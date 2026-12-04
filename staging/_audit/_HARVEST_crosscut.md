


################ FILE: actually-additions.md ################
## P. Contradictory Statements

1. **M1 status: "not started" vs an in-progress M1 slice.**
   - `PORTING\PORTING_STATUS.md` line 6: "| M1 Registry + assets modernization | not started | plan agreed in `PORT_PLAN.md` |"
   - `PORTING\SLICE.md` line 2: "M1-slice-1 (auto-split button, r28): implemented, built, deployed — awaiting client test."
   - `PORTING\STATE.md` → `## Current position`: "Current milestone | M1 slice 1 — auto-split button … version `1.8.9-r28`".
   - `PORTING\PORTING_LOG.md` → `## SLICE 1`, `## SLICE 1b`, `## SLICE 2`, `## SLICE 2b`.

2. **Phase progress wording.**
   - `PORTING\FINAL_REPORT.md` line 3: "Status: **in progress** — Phase 0 complete, milestones M1–M9 pending."
   - `PORTING\STATE.md` line 9: "Phase | 0 **passed** · 1 **passed** · 2 **passed** · 3 **passed** · 4 (implementation) not started".

3. **M0 completion wording.**
   - `PORTING\PORTING_STATUS.md` line 5: "**DONE — awaiting user client test**".
   - `PORTING\FINAL_REPORT.md` → `## Known issues` and `STATE.md` → gate 0c treat M0 client rows as unverified; `PORTING\PORTING_STATUS.md` → `## Verified so far` also lists server boot. (Both "done" and "awaiting test" appear in the same table row.)

4. **Evidence file referenced but absent.**
   - `PORTING\FINAL_REPORT.md` → `## Evidence index` row "server boot": "`evidence/smoke-server-last.log`, `evidence/smoke-server-result.txt`".
   - Evidence directory contains `smoke-server-result.txt` but **no** `smoke-server-last.log` (see A / `Get-ChildItem … *smoke*`).

5. **Naming strategy: snake_case rename vs revoked/no rename.**
   - `PORTING\FEATURE_LEDGER.md` → row B1: "Registry/asset/lang renaming to snake_case (`block_coal_generator`) … replaces r26 camelCase; `FMLMissingMappings` remap keeps r26 worlds" (status todo); rows F2, G2 "registry rename … to snake_case"; `API_DELTA.md` → `## 8` "`FMLMissingMappingsEvent` + `MissingMapping.remap` … (to be extended for the camelCase→snake_case remap)".
   - `PORTING\ASSUMPTIONS.md` → `## Naming decision (REVOKED — user curates)`: "**Existing r26 content keeps its current names** … No mass rename, no save-format change, no `FMLMissingMappings` table needed."
   - `PORTING\PORT_PLAN.md` → `## M1` step 4: "implement with the **r26 naming convention** (camelCase)".
   - `PORTING\PORTING_STATUS.md` line 6 labels M1 "Registry + assets modernization".

6. **Number of pending product decisions.**
   - `PORTING\PORTING_STATUS.md` → `## Blocked`: "Nothing hard. Three product decisions are pending (see `STATE.md`)."
   - `PORTING\STATE.md` → `## Pending user decisions` lists two items (curation list; r26 save compat noted "now a non-issue").

7. **Save-compat / r26 worlds.**
   - `PORTING\ASSUMPTIONS.md` → `## Mission parameters` "SAVE COMPAT": "**r26 1.8.9 worlds: yes**, via `FMLMissingMappingsEvent` remaps".
   - `PORTING\ASSUMPTIONS.md` → `## Naming decision (REVOKED…)`: "No mass rename … no `FMLMissingMappings` table needed."
   - `PORTING\FEATURE_LEDGER.md` → row B1 still requires the remap.

8. **Current version.**
   - `PORTING\STATE.md` / `PORTING\SLICE.md`: current `1.8.9-r28`.
   - `PORTING\PORTING_LOG.md` → `## SLICE 2b` (r31) and `PORTING\evidence\artifact-last.txt`: r31.

9. **`(BLOCKING)` flag promise vs content.**
   - `PORTING\ASSUMPTIONS.md` line 4: "Anything here that changes architecture is flagged **(BLOCKING)** and is also listed in `STATE.md`."
   - No `(BLOCKING)` marker is present in `ASSUMPTIONS.md`, and `STATE.md` contains no "(BLOCKING)" list. (Also `STATE.md` says "Blockers | none hard".)

---

## Q. Outdated / Deprecated Docs

- `PORTING\PORTING_STATUS.md` — snapshot from the M0 era; says M1 "not started" while M1 slices r28–r31 exist; "Three product decisions" vs two in `STATE.md`.
- `PORTING\FINAL_REPORT.md` — "Phase 0 complete, milestones M1–M9 pending" conflicts with `STATE.md` phases 0–3 passed; references missing `evidence/smoke-server-last.log`.
- `PORTING\STATE.md` — header "Updated: 2026-11-29 · session 1"; pins current milestone at r28 while the artifact is r31.
- `PORTING\SLICE.md` — still says M1-slice-1 (r28) although the log shows slices through r31.
- `PORTING\ASSUMPTIONS.md` — contains a self-marked `## Naming decision (REVOKED — user curates)` section whose decision contradicts ledger rows B1/B2/F2/G2.
- `actually additions\ActuallyAdditions-1.8.9\update\updateVersion.txt` — content `1.7.10-r21`, self-described fallback ("Don't change."); not the current fork version.
- `ActuallyAdditions-1.8.9\README.md` / `ActuallyAdditions-1.11.2\README.md` — point to external Minecraft Forum / CurseForge pages; contain no porting or version information.

---

*End of report.*


################ FILE: baubles-friendlychests.md ################
## P. Contradictory Statements
Do NOT resolve — reported as found.
1. Overall status:
   - `baubles/Baubles 1.8.9/PORTING_STATUS.md` (docs checklist): "Committed as M3b batch — **PORT DONE**."
   - `baubles/Baubles 1.8.9/PORTING_LOG.md` headings: "M3a - Item visuals ... - **AWAITING USER TEST**" and "M3b - Client ... - **AWAITING USER TEST**"; M2 heading also says "awaiting user test + approval".
2. Item-attach mechanism certainty:
   - `ARCHITECTURE.md` §"1.8.9 adaptations" item 3: nested-Item subscription "provably never fires on 1.8.9".
   - `PORTING_LOG.md` §"M2 fix 2": "the exact Item-vs-Entity asymmetry is unresolved".
3. Feature verification level:
   - `FEATURES.md` §intro: "All user-verified in Prism 1.8.9(9)... unless noted."
   - `FEATURES.md` rows: three features explicitly only "code-verified".
4. Slot count vs upstream description:
   - `baubles/Baubles 1.12.2/README.md`: "A mod api that adds 7 bauble slots to the players inventory."
   - `baubles/Baubles 1.8.9/FEATURES.md`/`ARCHITECTURE.md`: port ships 8 slots ("8 bauble slots instead of 7").
5. Source API "unchanged" vs additive:
   - `DEPENDENCIES.md` §"Not required": "No Baubles addon API changes: `BaubleType`/`IBauble`/`BaublesApi` signatures preserved".
   - Same sentence: "(only additive slot 7 on RING/TRINKET, user-directed)."
6. Remaining-milestone list vs completed work:
   - `PORTING_LOG.md` §"Remaining" lists "M4: ItemRing model + textures + lang assets" as future.
   - `PORTING_LOG.md` §M3a: "Pulled ahead of M3b ... All 23 source .lang files copied" and model/textures done.

## Q. Outdated / Deprecated Docs
- `baubles/Baubles 1.8.9/PORTING_LOG.md` §"Remaining (milestones regrouped...)" lists M3/M4/M5 as future work; superseded by the later M3a/M3b sections and by `PORTING_STATUS.md` ("PORT DONE").
- `PORTING_LOG.md` M2/M3a/M3b headings "awaiting user test"/"AWAITING USER TEST" appear stale relative to `PORTING_STATUS.md` approvals.
- `ARCHITECTURE.md` §"1.8.9 adaptations" item 2 and `RENDERING.md` §Textures describe the 8th slot as temporary pending an offhand backport; still flagged open in `PORTING_STATUS.md`.
- `DEPENDENCIES.md` §"Build toolchain" pins a machine-specific path (`C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot`); environment-specific and may not hold elsewhere.

---

# MOD 2 — Friendly Chests

## P. Contradictory Statements
Do NOT resolve — reported as found.
1. Status within the same file:
   - `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Current feature": "Status: **implemented, built, deployed — awaiting user runtime test**."
   - `docs/PORT_STATUS.md` §"Latest test result": "User-verified 2026-09-13 ... ALL CHECKS PASSED."
2. Test instance conflict within the same file:
   - `docs/PORT_STATUS.md` §"Build status": "(Earlier build was deployed to `1.8.9(6)`; `1.8.9(9)` is the test instance from now on.)"
   - `docs/PORT_STATUS.md` §"Next action": "USER: launch 1.8.9(6) instance, test per checklist above, report results."
3. Architecture completion:
   - `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §5: "## 5. Planned 1.8.9 hook set (NOT yet implemented)"
   - `docs/PORT_STATUS.md` §"Implementation status": "Port implemented: ... coremod (`ASMHandler` + `IASMClassTransformer` + 3 vanilla transformers) ...".
4. Migration status over time:
   - `docs/PORTING_LOG.md` §"Session 8": fix described as complete ("Rebuilt, redeployed"), then same section: "(Superseded by session 9: the fixer had in fact never executed at all due to the registration bug...)".
5. Verification method vs confidence:
   - `docs/KNOWN_ISSUES.md` §"Uncertain behavior (to resolve during implementation)" lists `correctFacing`, `shouldRefresh`, and client state-mapper as unresolved.
   - `docs/PORT_STATUS.md` §"Known problems": "None confirmed."
6. Scope claim vs original:
   - `docs/ARCHITECTURE.md` §1: "Compat: per-mod ASM (Atum/Quark/Lootr/CarryOn)".
   - `docs/KNOWN_ISSUES.md` item 3: "Quark / Lootr / CarryOn transformers from 1.12.2 have no 1.8.9 targets".

