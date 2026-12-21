import { test, expect } from "bun:test";
import { mkdtempSync, mkdirSync, writeFileSync, readFileSync, symlinkSync, statSync, lstatSync, readlinkSync, existsSync, chmodSync } from "node:fs";
import { join, dirname } from "node:path";
import { tmpdir } from "node:os";
import { sync, check } from "./render.ts";

const tmp = () => mkdtempSync(join(tmpdir(), "render-test-"));
function put(root: string, rel: string, content: string | Buffer) {
  mkdirSync(dirname(join(root, rel)), { recursive: true });
  writeFileSync(join(root, rel), content);
}
const read = (root: string, rel: string) => readFileSync(join(root, rel), "utf8");

const MANIFEST = `params: [NAME, LICENSE]
options: [WEB]
files:
  - { path: managed.md, status: managed }
  - { path: raw.md, status: managed, raw: true }
  - { path: seed.md, status: seed }
  - { path: CLAUDE.md, status: seed }
  - { path: AGENTS.md, status: seed }
  - { path: imports.md, status: seed }
  - { path: dir/, status: managed }
  - { path: web.md, status: managed, when: WEB }
  - { path: both.md, status: managed, when: "WEB, LICENSE" }
  - { path: LICENSE, status: seed, from: "licenses/{{LICENSE}}", when: LICENSE }
  - { path: team.md, status: seed, from: variants/team.md, when: WEB }
  - { path: team.md, status: seed, from: variants/solo.md, when: "!WEB" }
`;

function template(version = "v1") {
  const t = tmp();
  put(t, "template/manifest.yml", MANIFEST);
  put(t, "managed.md", `# {{NAME}} ${version}\n`);
  put(t, "seed.md", "seed {{NAME}}\n");
  put(t, "CLAUDE.md", "@managed.md\n@web.md\n@team.md\n@other.md\nsee @web.md\n");
  put(t, "AGENTS.md", "@managed.md\n@web.md\n@team.md\n@other.md\nsee @web.md\n");
  put(t, "imports.md", "@web.md\n");
  put(t, "raw.md", "{{NAME}}\n");
  put(t, "dir/ci.yml", "run: echo ${{ github.sha }} {{NAME}} {{NOT_A_PARAM_HERE}}\n");
  put(t, "dir/blob.bin", Buffer.from([0, 1, 2, 123, 123, 78, 65, 77, 69, 125, 125]));
  put(t, "dir/hook.sh", "#!/bin/sh\n");
  chmodSync(join(t, "dir/hook.sh"), 0o755);
  put(t, "real/skill.md", "x\n");
  symlinkSync("../real/skill.md", join(t, "dir/link.md"));
  put(t, "web.md", "web\n");
  put(t, "both.md", "both\n");
  put(t, "licenses/MIT", "MIT {{NAME}}\n");
  put(t, "template-only.md", "never copied\n");
  put(t, "variants/team.md", "team\n");
  put(t, "variants/solo.md", "solo\n");
  return t;
}

function project(answers: { web?: boolean; license?: string; exclude?: string } = {}) {
  const p = tmp();
  put(p, ".template-answers.yml", `template: me/tpl\nparams:\n  NAME: run-coach\n  LICENSE: ${answers.license ?? "none"}\noptions:\n  WEB: ${answers.web ?? false}\n${answers.exclude ? `exclude: ${answers.exclude}\n` : ""}`);
  return p;
}

