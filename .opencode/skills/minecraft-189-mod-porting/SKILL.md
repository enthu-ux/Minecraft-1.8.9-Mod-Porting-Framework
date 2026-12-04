---
name: Minecraft 1.8.9 Mod Porting
description: Port a Minecraft mod from an older version (1.5.2, 1.6.4, 1.7.10, 1.9, 1.10.2, 1.11.2, 1.12.2, …) to Minecraft 1.8.9 Forge 11.15.1.2318 using the porting framework in this repository. Use when asked to port, resume, verify, or document a 1.8.9 mod port, or to investigate a 1.8.9 API/migration problem.
---

# Minecraft 1.8.9 Mod Porting

Route your work through the framework's documentation. **Do not rely on memory of modern Forge — this framework targets Forge 11.15.1.2318 / MCP `stable_22` / JDK 8 / ForgeGradle 2.1 / Gradle 2.7.**

## Framework root and path rule

The **framework root** is the directory that contains this `SKILL.md` together with the `docs/`, `mods/`, `staging/`, and `templates/` folders (OpenCode supplies the skill's base directory). Resolve every path below against that root — **do not assume it is the current working directory**. In a project-local install the framework root is the repository root; in a global install it is the skill directory; a mod project may be the working directory while the docs still resolve from the skill's base.

## Document map (read only what you need)

| You need… | Read |
|---|---|
| The rules every port must follow | `docs/core/PORTING_PRINCIPLES.md` |
| What is authoritative (source vs target) and how to handle conflicts | `docs/core/SOURCE_AUTHORITY.md` |
| The 1.8.9/Forge baseline and the present/absent API map | `docs/core/TARGET_ENVIRONMENT.md` |
| Phases, milestones, gates, status model | `docs/core/PORTING_WORKFLOW.md` |
| Build/reobf/deploy steps and verification labels | `docs/core/VALIDATION_AND_TESTING.md` |
| How to write/record knowledge | `docs/core/DOCUMENTATION_STANDARDS.md` |
| Vanilla 1.8.9 internals | `docs/reference/MINECRAFT_1.8.9.md` |
| Forge 1.8.9 APIs | `docs/reference/FORGE_1.8.9.md` |
| Confirming a symbol exists / mappings / `javap` | `docs/reference/MAPPINGS_AND_API_DISCOVERY.md` |
| How to implement a subsystem | `docs/subsystems/<SUBSYSTEM>.md` |
| Failures to avoid | `docs/REJECTED_APPROACHES.md` and `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md` |
| Open gaps/conflicts | `docs/KNOWN_LIMITATIONS.md` and `staging/07_DOCUMENTATION_CONFLICTS.md` |
| A specific mod's port | `mods/<mod>/STATUS.md` then its other files |
| Raw evidence for a claim | `staging/extractions/` (by record ID) and `staging/_audit/` |
| Templates for records/milestones/bugs/handoffs | `templates/` (`SOLUTION_RECORD`, `PORTING_MILESTONE`, `BUG_REPORT`, `HANDOFF_REPORT`, `MOD_PROFILE`) and `mods/_TEMPLATE.md` |

Subsystem IDs: `REGISTRIES_AND_LIFECYCLE`, `EVENTS`, `CLIENT_SERVER_SEPARATION`, `MODELS_AND_TEXTURES`, `BLOCKS_AND_ITEMS`, `ITEMS_AND_INVENTORY`, `RENDERING`, `TILE_ENTITIES_AND_DATA`, `NETWORKING`, `GUI_AND_CONTAINERS`, `ENERGY_AND_CAPABILITIES`, `WORLDGEN`, `COMPATIBILITY`, `MIXINS_AND_ACCESS_TRANSFORMERS`, `CONFIGURATION`, `COMMON_MIGRATION_PROBLEMS`.

---

## Core workflow

### Phase 1 — Initial investigation
1. Identify the mod and its **original Minecraft version**; locate the source (`mods/<mod>/SOURCE_ARCHITECTURE.md`, then the source tree).
2. Read existing port documentation: `mods/<mod>/STATUS.md`, `KNOWN_ISSUES.md`, `DECISIONS.md`.
3. Confirm the target: `docs/core/TARGET_ENVIRONMENT.md` (baseline). Note any documented deviation.
4. Read the universal rules: `docs/core/PORTING_PRINCIPLES.md`.
5. Search for this problem already being solved: `staging/extractions/` (grep), `docs/subsystems/*`, `docs/REJECTED_APPROACHES.md`, `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md`.
6. Understand the original architecture (Phase 2 continues this).

### Phase 2 — Source analysis
1. Investigate original mechanics/behaviour from the **source**, not memory (`docs/core/SOURCE_AUTHORITY.md`).
2. List dependencies; classify required vs optional vs embeddable (see `docs/subsystems/COMPATIBILITY.md`).
3. Identify important classes/subsystems and the subsystems they map to.
4. Enumerate source→target API differences; for each symbol **confirm present/absent/renamed** using `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.
5. **Never guess** a missing implementation detail. If it cannot be established, record it as unresolved.

### Phase 3 — Porting plan
1. Produce a **milestone-based** plan (one bounded feature per milestone) following `docs/core/PORTING_WORKFLOW.md`; write it to `mods/<mod>/PORTING_PLAN.md`.
2. Define milestone boundaries and acceptance criteria.
3. Document dependencies between milestones.
4. Identify testing requirements per milestone (`docs/core/VALIDATION_AND_TESTING.md`).
5. Identify risks and required investigations; add them to `mods/<mod>/KNOWN_ISSUES.md` / `PORTING_PLAN.md`.
6. Stop and get approval for the plan and for each next milestone.

### Phase 4 — Implementation
1. Implement **only the active milestone**.
2. Preserve original behaviour (formulas, recipes, state, NBT, GUI, networking, rendering intent).
3. **Consult existing patterns before inventing a solution** (`docs/subsystems/*`, `staging/extractions/`).
4. Avoid rewrites and new features.
5. Keep client/server separation correct (`docs/subsystems/CLIENT_SERVER_SEPARATION.md`).
6. Document significant decisions in `mods/<mod>/DECISIONS.md` and implementation detail in `IMPLEMENTATION_NOTES.md`.

### Phase 5 — Validation
Follow `docs/core/VALIDATION_AND_TESTING.md` exactly:
1. Build (offline) and check compiler output.
2. Run the explicit-reobf + two-direction `javap` gate.
3. Inspect relevant runtime logs.
4. Verify both client and server behaviour where applicable (dedicated-server smoke is mandatory before claiming side safety).
5. Compare behaviour against the original source.
6. **Never confuse compilation with a completed port.** Record the verification label; do not upgrade it without evidence.

### Phase 6 — Knowledge contribution
When a new technical problem is solved, add a **knowledge record** using `templates/SOLUTION_RECORD.md` (see `docs/core/DOCUMENTATION_STANDARDS.md` §3):
- problem, root cause (or "not established"), failed approaches, correct solution, technical explanation, applicability, verification label, evidence, limitations.
- Decide scope: universal (≥2 independent mods + corroborated cause) / target-version / Forge-version / source-version / mod-specific.
- File it in the right home: a fact → the matching `docs/reference/*`; a recipe → the matching `docs/subsystems/*`; a failure → `docs/REJECTED_APPROACHES.md`; an open item → `docs/KNOWN_LIMITATIONS.md`.

### Phase 7 — Handoff
Report: completed work; modified files; build status; testing status; known problems; current milestone; next recommended action; documentation updated. Use `templates/HANDOFF_REPORT.md` and record it in `mods/<mod>/STATUS.md`.

---

## Documentation navigation rules

- **Before touching a subsystem**, open its `docs/subsystems/<SUBSYSTEM>.md` and the two `docs/reference/*` facts it depends on.
- **Before solving a known class of problem**, search `staging/extractions/`, `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md`, and `docs/REJECTED_APPROACHES.md`.
- **Before modifying an existing port**, read `mods/<mod>/STATUS.md` and `mods/<mod>/KNOWN_ISSUES.md`.
- **Do not load unrelated documents.** Read the specific file/section needed; cite it.
- One authoritative home per fact: reference it, do not duplicate it.

## Behavioral rules (never break these)

- Faithful port, **not** rewrite.
- No invented mechanics. No fabricated APIs/methods/fields. No silent behaviour changes.
- No unverified assumption presented as a fact.
- Never ignore a documented mistake or rejected approach.
- No undocumented architectural change.
- Never skip testing.
- Never declare completion without evidence.

## When documentation is incomplete, outdated, contradictory, or inapplicable

Do **not** follow it blindly. Instead:
1. **Incomplete / missing** → investigate the source and the target (`docs/reference/MAPPINGS_AND_API_DISCOVERY.md`); record the finding and any unresolved question.
2. **Outdated** → trust the newer/evidenced statement; note the stale one; do not delete it.
3. **Contradictory** → record both statements with sources and the investigation required (`staging/07_DOCUMENTATION_CONFLICTS.md` pattern); do not choose arbitrarily.
4. **Inapplicable (different version/side/subsystem)** → do not transfer it; mark applicability and record why.
5. **Unknown root cause** → write "root cause not established" and open an investigation. Prefer explicit failure over a guessed fallback.

## Stop and ask when

- The plan or a milestone needs approval.
- A blocking API/behaviour question cannot be resolved from evidence.
- A decision would change architecture or public behaviour (deviations).
- Two documents conflict and neither is authoritative.

## Reference

- Baseline: MC 1.8.9 / Forge 11.15.1.2318 / MCP `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (`docs/core/TARGET_ENVIRONMENT.md`).
- Verification labels: `docs/core/VALIDATION_AND_TESTING.md` §2.
- Evidence: `staging/` (frozen) — cite record IDs (`BUILD-*`, `MODEL-*`, `RENDER-*`, `REG-*`, `NET-*`, `ENERGY-*`, `COMPAT-*`, `TE-*`, `MIXIN-*`, `ITEM-*`, `GUI-*`, `WORLDGEN-*`, `API-*`).