## Q. Outdated / Deprecated Docs
- `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §5 "Planned 1.8.9 hook set (NOT yet implemented)" is stale relative to `docs/PORT_STATUS.md` §"Implementation status".
- `docs/PORT_STATUS.md` §"Next action" ("launch 1.8.9(6) instance") contradicts the current test instance `1.8.9(9)` named earlier in the same file.
- `docs/PORTING_LOG.md` §"Session 8" is explicitly superseded by its own note pointing to Session 9.
- `docs/KNOWN_ISSUES.md` §"Uncertain behavior (to resolve during implementation)" header implies work not yet done, while `PORT_STATUS.md` reports implementation and passing tests (items may still be open, but the heading is stale).
- `docs/PORT_STATUS.md` §"Git checkpoint": "See `git log` for implementation commit. Tree clean (verify with `git status` before next session)." — instruction assumes a git repo that is not verifiable from these docs; environment noted as "Is directory a git repo: no" for the framework root.

---

## Cross-Mod Notes (shared, still cited)
- Both ports target the same stack: MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / Gradle 2.7 / ForgeGradle 2.1 (`baubles/Baubles 1.8.9/PORTING_LOG.md` header; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Build status").
- Baubles cites a shared evidence source "decompiled tree at `drum-port-1.8.9/build/tmp/recompileMc/sources`" (`baubles/Baubles 1.8.9/PORTING_LOG.md` header), and Friendly Chests states its 1.8.9 ground truth comes from "`drum-port-1.8.9/build/tmp/recompileMc/sources`" (`Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 2") — the two mods rely on the same decompiled 1.8.9 tree.
- Both note a JDK 8 path `C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot` (`baubles/Baubles 1.8.9/DEPENDENCIES.md` §"Build toolchain"; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Build status").
- Both report deploying to Prism instance `1.8.9(9)` (`baubles/Baubles 1.8.9/PORTING_LOG.md` header; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Build status").

---

# Executive Summary (≤20 lines)

1. Baubles docs (8 files: 6 in `Baubles 1.8.9/`, README + changelog in `Baubles 1.12.2/`) claim a complete, user-approved port of Baubles 1.5.2 (1.12.2) to 1.8.9/Forge 2318 (`PORTING_STATUS.md` "PORT DONE").
2. But `PORTING_LOG.md` M3a/M3b headings still read "AWAITING USER TEST", and `FEATURES.md`'s "All user-verified" is qualified by rows that are only "code-verified" — status is internally contradictory.
3. Baubles has one honestly-flagged unresolved mechanism: the nested `AttachCapabilitiesEvent.Item` asymmetry (`PORTING_LOG.md` "M2 fix 2"), called "provably never fires" in `ARCHITECTURE.md`.
4. Baubles carries a deliberate, temporary deviation: 8 bauble slots replacing the ex-offhand slot, pending an offhand backport.
5. Baubles known issues are accepted losses (silent equip sounds, no curse lock, no offhand), not open bugs.
6. Friendly Chests docs (4 files under `Friendly-Chests-1.8.9/docs/`) claim a private 1.8.9 backport that is implemented, built, deployed and "ALL CHECKS PASSED" (`PORT_STATUS.md`).
7. Friendly Chests status is also internally contradictory: same file says "awaiting user runtime test" and "User-verified"; its "Next action" says launch `1.8.9(6)` though the test instance is `1.8.9(9)`.
8. `ARCHITECTURE.md` §5 still labels the hook set "NOT yet implemented" while `PORT_STATUS.md` says implemented — no resolution given (per instructions).
9. Friendly Chests upstream version is NOT STATED; only the 1.12.2 original MC version is given.
10. Both projects are entangled in a distribution-license blocker (Friendly Chests Mod Permissions License; Baubles ships no LICENSE).
11. Both cite the same decompiled 1.8.9 evidence tree (`drum-port-1.8.9`) and same toolchain/JDK path.
12. Friendly Chests documents real fix-loop churn: a never-running migration (`register(Class)` registers nothing on 1.8.9), a client-meta bug fixed via AT, and a contaminated test fixture.
13. Reusable 1.8.9 knowledge is rich in both: capital-F `Forge` ID, no `isEmpty()`/`EMPTY` (null instead), no `ModelRegistryEvent`, uppercase lang filenames, `GuiContainer` self-dim, event registration must be instance-based.
14. Friendly Chests 1.8.9 deltas: no `getStateForPlacement`, no `fromPos`, `getLockableContainer`, `hasWorldObj`, trapped chest same class, no capabilities/DataFixers.
15. Risks/unverified: Friendly Chests `correctFacing`, `shouldRefresh`, client `StateMap` ignore, and three migration edge cases remain explicitly open; `ARCHITECTURE.md` §4 is "INFERRED (strong)".
16. Neither mod's docs show a real dedicated-server test (Baubles only integrated-server; Friendly Chests no server test cited).
17. Recommended follow-up: reconcile each mod's status statements (approval vs awaiting test) and freeze stale sections/headings before treating either port as signed off.


################ FILE: brainstorming.md ################
## P. Contradictory Statements

Both quotes given; **not resolved** per instructions.

1. **Horizon commit hash.**
   - `plan.md` §14: "a shallow sparse clone of these paths is at **`vendor/horizon`** (commit `0e5055d`, gitignored)."
   - `docs\horizon-reuse.md`: "**Commit taken:** `2f8e8b7` (2026-11-21)."
   - `handoff.md` `## Environment`: "`vendor/horizon` (commit `2f8e8b7`, LGPL, gitignored)".
2. **Crate count / membership.**
   - `README.md` §Status: "Workspace scaffolded (11 crates)".
   - `docs\ARCHITECTURE.md` `# Architecture (scaffold)` table: lists **10** crates (no `mc-perf`).
   - `handoff.md` `## Session log`, session 1: "scaffolded the 10-crate workspace".
3. **`math_parity` line count.**
   - `plan.md` §15: "`math_parity` green: 492 lines match".
   - `handoff.md` `## How to verify`: "`math_parity` 493 (incl. the full `SIN_TABLE` hash)".
4. **Tools status.**
   - `tools\README.md`: "Not copied yet; M0 adapts them to our paths and jar layout."
   - `handoff.md` `## Session log` sessions 31/31b/31c: `tools\_parity_cache.py`, `tools\parity.py`,
     `tools\perf_baseline.py` are described as already built/used.
5. **Oracle harness list.**
   - `oracle\README.md`: "so far: random_parity, noise_parity, noise_batch_parity, biome_layer_parity,
     terrain_parity, caves_parity, worldgen_parity, structures_parity, jhash_parity, loot_parity,
     mineshaft_placement_parity, temple_placement_parity, decoration_parity, math_parity." (14)
   - `README.md` §Status / `handoff.md` `## How to verify`: 19 harnesses (adds `monument_placement_parity`,
     `nether_placement_parity`, `village_placement_parity`, `stronghold_placement_parity`, `populate_parity`).
6. **Horizon reuse stated as taken vs not taken.**
   - `plan.md` §14 heading/§9: "Horizon Components to Reuse / Adapt"; `plan.md` §14.2 "Crates — take (medium depth)".
   - `docs\horizon-performance-reuse.md` §"Current reality": "We copy **no Horizon runtime code today**."
     (`plan.md` §14 line 265 also states "Today we reuse no Horizon runtime code yet.")
7. **`worldgen` bug-for-bug vs "without implementation defects".**
   - `plan.md` §16.3: "**Worldgen stays bug-for-bug** — same seed → same terrain (fixing a worldgen bug
     breaks seeds/saves/servers)."
   - `plan.md` §1: "a **superior 1.8.9** … **without the implementation defects**"; §16.1: "**Implementation
     defects** … **Always fix** (invisible)."
   (Reported as-is; the docs do not reconcile whether worldgen defects are fixable.)
8. **`worldgen_seed` gate timing.**
   - `plan.md` §11 "Gate C — `worldgen_seed` (first meaningful milestone)" describes it as the
     Day/Week-2 milestone.
   - `handoff.md` `## At a glance`: M1 `worldgen_seed` is still "in progress" (session 32), with residuals.
   (Roadmap intent vs actual status; not resolved.)

---

## Q. Outdated / Deprecated Docs

- `brainstorming\oracle\README.md` — harness list stops at `math_parity` (14), before the five newer
  placement/populate harnesses. Stale.
- `brainstorming\tools\README.md` — "Not copied yet; M0 adapts them…" contradicts the session-31 tooling
  work (`handoff.md`). Stale.
- `brainstorming\docs\ARCHITECTURE.md` — crate table predates `mc-perf` (10 crates vs 11). Stale.
- `brainstorming\plan.md` §14 — Horizon commit `0e5055d`; `handoff.md`/`horizon-reuse.md` use `2f8e8b7`.
  Stale.
- `brainstorming\plan.md` §15 — `math_parity` "492 lines"; superseded by 493 after the `SIN_TABLE` fix
  (`handoff.md` session 32). Stale.
- `brainstorming\plan.md` §11 "First Two Weeks" — historical planning text; superseded by
  `handoff.md` status. Historical.
- `brainstorming\plan.md` §10 Roadmap — planned milestones M2–M8 have no implementation status attached
  (still prospective).
- `brainstorming\handoff.md` — session log is append-only; older session entries remain and encode
  superseded intermediate baselines (e.g. session 1 "10-crate", session 12 "73 total", session 23
  "115 total") that conflict with current counts. Historical by design.
- `brainstorming\README.md` §Layout / §Build — still lists `oracle/`, `tools/`, `vendor/` etc.; broadly
  current, but the §Status harness count must be kept in sync with `handoff.md` (currently 19).

---

## Executive Summary (≤20 lines)

1. `brainstorming` is "A from-scratch Rust rewrite of Minecraft: Java Edition 1.8.9" — a self-described
   "superior 1.8.9", vanilla-faithful with a (currently empty) Deviation Registry (`README.md`; `plan.md` §§1,16).
2. It is **not** itself an oracle: it validates against real 1.8.9 jars via a dev-only Forge 1.8.9 driver mod
   (`plan.md` §6.2; `oracle\README.md`).
3. Implemented scope is **worldgen parity + perf substrate only**; client/server/protocol/render/entity crates
   are scaffolded but not implemented (`docs\ARCHITECTURE.md`; `handoff.md`).
4. Status: M1 `worldgen_seed` "in progress"; docs claim 19/19 parity harnesses, 136 tests, 11 crates
   (`handoff.md` `## At a glance`; `README.md` §Status).
5. Three residual Gate-C gaps: unported `onBlockAdded` (torch drop), a lava-spring/cascade fixture, a
   1-block ore edge (`handoff.md` `## At a glance`).
6. No registered deviations exist (`deviations.toml`; `docs\deviations.md` `## Entries`).
7. Reusable knowledge is richest in documented vanilla-1.8.9 traps: HashMap order, RNG draw order, biome-cache
   transposition, cave/ravine liquid+meta, height-map opacity rule, structure grid seeds and ids/metas (K.1).
8. Horizon reuse is **planned, not realized** — "We copy no Horizon runtime code today"
   (`docs\horizon-performance-reuse.md` §"Current reality").
9. Documentation is rich but has stale/contradictory spots: Horizon commit, crate count, `math_parity` lines,
   tools/oracle READMEs, bug-for-bug vs no-defects tension (P, Q).
10. No findings should be treated as verified — this audit read prose only and ran nothing.


################ FILE: buildcraft.md ################
## P. Contradictory Statements

Contradictions are listed below and intentionally **not resolved**.

1. **"Port complete" vs "slice 13 open".**
   - `STATE.md` "Next Move": "**None - the port is complete and RELEASED.** ...
     every slice (1-12) is CLOSED / CLIENT-VERIFIED."
   - `STATE.md` "Handoff Snapshot (2026-11-13)": "**Open (in progress):** slice
     13, the LogisticsPipes integration hook."
   Both appear in the same file.

2. **Release signed off vs reopened release.**
   - `FINAL_REPORT.md` top matter: "Status: RELEASED ... and the release is
     signed off."
   - `PORT_PLAN.md` "Post-release - LogisticsPipes integration hook (OPEN)":
     "the Phase 8 artifact is superseded and must be re-verified and redeployed";
     `SLICE13...`: "reopens the closed release".
   - `STATE.md` (2026-11-15): slice 13 "superseding the Phase 8 jar", slice 14
     "superseding the slice-13 jar."

3. **Slice 13 status.**
   - `TEST_MATRIX.md` "## Slice 13 - LogisticsPipes integration hook (OPEN)":
     `S13-D1` Deployment = "DEFERRED", `S13-C1` Client test = "DEFERRED".
   - `SLICE13_LP_HOOK_INVESTIGATION.md` top: "Status: **DEPLOYED** (2026-11-15)."
   - `STATE.md` "Slice 13 deployed with LogisticsPipes (2026-11-15)".
   - `FEATURE_LEDGER.md` "Slice 13 - LogisticsPipes integration hook (OPEN,
     2026-11-13)".

4. **Transport 9g/9h status.**
   - `FEATURE_LEDGER.md` "Module Backlog" (Transport): "9g/9h are BLOCKED on
     Silicon/Builders."
   - `SLICE9_TRANSPORT_INVESTIGATION.md` "Sub-slice plan": 9h "(**BLOCKED** on
     the Builders blueprint framework)".
   - `STATE.md` "Gate Status": "Slices 9g/9h ... COMPLETE at the faithful-port
     scope"; `evidence/slice9gh_closure.txt`.

5. **Factory recipes / Energy / Factory status.**
   - `FEATURE_LEDGER.md` "Module Backlog": Energy "IN PROGRESS"; Factory
     "IN PROGRESS ... factory crafting recipes still deferred (tank/refinery
     portable now, pump dependency-blocked)"; Transport "IN PROGRESS".
   - `PORT_PLAN.md` Phase 3: "Factory crafting recipes ... **PORTED** in slice 12";
     Phase 8: "every slice ... CLOSED / CLIENT-VERIFIED".

6. **Blueprint providers / engine triggers.**
   - `STATE.md` (historical, "Next Move" items 6): "`BptBlockEngine`,
     `BptBlockTank`, `BptBlockRefinery`, and `TriggerEngineHeat` remain deferred
     ... The tank and refinery crafting recipes are not registered yet; the pump
     recipe is dependency-blocked."
   - `PORT_PLAN.md` Phase 3: "**PORTED** in slice 12 ... `TriggerEngineHeat` were
     already ported in slices 9e/9g-9h."

7. **API delta completeness.**
   - `STATE.md` "Gate Status": "Full 464-class API delta \| NOT STARTED - slice 1
     through slice 8a APIs are verified as they are ported."
   - `API_DELTA.md` "Open API Work - closed in Phase 8": "Every item is now
     ported, smoke-verified and client-verified."
   - `STATE.md` "Known Constraints": "The API delta is complete for every
     module".

