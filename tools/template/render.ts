#!/usr/bin/env bun
// Renders the project template into a project and keeps it in sync (skill `bootstrap`).
//
//   bun tools/template/render.ts sync --template <dir> --project <dir> [--base <dir>] [--dry-run]
//   bun tools/template/render.ts check --template <dir>
//
// sync: renders the template at <dir> with the answers of <project>/.template-answers.yml and
// writes it into the project. --base is the template at the version the project came from:
// a `managed` file the project left as that version rendered it is replaced without asking,
// a file it changed is a conflict, left alone and reported. With no --base (new project,
// conversion), any existing file that differs is a conflict. A `seed` file is only written
// when it is missing. Files outside template/manifest.yml, and those listed under `exclude:` in
// the answers, are never read nor written. In CLAUDE.md and AGENTS.md, a line that is exactly `@<path>` (an import)
// is dropped when <path> is a manifest path the project does not get (option off, or excluded).
// Prints one line per file (`add`, `update`, `delete`, `conflict`, `keep`) and the folder
// holding the rendered template, to diff the conflicts against.
//
// check: every manifest path exists and every {{PARAM}} in the files it lists is a known
// parameter (`raw: true` entries are copied verbatim and not scanned). Exit code 1 on any problem.
import { mkdtempSync, readFileSync, writeFileSync, mkdirSync, lstatSync, readdirSync, readlinkSync, symlinkSync, rmSync, chmodSync, existsSync } from "node:fs";
import { dirname, join, relative, isAbsolute } from "node:path";
import { tmpdir } from "node:os";

type Status = "managed" | "seed";
type Entry = { path: string; status: Status; when?: string; from?: string; raw?: boolean };
type Manifest = { params: string[]; options: string[]; files: Entry[] };
type Answers = { template: string; params: Record<string, string>; options: Record<string, boolean>; exclude: string[] };

const PLACEHOLDER = /\{\{([A-Z][A-Z0-9_]*)\}\}/g;

export function loadManifest(templateDir: string): Manifest {
  return Bun.YAML.parse(readFileSync(join(templateDir, "template/manifest.yml"), "utf8")) as Manifest;
}

export function loadAnswers(projectDir: string): Answers {
  const a = Bun.YAML.parse(readFileSync(join(projectDir, ".template-answers.yml"), "utf8")) as Answers;
  return { template: a.template, params: a.params ?? {}, options: a.options ?? {}, exclude: a.exclude ?? [] };
}

// An option is on when true; a parameter is on when set and not "none". "!X" negates; "A, B" needs both.
function enabled(when: string | undefined, a: Answers): boolean {
  if (!when) return true;
  if (when.includes(",")) return when.split(",").every((w) => enabled(w.trim(), a));
  if (when.startsWith("!")) return !enabled(when.slice(1), a);
  if (when in a.options) return a.options[when] === true;
  const v = a.params[when];
  return v !== undefined && v !== "" && v !== "none";
}

function substitute(text: string, params: Record<string, string>, known: Set<string>): string {
  return text.replace(PLACEHOLDER, (m, name: string) => {
    if (!known.has(name)) return m;
    const v = params[name];
    if (v === undefined) throw new Error(`parameter ${name} has no value in .template-answers.yml`);
    return v;
  });
}

// A path (possibly built from an answer, like LICENSE) must stay inside its root.
function inside(root: string, rel: string) {
  const r = relative(root, join(root, rel));
  if (isAbsolute(rel) || r.startsWith("..") || isAbsolute(r)) throw new Error(`path outside the template: ${rel}`);
}

// Paths the project opted out of (`exclude:` in its answers; a trailing / covers a folder).
const excluded = (a: Answers, rel: string) => a.exclude.some((x) => (x.endsWith("/") ? rel.startsWith(x) : rel === x));

const isBinary = (buf: Buffer) => buf.subarray(0, 8000).includes(0);

