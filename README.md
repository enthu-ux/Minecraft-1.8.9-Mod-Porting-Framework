# Minecraft 1.8.9 Mod Porting Framework

A documentation-driven framework for porting Minecraft mods from older versions (1.5.2, 1.6.4, 1.7.10, 1.9, 1.9.4, 1.10.2, 1.11.2, 1.12.2, …) to **Minecraft 1.8.9 / Forge 11.15.1.2318**.

It is packaged as an AI coding-agent skill plus a body of technical documentation, all derived from a read-only audit of real 1.8.9 ports.

**Target baseline:** Minecraft 1.8.9 · Forge 11.15.1.2318 · MCP `stable_22` · JDK 8 · ForgeGradle 2.1 · Gradle 2.7.

**Framework version:** 0.1.0 (see `VERSION` and `CHANGELOG.md`).

---

## The skill

| | |
|---|---|
| **File** | `.opencode/skills/minecraft-189-mod-porting/SKILL.md` |
| **Skill ID** | `minecraft-189-mod-porting` (path-derived) |
| **Entry point** | The skill is the workflow/navigation guide; it points to the technical docs rather than repeating them. |

### Using it

When OpenCode is started in this repository, the skill is discovered automatically from `.opencode/skills/` (no config required). Ask the agent to port, resume, verify, or document a 1.8.9 port, or to investigate a 1.8.9 API/migration problem — or invoke it explicitly by mentioning `@minecraft-189-mod-porting` in a prompt.

### Installing it elsewhere

OpenCode discovers project skills under `.opencode/skills/`, and global skills under `~/.config/opencode/skills/` (also `~/.claude/skills`, `~/.agents/skills`).

- **Project-local (default):** start OpenCode with this repository as the working directory — `.opencode/skills/minecraft-189-mod-porting/SKILL.md` is found automatically.
- **Global (user-wide):** OpenCode expects the file at `<global-skills>/minecraft-189-mod-porting/SKILL.md`. **Do not copy the repository root as-is** — that nests `.opencode/skills/...` and will not be discovered. Instead, copy the skill file and place its supporting documentation **beside it**, so the skill's relative paths resolve:
  ```
  <global-skills>/minecraft-189-mod-porting/
      SKILL.md
      docs/
      mods/
      staging/
      templates/
  ```
  where `<global-skills>` is `~/.config/opencode/skills`, `~/.claude/skills`, or `~/.agents/skills`. This is currently a manual copy.
- **Extra source:** alternatively, add a directory that contains `minecraft-189-mod-porting/SKILL.md` to the `skills` array in `opencode.json(c)`.

**Path resolution:** `SKILL.md` resolves its paths from the **framework root** — the directory containing `docs/`, `mods/`, `staging/`, `templates/` and `SKILL.md` itself (OpenCode supplies the skill's base directory). In the project-local layout that is this repository root; in the global layout it is the `minecraft-189-mod-porting/` directory above. Do **not** assume the current working directory is the framework root — verify by loading the skill from the repository root and from a nested mod project directory.

To hide the skill from automatic discovery but still load it on demand, set `metadata: { "opencode/autoinvoke": false }` in the frontmatter (or `disable-model-invocation: true`).

---

## How the framework is organised

```
SKILL.md                                      ← in .opencode/skills/minecraft-189-mod-porting/
docs/
  core/          universal rules, authority, target baseline, workflow, validation, doc standards
  reference/     MINECRAFT_1.8.9, FORGE_1.8.9, MAPPINGS_AND_API_DISCOVERY
  subsystems/    16 subsystem implementation guides
mods/            per-port documentation (21 discovered ports, 7 files each) + README + _TEMPLATE
templates/       document templates (MOD_PROFILE, PORTING_MILESTONE, BUG_REPORT, SOLUTION_RECORD, HANDOFF_REPORT)
staging/         FROZEN evidence layer (audit → extraction records → analysis → architecture)
```

### Where to look

| Question | Document |
|---|---|
| Rules every port follows | `docs/core/PORTING_PRINCIPLES.md` |
| Source vs target authority; conflicts | `docs/core/SOURCE_AUTHORITY.md` |
| Baseline and absent-API map | `docs/core/TARGET_ENVIRONMENT.md` |
| Phases, milestones, gates | `docs/core/PORTING_WORKFLOW.md` |
| Build/reobf/deploy + verification labels | `docs/core/VALIDATION_AND_TESTING.md` |
| How to record knowledge | `docs/core/DOCUMENTATION_STANDARDS.md` |
| Vanilla / Forge / mappings | `docs/reference/*.md` |
| Implementing a subsystem | `docs/subsystems/*.md` |
| A specific mod | `mods/<mod>/STATUS.md` … |
| Raw evidence for a claim | `staging/extractions/` (by record ID) |

---

## Core workflow (summary)

The skill drives seven phases: **Initial investigation → Source analysis → Porting plan → Implementation → Validation → Knowledge contribution → Handoff.** Each phase is detailed in `SKILL.md` with references to the documents above. Key invariants: faithful port (not a rewrite), no invented APIs/mechanics, milestone-by-milestone work, mandatory dedicated-server smoke, and no completion claim without evidence.

## Evidence and provenance

- `staging/` is the **immutable evidence layer**: `00_DOCUMENTATION_INVENTORY.md`, the analysis (`01`–`07`), the architecture (`08`), the 216 knowledge records (`extractions/`), and the per-mod audits (`_audit/`).
- Framework documents cite evidence by **record ID** (`BUILD-*`, `MODEL-*`, `RENDER-*`, `REG-*`, `NET-*`, `ENERGY-*`, `COMPAT-*`, `TE-*`, `MIXIN-*`, `ITEM-*`, `GUI-*`, `WORLDGEN-*`, `API-*`).
- Contradictions are recorded, never silently resolved (`staging/07_DOCUMENTATION_CONFLICTS.md`); open gaps are marked `UNRESOLVED`.
- The audit and all population stages were **read-only with respect to mod source code**.

## Project files

- `VERSION`, `CHANGELOG.md` — framework versioning.
- `LICENSE` (MIT) and `NOTICE.md` — cover the framework's **own** material only; upstream mod material is not covered.
- `tools/check-docs.ps1` — checks internal links, obsolete verification labels, and duplicate knowledge IDs (`pwsh -File tools/check-docs.ps1`).

## Maintaining the framework

See `docs/core/DOCUMENTATION_STANDARDS.md`: one authoritative home per fact, reference instead of copying, mark unresolved items, and promote a pattern to universal only with ≥2 independent mods and a corroborated root cause.

## Not a 1.8.9 port

Reference-only / other-version trees (AE2, Sophisticated Mods, Tom's Storage, Create, decompiled trees, and the `brainstorming` reimplementation) are listed in `mods/README.md` and do not have port documentation.
