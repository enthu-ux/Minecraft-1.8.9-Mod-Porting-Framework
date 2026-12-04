# 09 — FRAMEWORK AUDIT
### Independent technical review of the Minecraft 1.8.9 Mod Porting Framework

- **Audit date:** 2026-12-04
- **Scope:** `SKILL.md` (`.opencode/skills/minecraft-189-mod-porting/`), `README.md`, `docs/core/` (6), `docs/reference/` (3), `docs/subsystems/` (16), `mods/` (21 dirs × 7 + README + template), `templates/` (5), and the supporting `staging/` evidence layer.
- **Method:** file/reference scans (existence of every frameworks-qualified reference), read-through of the skill, core docs, reference docs, subsystem docs, and templates; cross-check against `staging/` records and `docs/core/VALIDATION_AND_TESTING.md`.
- **Changes made during the audit:** only clear **structure/reference** problems were fixed (see §4). **No technical claim was changed**, and **no mod source code was touched**.
- **Headline:** the framework is **structurally sound and navigable**, but it is **NOT complete** and **NOT technically verified**. Two authority documents were missing (now created), and several technical claims remain unverified or over-generalised. **No CRITICAL findings** were identified; the most severe are HIGH.

---

## 1. Findings summary

| ID | Severity | Location | Problem | Status |
|---|---|---|---|---|
| H-01 | HIGH | `docs/REJECTED_APPROACHES.md`, `docs/KNOWN_LIMITATIONS.md` | two authority-matrix homes referenced throughout did not exist | **FIXED** (created from `staging/05`, `staging/06`+`07`) |
| H-02 | HIGH | `SKILL.md` Phase 6/7 | skill pointed at `mods/_TEMPLATE.md` for knowledge records and omitted the templates dir | **FIXED** |
| H-03 | HIGH | `docs/core/TARGET_ENVIRONMENT.md` §4.1 | present-API table has no verification labels; single-mod-sourced facts can read as verified | REPORT |
| H-04 | HIGH | `MINECRAFT_1.8.9.md` §5, `TARGET_ENVIRONMENT.md` §4.3, `NETWORKING.md`, `GUI_AND_CONTAINERS.md`, templates | `sendProgressBarUpdate` "16-bit truncation" is an unverified claim presented as a fact | REPORT for investigation |
| H-05 | HIGH | `mods/friendly-chests/*`, `mods/dartcraft/*`, `mods/mekanism/*`, `mods/openblocks/*`, `mods/legacy-fixer/*` | bare `docs/<X>.md` refers to the **source mod's** docs, colliding with framework `docs/` | PARTIALLY FIXED (global note); per-file cleanup REPORTED |
| M-01 | MEDIUM | `docs/subsystems/CONFIGURATION.md`, `TILE_ENTITIES_AND_DATA.md` | inconsistent path `docs/core/KNOWN_LIMITATIONS.md` | **FIXED** |
| M-02 | MEDIUM | `docs/core/DOCUMENTATION_STANDARDS.md` | referenced `mods/INDEX.md`; actual file is `mods/README.md` | **FIXED** |
| M-03 | MEDIUM | `docs/subsystems/ITEMS_AND_INVENTORY.md` §4 | mod-specific offhand detail embedded in a universal subsystem doc | REPORT |
| M-04 | MEDIUM | `docs/core/PORTING_PRINCIPLES.md` R-F4 | rendering-performance policy from one mod presented as a universal rule | REPORT |
| M-05 | MEDIUM | `docs/core/PORTING_PRINCIPLES.md` R-B3 | worldgen RNG/iteration-order parity derived from a from-scratch reimplementation, applied universally | REPORT |
| M-06 | MEDIUM | `docs/subsystems/ENERGY_AND_CAPABILITIES.md` §2.3 | `EnergyStorageAdv` recommended although the Thermal evidence is self-contradictory | REPORT |
| M-07 | MEDIUM | `SKILL.md` Phase 1/3 | no bootstrap path to create the 7 mod docs for a new (undocumented) mod | REPORT |
| M-08 | MEDIUM | `docs/core/VALIDATION_AND_TESTING.md` §5 | dedicated-server smoke described but no concrete invocation/expected output | REPORT |
| M-09 | MEDIUM | `SKILL.md` path rule vs `README.md` install | relative paths break if the skill is installed without the framework docs beside it | REPORT |
| L-01 | LOW | `docs/subsystems/RENDERING.md` §2.4 / `BLOCKS_AND_ITEMS.md` §2.3 | held-transform detail appears in two subsystem docs (cross-referenced) | REPORT |
| L-02 | LOW | `docs/core/PORTING_WORKFLOW.md` | P0–P6 numbering vs per-mod numbering (acknowledged) | INFORMATIONAL |
| L-03 | LOW | `mods/README.md` | "21 ports" counts competing ports separately | INFORMATIONAL |
| L-04 | LOW | `docs/reference/*` `[V]` labels | `[V]` is inherited from extraction tags — a chain of trust, not independent re-verification | REPORT |
| L-05 | LOW | `templates/` | no index/README; `mods/_TEMPLATE.md` sits outside `templates/` | REPORT |
| I-01 | INFO | `docs/subsystems/CONFIGURATION.md` | deliberate gap (no extraction source) | INFORMATIONAL |
| I-02 | INFO | framework-wide | no agent-run client test exists; `USER_ATTESTED` is the ceiling | INFORMATIONAL |
| I-03 | INFO | `staging/` | frozen evidence layer (216 records; 182 conflicts) | INFORMATIONAL |
| I-04 | INFO | `.opencode/skills/...` | skill registered and discoverable | INFORMATIONAL |