8. **Toolchain Java version.**
   - `BuildCraft-1.5.2\README.md`: "**Ensure you're using Java version 11!**
     Java 17 doesn't support building for Java 6."
   - `STATE.md` "Environment": "JDK \| Temurin 1.8.0_492".
   (Different build contexts — the source vs the port — but the two documents
   state incompatible toolchains without reconciling them.)

9. **Slice 7 stated readiness.**
   - `SLICE7_ENGINE_INVESTIGATION.md` top: "the slice is implemented,
     server-verified, and deployed ... with the user re-test pending."
   - `PORT_PLAN.md` Phase 3 / `STATE.md`: slice 7 is "client-verified after fixes
     1-4" / CLOSED.

---

## Q. Outdated / Deprecated Docs

- `FINAL_REPORT.md`: dated 2026-11-13; does not mention slices 13/14 and states
  the release is signed off and "No other 1.5.2 feature is dropped" — superseded
  by the 2026-11-15 `STATE.md` entries and `SLICE14...` known delta.
- `PORT_PLAN.md` "Post-release - LogisticsPipes integration hook (OPEN)":
  describes slice 13 as open with deploy/client test held; superseded —
  `STATE.md`/`SLICE13...` report it deployed.
- `TEST_MATRIX.md` "## Slice 13 ... (OPEN)" rows (`S13-D1`, `S13-C1` DEFERRED):
  superseded by the deployment; and no slice-14 rows exist.
- `FEATURE_LEDGER.md` "Module Backlog" table (IN PROGRESS / BLOCKED) and "Slice
  13 ... (OPEN)": stale versus the closures.
- `STATE.md` "Next Move" and "Gate Status" "NOT STARTED" row / "remain deferred"
  items: contradicted by later sections in the same file (see P).
- `STATE.md` §"Slice 3 Implementation Update" and later historical sections are
  explicitly labelled historical but still carry current-tense imperatives (e.g.
  "Do not begin Transport, Builders, or Silicon before their own API delta and
  ledger rows are written.") that are moot.
- `HANDOFF.md` "Hard constraints"/"Key documents" and "If defects remain": still
  frame slice 13 as the only open item; no slice-14 section.
- `SLICE7_ENGINE_INVESTIGATION.md` top status ("user re-test pending");
  `SLICE8B_PUMP_WORKING.md`/`SLICE8C_REFINERY_WORKING.md` "Do not start the
  next ... until the user approves"; `SLICE10_closure.txt`/`SLICE11_closure.txt`
  "Next: do not start ... until approved" — all superseded (later slices landed).
- `SLICE9_TRANSPORT_INVESTIGATION.md` "Sub-slice plan" still lists 9c/9d/9e/9f/9g
  as DONE/BLOCKED in a mixed state and 9h BLOCKED.
- `API_DELTA.md`, `ASSUMPTIONS.md`, and `FEATURE_LEDGER.md` were not updated for
  slices 13/14 (no `IFullBlockPipe` row in `API_DELTA.md`; only the slice-13
  receive-filter hook is present).
- `BuildCraft-1.5.2\README.md`: upstream build instructions (1.5.2/Gradle,
  "Windows is not currently supported") are unrelated to the 1.8.9 port (which
  builds on Windows with the Gradle 2.7 wrapper).
- `evidence/deployed_slice9d_final_backup\README.txt`: records a superseded jar.

---

## Executive Summary (returned to the calling agent)

- Audited 21 `.md` docs under `BuildCraft porting\BuildCraft-1.8.9\PORTING\`, the 1.5.2 `README.md`, and the `reference\` tree (Forge 1.8.9 sources only — **no docs**). Evidence dir = 481 files (181 `.txt`, 297 `.log`, 52 backup dirs).
- BuildCraft 3.7.4: behavior port from MC 1.5.2 / Forge 7.8.1.738 → MC 1.8.9 / Forge 11.15.1.2318. Release artifact `buildcraft-1.8.9-3.7.4.jar` (1,079,340 B, `9E3DA0A4...`).
- 17 slices reported CLOSED/CLIENT-VERIFIED (1–12, 8a–8c, 9a–9h), plus Phases 0–8 closed; slices 13 (`IPipeReceiveFilter`) and 14 (`IFullBlockPipe`) reported DEPLOYED 2026-11-15, superseding the release jar.
- Two live docs (`FINAL_REPORT.md`, `PORT_PLAN.md`) and `TEST_MATRIX.md`/`FEATURE_LEDGER.md`/`STATE.md` "Next Move" + "Module Backlog" are stale: they say the port is complete/slice 13 open/Transport BLOCKED, contradicting the 2026-11-15 deployment entries (contradictions listed, not resolved).
- Deliberately preserved source bugs (9 documented), fixed port defects (many, e.g. reobf inherited-call `NoSuchMethodError`, 64x32 atlas rejection, `getWorldTime` vs `getTotalWorldTime`, fluid winding, BOM/comma JSON), one accepted residual delta (LP drop filter).
- Rich reusable 1.8.9/Forge knowledge captured (no custom render type, single atlas, model parent+elements rule, GlStateManager, `IRenderFactory` timing, reobf caveat) plus 1.5.2→1.8.9 mappings.
- Client verification is user-supplied only (no `runClient`); server smokes/artifacts verified by hash. `reference\forge-1.8.9\` holds the API authority.
- Report written to `staging\_audit\buildcraft.md` with sections A–Q. No existing files modified.


################ FILE: dartcraft.md ################
## P. Contradictory Statements (both quotes; NOT resolved)

1. M01 feasibility document exists vs "M01 has none".
   - `HANDOFF.md` § "§ 2. Repository layout & toolchain": "`MILESTONES.md` (12), `M02–M12_FEASIBILITY.md` (M01 has none — predates the pattern)".
   - `PORTING_LOG.md` § "2026-09-20 — M01 Phase A (commit `fc1747a`, no code)": "`docs/M01_FEASIBILITY.md`: wrench-slice inventory ..."; file exists at `DartCraft-1.8.9/docs/M01_FEASIBILITY.md`.

2. M01 commit status: pending vs committed.
   - `SOURCE_MAP.md` § "M01 — bootstrap & wrench (DONE code, test PASS, commit pending)".
   - `MILESTONES.md` § "M01 — Bootstrap & wrench slice [DONE, `milestone 01` committed]".

3. M02 commit status: pending vs committed.
   - `SOURCE_MAP.md` § "M02 — models, TileBox render, sounds (DONE code, tests PASS, commit pending)".
   - `MILESTONES.md` § "M02 — Item models, TileBox renderer, sounds baseline [DONE, `milestone 02` committed]".

4. M03 status: in progress vs committed.
   - `SOURCE_MAP.md` § "M03 — Networking (IN PROGRESS, user retest pending)".
   - `MILESTONES.md` § "M03 — Networking [DONE, `milestone 03` committed]".

5. "M01–M07 DONE" vs pending tests, within/around the same doc set.
   - `PORTING_STATUS.md` § "Where we are": "M01–M07: DONE".
   - `TESTING.md` § "M03 ... — AWAITING user retest"; § "M05 ... — AWAITING retest"; § "M06 ... — AWAITING user test"; § "M07 ... — AWAITING user test".

6. Infuser "push": "no bug found" vs re-opened and fixed.
   - `PORTING_LOG.md` § "2026-10-04 - M08 infuser leg/z-fight fix": "Push report (no bug found, all parity-verified) ... no pusher exists anywhere in the port."
   - `KNOWN_ISSUES.md` § "## Open" #9: "re-opened 2026-11-30, QoL deviation applied ... FIX: full-cell footprint `0,0,0 → 1,0.7,1`".

7. BC availability: absent vs present.
   - `M11_FEASIBILITY.md` § "2. Environment evidence (no guessing)": "search of ... ZERO hits. No BC API to compile against".
   - `M12_FEASIBILITY.md` § "1" UPDATE: "The user ported **BuildCraft 3.7.4 → 1.8.9** ... DartCraft now compiles against it (`provided` dep)". (The M11 doc carries its own "verdict SUPERSEDED" note; both statements remain in the files.)

8. M12 environment table BC cell: no vs superseded.
   - `M12_FEASIBILITY.md` § "1" table: "| **BuildCraft** | no (M11 already cache-searched: zero) | no | pipes stay deferred (M11 verdict) |".
   - `M12_FEASIBILITY.md` § "1" UPDATE: "This supersedes the "BC absent" rows in §1 for BuildCraft".

9. M05 milestone marker: none vs committed.
   - `PORTING_LOG.md` § "2026-09-28 — M05 close-out (session wrap, NO `milestone 05` marker)": "Next session: those two verdicts → `milestone 05` (needs explicit user approval like before)".
   - `PORTING_STATUS.md` § "Where we are": "M01–M07: DONE, `milestone 05` (`2c0c3af`), `milestone 06` (`dec5d7d`, provisional ...) committed."

10. Machine animation: U/recommend static vs TESR done.
    - `M08_FEASIBILITY.md` § "2" (original text): "Machine renders: baked static models first ... piston/lid animation via TESR is a U (recommendation: static now, animation in polish — see §4)."
    - `DEVIATIONS.md` #18: "Machine renders: **engine = TESR** ... the piston/trunk animation and the active/inactive trunk skin swap work." (M08 doc carries an UPDATE note to this effect.)

11. Section vs label in KNOWN_ISSUES.
    - `KNOWN_ISSUES.md` § "## Open" lists item "3. (VERIFIED) Chest-box render chain" and item "9. (VERIFIED, not a 1.5.2 bug — re-opened 2026-11-30, QoL deviation applied)".
    - `PORTING_STATUS.md` § "Known problems / blockers": "KNOWN_ISSUES C1–C10 closed; #3 VERIFIED (chest chain); #5 DECIDED".

12. Status-header date vs content.
    - `PORTING_STATUS.md` § "## Where we are (2026-10-04, ...)" while the same section and later sections describe 2026-11-30 and 2026-12-03 events ("2026-12-03: the GUI side-tabs were rewritten ..."; "M12 Phase B started 2026-12-03").

13. M08–M10 milestone status: committed vs no markers.
    - `MILESTONES.md` § "M08"/"M09"/"M10" carry no "[DONE ... committed]" status.
    - `PORTING_STATUS.md` § "Where we are": "M08+M09+M10: `port:` (`a5c51a3` ...) + `docs:` (`d70a844`) committed. NO `milestone` markers".

---

## Q. Outdated / Deprecated Docs

- `DartCraft-1.8.9/docs/PORTING_STATUS.md` § "## Where we are" header date "(2026-10-04, ...)" is stale relative to its own 2026-11-30/2026-12-03 content.
- `DartCraft-1.8.9/docs/M11_FEASIBILITY.md` § "2. Environment evidence" ("ZERO hits. No BC API to compile against") is explicitly marked "verdict SUPERSEDED" in the same file's 2026-12-03 UPDATE block.
- `DartCraft-1.8.9/docs/M12_FEASIBILITY.md` § "1" BuildCraft row / § "5. Per-module verdict" item 5 ("BuildCraft — none") are superseded by the same file's 2026-12-03 UPDATE.
- `DartCraft-1.8.9/docs/M08_FEASIBILITY.md` § "2" ("baked static models first") and § "4" ("static-first recommendation") are superseded by its own "UPDATE 2026-11-30 (engine)" note and by `DEVIATIONS.md` #18.
- `DartCraft-1.8.9/docs/SOURCE_MAP.md` § "M01" and "§ M02" headers ("commit pending") and § "M03"/"§ M04" headers ("IN PROGRESS") are outdated vs `MILESTONES.md` commit statuses.
- `DartCraft-1.8.9/docs/SOURCE_MAP.md` § "M11 — Transport pipes (UNBLOCKED 2026-12-03 ...)" already supersedes the M11 deferral, while `KNOWN_ISSUES.md` #5 still reads "DEFER, no code" with "M12 prerequisite: a BC7 1.8.9 API jar".
- `DartCraft-1.8.9/docs/M02_FEASIBILITY.md` § "3. Unknowns" U2 ("`net.minecraft.util.SoundEvent` absent in 2318") is contradicted by later sound work in `PORTING_LOG.md` § "2026-09-20 — M02 B1+B2" (sounds fixed and user-verified).
- `DartCraft-1.8.9/docs/M01_FEASIBILITY.md` § "3. Unknowns (must close in Phase B...)" U1–U6 are not marked closed in-file (closure is only implied by later log entries).
- `DartCraft-1.8.9/docs/PORTING_LOG.md` historical entries name the old deploy path; the doc itself notes this in § "2026-11-30 - deploy path change": "Historical entries above still name the old path; they record what was true then."
- `DartCraft-1.8.9/docs/TESTING.md` § "M03" and § "Prior M05 build" contain unchecked plans that are superseded by later builds (e.g. "M03 ... AWAITING user retest").

---

## Data-quality notes (typos / corruption observed, no action taken)

- `M09_FEASIBILITY.md` § "3": "M07 feasibility §3 decision Hacienda" (garbled token).
- `M08_FEASIBILITY.md` § "4": "fluid re-homing (untestedutterritory ...)" (corrupted word).
- `KNOWN_ISSUES.md` § "## Open" #9: footprint quoted inconsistently ("0.1/0.0/0.1 → 0.9/0.7/0.9" versus the fix line "`0,0,0 → 1,0.7,1`").
- `PORTING_STATUS.md` § "FRESH AGENTS: reading order": "transcript renders `MeshTileBox` as `SearchTileBox`" (known rendering quirk, not a file error).


################ FILE: extrautilities.md ################
## P. Contradictory Statements

Both quotes preserved; NOT resolved.

**P1 — M12/M13 verification status (three-way conflict).**
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 4): "All user-verified in game."
- `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (rows lines 39–44, status column): "committed, unverified".
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 26): "committed unverified per user order, deployed jar `8D76009E…517C89E6`; user-verified (per 2026-11-27 all-milestones confirmation)." (self-contradictory single sentence)
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 12` → `### Tests` (line 1242): "In-game verification PENDING user retest of all five fixes"; `## Milestone 13` → `### Tests` (line 1288): "In-game verification PENDING".
- Context: git commit `e7bba42` message reads "committed unverified per user order"; no later commit marks it verified.

