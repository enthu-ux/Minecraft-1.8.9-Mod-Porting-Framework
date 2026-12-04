# DOCUMENTATION_STANDARDS
### Minecraft 1.8.9 Mod Porting Framework — how to write and maintain the documentation

- **Status:** populated from the approved architecture (`staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md`).
- **Evidence base:** the audit's documentation findings (`staging/00_DOCUMENTATION_INVENTORY.md`), the extraction index (`staging/extractions/00_INDEX.md`), the conflicts register (`staging/07_DOCUMENTATION_CONFLICTS.md`), and the standards the architecture proposed.
- **Scope:** the rules for writing, structuring, and maintaining framework documentation. It is the practical implementation of project principle 7 (documentation).

---

## 1. Purpose

The audit showed the failure mode to avoid: ~150 port documents with duplicated, drifting, and contradictory status, no single authority per fact, and claims treated as verified. This document prevents recurrence by fixing **where a fact lives**, **how it is written**, and **how the set is maintained**.

## 2. The one-home rule (most important)

Every fact, rule, recipe, or status lives in **exactly one** document — its **authoritative home**. Everywhere else it is a **reference**, never a copy.

- A reference is `filename §heading` or a record ID (`MODEL-001`), never a restated explanation.
- If two documents need the same explanation, it is extracted to its home (a reference fact or a subsystem recipe) and both link to it.
- `SKILL.md` and `README.md` contain **no** technical detail.

### 2.1 Authority matrix
| Topic | Authoritative home |
|---|---|
| Universal porting principles/rules | `docs/core/PORTING_PRINCIPLES.md` |
| Source vs target authority; provenance; conflicts policy | `docs/core/SOURCE_AUTHORITY.md` |
| Target baseline, capability/absence map | `docs/core/TARGET_ENVIRONMENT.md` |
| Phases, milestones, gates, status process | `docs/core/PORTING_WORKFLOW.md` |
| Build/reobf/deploy, testing, verification taxonomy | `docs/core/VALIDATION_AND_TESTING.md` |
| Documentation rules | this file |
| Vanilla 1.8.9 API/engine facts | `docs/reference/MINECRAFT_1.8.9.md` |
| Forge 1.8.9 API facts | `docs/reference/FORGE_1.8.9.md` |
| Subsystem recipes/decision trees | `docs/subsystems/<file>.md` |
| Failed approaches | `docs/REJECTED_APPROACHES.md` |
| Open gaps & conflict summaries | `docs/KNOWN_LIMITATIONS.md` |
| Per-mod architecture/status/deviations | `mods/<mod>/` — the seven files (see `mods/_TEMPLATE.md`) |
| Raw evidence | `staging/` (frozen) |

## 3. The knowledge record format

New reusable knowledge is recorded as a **knowledge record** using the template `templates/SOLUTION_RECORD.md` (a superset of the `staging/extractions/` records):

```
# <PREFIX>-NNN — <short problem name>
## Origin            (mod, original MC version, target, source document, section)
## Problem
## Root Cause        (or: "Root cause not established in the documentation.")
## Incorrect Approaches   (or: "None documented.")
## Correct Solution
## Technical Explanation
## Applicability      (Universal / TARGET-VERSION / FORGE-VERSION / SOURCE-VERSION / Mod-specific)
## Verification       (label from VALIDATION_AND_TESTING.md §2)
## Evidence           (paths + headings + commits/logs)
## Limitations
```

Rules: preserve failed approaches; label workarounds; never state a root cause you did not establish; never claim runtime from compile; cite exact paths and headings.

## 4. Identifier scheme

| ID | Meaning | Home |
|---|---|---|
| `BUILD-`, `MODEL-`, `RENDER-`, `REG-`, `NET-`, `ENERGY-`, `COMPAT-`, `TE-`, `MIXIN-`, `ITEM-`, `GUI-`, `WORLDGEN-`, `API-` | knowledge records | `staging/extractions/` |
| `U-NNN` | universal candidate | `staging/01_UNIVERSAL_CANDIDATES.md` |
| `CONFLICT-NNN` | documentation conflict | `staging/07_DOCUMENTATION_CONFLICTS.md` |
| `R-XXn` | porting rule | `docs/core/PORTING_PRINCIPLES.md` |

IDs are **stable** — never renumber. When a record is superseded, annotate it rather than deleting it.

## 5. Status language

- Use the verification labels from `VALIDATION_AND_TESTING.md` §2 — that file is their only home.
- A status entry states: feature, label, evidence, date, instance.
- Do not write "done"/"complete"/"verified" without matching evidence. The audit found "PORT DONE" alongside "AWAITING USER TEST" and "user-verified" alongside "pending" (`staging/07`).