---

## 2. Finding detail

### H-01 (HIGH) — Missing authority documents — FIXED
- **Location:** `docs/REJECTED_APPROACHES.md`, `docs/KNOWN_LIMITATIONS.md`; referenced by `SKILL.md` (lines 28–29, 45, 84, 94), `docs/core/*`, `docs/subsystems/RENDERING.md`, `COMMON_MIGRATION_PROBLEMS.md`.
- **Problem:** the authority matrix named two homes that did not exist; the skill and six documents pointed at them.
- **Explanation:** the earlier architecture listed them as "planned", but the framework was declared populated. Structural incompleteness.
- **Correction (applied):** created both documents as **live summaries** citing `staging/05_REJECTED_APPROACHES.md` and `staging/06`+`staging/07` as the full registers. No technical claim was resolved.

### H-02 (HIGH) — Skill pointed at the wrong knowledge-record template — FIXED
- **Location:** `SKILL.md` Phase 6 ("template `mods/_TEMPLATE.md` sibling structure") and Phase 7.
- **Problem:** the canonical record template is `templates/SOLUTION_RECORD.md`, created after the skill; the skill never referenced the `templates/` directory.
- **Correction (applied):** Phase 6 now references `templates/SOLUTION_RECORD.md`; Phase 7 references `templates/HANDOFF_REPORT.md`; the document map gained a templates row.

### H-03 (HIGH) — Unlabeled verification in the target capability map — REPORT
- **Location:** `docs/core/TARGET_ENVIRONMENT.md` §4.1 ("Present on 1.8.9 (use them)").
- **Problem:** the table lists capabilities with record IDs but **no verification column**. Some entries are single-mod-sourced (e.g. `FastTESR` from OpenBlocks `RENDER-007`; `MCMultiPart` from Mekanism `COMPAT-001`; `FMLMissingMappings` from Actually Additions). A reader can mistake "listed" for "verified".
- **Explanation:** this is the most-consulted target document; the framework's own rule is that a claim is not verified until evidenced (`docs/core/VALIDATION_AND_TESTING.md` §2).
- **Recommended correction:** add a `Status` column (`[V]` / single-source / UNVERIFIED) to §4.1, or a one-line caveat: "presence shown here is sourced from the cited records; confirm per `docs/reference/MAPPINGS_AND_API_DISCOVERY.md` before relying on it." Do **not** upgrade labels without evidence.