**P2 — Remaining file count.**
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 32): "rest of the 484-file source tree (~450 files)".
- `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (line 46): "Everything else (~430 files)".
- Context (measured, not doc): `extra utilities 1.7.10 decompiled` contains 527 `.java` files.

**P3 — M3 shading verdict.**
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3f -- Pixel verdict: no defect, experiment reverted` (line 378): "Shading issue CLOSED as environmental".
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3g -- XU2 rendering backport` (line 382): "User rejected the 'no defect' verdict and ordered: backport the spike RENDERING from Extra Utilities 2".

**P4 — Drum third-person roll (within M15).**
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` fix round 12 (line 1464): "Also dropped the third-person 170 roll (the drum is vertically symmetric; the verified reference port uses 0)."
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` fix round 13 (line 1486): "Fix: roll 0 -> 170 in `DrumItemModel.PERSPECTIVE` (vanilla/spike parity)."
- `extrautilities-1.8.9/RENDERING.md` → `## Drum (M15)` (lines 258–261): "That entry carries the vanilla block roll 170 (not 0)".

**P5 — Spike render path within M3.**
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3` item 2 (line 213): "ISBRH + IItemRenderer → TESR-only world (`getRenderType -1`)".
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3b` (line 285): "`getRenderType` → 3".

**P6 — XU network stack "stays unported" vs used.**
- `extrautilities-1.8.9/ARCHITECTURE.md` (lines 22–26): "the XU packet stack stays unported (chat prints locally instead) -- except a minimal `SimpleNetworkWrapper` … the first and only network use."
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 14` item 2 (lines 1315–1316): "XU packet stack -> MessageAngelWings on the port's SimpleNetworkWrapper (trading precedent, second use)". ("first and only" vs "second use".)

**P7 — FEATURES "not ported by design" vs "not started".**
- `extrautilities-1.8.9/FEATURES.md` (line 17): spike sword "excluded, logged | not ported by design".
- `extrautilities-1.8.9/FEATURES.md` (line 46): "Everything else (~430 files) … not started". (Classification boundary between deliberately-excluded and merely-unstarted is asserted inconsistently.)

---

## Q. Outdated / Deprecated Docs

- `extrautilities-1.8.9/RENDERING.md` title `# Rendering — Magnum Torch` is stale; the file covers all milestones through M15.
- `extrautilities-1.8.9/RENDERING.md` → `## Unstable line (M12)` (lines 221–226) still lists LawSword/Kikoku among rendered items, though it notes removal at line 226; `PORTING_LOG.md` → `## Milestone 12` fix round 9 (lines 1236–1241) records LawSword removed entirely.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3` (line 257): "SUPERSEDED before testing: user ordered migration off the TESR to baked chunk models"; `## Milestone 3b`/`## Milestone 3d` explicitly superseded by `## Milestone 3g` (line 380 "supersedes M3b/M3d"). These sections remain in the doc.
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (lines 15–21): "Suggested next (M7 candidates)… (M8)… (M9)" are historical menus, superseded by M10–M15.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 1` → `### Tests` (line 80): "PENDING user smoke test", superseded by line 111 "M01 user-verified in game 2026-10-02".
- `extrautilities-1.8.9/FEATURES.md` rows 39–44 status "committed, unverified" may be outdated relative to `PORTING_STATUS.md` line 4 (contradiction P1 — not resolved).
- `extrautilities-1.8.9/ARCHITECTURE.md` (lines 14–15) "toward the 2034-line source layout" is a target, not current (line 10 "incremental holder … so far").
- `extrautilities-1.8.9/DEPENDENCIES.md` (lines 21–22) duplicated asset lines and line 30 "No Baubles/EE3/TCon/Thaumcraft shims" predate later additions (RF API embed M4/M11) — manifest partly stale.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3` item 3 (line 219) "`hasTileEntity` always true" and item 9 (line 240) "TESR binding unconditional" are reverted by `## Milestone 3b` (line 285) — superseded in place.

---

### Executive audit notes (non-heading summary)

- Docs form a consistent chain (ARCHITECTURE/DEPENDENCIES/FEATURES/RENDERING summarize; PORTING_LOG is authority; PORTING_STATUS is the board).
- Only six prose docs exist in the port tree; reference trees hold no prose docs (one placeholder `.txt`).
- Biggest integrity issue: M12/M13 verification status is contradictory across FEATURES.md vs PORTING_STATUS.md vs PORTING_LOG.md (P1).
- Counts disagree (430 vs ~450 vs 484) (P2).
- M3 shading, drum roll, and spike render-path histories contain internally contradictory intermediate statements (P3–P5).
- Every status is documentation-asserted; no automated test, no dedicated-server test, and no current open-issue register exist.


################ FILE: ic2-classic.md ################
## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **M12 phase state, `ic2 classic\`:**
   - `ic2 classic\PORTING_STATUS.md` heading: "## Where we are (2026-09-17, M11 user-tested/ACCEPTED, M12 Phase A starting)" and line 112 "Current milestone: M12 ... **Phase A investigation starting; no code, no smoke**".
   - `ic2 classic\KNOWN_ISSUES.md` heading: "## M12 (**Phase B code-complete** 2026-09-17, deployed `3D159342…` — USER TEST PENDING)".

2. **M10 status, `ic2 classic\`:**
   - `ic2 classic\KNOWN_ISSUES.md` §M10 heading: "## M10 (**user-tested 2026-09-17** on `B6D5849F…` — ACCEPTED ...)".
   - `ic2 classic\TESTING.md` §M10 heading: "## M10 user test (polish 2b deployed 2026-09-17, `B3850939…` — **USER RETEST PENDING**)" and `PORTING_STATUS.md` line 408 "Awaiting user retest (crossed plants + bake log lines)."

3. **Last deployed jar, `ic2 classic\`:**
   - `ic2 classic\PORTING_STATUS.md` lines 185–189: "Last deployed JAR: ... (3,846,403 bytes, hash `B3850939` ...) copied to ... (2026-09-17...)".
   - `ic2 classic\HANDOFF.md` line 5: "Deployed jar `12190A73…` in Prism `1.8.9(9)/mods` (clean build GREEN...)". (Both dated 2026-09-17.)

4. **Current milestone / reading order, `ic2 classic\PORTING_STATUS.md`:**
   - Line 112: "Current milestone: **M12**".
   - Lines 173–177: "FRESH AGENTS: read THIS file first, then `PORTING_LOG.md` tail ("**M10 Phase A**" - current state) ... `M10_FEASIBILITY.md`".

5. **HANDOFF top-block self-contradiction, `ic2 classic\HANDOFF.md`:**
   - Line 9: "Next: M12 Phase A ... DO NOT begin Phase B without explicit user approval."
   - Line 12: "Next: M10 user retest (...); on approval: `milestone 10` commit. DO NOT begin M11."
   - Line 14: "Next: M09 user test ... DO NOT begin M10."

6. **Rendering-core status, `porting ic2c to 1.8.9 project\`:**
   - `...\PORTING\FEATURES.md`: "Rendering core (sprite sheets + custom models) | full | **done** (Slice 1a, client-verified...)".
   - `...\PORTING\TEST_MATRIX.md`: "L-010 sprite/SubIcon ... | todo" and "L-011 block renderers ... | todo".

7. **L-000 scaffold status, `porting ic2c to 1.8.9 project\`:**
   - `...\PORTING\FEATURE_LEDGER.md`: "L-000 | Mod entry, lifecycle... | **todo** | Scaffold exists; full port in Slice 1".
   - `...\PORTING\PORTING_STATUS.md`: "Phase 0–3 complete. Phase 4 — **Slice 1 DONE**"; `...\PORTING\STATE.md` §Gate status "Slice 1a gate ✅".

8. **Within-doc PORTING_STATUS M12, `ic2 classic\`:**
   - `ic2 classic\PORTING_STATUS.md` line 113: "Current milestone: M12 ... (Phase A investigation starting; **no code, no smoke** — 0 of 2 runs spent)".
   - `ic2 classic\KNOWN_ISSUES.md` §M12: "smoke Done (2.364s) AFTER deploy (M12 run 1 of 2...)".

9. **Cross-project TESR/baked claim:**
   - `ic2 classic\RENDERING_MIGRATION.md` line 6–8: "Reference (authority): `...\porting ic2c to 1.8.9 project` (the 1.10.2 -> 1.8.9 backport). Verified: it has **zero** `bindTileEntitySpecialRenderer` calls."
   - `...\porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Strategy summary: "Machines/generators with moving parts, lights, animated gauges | TESR | **TESR** (`ClientRegistry.bindTileEntitySpecialRenderer`)".

