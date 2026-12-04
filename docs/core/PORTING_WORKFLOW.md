# PORTING_WORKFLOW
### Minecraft 1.8.9 Mod Porting Framework — process, phases, and milestones

- **Status:** populated from the approved architecture (`staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md`).
- **Evidence base:** the phase/milestone structures documented across the audited ports — `staging/extractions/01_build_toolchain_reobf.md`, the phase tables in `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md`, and the mod audits in `staging/_audit/` (BuildCraft `PORT_PLAN.md`, AE1 `STATE.md`, Actually Additions `STATE.md`/`PORT_PLAN.md`, JEI `PORT_PLAN.md`, Extra Utilities milestone model).
- **Scope:** the process. This document owns phases/gates/milestones/status. It does **not** own build commands (→ `VALIDATION_AND_TESTING.md`), technical facts (→ `TARGET_ENVIRONMENT.md`), or rules (→ `PORTING_PRINCIPLES.md`).

---

## 1. Purpose

To make porting **incremental, reviewable, and evidence-based** (project principles 4 and 6). A port advances one milestone at a time, each with a defined scope and an acceptance gate, and stops for approval before the next.

## 2. The phase model

Phases are the large-scale plan; milestones are the small implementation steps inside Phase 4. Each phase has an entry condition and an exit gate.

| Phase | Name | Output | Exit gate |
|---|---|---|---|
| **P0** | Scaffold & toolchain | project skeleton, pinned baseline, offline build | build GREEN under the baseline; reobf verified (see `VALIDATION_AND_TESTING.md`) |
| **P1** | Source inventory | list of source modules/registries/proxies/assets | inventory reviewed against the source tree |
| **P2** | API delta | source→target mapping of every referenced symbol | every unresolved symbol classified present/absent/renamed |
| **P3** | Port plan | ordered milestone list with acceptance criteria | plan approved (user/maintainer) |
| **P4** | Implementation | milestone-by-milestone port | each milestone passes its gate before the next begins |
| **P5** | Verification | build + dedicated-server smoke + client test | verification taxonomy satisfied for claimed features |
| **P6** | Release | release artifact + evidence + docs | artifact hash recorded; remaining gaps documented |

This phase naming is corroborated by AE1 (`Phase 0–7` with a phase-gate table), Actually Additions (`Phase 0 passed … Phase 4 not started`), JEI (`Phase 4 batch`, gates), and BuildCraft (Phases 0–8 + post-release slices). **Adopt the phase *concept*; keep the project's own numbering if it differs.**

## 3. The milestone model (Phase 4)

- **One milestone implements one bounded feature or subsystem slice** ("isolated scope, one feature at a time"). Evidence: Extra Utilities `PORTING_STATUS.md` ("after every milestone the assistant always suggests the next single feature; the user picks before work starts"); BuildCraft slice plan.
- Each milestone entry records:
  1. **Scope** — what is being ported, referencing source files/classes.
  2. **Acceptance criteria** — observable results.
  3. **Dependencies** — preceding milestones / APIs.
  4. **Status** — using the status vocabulary (§4).
  5. **Evidence** — build log, jar hash, smoke output, test results.
  6. **Deviations** — any intentional divergence.
  7. **Next action** — the decision required before continuing.
- **Do not batch milestones silently.** Grouping is allowed only when explicitly agreed (e.g. EU "M12+M13 committed unverified per user order"), and the grouping must be recorded.
- **Do not start the next milestone without approval.** (Principle 4; the ports repeatedly state "DO NOT begin X before approval".)

### Milestone size heuristics (from the corpus)
- Prefer the smallest bounded unit (a block+TE, a menu, a packet family).
- Large subsystems are sub-sliced (BuildCraft `9a–9h`; IC2 `M04` cable/`M05`…; AA `r28…r31`).
- Verification-heavy rendering work may need multiple fix rounds within one milestone (OpenBlocks glider fix loops).

## 4. Status model

Every milestone and every mod has a status drawn from the vocabulary in **`VALIDATION_AND_TESTING.md` §2** (the single home). Summary here:

- `ASSERTED` — documented but not built/tested.
- `BUILD_VERIFIED` — compiles/reobfs with evidence.
- `SERVER_VERIFIED` — dedicated-server smoke passed.
- `USER_ATTESTED` — in-game result reported by the user (the observed ceiling; no agent-run client test exists in the corpus).
- `PARTIALLY_VERIFIED` — some conditions only.
- `UNVERIFIED` — proposed/assumed.
- `REJECTED` — investigated and found incorrect.

**Never promote a lower level to a higher one without the corresponding evidence** (`REG-007`, `ENERGY-005` show why).

## 5. The decision queue

- Maintain an explicit **open-questions / decisions** list per port (`staging/06_UNRESOLVED_QUESTIONS.md` shows 76 such items across the corpus).
- Items are: blocking (must resolve before a milestone), non-blocking (can proceed), or delegated (user/maintainer decision).
- A milestone with a blocking item cannot be marked done.

## 6. Handoff

At the end of a session/milestone, record a handoff with:
- current phase and milestone;
- what was built and its **deployed artifact hash** (if deployed);
- status + evidence;
- open questions and blocking items;
- the exact next action.

Evidence: the handoff/state files audited (`STATE.md`, `HANDOFF.md`, `SESSION_HANDOFF.md`) and the "session handover" sections in the `PORTING_LOG`s.

## 7. Failure handling during a milestone (principle 8)

- When something fails, **capture the failure explicitly**: the symptom, the evidence (log/crash), and the investigation. Do not mask it with a fallback.
- If a fix is a **workaround**, label it. If the **root cause is unknown**, write that verbatim and open a question. (Examples: `RENDER-020`, `RENDER-006`, `ENERGY-005`.)
- Failed attempts are preserved in `docs/REJECTED_APPROACHES.md` when they become reusable knowledge.
- If a milestone cannot satisfy its acceptance criteria under the target, record a **deviation** (`SOURCE_AUTHORITY.md` §6) rather than silently adjusting the criteria.

## 8. Phase-4 loop (per milestone)

```
1. Pick + record the milestone scope (from the approved plan).
2. Resolve the API delta for the symbols it touches (authority rank 2/3).
3. Implement against the source's behaviour (authority rank 1).
4. Build + verify (VALIDATION_AND_TESTING.md): clean build → explicit reobf → javap gate.
5. Deploy the verified artifact (hash receipt) before smoke.
6. Dedicated-server smoke; then user client test where required.
7. Record status + evidence; open any questions; note deviations.
8. Update the plan and propose the next single milestone; STOP for approval.
```

## 9. What the workflow must not do

- Must not implement more than the current milestone.
- Must not introduce new features or redesigns (principle 1).
- Must not mark a milestone done on compile success alone.
- Must not resolve an open question by assumption.

## 10. References

- `PORTING_PRINCIPLES.md` §4.C/§4.E — rules this workflow enforces.
- `VALIDATION_AND_TESTING.md` — gates, status vocabulary, evidence format.
- `SOURCE_AUTHORITY.md` — phase P2 API-delta authority.
- `DOCUMENTATION_STANDARDS.md` — how milestone records and status are written.
- `staging/07_DOCUMENTATION_CONFLICTS.md` — where the phase/status conflicts across ports are catalogued.
- `templates/PORTING_MILESTONE.md` — the milestone record.

*Populated from the approved architecture; the phase concept is corroborated across ports but each project may keep its own numbering. No technical fact invented.*