test("new project: renders parameters, keeps ${{ }}, binaries, exec bits and symlinks", () => {
  const t = template();
  const p = project({ license: "MIT" });
  const { report } = sync({ template: t, project: p });
  expect(report.every(([a]) => a === "add")).toBe(true);
  expect(read(p, "managed.md")).toBe("# run-coach v1\n");
  expect(read(p, "dir/ci.yml")).toBe("run: echo ${{ github.sha }} run-coach {{NOT_A_PARAM_HERE}}\n");
  expect(readFileSync(join(p, "dir/blob.bin"))).toEqual(readFileSync(join(t, "dir/blob.bin")));
  expect(statSync(join(p, "dir/hook.sh")).mode & 0o111).toBeTruthy();
  expect(lstatSync(join(p, "dir/link.md")).isSymbolicLink()).toBe(true);
  expect(readlinkSync(join(p, "dir/link.md"))).toBe("../real/skill.md");
  expect(read(p, "LICENSE")).toBe("MIT run-coach\n");
  expect(read(p, "raw.md")).toBe("{{NAME}}\n");
  expect(existsSync(join(p, "web.md"))).toBe(false);
  expect(existsSync(join(p, "template-only.md"))).toBe(false);
  expect(read(p, "team.md")).toBe("solo\n");
});

test("when: a list needs every item", () => {
  for (const [web, license, expected] of [[true, "MIT", true], [true, "none", false], [false, "MIT", false]] as const) {
    const p = project({ web, license });
    sync({ template: template(), project: p });
    expect(existsSync(join(p, "both.md"))).toBe(expected);
  }
});

test("CLAUDE.md, AGENTS.md: the import of a file the project does not get is dropped, the others are kept", () => {
  const off = project();
  sync({ template: template(), project: off });
  for (const f of ["CLAUDE.md", "AGENTS.md"]) expect(read(off, f)).toBe("@managed.md\n@team.md\n@other.md\nsee @web.md\n");
  expect(read(off, "imports.md")).toBe("@web.md\n"); // only CLAUDE.md and AGENTS.md are filtered
  const on = project({ web: true });
  sync({ template: template(), project: on });
  for (const f of ["CLAUDE.md", "AGENTS.md"]) expect(read(on, f)).toBe("@managed.md\n@web.md\n@team.md\n@other.md\nsee @web.md\n");
  const excl = project({ web: true, exclude: "[web.md]" });
  sync({ template: template(), project: excl });
  for (const f of ["CLAUDE.md", "AGENTS.md"]) expect(read(excl, f)).toBe("@managed.md\n@team.md\n@other.md\nsee @web.md\n");
});

test("update: untouched managed files follow the template, edited ones are conflicts, seeds never move", () => {
  const v1 = template("v1");
  const v2 = template("v2");
  put(v2, "seed.md", "new seed\n");
  const p = project();
  sync({ template: v1, project: p });
  put(p, "seed.md", "my seed\n");
  put(p, "dir/ci.yml", "my ci\n");
  put(v2, "dir/ci.yml", "new ci\n");
  const { report } = sync({ template: v2, project: p, base: v1 });
  const act = Object.fromEntries(report.map(([a, r]) => [r, a]));
  expect(act["managed.md"]).toBe("update");
  expect(read(p, "managed.md")).toBe("# run-coach v2\n");
  expect(act["dir/ci.yml"]).toBe("conflict");
  expect(read(p, "dir/ci.yml")).toBe("my ci\n");
  expect(act["seed.md"]).toBe("keep");
  expect(read(p, "seed.md")).toBe("my seed\n");
});

test("update: a file only the project changed is kept, not a conflict", () => {
  const v1 = template("v1");
  const p = project();
  sync({ template: v1, project: p });
  put(p, "dir/ci.yml", "my ci\n");
  const { report } = sync({ template: template("v2"), project: p, base: v1 });
  const act = Object.fromEntries(report.map(([a, r]) => [r, a]));
  expect(act["dir/ci.yml"]).toBe("keep");
  expect(read(p, "dir/ci.yml")).toBe("my ci\n");
});

test("update: a file dropped by the template is deleted only if untouched", () => {
  const v1 = template();
  const p = project({ web: true });
  sync({ template: v1, project: p });
  put(p, "dir/hook.sh", "#!/bin/sh\necho mine\n");
  const v2 = template();
  put(v2, "template/manifest.yml", MANIFEST.replace("  - { path: web.md, status: managed, when: WEB }\n", "").replace("dir/", "dir/ci.yml"));
  const { report } = sync({ template: v2, project: p, base: v1 });
  const act = Object.fromEntries(report.map(([a, r]) => [r, a]));
  expect(act["web.md"]).toBe("delete");
  expect(existsSync(join(p, "web.md"))).toBe(false);
  expect(act["dir/hook.sh"]).toBe("conflict");
  expect(existsSync(join(p, "dir/hook.sh"))).toBe(true);
});