10. **"Known bugs: none open" vs pending-client hotfixes, `porting ic2c to 1.8.9 project\`:**
    - `...\PORTING\PORTING_STATUS.md` §Known bugs: "none open."
    - `...\scripts\MANUAL_CLIENT_TEST.md` headings: "Hotfix - crop black-patch rendering (L-024a) - SERVER-VERIFIED, **awaiting client re-test**" / "Hotfix - crop right-click NPE (L-024a) - SERVER-VERIFIED, **awaiting client re-test**".

---

## Q. Outdated / Deprecated Docs

- `ic2 classic\M04_RECOVERY.md` — explicitly historical recovery record (reconstructed state after
  interrupted sessions); `M04_RECOVERY.md` §10 "SUPERSEDED by §11".
- `ic2 classic\M04_CABLE_BAKED_MODEL_FEASIBILITY.md` — §I verdict C: "KEEP TESR, user decision
  2026-09-15"; the cable-baked approach was **reverted** (`ic2 classic\KNOWN_ISSUES.md` §M04:
  "Baked-cable prototype REJECTED ... `c5bc977` reverts `e317d7d`"). Note this predates the
  2026-11-30 `RENDERING_MIGRATION.md` reversal for cables/machines (itself flagged as a risk there:
  "Cables were previously rejected as baked (`c5bc977`); this pass uses the backport's working
  `ISmartBlockModel` mechanism").
- `ic2 classic\HANDOFF.md` — contains explicit SUPERSEDED banners: "SUPERSEDED (2026-09-14 recovery)"
  and "the ORIGINAL M04 Phase-B handoff, kept HISTORICAL", plus the mixed CURRENT block (see P5).
- `ic2 classic\PORTING_STATUS.md` — header and "Last deployed JAR"/"Files currently being modified"
  sections are stale relative to `KNOWN_ISSUES.md`/`HANDOFF.md` (see P1, P3, P4).
- `ic2 classic\API_CHANGES.md`/`RENDERING_NOTES.md` retain "PROPOSED" rows (e.g. §Mechanical/§Rendering
  tables) for items now implemented elsewhere.
- `...\PORTING\FINAL_REPORT.md` — placeholder ("*Placeholder. Completed at Phase 7...*").
- `...\PORTING\STATE.md`/`PORTING_STATUS.md` retain many "artifact (superseded by …)" entries
  (e.g. "Slice 5b rev2/rev3 artifact (superseded by rev4)", "Audio pass rev3/rev4 artifact (superseded)").
- `...\PORTING\PORTING_LOG.md` contains a template stub "## Slice N — <feature>" at the end.
- `...\PORTING\API_DELTA.md` §Caveats of `...\ic2 classic 1.10.2 deompiled\DEOBFUSCATION.md` explicitly
  warn that SRG ids in `PORTING_LOG.md`/`API_DELTA.md`/`STATE.md` are now MCP names — historical
  entries are "outdated" for grepping but preserved intentionally.

---

## Executive Summary

- **Two separate ports, not duplicates:** `ic2 classic\` ports **1.7.10** (JAR 1.2.6) → 1.8.9; `porting ic2c to 1.8.9 project\` ports **1.10.2 (v2.6.800)** → 1.8.9. They share lessons but are independent.
- **`ic2 classic\` status:** M01–M11 approved/user-accepted; **M12 armor is Phase-B code-complete, user test PENDING**; M13 Phase A complete (verdict FEASIBLE); M14/M15 not started.
- **`porting…` status:** Slices 1a–L-024a built + deployed, most CLIENT-VERIFIED; remaining = L-024b/c, L-021d…, L-041c, L-031c, MV/HV, personal/trade/tele, misc blocks, integrations, polish (`PORTING_STATUS.md`, `FEATURES.md`).
- **Most reusable knowledge** is the 1.8.9 model pipeline: parent+elements ban, `builtin/generated`/`block/cube`, BLOCK quads POSITION/COLOR/TEX/LIGHTMAP (no NORMAL), `ISmartBlockModel`+`getExtendedState`, bake keyed by blockstate, TESR lighting/neighbor-light, sheet-stride slicing (docs: `RENDERING_NOTES.md`, `...\PORTING\RENDERING.md`, `API_DELTA.md`).
- **Recurring mistakes:** sheet-slicer stride/up-row/wrong-cell; JSON parent/display/stub errors; wrong bake registry name; stale MCP/MIXED reobf jars; stale "read-first" banners.
- **Recurring fixes:** clean build + two-direction SRG javap; deploy before smoke (never copy after `runServer`); elements-only models; file-backed slice PNGs; null-guard unported fields; post-slice audit triage.
- **Contradictions left unresolved** (Section P): M12 Phase A vs Phase B; M10 accepted vs retest-pending; last-deployed-jar; current milestone/reading order; rendering "zero TESR" (ic2 classic) vs "machines = TESR" (porting); FEATURES "Rendering core done" vs TEST_MATRIX "L-010/L-011 todo".
- **Biggest documentation quality risk:** status headers kept "CURRENT" while superseded (`PORTING_STATUS.md`, `HANDOFF.md`); treat body/`KNOWN_ISSUES.md`/`STATE.md` as newer, but verify against `PORTING_LOG.md`, never assume completeness from doc claims.
- **Largest files:** `porting…\PORTING\PORTING_LOG.md` (261 KB), `ic2 classic\PORTING_LOG.md` (147 KB), `...\STATE.md` (100 KB); all other docs read directly or via headings.


################ FILE: jei.md ################
## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **Brewing `getRecipes()` existence in 1.8.9.**
   - "`PotionType/PotionUtils/PotionTypes` are 1.9+ → reimplement on 1.8.9 metadata potions (`PotionHelper`, damage values); `BrewingRecipeRegistry` verify in 2318. Phase 2: **NO `getRecipes()`**/`doReaction`/`isReagent` in 1.8.9 → vanilla-only brewing tab (modded recipes not enumerable, partial FEATURE-LOSS)…" — `JEI\PORTING\FEATURE_LEDGER.md`, row F15 notes.
   - "brewing reimplemented on metadata potions (getOutput BFS + **getRecipes() modded triples — 1.8.9 registry HAS getRecipes, contrary to Phase 2 grep**)." — `JEI\PORTING\PORTING_LOG.md`, `## What was done (per slice)`, S5.
   - (Also `STATE.md`, `## Gates passed`, Phase 2: "no `getRecipes()`/`doReaction`/`isReagent` (brewing = vanilla-only)" — same contradiction.)

2. **Javac warnings.**
   - "reobf `jei_1.8.9-3.14.8.jar`, 467 KB, **zero javac warnings**" — `JEI\PORTING\STATE.md`, `## Current phase`.
   - "Warnings: **only standard FG banner + deprecation/unchecked notes** (same class as any FG build)." — `JEI\PORTING\PORTING_LOG.md`, `## Tests`.
   - Compile logs show e.g. `Note: Some input files use or override a deprecated API.` / `Note: Some input files use unchecked or unsafe operations.` — `compile5.log`, `runClient1.log`.

3. **Test status of implemented features.**
   - Every row: "| F02 startup wiring/restart | S3 | client | … | **untested** |" (and all other rows) — `JEI\PORTING\TEST_MATRIX.md`, table.
   - "client user-tested OK. Ledger rows flipped to implemented." — `JEI\PORTING\STATE.md`, `## Current phase`; and every ledger status "implemented (batch S1-S6 2026-10-09, uncommitted, **client-verified by user**)" — `JEI\PORTING\FEATURE_LEDGER.md`, `## Rows`.

4. **Access-transformer entry count.**
   - "AT re-derived (4 entries verbatim, **2** RenderItem entries repathed…)" and F20 "AT (6 entries)" and `STATE.md` "AT (6 entries) | S1". — `JEI\PORTING\STATE.md`, `## Gates passed` Phase 2; `JEI\PORTING\FEATURE_LEDGER.md`, F20; `JEI\PORTING\TEST_MATRIX.md`, row "F20 AT (6 entries)".
   - Actual file contains **7 transform rules** (4 `GuiContainer` + 1 `GuiTextField` + 2 `RenderItem`) — `JEI\JEI-1.8.9\src\main\resources\jei_at.cfg`; runtime log says "**Loaded 7 rules** from AccessTransformer mod jar file … jei_at.cfg" — `JEI\JEI-1.8.9\run\logs\fml-server-latest.log`.

5. **Observed behavioral reference.**
   - "there is currently **NO observed behavioral reference** — source is the sole authority." — `JEI\PORTING\ASSUMPTIONS.md`, item 3.
   - "Client: **user-tested, works fine** (per user 2026-10-09…)" — `JEI\PORTING\PORTING_LOG.md`, `## Tests`; "client user-tested OK." — `JEI\PORTING\STATE.md`, `## Current phase`.

6. **"100% implemented" vs "Slice 7 excluded / MP unverified".**
   - "Slices 1–6 implement **100% of rows** marked port/adapt/reimplement/drop (F00–F20); slice 7 verifies all." — `JEI\PORTING\PORT_PLAN.md`, `## Coverage statement (Phase 3 gate)`.
   - "- Slice 7 (excluded by instruction)… MP transfer/cheat paths UNVERIFIED…" — `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done`.

7. **Deploy path / run mods vs release test.**
   - "deploy dir for release-jar tests: `…\PrismLauncher\instances\1.8.9\minecraft\mods`." — `JEI\PORTING\PORT_PLAN.md`, header.
   - "release-jar Prism test" listed as **not done** — `JEI\PORTING\PORTING_LOG.md`, `## Remaining / not done`. `JEI\JEI-1.8.9\run\mods` is empty (filesystem check); no jar was deployed into `run/mods`.

---

## Q. Outdated / Deprecated Docs

| Doc + heading | Why outdated | Supporting citation |
|---|---|---|
| `JEI\PORTING\TEST_MATRIX.md`, whole table | Statuses all `untested`, but implementation status was later flipped to "implemented … client-verified". Matrix predates `feat-flip-status.ps1`. | `TEST_MATRIX.md` rows vs `FEATURE_LEDGER.md`, `## Rows`; `evidence\flip-status.ps1`. |
| `JEI\PORTING\PORT_PLAN.md`, `## Slice 1`–`## Slice 7` | Written in future tense ("will", "Acceptance:"); S1–S6 already executed per `PORTING_LOG.md`. | `PORT_PLAN.md` vs `PORTING_LOG.md`, `# PORTING_LOG.md — batch S1–S6`. |
| `JEI\PORTING\API_DELTA.md`, `## D. Remaining slice-time verifications` | Several items since resolved: `FurnaceRecipes.getSmeltingList` "compiled OK — actually verified by green build"; `HoverChecker/GuiUtils members (compile-verified)`. | `API_DELTA.md`, `## D` vs `PORTING_LOG.md`, `## Remaining / not done`. |
| `JEI\PORTING\FEATURE_LEDGER.md`, F15 note "NO getRecipes()" | Superseded by later finding "1.8.9 registry HAS getRecipes". | `FEATURE_LEDGER.md`, F15 vs `PORTING_LOG.md`, S5. |
| `JEI\PORTING\FEATURE_LEDGER.md`, F03/F07/F14/F16 "verify" notes | Many `verify` notes now resolved by green build / later slices but not edited (e.g., F14 `FurnaceRecipes` names, F07 `renderModel` private, F16 `creativeTabArray`). | `FEATURE_LEDGER.md`, `## Rows` vs `PORTING_LOG.md`, `## What was done`. |
| `JEI\PORTING\ASSUMPTIONS.md`, item 3 | Superseded by `STATE.md` note that the item was updated ("ASSUMPTIONS.md #3 updated"). | `STATE.md`, `## Notes / deviations from earlier assumptions`. |
| `JEI\JustEnoughItems-1.10\README.md` | Upstream 1.10.2 readme; references a 1.10-era CurseForge project and Jenkins badge; not the port. | `README.md`, `# [JustEnoughItems (JEI)]`. |
| `JEI\JustEnoughItems-1.10\.github\ISSUE_TEMPLATE.md` | Upstream-only; not updated for the port. | N/A (file scope). |
| `JEI\PORTING\evidence\runClient.log` / `runServer.log` | Phase 0 **scaffold** logs, not the port; easily mistaken for final evidence. | `runClient.log`/`runServer.log` line: `JEI 1.8.9 scaffold alive: toolchain proof only.` |
| `JEI\JEI-1.8.9\src\main\resources\mcmod.info` | Contains unresolved placeholders `${version}` / `${mcversion}`. | Filesystem read of `mcmod.info`. |
| `JEI\JEI-1.8.9\run\logs\*` (gzip + latest) | Runtime artifacts; `fml-client-latest.log` is from the Phase 0 scaffold (15:54), while `latest.log`/`fml-server-latest.log` are post-port — mixed vintages in one directory. | File timestamps (09/10/2026 15:54 vs 19:19). |

---

## Summary of Most Material Findings

- Documentation set is internally rich (7 PORTING `.md` + 3 evidence `.txt` + 9 scripts/logs) but **no row in `TEST_MATRIX.md` has ever been marked passed**; runtime evidence is limited to startup/build/server-lifecycle logs.
- The three highest-impact documentation defects for downstream consumers are: (§P2) "zero javac warnings" vs "deprecation/unchecked notes"; (§P1) `getRecipes()` present v. absent; (§P3) "untested" v. "client-verified".
- JEI-1.8.9 itself ships **no prose docs**, and its `mcmod.info` retains unresolved `${version}`/`${mcversion}` placeholders.
- The port is **uncommitted**, **no git repo exists**, and **Slice 7 (release-jar Prism test, log audit, asset linter, final docs) is entirely outstanding** (`STATE.md` `## Current phase`/`## Next action`; `PORTING_LOG.md` `## Remaining / not done`).


################ FILE: mekanism.md ################
## P. Contradictory Statements

> Recorded verbatim; not resolved.

