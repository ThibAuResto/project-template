// Strict-YAML check of the front matter of skills, agents and rules. Usage: bun check-headers.ts <root>
// A skill or agent must have a header; a rule without one is allowed (it then applies everywhere).
// Home-made skills also get the 50-300 character description of .claude/rules/skills.md; third-party
// skills are only parsed, never fixed here.
import { Glob } from "bun";

const root = process.argv[2] ?? ".";
const thirdParty = new Set(Object.keys((await Bun.file(`${root}/skills-lock.json`).json()).skills));
for (const s of ["find-docs", "modern-web-guidance", "playwright-cli"]) thirdParty.add(s);

const errors: string[] = [];
const check = async (pattern: string, kind: "skill" | "agent" | "rule") => {
  for (const f of [...new Glob(pattern).scanSync({ cwd: root })].sort()) {
    const m = (await Bun.file(`${root}/${f}`).text()).match(/^---\n([\s\S]*?)\n---\n/);
    if (!m) {
      if (kind !== "rule") errors.push(`${f}: no front matter`);
      continue;
    }
    let header: any;
    try {
      header = Bun.YAML.parse(m[1]);
    } catch (e) {
      errors.push(`${f}: invalid YAML (${String(e).replace(/^\w*Error: /, "")})`);
      continue;
    }
    if (kind === "rule") continue;
    const d = header?.description;
    if (typeof d !== "string") {
      errors.push(`${f}: description is not a string`);
      continue;
    }
    if (kind === "skill" && !thirdParty.has(f.split("/")[2]) && (d.length < 50 || d.length > 300))
      errors.push(`${f}: description is ${d.length} characters, expected 50 to 300`);
  }
};
await check(".claude/skills/*/SKILL.md", "skill");
await check(".claude/agents/*.md", "agent");
await check(".claude/rules/*.md", "rule");

if (errors.length) {
  console.error(errors.join("\n"));
  process.exit(1);
}
console.log("headers ok");