// Every file (or symlink) under a manifest path, relative to root; symlinks are not followed.
function walk(root: string, rel: string): string[] {
  const abs = join(root, rel);
  const st = lstatSync(abs);
  if (!st.isDirectory()) return [rel];
  return readdirSync(abs).sort().flatMap((name) => walk(root, join(rel, name)));
}

type Node = { kind: "file"; data: Buffer; mode: number } | { kind: "link"; target: string };

function readNode(path: string): Node | undefined {
  let st;
  try { st = lstatSync(path); } catch { return undefined; }
  if (st.isDirectory()) return undefined;
  if (st.isSymbolicLink()) return { kind: "link", target: readlinkSync(path) };
  return { kind: "file", data: readFileSync(path), mode: st.mode & 0o777 };
}

function sameNode(a: Node | undefined, b: Node | undefined): boolean {
  if (!a || !b) return a === b;
  if (a.kind === "link" || b.kind === "link") return a.kind === b.kind && (a as any).target === (b as any).target;
  return a.data.equals(b.data);
}

function writeNode(path: string, node: Node) {
  mkdirSync(dirname(path), { recursive: true });
  rmSync(path, { force: true });
  if (node.kind === "link") symlinkSync(node.target, path);
  else { writeFileSync(path, node.data); chmodSync(path, node.mode); }
}

// Renders the template into a fresh folder; returns it with each rendered path's status.
export function render(templateDir: string, a: Answers): { dir: string; status: Map<string, Status> } {
  const m = loadManifest(templateDir);
  const known = new Set(m.params);
  const out = mkdtempSync(join(tmpdir(), "template-render-"));
  const status = new Map<string, Status>();
  const rendered = new Set(m.files.filter((e) => enabled(e.when, a)).map((e) => e.path));
  const left = new Set(m.files.map((e) => e.path).filter((p) => !rendered.has(p) || excluded(a, p)));
  for (const e of m.files) {
    if (!enabled(e.when, a)) continue;
    const src = e.from ? substitute(e.from, a.params, known) : e.path;
    inside(templateDir, src); inside(out, e.path);
    for (const rel of walk(templateDir, src)) {
      const dest = e.from ? e.path : rel;
      const node = readNode(join(templateDir, rel))!;
      if (node.kind === "file" && !e.raw && !isBinary(node.data)) {
        let text = substitute(node.data.toString("utf8"), a.params, known);
        if (dest === "CLAUDE.md" || dest === "AGENTS.md") text = text.split("\n").filter((l) => !(l.startsWith("@") && left.has(l.slice(1)))).join("\n");
        node.data = Buffer.from(text);
      }
      writeNode(join(out, dest), node);
      status.set(dest, e.status);
    }
  }
  return { dir: out, status };
}

export type Action = "add" | "update" | "delete" | "conflict" | "keep";

// Files under a folder, relative to root (a symlink counts as a file, and is not followed).
function filesUnder(root: string, rel: string): string[] {
  return readdirSync(join(root, rel), { withFileTypes: true }).flatMap((d) => {
    const r = join(rel, d.name);
    return d.isDirectory() ? filesUnder(root, r) : [r];
  });
}

// A path whose parent folder is a link (a skill folder that became a link) is not a file of its own.
function readOwn(root: string, rel: string): Node | undefined {
  const parts = rel.split("/");
  for (let i = 1; i < parts.length; i++) {
    const n = readNode(join(root, ...parts.slice(0, i)));
    if (n?.kind === "link") return undefined;
  }
  return readNode(join(root, rel));
}