1. **Asset linter existence**
   - `mekanism/PORTING/TEST_MATRIX.md`, "Automated checks available now": "Asset linter — **not yet written** (needed for Phase 5 step 7)."
   - `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Asset linter (Phase 5 step 7)": "`powershell ... PORTING\asset-lint.ps1` … Currently: **0 missing** (372 JSON files)."
   - `mekanism/PORTING/PORTING_LOG.md`, FIX-6: "Built the **asset linter** (`PORTING/asset-lint.ps1`) which flags exactly these case mismatches".

2. **`/mk version` presence**
   - `mekanism/PORTING/FEATURE_LEDGER.md`, row A24: "`/mk version` casts sender to EntityPlayer".
   - `mekanism/PORTING/PORTING_LOG.md`, FIX-9: "removed `/mk version|latest|news`".

3. **Deployment / test stage**
   - `mekanism/PORTING/PORTING_STATUS.md`, "In progress": "**First user-visible deployment** for in-game testing."
   - `mekanism/PORTING/STATE.md`, "What works right now (evidence)": "Release jars produced and **deployed to the Prism instance** (see BUILD_AND_DEPLOY.md)." and "Blockers" lists P0-7/P0-8 as "in-game verified" / "user-confirmed fixed".

4. **Count of P0 fixes**
   - `mekanism/PORTING/PORTING_STATUS.md`, "Completed": "**4 P0 crash fixes** + 3 build fixes (see PORTING_LOG.md)."
   - `mekanism/PORTING/PORTING_STATUS.md`, "Known bugs / issues": lists P0-1 through P0-9 (nine P0 items).

5. **1.8.9 development doc states 1.7.10**
   - `mekanism/Mekanism-1.8.9/docs/Development.md`, line 3: "Mekanism is developed for Minecraft 1.7.10 using Minecraft Forge."
   - `mekanism/Mekanism-1.8.9/README.md`, line 1: "# Mekanism for Minecraft 1.8.9 #"

6. **Gradle version**
   - `mekanism/Mekanism-1.8.9/docs/Development.md`, "Prerequisites": "Gradle - Version 1.12 is known to work".
   - `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Environment": "Gradle: 2.7 (wrapper, copied from `..\1.8.9fix`)".

7. **STATE "last updated" vs content**
   - `mekanism/PORTING/STATE.md`, line 3: "Last updated: 2026-11-14 (Phase 0/1 recon + first P0 crash-fix pass)".
   - Same file, "Blockers / open P0 items": describes FIX-7/FIX-8 as user-verified and FIX-9 done, i.e. content beyond "first P0 crash-fix pass".

8. **Crash evidence jar vs documented deploy artifact**
   - `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Build": "`MekanismAll-<ver>.jar` is the combined dev jar and is **not** deployed."
   - `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_11.56.18-server.txt` and `…12.31.56…`/`…12.38.45…`: the loaded mod list shows `Mekanism{9.0.1} … (MekanismAll-1.8.9-9.0.1.homebaked.jar)` and `MekanismGenerators`/`MekanismTools` from the same combined jar.

9. **SOURCE_VERSION cell ambiguity**
   - `mekanism/PORTING/ASSUMPTIONS.md`, table: "`SOURCE_VERSION (A)` | 1.7.10 (reference) → **continuation target already 1.8.9**" (one row holds both the original and the target as the "source version").

---

## Q. Outdated / Deprecated Docs

- `mekanism/PORTING/TEST_MATRIX.md`, "Automated checks available now" — asset-linter line is stale (contradicted by BUILD_AND_DEPLOY.md and PORTING_LOG.md FIX-6).
- `mekanism/PORTING/FEATURE_LEDGER.md`, row A24 — references the removed `/mk version` command (PORTING_LOG FIX-9).
- `mekanism/Mekanism-1.8.9/docs/Development.md` — entire document describes 1.7.10 development and Gradle 1.12; it is a byte-for-byte duplicate of the 1.7.10 doc and was not updated for the port tree.
- `mekanism/PORTING/PORTING_STATUS.md`, "Completed" count "4 P0 crash fixes" — superseded by the nine-row known-bugs table.
- `mekanism/PORTING/PORTING_STATUS.md`, "In progress" "First user-visible deployment" — superseded by `STATE.md` "deployed … user-verified".
- `mekanism/PORTING/STATE.md` header "Last updated: 2026-11-14 (Phase 0/1 recon + first P0 crash-fix pass)" — stale relative to its own body.
- `mekanism/Mekanism-1.7.10/README.md` and `mekanism/Mekanism-1.8.9/README.md`, line 5 — both link a forum topic titled "...164-mekanism-557..." (i.e. MC 1.6.4/1.7-era), not current for 1.8.9.
- `mekanism/PORTING/ASSUMPTIONS.md`, line 3: "Filled in from the repo/brief because section 0 was partly blank." — flags that the source brief was incomplete; treat the parameter table as reconstructed.
- `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Deploy receipt (latest)" — lists superseded prior hashes "`C35DDA2B…` → `D838BC4C…` → `492D4B27…` → `1EF5353B…`"; only the latest 3 hashes are current.
- `mekanism/PORTING/BUILD_AND_DEPLOY.md`, "Asset linter" phrase "(Phase 5 step 7)" and `TEST_MATRIX.md` "(needed for Phase 5 step 7)" — phase naming is not reconciled with STATE's "Phase 0/1 … Phase 2/3 … Phase 4" progression.


################ FILE: offhand-189fix.md ################
## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **Commit state of M2/M3/M4.**
   - `offhand/PORTING_STATUS.md` §Milestones: "[in progress → awaiting commit approval] M2..."; "[in progress → awaiting final smoke + commit approval] M3..."; "[in progress → awaiting compact gameplay round + commit approval] M4...".
   - `offhand/PORTING_LOG.md` §M2: "...committed as bd646e5."; §M3: "M3 committed as e7a0368."; §M4: "M4 COMMITTED on user approval (2026-09-27)".

2. **Whether mixin code exists.**
   - `offhand/PORTING_STATUS.md` §Known open items: "No mixin code yet; MixinBooteryarn/published-jar wiring lands with M2."
   - `offhand/PORTING_LOG.md` §M2–§M5: mixins exist and were proven applied ("APPLY mixins.offhand.json:MixinInventoryPlayer ... -> InventoryPlayer"; "all 6 mixins apply").

3. **Whether 1.9 authority was inspected.**
   - `offhand/PORTING_STATUS.md` §Known open items: "Vanilla 1.9 source authority not yet inspected locally (1.9 NBT slot id, GUI coords, swap-key default, container indices)."
   - `offhand/PORTING_LOG.md` §M2: "1.9 AUTHORITY OBTAINED (2026-09-27...)" plus §M3/M4 primary-source readings.

4. **Whether M5 rendering is "Deferred" vs in progress/proven.**
   - `offhand/FEATURES.md` §Deferred: "First/third-person offhand rendering (M5), remaining sync hardening (M6)."
   - `offhand/PORTING_LOG.md` §M5: "third-person FIXED (user-confirmed)"; "BOTH HANDS RENDER in FPV".

5. **Whether M4 is "Done (user-verified in production)" vs "awaiting commit approval".**
   - `offhand/FEATURES.md` §Done: "M4 Survival inventory slot ..." listed as done.
   - `offhand/PORTING_STATUS.md` §Milestones: M4 "[in progress → awaiting compact gameplay round + commit approval]".

6. **Texture-override pixel descriptions differ.**
   - `offhand/RENDERING.md` §M4: "Override = 1.8.9 base + 1.9's exact (75,7)-(170,78) block pasted at identical coords (2531/2531 px...)."
   - `offhand/PORTING_LOG.md` §M4: "Override = 1.8.9 png + 1.9's exact 18x18 block pasted at (76,61) (322/324 px changed ...)" — vs later in same section / §M4 layout port: "1.9's full crafting block (x75..170 y7..78 = exactly the 2531-px ...)".

7. **GUI slot art: "not code-drawn frames" vs "code-drawn frame".**
   - `offhand/RENDERING.md` §Strategy per feature: "GUI slot art: vanilla-texture override (see M4 below), not code-drawn frames."
   - `offhand/PORTING_LOG.md` §M5: "HUD slot via Post(HOTBAR) with code-drawn frame".

8. **Correctness of refmap requirement.**
   - `offhand/PORTING_LOG.md` §M2 item 2: "@Shadow player declaration keeps MCP name, so the refmap field entry is load-bearing."
   - `offhand/PORTING_LOG.md` §M2 Failure 2 fix: "refmap deleted entirely; mixin is now SRG-direct + refmap-less".

## Q. Outdated / Deprecated Docs

- `offhand/PORTING_STATUS.md` — §Milestones/§Known open items contradict the log (commit state, "no mixin code yet", 1.9 not inspected). Appears stale relative to `offhand/PORTING_LOG.md`.
- `offhand/FEATURES.md` — §Deferred lists M5 rendering as deferred while §Done is present; inconsistent with PORTING_LOG M5 progress.
- `offhand/RENDERING.md` §Strategy: "Nothing animates yet." — superseded by M5 rendering work.
- `offhand/src/main/resources/mcmod.info` — description "Milestone 1 scaffold (no gameplay yet)." (supporting artifact, not `.md`; stale vs M2–M5).
- `offhand/MixinBooter-main/README.md` §For Developers — prescribes `annotationProcessor mixin` + RetroFuturaGradle, which `offhand/DEPENDENCIES.md`/`offhand/build.gradle` say are unavailable/not used (Gradle 2.7). Upstream docs, not applicable here.
- `offhand/PORTING_LOG.md` §M0/§M1 H1–H3 hypotheses marked "PENDING" later queued as confirmed — historical entries retained (not marked deprecated).

---

# Project 2 — 1.8.9fix (Legacy Fixer)

## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **"No ASM, no coremod" vs a documented coremod exception.**
   - `1.8.9fix/docs/ARCHITECTURE.md` §Basics: "No ASM, no coremod." ; §Why no ASM: "Normal Forge hooks fully solve the problem."
   - `1.8.9fix/docs/CHANGELOG.md` §1.0.0 last bullets: "(Held-item fixes are the documented coremod exception — no event reaches those points.)"

2. **Two fixes vs held-item coremod presence in the changelog.**
   - `1.8.9fix/README.md` §Fixes included: only "World-join flicker fix" and "No-potion-shift backport".
   - `1.8.9fix/docs/CHANGELOG.md` §1.0.0: extensive held-item coremod history retained ("History below retained for the record.").

3. **Release state: unreleased vs deployed.**
   - `1.8.9fix/docs/CHANGELOG.md`: heading "## 1.0.0 (unreleased)".
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — REMOVED: "Deployed build/libs/LegacyFixer-1.8.9-1.0.0.jar (DF4A3F9A) to Prism 1.8.9(6)/mods. Done."

4. **Jar/mod name in tests.**
   - `1.8.9fix/docs/TESTING.md` §Recorded live results: "WorldJoinFix-1.8.9-1.0.0.jar" and "WorldJoinFix 1.0.0 (cancel-only)".
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — renamed / §2026-09-19: "LegacyFixer-1.8.9-1.0.0.jar".

5. **Held-item feature: "CLOSED v8 ships" vs "REMOVED".**
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED: "Held-item saga CLOSED ... v8 dark seams gone — the original complaint fixed. ... No further geometry work planned."
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — REMOVED: "REMOVED held-item coremod per user; mod back to 2 event fixes"; `1.8.9fix/docs/CHANGELOG.md`: "Held-item render fix REMOVED (user decision)".

6. **Potion-shift tested vs untested.**
   - `1.8.9fix/docs/CHANGELOG.md`: potion backport listed among included fixes; `1.8.9fix/README.md`: listed under "Fixes included".
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines / gap-seal follow-up: "PotionShiftGuard (untested live)".

7. **World-join status "complete" vs matrix unrun.**
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — final: "Current state: Complete except user-deferred in-game matrix."
   - `1.8.9fix/docs/TESTING.md` §Recorded live results v2: "Full T1-T11 matrix still not run item-by-item."

8. **Coremod necessity framing.**
   - `1.8.9fix/docs/ARCHITECTURE.md` §Basics: "No ASM, no coremod."
   - `1.8.9fix/docs/CHANGELOG.md`: coremod production fix described ("Coremod production fix: transformers run before FML's runtime deobfuscation...") as part of 1.0.0 history (now removed).

## Q. Outdated / Deprecated Docs

- `1.8.9fix/docs/CHANGELOG.md` held-item sections — explicitly retained but no longer current ("History below retained for the record"; feature removed).
- `1.8.9fix/docs/CHECKPOINTS.md` held-item entries (2026-09-18 through 2026-09-19 v8) — superseded by the removal checkpoint; `coremod` files no longer present.
- `1.8.9fix/docs/TESTING.md` — references old `WorldJoinFix` jar name and Forge 1855 v1 results; P1–P5 matrix blank.
- `1.8.9fix/docs/ARCHITECTURE.md` — current for the two event fixes; its "No ASM, no coremod" statement conflicts with retained changelog history (see §P1).
- `1.8.9fix/src/main/resources/mcmod.info` — description still accurate ("Currently: world-join main-menu flicker fix, no-potion-shift backport.").
- `1.8.9fix/docs/CHECKPOINTS.md` §baseline — build.gradle Forge 1855 (now 2318); historical snapshot.