test("conversion (no base): differing files are conflicts, existing seeds are kept, dry run writes nothing", () => {
  const t = template();
  const p = project();
  put(p, "managed.md", "existing\n");
  put(p, "seed.md", "existing seed\n");
  const dry = sync({ template: t, project: p, dryRun: true });
  expect(existsSync(join(p, "dir/ci.yml"))).toBe(false);
  const act = Object.fromEntries(dry.report.map(([a, r]) => [r, a]));
  expect(act["managed.md"]).toBe("conflict");
  expect(act["seed.md"]).toBe("keep");
  expect(act["dir/ci.yml"]).toBe("add");
});

test("check: unknown parameters and missing paths are reported", () => {
  const t = template();
  expect(check(t)).toEqual(["dir/ci.yml: unknown parameter {{NOT_A_PARAM_HERE}}"]);
  put(t, "template/manifest.yml", MANIFEST + "  - { path: missing.md, status: managed }\n");
  expect(check(t)).toContain("missing.md: missing");
});

test("exclude: listed files and folders are never written, even when missing", () => {
  const p = project({ exclude: "[seed.md, dir/]" });
  const { report } = sync({ template: template(), project: p });
  expect(report.map(([, r]) => r)).not.toContain("seed.md");
  expect(existsSync(join(p, "seed.md"))).toBe(false);
  expect(existsSync(join(p, "dir/ci.yml"))).toBe(false);
  expect(existsSync(join(p, "managed.md"))).toBe(true);
});

test("a parameter cannot point a source outside the template", () => {
  const p = project({ license: "../../etc/passwd" });
  expect(() => sync({ template: template(), project: p })).toThrow("outside the template");
});

test("update: a folder that becomes a link is replaced when the sync deletes all its files, else it is a conflict", () => {
  const MANIFEST_V1 = "params: []\noptions: []\nfiles:\n  - { path: skill/, status: managed }\n";
  const MANIFEST_V2 = "params: []\noptions: []\nfiles:\n  - { path: real/, status: managed }\n  - { path: skill, status: managed }\n";
  const v1 = tmp();
  put(v1, "template/manifest.yml", MANIFEST_V1);
  put(v1, "skill/SKILL.md", "x\n");
  put(v1, "skill/sub/a.md", "a\n");
  const v2 = tmp();
  put(v2, "template/manifest.yml", MANIFEST_V2);
  put(v2, "real/SKILL.md", "x\n");
  symlinkSync("real", join(v2, "skill"));
  const answers = "template: me/tpl\nparams: {}\noptions: {}\n";
  const clean = tmp();
  put(clean, ".template-answers.yml", answers);
  sync({ template: v1, project: clean });
  const dry = sync({ template: v2, project: clean, base: v1, dryRun: true });
  expect(dry.report).toContainEqual(["add", "skill"]);
  expect(lstatSync(join(clean, "skill")).isDirectory()).toBe(true);
  sync({ template: v2, project: clean, base: v1 });
  expect(lstatSync(join(clean, "skill")).isSymbolicLink()).toBe(true);
  expect(read(clean, "real/SKILL.md")).toBe("x\n");
  sync({ template: v2, project: clean, base: v1 }); // again: nothing is removed through the link
  expect(read(clean, "real/SKILL.md")).toBe("x\n");
  const edited = tmp();
  put(edited, ".template-answers.yml", answers);
  sync({ template: v1, project: edited });
  put(edited, "skill/SKILL.md", "mine\n");
  const { report } = sync({ template: v2, project: edited, base: v1 });
  expect(report).toContainEqual(["conflict", "skill"]);
  expect(read(edited, "skill/SKILL.md")).toBe("mine\n");
});