### H-04 (HIGH) — "16-bit truncation" claim presented as verified — REPORT
- **Location:** `docs/reference/MINECRAFT_1.8.9.md` §5 (`[V]`/harness), `docs/core/TARGET_ENVIRONMENT.md` §4.3 ("`sendProgressBarUpdate` is 16-bit"), `docs/subsystems/NETWORKING.md` §2.4, `docs/subsystems/GUI_AND_CONTAINERS.md` §2.5, `docs/reference/FORGE_1.8.9.md` §? and templates.
- **Problem:** the claim originates in mod source docs (`thermal ... SESSION_HANDOFF.md §6`, "S31 progress bars truncate to short"). Whether 1.8.9 `ICrafting.sendProgressBarUpdate` / `S31PacketWindowProperty` actually truncates to 16 bits was **not independently verified** in the audit; some quick checks suggest the 1.8 packet may carry a wider value. It is currently stated across five documents and a template as fact.
- **Explanation:** if wrong, an agent may add unnecessary low/high splitting (harmless but non-faithful) or, worse, mis-model a resync bug. The framework should not carry an unverified mechanism as verified.
- **Recommended correction:** mark this entry `UNVERIFIED (per-mod observation)` in all five locations and open an investigation: read 1.8.9 `S31PacketWindowProperty`/`ICrafting` and confirm the wire width. **Do not change the claim until verified.**

### H-05 (HIGH) — Source-mod `docs/<X>` path ambiguity — PARTIALLY FIXED
- **Location:** `mods/friendly-chests/*` (many), `mods/dartcraft/*`, `mods/mekanism/*`, `mods/openblocks/*`, `mods/legacy-fixer/*`.
- **Problem:** a bare backticked path such as `docs/ARCHITECTURE.md`, `docs/KNOWN_ISSUES.md`, `docs/PORT_STATUS.md`, `docs/PORTING_LOG.md`, `docs/TESTING.md` refers to the **original mod's** documentation folder, but collides visually with the framework's `docs/`. An agent may open the wrong file. (Some instances are correctly prefixed, e.g. `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md`.)
- **Explanation:** these were generated from the source-mod audit and inherit its relative paths.
- **Correction (applied):** added a global disambiguation note to `mods/README.md` ("inside a mod's files, a bare `docs/<NAME>.md` refers to the original mod's documentation…"). **Recommended follow-up:** qualify the references per file (e.g. `<SourceTree>/docs/...`) — not done automatically to avoid guessing source-tree names.

### M-01 (MEDIUM) — Inconsistent `KNOWN_LIMITATIONS` path — FIXED
- `docs/subsystems/CONFIGURATION.md` and `TILE_ENTITIES_AND_DATA.md` used `docs/core/KNOWN_LIMITATIONS.md`; corrected to `docs/KNOWN_LIMITATIONS.md`.

### M-02 (MEDIUM) — `mods/INDEX.md` does not exist — FIXED
- `docs/core/DOCUMENTATION_STANDARDS.md` referenced `mods/INDEX.md`; the actual inventory file is `mods/README.md`. Corrected.

### M-03 (MEDIUM) — Mod-specific detail in a universal subsystem doc — REPORT
- **Location:** `docs/subsystems/ITEMS_AND_INVENTORY.md` §4 (offhand NBT slot −106, armor math, GUI slot index) and §5 (Baubles 8th slot).
- **Problem:** this is mod-specific knowledge living in a universal subsystem document; the framework's rule is mod-specific knowledge belongs in `mods/<mod>/` (checked #13).
- **Explanation:** it is labelled "mod-specific patterns … worked example", which mitigates but does not eliminate the risk of accidental promotion.
- **Recommended correction:** move the offhand/Baubles tables to `mods/offhand/` and `mods/baubles/` and leave a one-line pointer here. (Not done automatically — it is a content decision.)