---

# Cross-Project Notes

- Both projects share the same toolchain contract: ForgeGradle 2.1 + Gradle 2.7 + JDK 8, MC 1.8.9, Forge 11.15.1.2318, MCP `stable_22`, `runDir = "run"` (`offhand/build.gradle`, `1.8.9fix/build.gradle`).
- Both use a "proven offline build" discipline and record SHA256/truncated build hashes in logs (`offhand/PORTING_LOG.md`; `1.8.9fix/docs/CHECKPOINTS.md`).
- No significant shared technical conclusions between the two mods are documented; per audit rules this audit does **not** transfer solutions between them.


################ FILE: openblocks.md ################
## P. Contradictory Statements

Contradictions are listed, not resolved.

1. `ARCHITECTURE.md` → `## Open` vs `ARCHITECTURE.md` → `## Decided` / `KNOWN_ISSUES.md` #1:
   - Open: "(2026-09-11) How the 1.8.9 project consumes OpenModsLib is UNDECIDED (see KNOWN_ISSUES.md). … Options: (a) port OpenModsLib to 1.8.9 as separate Gradle project, (b) compatibility shim, (c) small local equivalents per feature."
   - Decided: "NO OpenModsLib port (§9: per-feature local equivalents)."
   - KNOWN_ISSUES #1: "Closed 2026-09-12".
2. `ARCHITECTURE.md` → `## Open` vs `KNOWN_ISSUES.md` #2:
   - Open: "(2026-09-11) 1.8.9 project scaffold (ForgeGradle version, mappings, package layout) does not exist yet — created with the first feature port."
   - KNOWN_ISSUES #2: "Scaffolded with Hang Glider: builds, reobfs, deploys, pushed to GitHub | Closed 2026-09-12".
3. `PORT_STATUS.md` header block internal contradiction:
   - "**Last successful build:** `OpenBlocks-1.8.9-1.0.0.jar` (581,416 bytes …) — BUILD SUCCESSFUL 2026-09-19 (Sponge shapeless-crash fix)"
   - "**Last deployment:** same JAR copied … — 2026-09-29; rebuilt + redeployed 2026-10-29 after GUI background darkening fix (581,390 bytes)"
4. `PORT_STATUS.md` "Current problem: none — no open problems" vs:
   - `KNOWN_ISSUES.md` #8: "FIXED 2026-10-29 — rebuild deployed" (not user-verified); `FEATURES.md` Auto Anvil entry: "deployed, awaiting retest."
5. `PORT_STATUS.md` "Last push 2026-09-13 (`9e4e580` …)" vs "Last known-good Git commit: `9e357ce`" (two different hashes presented as the current/last states).
6. `PORT_STATUS.md` duplicated/degenerate "Next exact action" list (three items numbered 1,2,2,2,3 in sequence; lines 38–50) — internally inconsistent ordering.
7. `PORTING_LOG.md` fix-loop 1 vs fix-loop 4 root causes (glider):
   - `## 2026-09-11 — Feature: Hang Glider (fix loop 1 …)` item b: "1.8.9 resolves item model FILES from the registered variant-name strings, and `ModelResourceLocation.toString()` form (`name#inventory`) breaks file lookup."
   - `## 2026-09-11 — Feature: Hang Glider (bake mechanism VERIFIED …)` item 2: "The old 'MRL `#inventory` strings break file lookup (no `#` stripping)' theory is WRONG."
   - `ARCHITECTURE.md` → `### Hang Glider` item 4: "CORRECTION (2026-09-11, supersedes the old `#`-poisoning claim in fix loop 1)."
8. `ARCHITECTURE.md` → `### Fan` vs `ARCHITECTURE.md` → `## Standing constraints`:
   - Standing constraint: "The historical OpenBlocks/OpenModsLib 1.8 branches must NOT be consulted or used."
   - Fan: "rendering is taken from OpenBlocks 1.8.X (`OpenMods/OpenBlocks@1.8.X`) — a user-authorized, fan-only exception to the no-1.8-branches rule."
9. `PORTING_LOG.md` deployment-path inconsistency: early entries say `1.8.9(6)/minecraft/mods`; later `PORT_STATUS.md` says "new PrismLauncher instance path" — two instance paths referenced without a reconciling statement.
10. `ARCHITECTURE.md` / `PORTING_LOG.md` build-vs-runtime Forge version: "we BUILD against 1722" (`ARCHITECTURE.md` → `### Hang Glider`) while runtime ground truth used is 2318 (`PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 4 …)`).
11. `FEATURES.md` → `## COMPLETED` says Hang Glider "Post-completion survival hand-hiding fix … user-confirmed FIXED 2026-09-12" while `PORTING_LOG.md` survival-hand-hiding entry is dated `## 2026-09-12` but describes the mechanism as unproven; `PORTING_LOG.md` → Tank COMPLETED entry confirms it "fixed now" the same day. (Two same-day records; not reconciled to a single event.)

---

## Q. Outdated / Deprecated Docs

- `ARCHITECTURE.md` → `## Open` still describes the lib wiring and scaffold as undecided/nonexistent although later `## Decided` sections and `KNOWN_ISSUES.md` #1/#2 mark them resolved (see P1/P2).
- `ARCHITECTURE.md` → `### Hang Glider` contains multiple explicitly superseded fix-loop narratives: fix loops 1–3 item-model theories ("all above superseded" by the root cause), the old "MRL `#`-poisoning" claim ("Do NOT retry form-swapping"), and the old "hidden in ALL contexts incl. GUI" deviation ("GONE").
- `ARCHITECTURE.md` → `### Fan` retains the first render-path description (baked-model + GL-yaw) that was later replaced by the 1.8.X approach ("Render-path REPLACEMENT (fix loop 1…)"), and references deleted files (`FanBlockModel`, `FanRenderState`, `fan.json`/`fan_frame.json`/`fan_blades.json`).
- `ARCHITECTURE.md` → `### Tank` mentions "the old KNOWN DEVIATION v1 is GONE" — an explicitly retired deviation.
- `PORTING_LOG.md` → `## 2026-09-12 — Feature: Tank (Phase B — plan)` lists "KNOWN DEVIATIONS v1" superseded by later fix loops.
- `PORTING_LOG.md` early entries still say "docs/" while later notes state docs moved into the project ("Docs moved into the project 2026-09-12 … older entries above still say `docs/`").
- `openblocks\OpenBlocks-1.12.X\README.md` → `## Compiling` instructs `git submodule init`/`git submodule update` and `git clone https://github.com/OpenMods/OpenBlocks.git`; this conflicts with the port finding that the submodule directory is EMPTY and the lib is taken from the sibling tree (`KNOWN_ISSUES.md` #1; `ARCHITECTURE.md` → `### Hang Glider`). The README's build instructions are not updated for the port's actual workflow.
- `PORT_STATUS.md` "Next exact action" duplicates/stale numbered entries (P6).
- `PORTING_LOG.md` → `## 2026-09-11 — SESSION HANDOFF` and `## 2026-09-12 — SESSION HANDOFF` reference an OPEN glide-distance issue and unread bake logs that are later closed — historical, but stale as status.

---

*End of audit. This file is the only artifact written; all source documents were read-only.*


################ FILE: refined-storage.md ################
## P. Contradictory Statements (both quotes; NOT resolved)

1. **TREE A message/packet count: 17 vs 19.**
   - `refined storage\refined storage 1.8.9\FEATURES.md`, `# FEATURES — parity vs 0.7.19 (COMPLETE, user-verified)`: "| 17 packets + GuiHandler 17 IDs | network/GUI | ported, tested |".
   - `refined storage\refined storage 1.8.9\PORTING_STATUS.md`, `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`: "Port complete: 20 blocks / 10 items / 18 TEs / **19 messages** / 17 GUIs / JEI / Drawers."
   - Also `refined storage\refined storage 1.8.9\ARCHITECTURE.md`: "17 packets"; `PORTING_LOG.md` `## M06`: "6 messages (all 17 now registered)".

2. **TREE A StorageDrawers/MFR integration status.**
   - `refined storage\refined storage 1.8.9\ARCHITECTURE.md`, `# ARCHITECTURE — Refined Storage 0.7.19 (source, preserved)`: "DROPPED per user: StorageDrawers `DrawerStorage`, MFR `DeepStorageUnitStorage`."
   - `refined storage\refined storage 1.8.9\PORTING_STATUS.md`, `# PORTING_STATUS…` / M09 line: "M09 Storage Drawers compat (vendored API, DrawerStorage, restored branches) — build GREEN, deployed, gameplay test pending".

3. **TREE A "Port complete" vs per-milestone "gameplay test pending".**
   - "Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers." (`PORTING_STATUS.md`).
   - `[x] M03 … gameplay test pending`, `M04 … gameplay test pending`, `M06 … gameplay test pending`, `M07 … gameplay test pending`, `M09 … gameplay test pending`, `M10 … gameplay test pending` (same file).

4. **TREE B Slice 5 committed vs uncommitted.**
   - `PORTING_STATUS.md` title: "Slice 5 HANDOFF — **uncommitted tree**, drive disks unverified"; `## In progress`: "TREE IS DIRTY (15 java + 2 json, uncommitted since c8f39a9)".
   - Same file, `## In progress` line 134: "COMMITTED 2026-10-09 as 74194a5 `port(slice-5+energy+jei)…`".

5. **TREE B "Not started: Slice 5" vs Slice 5 in progress/deployed.**
   - `PORTING_STATUS.md` `## Not started`: "Slice 5 (meshes/TESR/tinting), Slice 6 …".
   - `STATE.md` `## Current phase`: "Phase 4, Slice 5 IN PROGRESS (built + deployed mapped…)".

6. **TREE B current deployed jar identity.**
   - `PORTING_STATUS.md` title/`## In progress`: "Deployed SHA256 …91A7EC4E… (1,572,134 bytes)" as the session-handoff build.
   - Same `## In progress` later lines: "Redeployed SHA256 9D8E64E2…", then "79CB3EE2…", "CBAE450A…", "CAE426E2…", "BF8B7E23…", "055D4833…", "CCDBF4FD… (1,583,678 bytes)". Multiple later builds supersede the header's stated current tree.

7. **TREE B JEI status: dropped vs restored.**
   - `STATE.md` `## User decisions (2026-10-05)`: "Integrations (JEI/Tesla/MCMultiPart/OC): DROP all."; `FEATURE_LEDGER.md` `L7.1`: "JEI … drop".
   - `DEPENDENCIES.md`, `# DEPENDENCIES.md (Slice 1)`: "JEI 4.5.0 | … | RESTORED 2026-10-09 as soft-dep"; `PORTING_STATUS.md` `JEI SUPPORT (NEW SCOPE) 2026-10-09`.

8. **TREE B TREE A conceptual conflict (same target, different source).** Both trees target MC 1.8.9 "Refined Storage":
   - TREE A: source "Refined Storage 0.7.19 (1.9.4 → 1.8.9)", pushed to `github.com/Wasad12/RefinedStorage-1.8.9 (master)` (`PORTING_STATUS.md`).
   - TREE B: source "1.4.21 on MC 1.11.2", `branch main tracks github Wasad12/RefinedStorageUnofficial` (`STATE.md` `## Current phase`).
   The docs never reconcile which repository/branch is authoritative.

9. **TREE B capabilities risk closed vs left open.** `STATE.md` `## Top 5 risks` item 1 says capability API "UNVERIFIED", while `API_DELTA.md` `## C1`/`## Gate` asserts "No P0/P1 API unmapped at class level" and "`common.capabilities.*` EXISTS" (`ASSUMPTIONS.md` `## Non-blocking notes`).

10. **TREE B plan approval status.** `PORT_PLAN.md` `# PORT_PLAN.md — v1 (Phase 3; approval pending)` vs `STATE.md` `## Decisions 2026-10-05 (plan gate)`: "Plan v1 APPROVED, Slice 1 started."

11. **TREE B Slice-2/3+4 test status.** `STATE.md` `## Slices 3+4a+4b evidence (2026-10-08, deployed, user test pending)` vs `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)` "USER-VERIFIED in Prism … and COMMITTED."

12. **TREE B energy decision "TBD"/"pending" vs decided.** `PORT_PLAN.md` "energy = mod-local + RF-1.8 bridge (OPTION A, **pending user confirm**)" and `API_DELTA.md` `## Gate` "L7.4 energy decision (user call at plan gate)" vs `STATE.md` `## Decisions 2026-10-05`: "Energy: OPTION A … Plan v1 APPROVED."

---

## Q. Outdated / Deprecated Docs

1. **`refined storage\refined storage 1.8.9\ARCHITECTURE.md`** — stale: still says StorageDrawers/MFR "DROPPED per user" and "17 packets", contradicting the later M07/M09 reversals and the 19-message count in `PORTING_STATUS.md`/`PORTING_LOG.md`.
2. **`refined storage porting project\PORTING\PORTING_STATUS.md` `## Not started`** — stale: lists "Slice 5" as not started while the same file's `## In progress` and the title describe Slice 5 work.
3. **`refined storage porting project\PORTING\STATE.md`** — stamped "Session handoff (2026-10-09 … new session starts here)" but its `## Current phase` (Slice 5 in progress) conflicts with the same file's later evidence sections and with `PORTING_STATUS.md` commit notes.
4. **`refined storage porting project\PORTING\PORT_PLAN.md`** — "approval pending" and "OPTION A, pending user confirm" are superseded by `STATE.md` `## Decisions 2026-10-05` (approved; OPTION A chosen).
5. **`refined storage porting project\PORTING\ASSUMPTIONS.md` `## Open blocking questions for user`** — all 7 questions are answered by later decisions in `STATE.md` `## User decisions (2026-10-05)`; the questions were never struck.
6. **`refined storage porting project\PORTING\FEATURE_LEDGER.md`** — status line "all rows CODE-complete except L6 render (pass-through shells; behavior in Slice 5)" is outdated after Slice-5 work; its `L7.1 JEI drop` and `L7.6 StorageDrawers drop` rows are superseded by the JEI restoration (`DEPENDENCIES.md`).
7. **`refined storage porting project\PORTING\RENDERING.md` `## Current state (Slice 1)`** — describes pass-through shells, superseded by Slice-5 implementation.
8. **`refined storage porting project\PORTING\FEATURES.md` (Slice 1)** — statuses predate slices 3/4a/4b/5.
9. **`refined storage porting project\PORTING\API_DELTA.md` `## Gate`** — unchecked items ("Method-signature verification per slice", "Event-bus confirmation per event (slice 7)", "L7.4 energy decision") are stale w.r.t. later slices/decisions.
10. **`refined storage porting project\refinedstorage-1.8.9\errlist.txt`** — historical compile-error dump; superseded by `evidence\build-proof.log` (BUILD SUCCESSFUL) and status docs.
11. **`refined storage\refined storage 1.8.9\PORTING_LOG.md` first `## M01 — Foundation…` block (lines 8–16) superseded by the second `## M01` block (lines 27–35)** — the file contains two `M01` sections; the earlier one is a scaffold-only record.
12. **Upstream changelogs (`refined storage 1.9.4\CHANGELOG.md`, `refinedstorage 1.11.2\CHANGELOG.md`)** — reference material only, not port docs.


################ FILE: thermal-expansion.md ################
## P. Contradictory Statements (both quotes, not resolved)

1. **Copy A — slice 6 pending vs closed (within `STATE.md`).**
   - `STATE.md` §Next action: "**Slice 6 (Fluids) is awaiting the user's client test.**"
   - `STATE.md` §Gate status: "**Phase 4 slice 6 - client (user) | PASS (user client test 2026-11-30
     … slice 6 CLOSED …)**".
   - Also `STATE.md` header: "Last updated: 2026-11-20" vs the 2026-11-30 closure recorded inside.