## 6. Applicability statements

Every reusable solution states its applicability class (see `PORTING_PRINCIPLES.md` §3). Do not claim a solution is universal without ≥2 independent mods and a corroborated root cause (`staging/01` §0).

## 7. Recording unresolved items and conflicts

- **Unresolved question:** record what is known, what evidence is missing, and the **specific investigation required**. Do not fill the gap. (`staging/06_UNRESOLVED_QUESTIONS.md`.)
- **Conflict:** record statement A + source, statement B + source, why they conflict, and the investigation required. **Do not choose.** The full register is `staging/07`; the live summary is `docs/KNOWN_LIMITATIONS.md`.
- **Deviation:** record in the mod's document per `SOURCE_AUTHORITY.md` §6.

## 8. Mod documentation standards

Each `mods/<mod>/` directory holds **only** mod-specific content, split across the seven files defined in `mods/_TEMPLATE.md` (`STATUS`, `SOURCE_ARCHITECTURE`, `PORTING_PLAN`, `IMPLEMENTATION_NOTES`, `KNOWN_ISSUES`, `TESTING`, `DECISIONS`):
- identity and provenance (upstream version, source tree, licence status);
- target baseline (or documented deviation);
- architecture summary;
- milestone/status table (per `PORTING_WORKFLOW.md`);
- implemented subsystems;
- known issues;
- **deviations**;
- testing evidence;
- links to the shared subsystem/reference docs it uses (no restating);
- unresolved items.

`mods/README.md` is the single source of mod inventory and status.

## 9. Evidence citation

- Cite raw evidence by **record ID** or by exact path + heading; keep raw quotes in `staging/`.
- Do not paraphrase evidence into a stronger claim.
- Distinguish, in the text, a verified fact from an assumption from a proposal (`SOURCE_AUTHORITY.md` §2).

## 10. Avoiding duplication between these core docs

The six core documents have distinct jobs:
- `PORTING_PRINCIPLES` — *what must be true*.
- `SOURCE_AUTHORITY` — *what is authoritative*.
- `TARGET_ENVIRONMENT` — *what the target is*.
- `PORTING_WORKFLOW` — *the process*.
- `VALIDATION_AND_TESTING` — *how to prove it*.
- `DOCUMENTATION_STANDARDS` — *how to write it down*.

If content appears to belong in two, it belongs in one and is referenced from the other.

## 11. Maintenance process

1. New knowledge → **append** a record to `staging/extractions/<subsystem>.md` (template §3), then update the derived live document. Never rewrite an existing frozen record (§12).
2. If it is a vanilla/Forge fact → add to the matching reference doc.
3. If it is a recipe → add to the matching subsystem doc.
4. If it is a failure → add to `REJECTED_APPROACHES.md`.
5. If it is open/contradictory → add to `KNOWN_LIMITATIONS.md` and `staging/07`.
6. If it is mod-specific → add to the mod doc only.
7. Promote to universal only with ≥2 independent mods and a corroborated cause.

## 12. Frozen evidence and corrections (append-only)

`staging/` is the frozen evidence layer (`staging/00`…`10`, `_audit/`, `extractions/`). It is **append-only**:

- Never silently rewrite or delete an original extracted finding.
- Never delete an old failed approach because a better solution was later found.
- Record corrections and superseding findings **separately**, as new entries that reference the old ones.
- Preserve original evidence references (paths, hashes, record IDs).
- When evidence changes, update the **derived** live documents (`docs/`, `mods/`) and annotate the frozen entry — do not edit the frozen entry to match.
- Map historical verification labels when restating them; do not rewrite them (`VALIDATION_AND_TESTING.md` §2.4).

## 13. Review checklist (per document change)

- [ ] The fact has exactly one home.
- [ ] Other locations reference, not copy.
- [ ] Applicability is stated.
- [ ] Verification label matches the evidence.
- [ ] Unresolved/contradictory items are marked, not resolved.
- [ ] Evidence is cited by ID/path.
- [ ] No invented API/method/field/behaviour.

## 14. References

- `staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md` — the approved structure.
- `docs/core/PORTING_PRINCIPLES.md` — principle 7 in rule form.
- `docs/core/SOURCE_AUTHORITY.md` — authority and conflict policy.
- `docs/core/VALIDATION_AND_TESTING.md` — the status labels.
- `templates/` — the document templates: `MOD_PROFILE.md`, `PORTING_MILESTONE.md`, `BUG_REPORT.md`, `SOLUTION_RECORD.md`, `HANDOFF_REPORT.md` (and `mods/_TEMPLATE.md` for mod-doc field structure).

*Populated from the approved architecture; no technical fact invented. Unresolved items marked.*