### M-04 (MEDIUM) — Mod-specific policy promoted to a universal rule — REPORT
- **Location:** `docs/core/PORTING_PRINCIPLES.md` §4.F R-F4 ("choose baked vs TESR for correctness, never for performance alone").
- **Problem:** the parenthetical derives from one mod (`RENDER-001`, EU "never convert a TESR to baked rendering for performance alone"). It is a reasonable engineering principle but is evidenced by a single mod, not ≥2 (the framework's promotion bar).
- **Recommended correction:** either cite ≥2 mods or mark it `MOD-SPECIFIC (EU)` / downgrade to guidance.

### M-05 (MEDIUM) — Reimplementation knowledge applied as universal — REPORT
- **Location:** `docs/core/PORTING_PRINCIPLES.md` R-B3 ("including RNG draw order and iteration order"), sourced from `WORLDGEN-*`.
- **Problem:** the `WORLDGEN-*` facts come from a **from-scratch reimplementation**, not a Forge mod port. Applying them as a universal porting rule may be inapplicable to ordinary ports.
- **Recommended correction:** scope R-B3 to "where output must match vanilla bit-for-bit" and cite the subsystem `WORLDGEN.md` (which already carries the caveat).

### M-06 (MEDIUM) — Contested solution recommended — REPORT
- **Location:** `docs/subsystems/ENERGY_AND_CAPABILITIES.md` §2.3.
- **Problem:** `EnergyStorageAdv` is recommended, but the Thermal evidence for the RF fix is self-contradictory (`ENERGY-005` reflection workaround vs `ENERGY-010` decoupled subclass) per `staging/07`.
- **Recommended correction:** add an explicit note that the Thermal fix is contested and that the recommendation rests on the Refined Storage / Actually Additions evidence; keep the workaround labelled.

### M-07 (MEDIUM) — No new-mod bootstrap — REPORT
- **Location:** `SKILL.md` Phase 1.1/1.2.
- **Problem:** Phase 1 assumes `mods/<mod>/SOURCE_ARCHITECTURE.md` and `STATUS.md` already exist. For a mod with no port docs, the skill gives no instruction to create the seven files from templates.
- **Recommended correction:** add a Phase 1 step: "If no `mods/<mod>/` exists, scaffold the seven files from `templates/`/`mods/_TEMPLATE.md` and register the mod in `mods/README.md`."

### M-08 (MEDIUM) — Dedicated-server smoke not concrete — REPORT
- **Location:** `docs/core/VALIDATION_AND_TESTING.md` §5.
- **Problem:** it says "runServer" without an invocation, expected state, or how to capture evidence; mods vary (some used `runServer` + rcon scripts).
- **Recommended correction:** add a minimal example (`gradlew runServer`, expected `Done (…)!`, capture `run/logs/latest.log`) and note per-mod harnesses.

### M-09 (MEDIUM) — Skill path portability — REPORT
- **Location:** `SKILL.md` "Framework root and path rule".
- **Problem:** if the skill is installed globally without the framework docs beside it, its relative paths fail. The README explains this, but the skill itself does not state the requirement.
- **Recommended correction:** one line in the skill: "This skill requires `docs/`, `mods/`, `staging/`, `templates/` to be resolvable from the framework root (see `README.md` install)."

### L-01…L-05, I-01…I-04 — see §1 for descriptions. These are advisory.

---

## 3. Check-by-check results

1. **Documentation completeness** — Mostly complete. Two authority documents were missing (H-01, fixed). `docs/subsystems/CONFIGURATION.md` is a deliberate stub (I-01). The architecture proposed a glossary (`docs/GLOSSARY.md`); no shipped document references one, so its absence is optional (LOW).
2. **Contradictory instructions** — One found and fixed (H-02); no other direct instruction conflicts between skill and docs. Phase numbering differs from some mod docs but is explicitly acknowledged (L-02).
3. **Duplicated information** — Largely controlled by the one-home rule. Overlaps: held transforms in `RENDERING.md`/`BLOCKS_AND_ITEMS.md` (cross-referenced, L-01); the 16-bit claim repeated in five places (H-04); target baseline repeated only in authoritative homes. Acceptable but watch.
4. **Missing references** — Framework-qualified references now all resolve (verified: 32 distinct, 0 missing). The source-`docs/` ambiguity remains (H-05).
5. **Incorrect technical claims** — H-04 (16-bit) is the clearest candidate; others could not be verified from the documentation alone and are marked for investigation rather than changed.
6. **Unverified presented as verified** — H-03 (capability table) and L-04 (`[V]` chain-of-trust). The framework is generally careful; these are the weak spots.
7. **Version applicability** — Good: `NET-003` (1.7.10) is flagged; `WORLDGEN` carries a reimplementation caveat; `TARGET_ENVIRONMENT` §6 lists deviations. Note M-05 (R-B3 scope).
8. **Source vs target authority** — Clear and consistently applied (`SOURCE_AUTHORITY.md`); no confusion found.
9. **Client/server considerations** — Present in the relevant subsystems and templates. Gaps: `CONFIGURATION.md` (no config sync) and `WORLDGEN.md` (no side note) — both consequence of thin evidence (LOW).
10. **Validation procedures** — Comprehensive (build → reobf gate → deploy → server → client → asset lint → parity). Gap: concrete smoke invocation (M-08).
11. **Skill vs documentation** — One conflict fixed (H-02); otherwise aligned and navigable.
12. **Missing templates** — None missing; `SOLUTION_RECORD`/`BUG_REPORT`/`PORTING_MILESTONE`/`HANDOFF_REPORT`/`MOD_PROFILE` + `mods/_TEMPLATE.md` exist. No `templates/README.md` (L-05).
13. **Mod-specific → universal** — Three candidates flagged: R-F4 (M-04), R-B3 (M-05), offhand in `ITEMS_AND_INVENTORY` (M-03); plus the contested `EnergyStorageAdv` (M-06).

### Can the skill guide an AI through the full workflow?
**Yes, with one gap (M-07).** Phases 1–7 map cleanly to the documents; Phases 1–2 enforce source inspection and no-guessing; Phase 3–4 enforce milestones and pattern reuse; Phase 5 points at the validation doc; Phase 6/7 now reference the templates. The missing piece is the new-mod bootstrap.

### Does every major section have a location?
**Yes, except configuration** (deliberate stub). Vanilla/Forge/mappings, all 16 subsystems, failures, limitations, workflow, validation, standards, per-mod docs, and templates each have a home.

### Can future discoveries be incorporated without restructuring?
**Yes.** The pipeline is additive: new `SOLUTION_RECORD` → promote to `docs/reference/*` (fact) or `docs/subsystems/*` (recipe) → failures to `docs/REJECTED_APPROACHES.md` → open items/conflicts to `docs/KNOWN_LIMITATIONS.md`. Per-mod additions use the seven-file template. No restructuring required; the only caveat is that `staging/` must remain the evidence register.

---

## 4. Structural fixes applied during this audit

| # | Fix | Evidence |
|---|---|---|
| 1 | Created `docs/REJECTED_APPROACHES.md` | referenced by SKILL + 4 docs; content from `staging/05` |
| 2 | Created `docs/KNOWN_LIMITATIONS.md` | referenced by SKILL + 5 docs; content from `staging/06`/`07` |
| 3 | Corrected `docs/core/KNOWN_LIMITATIONS.md` → `docs/KNOWN_LIMITATIONS.md` | `CONFIGURATION.md`, `TILE_ENTITIES_AND_DATA.md` |
| 4 | Corrected `mods/INDEX.md` → `mods/README.md` | `DOCUMENTATION_STANDARDS.md` |
| 5 | Skill: Phase 6 → `templates/SOLUTION_RECORD.md`; Phase 7 → `templates/HANDOFF_REPORT.md`; doc map gained templates row | `SKILL.md` |
| 6 | Removed stale "(planned)" markers for now-existing docs | `DOCUMENTATION_STANDARDS.md`, `SOURCE_AUTHORITY.md`, `VALIDATION_AND_TESTING.md`, `COMMON_MIGRATION_PROBLEMS.md`, `RENDERING.md`, `SKILL.md` |
| 7 | Added source-`docs/` disambiguation note | `mods/README.md` |

**Not fixed (by design):** all technical-claim findings (H-03, H-04, M-03…M-06, R-B3) are reported for investigation, not silently changed. Per-file path cleanup (H-05) was not automated to avoid guessing source-tree names.

---

## 5. Verdict

- **Structure:** sound and navigable after the fixes; every framework-qualified reference resolves.
- **Completeness:** **not complete.** Configuration is a gap; two authority docs were absent until this audit; several technical claims are unverified.
- **Correctness:** not independently established. The audit did not re-run builds/runtimes; the 16-bit sync claim and single-source capability entries require investigation.
- **Skill:** usable for the full workflow, pending the new-mod bootstrap (M-07).
- **Extensibility:** good; additive pipeline with a frozen evidence layer.

**The framework must not be considered finished merely because the expected files exist.** The next stage is to resolve H-03/H-04/M-03…M-06 and complete the configuration subsystem.

*End of audit. No mod source code was modified; only documentation structure/references were corrected as listed in §4.*