2. **Copy A — "baked models cannot blend" (within `RENDERING.md` vs `STATE.md`).**
   - `RENDERING.md` §Energy cell: "Opaque also makes the placed block match the item icon **(baked
     models cannot blend)**."
   - `STATE.md` §Reference notes: "**"baked models cannot blend" is false** (the block layer's alpha
     test is what differs)."

3. **Copy A — machine block rendering (within `PORTING_LOG.md` vs `RENDERING.md`).**
   - `PORTING_LOG.md` `S1-D4`: "the machine block is drawn by a TESR (`RenderMachine`), and the block
     model is `builtin/entity`".
   - `RENDERING.md` §Machine block: "Rendering intent is preserved with the 1.8.9 pipeline … 1.8.9
     implementation (`thermalexpansion.render.MachineModel` …)" (baked model, no TESR). `CF1-3`
     deletes `RenderMachine`.

4. **Copy A — energy API collision (within `PORTING_LOG.md`).**
   - `S1-D1`: local namespace kept "instead of preserving the shaded `buildcraft.api.power` package.
     Reason: … would collide on the classpath".
   - `S2-D7`: "the collision fear was unfounded … The shaded `buildcraft.api.power` types are back."
     (`S1-D1` is struck through but its text remains alongside `S2-D7`.)

5. **Copy A — slice 6 smoke assertion count.**
   - `evidence\slice6_smoke_summary.txt`: "asserts_matched=7 **(expected 6)**".
   - `TEST_MATRIX.md` §Slice 6: "`asserts_matched=7`, 0 exceptions" (reported as PASS with no
     "expected" mention).

6. **Copy A — CoFH Core / framework completion (`FEATURES.md` vs `FEATURE_LEDGER.md`).**
   - `FEATURES.md`: "CoFH Core framework | adapted | **done** (slice 1; grows per slice)";
     "TE base block/tile classes | adapted | **done** (slice 1…)".
   - `FEATURE_LEDGER.md` §CoFH Core foundation: rows C01..C17 mostly "**not-started**"; §Thermal
     Expansion framework rows T01..T10/T14/T16/T17/T19/T20 "**not-started**".

7. **Copy A — deploy target.** `HANDOFF.md` §Where things are / `STATE.md` §Environment /
   `PORT_PLAN.md` §Rules: `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods`; Copy B
   `PORTING_STATUS.md` D13: `PrismLauncher instances\1.8.9\` ("Older doc references to `1.8.9(6)`
   were stale"). (Across copies, different instances.)

8. **Copy B — energy cell synchronisation described two ways.**
   - `ARCHITECTURE.md` §13.3: "GUI sync: vanilla `ICrafting.sendProgressBarUpdate` shorts, 16 indices
     … 3+4=energy lo/hi (**capacity FIRST …**)".
   - `SESSION_HANDOFF.md` §6: "S31 progress bars truncate to short: capacity+energy split across 4
     bars, capacity first; full live map is now **16 bars**" vs `PORTING_STATUS.md` §3/§13: "bars
     **20-25** 16-bit pairing" for the Cells container.

9. **Copy B — Dynamo status.**
   - `FEATURES.md` §Dynamos: "[x] **COMPLETE** (milestone, deployed + built, pending user test loop)".
   - `RENDERING.md` §R2: "**[~] IMPLEMENTED** (built + jar-verified, pending user test loop)".
   - `PORTING_STATUS.md` §1: "Dynamo build SHA256 **pending user verification**".

10. **Copy B — "no feature may begin" (stale rule vs completed work).**
    - `PORTING_STATUS.md` §4: "No other feature may begin until the Pulverizer is implemented, tested,
      visually verified, polished, documented, and committed (user directive)."
    - `PORTING_STATUS.md` §1: thirteen machines + device family + dynamos already committed.

11. **Copy B — deploy instance inside `PORTING_LOG.md` vs `PORTING_STATUS.md`.**
    - `PORTING_LOG.md` §"Session 2": deployed to "`PrismLauncher/instances/1.8.9(6)/minecraft/mods/`".
    - `PORTING_STATUS.md` D13: "Deploy/test instance is PrismLauncher `instances\1.8.9\` … Older doc
      references to `1.8.9(6)` were stale." (later override of an earlier statement).

12. **Cross-copy — mod version / upstream source.**
    - Copy A `ASSUMPTIONS.md`: MOD_ID "v2.4.6.0 + CoFH Core v1.5.2.5"; SOURCE_VERSION "1.5.2".
    - Copy B `ARCHITECTURE.md` §1: "v1.7.10R4.1.5"; `DEPENDENCIES.md`: "TE 4.1.5".

13. **Copy B — `FIX_SUMMARY.md` fix vs `PORTING_STATUS.md`.** `FIX_SUMMARY.md` §Verification states
    "BUILD SUCCESSFUL" and "User confirmed: 'it worked'". `PORTING_STATUS.md` §6 records the same class
    ("ActuallyAdditions RF-API classpath crash (`EnergyStorage.setCapacity` NoSuchMethodError)") as
    resolved via "own `EnergyStorageAdv` subclass", while `FIX_SUMMARY.md` describes reflection
    fallbacks in `TileMachineBase.applyClientEnergy()`. Two different stated fixes for the same
    classpath symptom (not resolved here).

---

## Q. Outdated / Deprecated Docs

### Copy A

- **`STATE.md` "Last updated: 2026-11-20"** — stale vs the 2026-11-30 slice-6 closure recorded in
  `PORTING_STATUS.md`, `HANDOFF.md`, `CLIENT_TEST.md`, `TEST_MATRIX.md`, and within `STATE.md` itself
  (§Gate status). §Next action still says "awaiting the user's client test".
- **`API_DELTA.md` §Open API work** — mixed tense: "Later slices: gates/triggers, transport pipes,
  **tesseract linking (done)**, fluids, **Conduit grids, engines**" although conduits/engines/tesseracts
  are already done (per `PORTING_STATUS.md`).
- **`FEATURE_LEDGER.md`** — many C/T rows still "not-started" and S-rows' prose predates closure
  (e.g. `S2.7` "deferred", `T09` "not-started") while `FEATURES.md`/`PORTING_STATUS.md` mark them done.
- **`PORTING_LOG.md` `S1-D4`** — describes `RenderMachine` TESR + `builtin/entity`, superseded by
  `CF1-2`/`CF1-3` (baked model, TESR deleted) but the row text is not struck through.
- **`PORTING_LOG.md` `S1-D1`/`DEV-04`** — kept as struck-through text after `S2-D7` reverted them.
- **`PORT_PLAN.md` §Phase order item 4** — lists a forward sequence ("devices (energy cell, then
  engines, then lamp, tank)") that partly contradicts actual order (slice 4 = conduit+hammer,
  slice 5 = tesseracts, slice 6 = fluids) — plan vs execution.
- **`TEST_MATRIX.md`** references multiple `evidence\*.ps1`/`.log`/phase files that are absent from
  disk (only `.txt` present).
- **`ASSUMPTIONS.md`** number skipping: assumptions jump "#2 … #4" (no #3) — a numbering defect.

### Copy B

- **`PORTING_STATUS.md` §4 "Not started"**: "No other feature may begin until the Pulverizer is
  implemented…" — obsolete; pulverizer+machines+devices committed.
- **`ARCHITECTURE.md`** header: "§11 plans were decided during implementation; outcomes recorded in
  §13" while §11/§12 remain "PROPOSED, not implemented" text.
- **`FEATURES.md`** header "State as of 2026-10-24" but the status key does not define `[x]` used in
  §Dynamos.
- **`SESSION_HANDOFF.md`** still framed around session 2 ("What we were trying to accomplish (session
  2…)") with later state layered on top; deploy-instance line names `1.8.9` while `PORTING_LOG.md`
  §Session 2 still shows `1.8.9(6)`.
- **`DEPENDENCIES.md` §1.7** — CCL/CCModel "slated for removal" while the port already ships no CCL
  path (per `FEATURES.md`/`PORTING_STATUS.md`).
- **`FIX_SUMMARY.md`** — a single-issue snapshot ("# Fix Summary: Client Energy GUI Sync") that does
  not state the mod version or date; narrow in scope relative to the other status docs.

---

## Notes on scope limits of this audit

- Only prose `.md` and documentation `.txt` files were read in full or sampled; `.java`, `.json`,
  `.png`, `.gradle`, licenses, the Forge changelog, texture placeholders and build outputs were
  excluded as instructed.
- `PORTING_LOG.md` files (105 KB and 157 KB) were read at their first ~130 lines, all headings via
  grep, and the decision/bug/fix sections; not every line was read.
- No claim of completeness is made. Absence of a topic in a doc is recorded as NOT STATED for that
  doc, not as evidence the topic is absent from the code.