export function sync(opts: { template: string; project: string; base?: string; dryRun?: boolean }) {
  const a = loadAnswers(opts.project);
  const next = render(opts.template, a);
  const base = opts.base ? render(opts.base, a) : undefined;
  const report: [Action, string][] = [];
  const paths = new Set([...next.status.keys(), ...(base?.status.keys() ?? [])]);
  const todo: { act: Action; rel: string; node?: Node; replaceDir?: boolean }[] = [];
  for (const rel of [...paths].sort()) {
    if (excluded(a, rel)) continue;
    const mine = readOwn(opts.project, rel);
    const theirs = next.status.has(rel) ? readNode(join(next.dir, rel)) : undefined;
    const old = base?.status.has(rel) ? readNode(join(base.dir, rel)) : undefined;
    const st = next.status.get(rel) ?? base!.status.get(rel)!;
    let act: Action;
    if (!theirs) {
      // Gone from the template (or its option turned off): remove only an untouched managed file.
      if (!mine) continue;
      act = st === "seed" ? "keep" : sameNode(mine, old) ? "delete" : "conflict";
    } else if (!mine) act = "add";
    else if (sameNode(mine, theirs) || st === "seed") act = "keep";
    else if (old && sameNode(theirs, old)) act = "keep"; // only the project changed it
    else if (old && sameNode(mine, old)) act = "update";
    else act = "conflict";
    todo.push({ act, rel, node: theirs });
  }
  // A path the template now makes a file or a link may be a folder in the project (a skill that moved
  // to a link): it is replaced when everything in it is deleted by this very sync, else it is a conflict.
  const deleted = new Set(todo.filter((t) => t.act === "delete").map((t) => t.rel));
  for (const t of todo) {
    if (t.act !== "add" || !existsSync(join(opts.project, t.rel))) continue;
    if (filesUnder(opts.project, t.rel).every((f) => deleted.has(f))) t.replaceDir = true;
    else t.act = "conflict";
  }
  if (!opts.dryRun) {
    for (const t of todo.filter((t) => t.act === "delete")) rmSync(join(opts.project, t.rel));
    for (const t of todo) {
      if (t.act !== "add" && t.act !== "update") continue;
      if (t.replaceDir) rmSync(join(opts.project, t.rel), { recursive: true });
      writeNode(join(opts.project, t.rel), t.node!);
    }
  }
  for (const t of todo) report.push([t.act, t.rel]);
  return { report, rendered: next.dir };
}

export function check(templateDir: string): string[] {
  const m = loadManifest(templateDir);
  const known = new Set(m.params);
  const problems: string[] = [];
  for (const e of m.files) {
    for (const item of e.when?.split(",") ?? []) {
      const w = item.trim().replace(/^!/, "");
      if (!m.options.includes(w) && !known.has(w)) problems.push(`${e.path}: unknown when ${e.when}`);
    }
    if (e.from || e.raw) { if (e.raw && !readNode(join(templateDir, e.path))) problems.push(`${e.path}: missing`); continue; }
    if (!existsSync(join(templateDir, e.path)) && !readNode(join(templateDir, e.path))) { problems.push(`${e.path}: missing`); continue; }
    for (const rel of walk(templateDir, e.path)) {
      const node = readNode(join(templateDir, rel))!;
      if (node.kind !== "file" || isBinary(node.data)) continue;
      for (const [, name] of node.data.toString("utf8").matchAll(PLACEHOLDER)) {
        if (!known.has(name!)) problems.push(`${rel}: unknown parameter {{${name}}}`);
      }
    }
  }
  return problems;
}

if (import.meta.main) {
  const [cmd, ...rest] = Bun.argv.slice(2);
  const flag = (name: string) => { const i = rest.indexOf(`--${name}`); return i >= 0 ? rest[i + 1] : undefined; };
  if (cmd === "sync" && flag("template") && flag("project")) {
    const { report, rendered } = sync({ template: flag("template")!, project: flag("project")!, base: flag("base"), dryRun: rest.includes("--dry-run") });
    for (const [act, rel] of report) if (act !== "keep" || rest.includes("--verbose")) console.log(`${act.padEnd(8)} ${rel}`);
    console.log(`rendered ${rendered}`);
    process.exit(report.some(([act]) => act === "conflict") ? 2 : 0);
  } else if (cmd === "check" && flag("template")) {
    const problems = check(flag("template")!);
    for (const p of problems) console.error(p);
    process.exit(problems.length ? 1 : 0);
  } else {
    console.error("usage: render.ts sync --template <dir> --project <dir> [--base <dir>] [--dry-run] [--verbose] | check --template <dir>");
    process.exit(64);
  }
}
