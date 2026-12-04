# 07 — DOCUMENTATION CONFLICT REGISTER
### Universal Minecraft 1.8.9 Mod Porting Framework — Stage (Analysis Only)

- **Audit date:** 2026-12-04
- **Scope:** Documentation-only cross-mod conflict register. **No existing document or source file was read for modification; all are READ-ONLY.** The only file created is this register.
- **Inputs:** `staging/_audit/_HARVEST_crosscut.md` (§P/§Q of every per-mod report), the per-mod reports `staging/_audit/*.md` (§P/§Q), `staging/00_DOCUMENTATION_INVENTORY.md` §7, and the 12 extraction files `staging/extractions/*.md` (`## Open Questions`; `## Limitations` notes).
- **Rule:** Every conflict below is **reported, not resolved**. No winner is chosen. Where a doc self-labels "SUPERSEDED"/"REVOKED", both statements are still recorded. Quotes preserve original wording; paths + headings are cited.
- **Verification note:** No build, run, client or server test was performed for this register. All "verification" language describes what the documents assert.

### Legend — Severity / impact
`BLOCK-CORRECTNESS` (affects whether the port actually works) · `BLOCK-VERIFICATION` (affects whether a claim can be trusted / signed off) · `BLOCK-DISTRIBUTION` (license/provenance before shipping) · `PROVENANCE` (which source/jar/repo is authoritative) · `DOC-QUALITY` (stale heading/label only).

---
---

# PART 1 — PER-MOD / PER-PROJECT CONFLICTS

## 1.1 Actually Additions
*ActuallyAdditions 1.11.2 r110 (fork base r26) → MC 1.8.9. Files under `actually additions\PORTING\`.*

#### CONFLICT-001 — M1 status: "not started" vs an in-progress M1 slice
- **Statement A:** "| M1 Registry + assets modernization | not started | plan agreed in `PORT_PLAN.md` |" — `actually additions\PORTING\PORTING_STATUS.md`, line 6.
- **Statement B:** "M1-slice-1 (auto-split button, r28): implemented, built, deployed — awaiting client test." — `actually additions\PORTING\SLICE.md`, line 2; `STATE.md` §Current position: "Current milestone | M1 slice 1 — auto-split button … version `1.8.9-r28`"; `PORTING_LOG.md` has §SLICE 1/1b/2/2b.
- **Why conflict:** The milestone cannot be both un-started and actively sliced.
- **Investigation:** Open `PORTING_STATUS.md` §Status vs `STATE.md` §Current position and `SLICE.md`; determine whether `PORTING_STATUS.md` is a stale M0-era snapshot (it is so labelled in §Q).
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-002 — Phase progress wording
- **Statement A:** "Status: **in progress** — Phase 0 complete, milestones M1–M9 pending." — `actually additions\PORTING\FINAL_REPORT.md`, line 3.
- **Statement B:** "Phase | 0 **passed** · 1 **passed** · 2 **passed** · 3 **passed** · 4 (implementation) not started" — `actually additions\PORTING\STATE.md`, line 9.
- **Why conflict:** "Phase 0 complete" vs phases 0–3 passed.
- **Investigation:** Reconcile `FINAL_REPORT.md` header against `STATE.md` §Current position gate table.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-003 — M0 completion wording ("done" and "awaiting test" in one row)
- **Statement A:** "**DONE — awaiting user client test**" — `actually additions\PORTING\PORTING_STATUS.md`, line 5.
- **Statement B:** `FINAL_REPORT.md` §Known issues and `STATE.md` → gate 0c treat M0 client rows as unverified.
- **Why conflict:** One statement asserts completion; the other asserts the same rows are not yet verified.
- **Investigation:** Open `STATE.md` gate 0c; confirm whether M0 client rows were ever user-tested.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-004 — Evidence file referenced but absent
- **Statement A:** `FINAL_REPORT.md` §Evidence index row "server boot": "`evidence/smoke-server-last.log`, `evidence/smoke-server-result.txt`".
- **Statement B:** The evidence directory contains `smoke-server-result.txt` but **no** `smoke-server-last.log`.
- **Why conflict:** A cited evidence artifact does not exist; the doc cites an absent file.
- **Investigation:** Regenerate/confirm `evidence/smoke-server-last.log` or amend the index; verify the boot claim from `smoke-server-result.txt`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-005 — Naming strategy: snake_case rename vs revoked/no rename
- **Statement A:** `FEATURE_LEDGER.md` row B1: "Registry/asset/lang renaming to snake_case (`block_coal_generator`) … replaces r26 camelCase; `FMLMissingMappings` remap keeps r26 worlds" (status todo); rows F2/G2 same; `API_DELTA.md` §8 "(to be extended for the camelCase→snake_case remap)".
- **Statement B:** `ASSUMPTIONS.md` §"Naming decision (REVOKED — user curates)": "**Existing r26 content keeps its current names** … No mass rename, no save-format change, no `FMLMissingMappings` table needed."; `PORT_PLAN.md` §M1 step 4: "implement with the **r26 naming convention** (camelCase)".
- **Why conflict:** One set mandates a mass rename + remap table; the other cancels the rename and the table.
- **Investigation:** Determine which decision is current; the REVOKED banner is self-marked in `ASSUMPTIONS.md` only.
- **Severity:** BLOCK-CORRECTNESS (save format) / PROVENANCE.

#### CONFLICT-006 — Number of pending product decisions
- **Statement A:** "Nothing hard. Three product decisions are pending (see `STATE.md`)." — `PORTING_STATUS.md` §Blocked.
- **Statement B:** `STATE.md` §Pending user decisions lists two items (curation list; r26 save compat "now a non-issue").
- **Why conflict:** "Three" vs two.
- **Investigation:** Enumerate current pending decisions in `STATE.md`.
- **Severity:** DOC-QUALITY.

#### CONFLICT-007 — Save-compat / r26 worlds
- **Statement A:** `ASSUMPTIONS.md` §Mission parameters "SAVE COMPAT": "**r26 1.8.9 worlds: yes**, via `FMLMissingMappingsEvent` remaps".
- **Statement B:** `ASSUMPTIONS.md` §"Naming decision (REVOKED…)" "No mass rename … no `FMLMissingMappings` table needed"; `FEATURE_LEDGER.md` row B1 still requires the remap.
- **Why conflict:** Save-compat is asserted via a remap table whose necessity is cancelled elsewhere.
- **Investigation:** Confirm post-decision mission parameters; extract echoes this as extraction `07_tileentity_worlddata.md` TE-014.
- **Severity:** BLOCK-CORRECTNESS (world load).

#### CONFLICT-008 — Current version
- **Statement A:** `STATE.md` / `SLICE.md`: current `1.8.9-r28`.
- **Statement B:** `PORTING_LOG.md` §SLICE 2b (r31) and `evidence/artifact-last.txt`: r31.
- **Why conflict:** Two different current versions.
- **Investigation:** Confirm deployed jar/hash on disk; open `evidence/artifact-last.txt`.
- **Severity:** PROVENANCE (deployed artifact identity).

#### CONFLICT-009 — `(BLOCKING)` flag promise vs content
- **Statement A:** `ASSUMPTIONS.md` line 4: "Anything here that changes architecture is flagged **(BLOCKING)** and is also listed in `STATE.md`."
- **Statement B:** No `(BLOCKING)` marker is present in `ASSUMPTIONS.md`; `STATE.md` has no "(BLOCKING)" list and says "Blockers | none hard".
- **Why conflict:** The declared flagging convention is not followed.
- **Investigation:** Search both files for `(BLOCKING)`; add the missing list or remove the promise (no edit here).
- **Severity:** DOC-QUALITY.

---

## 1.2 Baubles
*Baubles 1.5.2 (as shipped in `Baubles 1.12.2\`) → MC 1.8.9. Files under `baubles\Baubles 1.8.9\`.*

#### CONFLICT-010 — Overall status: PORT DONE vs AWAITING USER TEST
- **Statement A:** "Committed as M3b batch — **PORT DONE**." — `baubles\Baubles 1.8.9\PORTING_STATUS.md` (docs checklist).
- **Statement B:** `PORTING_LOG.md` headings: "M3a - Item visuals ... - **AWAITING USER TEST**" and "M3b - Client ... - **AWAITING USER TEST**"; M2 heading "awaiting user test + approval".
- **Why conflict:** "PORT DONE" and "AWAITING USER TEST" cannot both be the current status.
- **Investigation:** Open `PORTING_STATUS.md` vs `PORTING_LOG.md` headings; reconciliation recommended (audit §Q calls the headings stale).
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-011 — Item-attach mechanism certainty
- **Statement A:** `ARCHITECTURE.md` §"1.8.9 adaptations" item 3: nested-Item subscription "provably never fires on 1.8.9".
- **Statement B:** `PORTING_LOG.md` §"M2 fix 2": "the exact Item-vs-Entity asymmetry is unresolved".
- **Why conflict:** A mechanism cannot be both "provably" settled and "unresolved".
- **Investigation:** Open extraction `04_registration_lifecycle_events.md` REG-012 and `09_items_inventory_equipment.md` ITEM-009; reproduce a probe to settle the asymmetry. (Audit: no proof artifact.)
- **Severity:** BLOCK-CORRECTNESS (capability attach).

#### CONFLICT-012 — Feature verification level
- **Statement A:** `FEATURES.md` §intro: "All user-verified in Prism 1.8.9(9)... unless noted."
- **Statement B:** `FEATURES.md` rows: three features explicitly only "code-verified".
- **Why conflict:** "All user-verified … unless noted" is undercut by rows that are only code-verified.
- **Investigation:** Reconcile the §intro blanket claim with the row-level tags.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-013 — Slot count vs upstream description
- **Statement A:** "A mod api that adds 7 bauble slots to the players inventory." — `baubles\Baubles 1.12.2\README.md`.
- **Statement B:** `Baubles 1.8.9\FEATURES.md`/`ARCHITECTURE.md`: port ships 8 slots ("8 bauble slots instead of 7").
- **Why conflict:** 7 vs 8; the port deliberately differs from upstream.
- **Investigation:** Confirm `BAUBLE_SLOTS=8` in source (extraction `09_items_inventory_equipment.md` ITEM-008); confirm user-directed deviation is documented.
- **Severity:** DOC-QUALITY (deliberate deviation) — but affects feature parity claims.

#### CONFLICT-014 — Source API "unchanged" vs additive
- **Statement A:** `DEPENDENCIES.md` §"Not required": "No Baubles addon API changes: `BaubleType`/`IBauble`/`BaublesApi` signatures preserved".
- **Statement B:** Same sentence: "(only additive slot 7 on RING/TRINKET, user-directed)."
- **Why conflict:** "unchanged" vs "additive" in one sentence — a compatibility boundary stated inconsistently.
- **Investigation:** Confirm the additive slot enum addition against `BaubleType` source.
- **Severity:** DOC-QUALITY.

#### CONFLICT-015 — Remaining-milestone list vs completed work
- **Statement A:** `PORTING_LOG.md` §"Remaining" lists "M4: ItemRing model + textures + lang assets" as future.
- **Statement B:** `PORTING_LOG.md` §M3a: "Pulled ahead of M3b ... All 23 source .lang files copied" and model/textures done.
- **Why conflict:** M4 is listed future though its content is described as already done under M3a.
- **Investigation:** Reconcile the milestone remainder list with M3a/M3b sections.
- **Severity:** DOC-QUALITY.

---

## 1.3 Friendly Chests
*Friendly Chests, upstream MC 1.12.2 (upstream version NOT STATED) → 1.8.9. Files under `Friendly-Chests-1.8.9\docs\`.*

#### CONFLICT-016 — Status within the same file
- **Statement A:** `docs\PORT_STATUS.md` §"Current feature": "Status: **implemented, built, deployed — awaiting user runtime test**."
- **Statement B:** `docs\PORT_STATUS.md` §"Latest test result": "User-verified 2026-09-13 ... ALL CHECKS PASSED."
- **Why conflict:** "awaiting user runtime test" vs "User-verified … ALL CHECKS PASSED" in one file.
- **Investigation:** Open `PORT_STATUS.md` both headings; confirm whether the §Latest test result predates or postdates the §Current feature.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-017 — Test instance within the same file
- **Statement A:** `docs\PORT_STATUS.md` §"Build status": "(Earlier build was deployed to `1.8.9(6)`; `1.8.9(9)` is the test instance from now on.)"
- **Statement B:** `docs\PORT_STATUS.md` §"Next action": "USER: launch 1.8.9(6) instance, test per checklist above, report results."
- **Why conflict:** Test instance is `1.8.9(9)` vs the next action naming `1.8.9(6)`.
- **Investigation:** Determine the true current test instance; confirm which jar was deployed where.
- **Severity:** PROVENANCE / BLOCK-VERIFICATION.

#### CONFLICT-018 — Architecture completion
- **Statement A:** `Friendly-Chests-1.8.9\docs\ARCHITECTURE.md` §5: "## 5. Planned 1.8.9 hook set (NOT yet implemented)".
- **Statement B:** `docs\PORT_STATUS.md` §"Implementation status": "Port implemented: ... coremod (`ASMHandler` + `IASMClassTransformer` + 3 vanilla transformers) ...".
- **Why conflict:** Hook set marked "NOT yet implemented" while status says implemented.
- **Investigation:** Open `ARCHITECTURE.md` §5 vs `PORT_STATUS.md` §Implementation status; audit §Q calls §5 stale.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-019 — Migration status over time (in-file supersession)
- **Statement A:** `docs\PORTING_LOG.md` §"Session 8": fix described as complete ("Rebuilt, redeployed").
- **Statement B:** Same section: "(Superseded by session 9: the fixer had in fact never executed at all due to the registration bug...)".
- **Why conflict:** The same record calls the fix complete then says it never ran.
- **Investigation:** Read Session 8/9; confirm `register(Class)` registers nothing on 1.8.9.
- **Severity:** BLOCK-CORRECTNESS (migration never executed).

#### CONFLICT-020 — Verification method vs confidence
- **Statement A:** `docs\KNOWN_ISSUES.md` §"Uncertain behavior (to resolve during implementation)" lists `correctFacing`, `shouldRefresh`, and client state-mapper as unresolved.
- **Statement B:** `docs\PORT_STATUS.md` §"Known problems": "None confirmed."
- **Why conflict:** Open uncertain behaviors vs "None confirmed".
- **Investigation:** Open `KNOWN_ISSUES.md`; test `correctFacing`/`shouldRefresh`/client `StateMap`.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-021 — Scope claim vs original
- **Statement A:** `docs\ARCHITECTURE.md` §1: "Compat: per-mod ASM (Atum/Quark/Lootr/CarryOn)".
- **Statement B:** `docs\KNOWN_ISSUES.md` item 3: "Quark / Lootr / CarryOn transformers from 1.12.2 have no 1.8.9 targets".
- **Why conflict:** Compatibility is claimed for per-mod ASM transformers that have no 1.8.9 targets.
- **Investigation:** Enumerate which 1.12.2 transformer targets exist on 1.8.9.
- **Severity:** BLOCK-CORRECTNESS / scope.

---

## 1.4 DartCraft
*DartCraft Beta 0.1.20 on MC 1.5.2 → 1.8.9. Files under `DartCraft-1.8.9\docs\`.*

#### CONFLICT-022 — M01 feasibility document exists vs "M01 has none"
- **Statement A:** `HANDOFF.md` §"§ 2. Repository layout & toolchain": "`MILESTONES.md` (12), `M02–M12_FEASIBILITY.md` (M01 has none — predates the pattern)".
- **Statement B:** `PORTING_LOG.md` §"2026-09-20 — M01 Phase A (commit `fc1747a`, no code)": "`docs/M01_FEASIBILITY.md`: wrench-slice inventory ..."; file exists at `DartCraft-1.8.9\docs\M01_FEASIBILITY.md`.
- **Why conflict:** The doc is asserted absent and present.
- **Investigation:** List `docs/` to confirm `M01_FEASIBILITY.md` exists.
- **Severity:** DOC-QUALITY.

#### CONFLICT-023 — M01 commit status
- **Statement A:** `SOURCE_MAP.md` §"M01 — bootstrap & wrench (DONE code, test PASS, commit pending)".
- **Statement B:** `MILESTONES.md` §"M01 — Bootstrap & wrench slice [DONE, `milestone 01` committed]".
- **Why conflict:** "commit pending" vs "committed".
- **Investigation:** Confirm `milestone 01` commit in git or log.
- **Severity:** PROVENANCE.

#### CONFLICT-024 — M02 commit status
- **Statement A:** `SOURCE_MAP.md` §"M02 — models, TileBox render, sounds (DONE code, tests PASS, commit pending)".
- **Statement B:** `MILESTONES.md` §"M02 — Item models, TileBox renderer, sounds baseline [DONE, `milestone 02` committed]".
- **Why conflict:** "commit pending" vs "committed".
- **Investigation:** Confirm `milestone 02`.
- **Severity:** PROVENANCE.

#### CONFLICT-025 — M03 status
- **Statement A:** `SOURCE_MAP.md` §"M03 — Networking (IN PROGRESS, user retest pending)".
- **Statement B:** `MILESTONES.md` §"M03 — Networking [DONE, `milestone 03` committed]".
- **Why conflict:** "IN PROGRESS" vs "DONE".
- **Investigation:** Confirm `milestone 03`.
- **Severity:** PROVENANCE / BLOCK-VERIFICATION.

#### CONFLICT-026 — "M01–M07 DONE" vs pending tests
- **Statement A:** `PORTING_STATUS.md` §"Where we are": "M01–M07: DONE".
- **Statement B:** `TESTING.md` §"M03 ... — AWAITING user retest"; §"M05 ... — AWAITING retest"; §"M06 ... — AWAITING user test"; §"M07 ... — AWAITING user test".
- **Why conflict:** "DONE" vs four milestones still awaiting user tests.
- **Investigation:** Reconcile `PORTING_STATUS.md` with `TESTING.md`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-027 — Infuser "push": no bug found vs reopened and fixed
- **Statement A:** `PORTING_LOG.md` §"2026-10-04 - M08 infuser leg/z-fight fix": "Push report (no bug found, all parity-verified) ... no pusher exists anywhere in the port."
- **Statement B:** `KNOWN_ISSUES.md` §"## Open" #9: "re-opened 2026-11-30, QoL deviation applied ... FIX: full-cell footprint `0,0,0 → 1,0.7,1`".
- **Why conflict:** "no bug found" vs a re-opened bug with a fix.
- **Investigation:** Open `KNOWN_ISSUES.md` #9 history.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-028 — BuildCraft availability: absent vs present
- **Statement A:** `M11_FEASIBILITY.md` §"2. Environment evidence (no guessing)": "search of ... ZERO hits. No BC API to compile against".
- **Statement B:** `M12_FEASIBILITY.md` §"1" UPDATE: "The user ported **BuildCraft 3.7.4 → 1.8.9** ... DartCraft now compiles against it (`provided` dep)".
- **Why conflict:** BC absent vs present; the M11 doc carries its own "verdict SUPERSEDED" note but both remain.
- **Investigation:** Confirm the BC 3.7.4 1.8.9 API jar is actually available and referenced.
- **Severity:** PROVENANCE / BLOCK-CORRECTNESS.

#### CONFLICT-029 — M12 environment table BC cell: no vs superseded
- **Statement A:** `M12_FEASIBILITY.md` §"1" table: "| **BuildCraft** | no (M11 already cache-searched: zero) | no | pipes stay deferred (M11 verdict) |".
- **Statement B:** `M12_FEASIBILITY.md` §"1" UPDATE: "This supersedes the "BC absent" rows in §1 for BuildCraft".
- **Why conflict:** The same file says BC absent and that the absent-row is superseded.
- **Investigation:** Read the UPDATE block in full.
- **Severity:** PROVENANCE.

#### CONFLICT-030 — M05 marker: none vs committed
- **Statement A:** `PORTING_LOG.md` §"2026-09-28 — M05 close-out (session wrap, NO `milestone 05` marker)": "Next session: those two verdicts → `milestone 05` (needs explicit user approval like before)".
- **Statement B:** `PORTING_STATUS.md` §"Where we are": "M01–M07: DONE, `milestone 05` (`2c0c3af`), `milestone 06` (`dec5d7d`, provisional ...) committed."
- **Why conflict:** No marker vs a committed `milestone 05`.
- **Investigation:** Confirm commit `2c0c3af`.
- **Severity:** PROVENANCE.

#### CONFLICT-031 — Machine animation: static vs TESR done
- **Statement A:** `M08_FEASIBILITY.md` §"2" (original): "Machine renders: baked static models first ... piston/lid animation via TESR is a U (recommendation: static now …)".
- **Statement B:** `DEVIATIONS.md` #18: "Machine renders: **engine = TESR** ... the piston/trunk animation ... work." (M08 carries an UPDATE note.)
- **Why conflict:** Static-first recommendation vs implemented TESR animation.
- **Investigation:** Open M08 UPDATE and `DEVIATIONS.md` #18.
- **Severity:** DOC-QUALITY (superseded) / BLOCK-VERIFICATION.

#### CONFLICT-032 — KNOWN_ISSUES section vs status label
- **Statement A:** `KNOWN_ISSUES.md` §"## Open" lists item "3. (VERIFIED) Chest-box render chain" and item "9. (VERIFIED, not a 1.5.2 bug — re-opened 2026-11-30 …)".
- **Statement B:** `PORTING_STATUS.md` §"Known problems / blockers": "KNOWN_ISSUES C1–C10 closed; #3 VERIFIED (chest chain); #5 DECIDED".
- **Why conflict:** Verified items remain listed under "## Open"; #9 VERIFIED but re-opened.
- **Investigation:** Reconcile the "## Open" section with item labels.
- **Severity:** DOC-QUALITY.

#### CONFLICT-033 — Status-header date vs content
- **Statement A:** `PORTING_STATUS.md` §"## Where we are (2026-10-04, ...)".
- **Statement B:** Same section and later sections describe 2026-11-30 and 2026-12-03 events ("2026-12-03: the GUI side-tabs were rewritten ..."; "M12 Phase B started 2026-12-03").
- **Why conflict:** The header date is two months behind its own content.
- **Investigation:** Re-stamp or banner the header (no edit here).
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-034 — M08–M10: committed vs no markers
- **Statement A:** `MILESTONES.md` §"M08"/"M09"/"M10" carry no "[DONE ... committed]" status.
- **Statement B:** `PORTING_STATUS.md` §"Where we are": "M08+M09+M10: `port:` (`a5c51a3` ...) + `docs:` (`d70a844`) committed. NO `milestone` markers".
- **Why conflict:** MILESTONES shows no commit status; status doc says committed (without markers).
- **Investigation:** Confirm commits `a5c51a3` / `d70a844`.
- **Severity:** PROVENANCE.

---

## 1.5 IC2 Classic — 1.7.10 line
*IC2 Classic 1.7.10 (JAR 1.2.6) → 1.8.9. Files under `ic2 classic\`.*

#### CONFLICT-035 — M12 phase state
- **Statement A:** `ic2 classic\PORTING_STATUS.md` heading: "## Where we are (2026-09-17, M11 user-tested/ACCEPTED, M12 Phase A starting)" and line 112 "Current milestone: M12 ... **Phase A investigation starting; no code, no smoke**".
- **Statement B:** `ic2 classic\KNOWN_ISSUES.md` heading: "## M12 (**Phase B code-complete** 2026-09-17, deployed `3D159342…` — USER TEST PENDING)".
- **Why conflict:** Phase A "no code" vs Phase B code-complete, same date.
- **Investigation:** Open `KNOWN_ISSUES.md` §M12 vs `PORTING_STATUS.md` line 112.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-036 — M10 status
- **Statement A:** `ic2 classic\KNOWN_ISSUES.md` §M10 heading: "## M10 (**user-tested 2026-09-17** on `B6D5849F…` — ACCEPTED ...)".
- **Statement B:** `ic2 classic\TESTING.md` §M10 heading: "## M10 user test (polish 2b deployed 2026-09-17, `B3850939…` — **USER RETEST PENDING**)"; `PORTING_STATUS.md` line 408 "Awaiting user retest (crossed plants + bake log lines)."
- **Why conflict:** ACCEPTED vs USER RETEST PENDING; also differing jar hashes `B6D5849F` vs `B3850939`.
- **Investigation:** Determine which polish build the user accepted.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-037 — Last deployed jar
- **Statement A:** `ic2 classic\PORTING_STATUS.md` lines 185–189: "Last deployed JAR: ... (3,846,403 bytes, hash `B3850939` ...) copied to ... (2026-09-17...)".
- **Statement B:** `ic2 classic\HANDOFF.md` line 5: "Deployed jar `12190A73…` in Prism `1.8.9(9)/mods` (clean build GREEN...)". (Both dated 2026-09-17.)
- **Why conflict:** Two different deployed-jar hashes for the same date.
- **Investigation:** Confirm the deployed jar/hash on disk.
- **Severity:** PROVENANCE.

#### CONFLICT-038 — Current milestone / reading order
- **Statement A:** `ic2 classic\PORTING_STATUS.md` line 112: "Current milestone: **M12**".
- **Statement B:** `PORTING_STATUS.md` lines 173–177: "FRESH AGENTS: read THIS file first, then `PORTING_LOG.md` tail ("**M10 Phase A**" - current state) ... `M10_FEASIBILITY.md`".
- **Why conflict:** Current milestone M12 vs read-first guidance pointing at M10.
- **Investigation:** Refresh the reading-order pointer.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-039 — HANDOFF top-block self-contradiction
- **Statement A:** `ic2 classic\HANDOFF.md` line 9: "Next: M12 Phase A ... DO NOT begin Phase B without explicit user approval."
- **Statement B:** Line 12: "Next: M10 user retest (...); on approval: `milestone 10` commit. DO NOT begin M11."; line 14: "Next: M09 user test ... DO NOT begin M10."
- **Why conflict:** Three mutually incompatible "Next" instructions in one top block.
- **Investigation:** Establish which block is CURRENT (the doc mixes CURRENT/HISTORICAL banners).
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-040 — Within-doc PORTING_STATUS M12 vs KNOWN_ISSUES M12 smoke
- **Statement A:** `PORTING_STATUS.md` line 113: "Current milestone: M12 ... (Phase A investigation starting; **no code, no smoke** — 0 of 2 runs spent)".
- **Statement B:** `KNOWN_ISSUES.md` §M12: "smoke Done (2.364s) AFTER deploy (M12 run 1 of 2...)".
- **Why conflict:** "no smoke / 0 of 2 runs" vs a completed smoke run.
- **Investigation:** Inspect the M12 run log.
- **Severity:** BLOCK-VERIFICATION / count.

---

## 1.6 IC2 Classic — 1.10.2 line
*IC2 Classic 1.10.2 (v2.6.800) → 1.8.9. Files under `porting ic2c to 1.8.9 project\PORTING\`.*

#### CONFLICT-041 — Rendering-core status
- **Statement A:** `...\PORTING\FEATURES.md`: "Rendering core (sprite sheets + custom models) | full | **done** (Slice 1a, client-verified...)".
- **Statement B:** `...\PORTING\TEST_MATRIX.md`: "L-010 sprite/SubIcon ... | todo" and "L-011 block renderers ... | todo".
- **Why conflict:** "done (client-verified)" vs both rows `todo`.
- **Investigation:** Open `FEATURES.md` vs `TEST_MATRIX.md` L-010/L-011.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-042 — L-000 scaffold status
- **Statement A:** `...\PORTING\FEATURE_LEDGER.md`: "L-000 | Mod entry, lifecycle... | **todo** | Scaffold exists; full port in Slice 1".
- **Statement B:** `...\PORTING\PORTING_STATUS.md`: "Phase 0–3 complete. Phase 4 — **Slice 1 DONE**"; `STATE.md` §Gate status "Slice 1a gate ✅".
- **Why conflict:** Ledger `todo` vs status/slice gate done.
- **Investigation:** Reconcile ledger L-000 with the slice gate.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-043 — "Known bugs: none open" vs pending-client hotfixes
- **Statement A:** `...\PORTING\PORTING_STATUS.md` §Known bugs: "none open."
- **Statement B:** `...\scripts\MANUAL_CLIENT_TEST.md` headings: "Hotfix - crop black-patch rendering (L-024a) - SERVER-VERIFIED, **awaiting client re-test**" / "Hotfix - crop right-click NPE (L-024a) - SERVER-VERIFIED, **awaiting client re-test**".
- **Why conflict:** "none open" vs two hotfixes awaiting client re-test.
- **Investigation:** Reconcile the bug register with the hotfix table.
- **Severity:** BLOCK-VERIFICATION.

---

## 1.7 BuildCraft
*BuildCraft 3.7.4, MC 1.5.2 / Forge 7.8.1.738 → MC 1.8.9 / Forge 11.15.1.2318. Files under `BuildCraft porting\BuildCraft-1.8.9\PORTING\` + `BuildCraft-1.5.2\README.md`.*

#### CONFLICT-044 — "Port complete" vs "slice 13 open"
- **Statement A:** `STATE.md` "Next Move": "**None - the port is complete and RELEASED.** ... every slice (1-12) is CLOSED / CLIENT-VERIFIED."
- **Statement B:** `STATE.md` "Handoff Snapshot (2026-11-13)": "**Open (in progress):** slice 13, the LogisticsPipes integration hook."
- **Why conflict:** "complete" and "slice 13 open" in one file.
- **Investigation:** Determine whether slice 13/14 superseded the release.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-045 — Release signed off vs reopened release
- **Statement A:** `FINAL_REPORT.md` top matter: "Status: RELEASED ... and the release is signed off."
- **Statement B:** `PORT_PLAN.md` "Post-release - LogisticsPipes integration hook (OPEN)": "the Phase 8 artifact is superseded and must be re-verified and redeployed"; `SLICE13...`: "reopens the closed release"; `STATE.md` (2026-11-15): slice 13 "superseding the Phase 8 jar", slice 14 "superseding the slice-13 jar."
- **Why conflict:** A signed-off release cannot also be reopened/superseded.
- **Investigation:** Open `FINAL_REPORT.md` vs `STATE.md` 2026-11-15 entries.
- **Severity:** BLOCK-VERIFICATION / PROVENANCE.

#### CONFLICT-046 — Slice 13 status
- **Statement A:** `TEST_MATRIX.md` "## Slice 13 - LogisticsPipes integration hook (OPEN)": `S13-D1` Deployment = "DEFERRED", `S13-C1` Client test = "DEFERRED".
- **Statement B:** `SLICE13_LP_HOOK_INVESTIGATION.md` top: "Status: **DEPLOYED** (2026-11-15)."; `STATE.md` "Slice 13 deployed with LogisticsPipes (2026-11-15)"; `FEATURE_LEDGER.md` "Slice 13 ... (OPEN, 2026-11-13)".
- **Why conflict:** DEFERRED vs DEPLOYED vs OPEN.
- **Investigation:** Reconcile the three docs; check for a deployment receipt.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-047 — Transport 9g/9h status
- **Statement A:** `FEATURE_LEDGER.md` "Module Backlog" (Transport): "9g/9h are BLOCKED on Silicon/Builders."; `SLICE9_TRANSPORT_INVESTIGATION.md` "Sub-slice plan": 9h "(**BLOCKED** on the Builders blueprint framework)".
- **Statement B:** `STATE.md` "Gate Status": "Slices 9g/9h ... COMPLETE at the faithful-port scope"; `evidence/slice9gh_closure.txt`.
- **Why conflict:** BLOCKED vs COMPLETE.
- **Investigation:** Open `evidence/slice9gh_closure.txt`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-048 — Factory recipes / Energy / Factory status
- **Statement A:** `FEATURE_LEDGER.md` "Module Backlog": Energy "IN PROGRESS"; Factory "IN PROGRESS ... factory crafting recipes still deferred ..."; Transport "IN PROGRESS".
- **Statement B:** `PORT_PLAN.md` Phase 3: "Factory crafting recipes ... **PORTED** in slice 12"; Phase 8: "every slice ... CLOSED / CLIENT-VERIFIED".
- **Why conflict:** "deferred/IN PROGRESS" vs "PORTED/CLOSED".
- **Investigation:** Reconcile `FEATURE_LEDGER.md` with `PORT_PLAN.md` Phase 3/8.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-049 — Blueprint providers / engine triggers
- **Statement A:** `STATE.md` (historical "Next Move" item 6): "`BptBlockEngine`, `BptBlockTank`, `BptBlockRefinery`, and `TriggerEngineHeat` remain deferred ... The tank and refinery crafting recipes are not registered yet; the pump recipe is dependency-blocked."
- **Statement B:** `PORT_PLAN.md` Phase 3: "**PORTED** in slice 12 ... `TriggerEngineHeat` were already ported in slices 9e/9g-9h."
- **Why conflict:** "remain deferred" vs "already ported".
- **Investigation:** Open Phase 3 vs the historical Next Move block.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-050 — API delta completeness
- **Statement A:** `STATE.md` "Gate Status": "Full 464-class API delta | NOT STARTED - slice 1 through slice 8a APIs are verified as they are ported."
- **Statement B:** `API_DELTA.md` "Open API Work - closed in Phase 8": "Every item is now ported, smoke-verified and client-verified."; `STATE.md` "Known Constraints": "The API delta is complete for every module".
- **Why conflict:** "NOT STARTED" vs "complete" (and the 464-class count is a count conflict too).
- **Investigation:** Reconcile `STATE.md` Gate Status with `API_DELTA.md`.
- **Severity:** BLOCK-VERIFICATION / count.

#### CONFLICT-051 — Toolchain Java version
- **Statement A:** `BuildCraft-1.5.2\README.md`: "**Ensure you're using Java version 11!** Java 17 doesn't support building for Java 6."
- **Statement B:** `STATE.md` "Environment": "JDK | Temurin 1.8.0_492".
- **Why conflict:** Two incompatible toolchains stated (different build contexts — source vs port — but unreconciled).
- **Investigation:** Confirm which README is authoritative for the 1.8.9 fork.
- **Severity:** DOC-QUALITY / PROVENANCE.

#### CONFLICT-052 — Slice 7 stated readiness
- **Statement A:** `SLICE7_ENGINE_INVESTIGATION.md` top: "the slice is implemented, server-verified, and deployed ... with the user re-test pending."
- **Statement B:** `PORT_PLAN.md` Phase 3 / `STATE.md`: slice 7 is "client-verified after fixes 1-4" / CLOSED.
- **Why conflict:** "user re-test pending" vs "client-verified".
- **Investigation:** Confirm whether the user retest occurred.
- **Severity:** BLOCK-VERIFICATION.

---

## 1.8 JEI
*JEI 3.14.8 on MC 1.10.2 / Forge 12.18.3.2254 → 1.8.9. Files under `JEI\PORTING\` + `JEI\JEI-1.8.9\`.*

#### CONFLICT-053 — Brewing `getRecipes()` existence in 1.8.9
- **Statement A:** "`PotionType/PotionUtils/PotionTypes` are 1.9+ → ... `BrewingRecipeRegistry` verify in 2318. Phase 2: **NO `getRecipes()`**/`doReaction`/`isReagent` in 1.8.9 → vanilla-only brewing tab ..." — `JEI\PORTING\FEATURE_LEDGER.md`, row F15 notes; `STATE.md` §Gates passed Phase 2 concurs.
- **Statement B:** "brewing reimplemented on metadata potions (getOutput BFS + **getRecipes() modded triples — 1.8.9 registry HAS getRecipes, contrary to Phase 2 grep**)." — `JEI\PORTING\PORTING_LOG.md`, §"What was done (per slice)", S5.
- **Why conflict:** `getRecipes()` absent vs present.
- **Investigation:** Confirm against the 1.8.9 `BrewingRecipeRegistry` class. Extraction `08_mixins_asm_at.md` notes it unresolved.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-054 — Javac warnings
- **Statement A:** "reobf `jei_1.8.9-3.14.8.jar`, 467 KB, **zero javac warnings**" — `JEI\PORTING\STATE.md` §Current phase.
- **Statement B:** "Warnings: **only standard FG banner + deprecation/unchecked notes** ..." — `JEI\PORTING\PORTING_LOG.md` §Tests; compile logs show `Note: Some input files use or override a deprecated API.` — `compile5.log`, `runClient1.log`.
- **Why conflict:** "zero javac warnings" vs deprecation/unchecked notes.
- **Investigation:** Re-read the compile logs; define whether "Note:" lines count as warnings.
- **Severity:** DOC-QUALITY / BLOCK-VERIFICATION.

#### CONFLICT-055 — Test status of implemented features
- **Statement A:** Every `TEST_MATRIX.md` row: "| F02 startup wiring/restart | S3 | client | … | **untested** |" (and all other rows).
- **Statement B:** "client user-tested OK. Ledger rows flipped to implemented." — `STATE.md` §Current phase; every ledger status "implemented (batch S1-S6 2026-10-09, uncommitted, **client-verified by user**)" — `FEATURE_LEDGER.md` §Rows.
- **Why conflict:** "untested" matrix vs "client-verified" ledger.
- **Investigation:** Determine whether `TEST_MATRIX.md` predates the `feat-flip-status.ps1` edit.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-056 — Access-transformer entry count
- **Statement A:** "AT re-derived (4 entries verbatim, **2** RenderItem entries repathed…)" and F20 "AT (6 entries)" and `STATE.md` "AT (6 entries) | S1".
- **Statement B:** Actual file contains **7 transform rules** — `JEI\JEI-1.8.9\src\main\resources\jei_at.cfg`; runtime log "**Loaded 7 rules**" — `JEI\JEI-1.8.9\run\logs\fml-server-latest.log`.
- **Why conflict:** 6 vs 7 entries.
- **Investigation:** Open `jei_at.cfg` and the server log. Extraction `08_mixins_asm_at.md` MIXIN-014 records this unresolved.
- **Severity:** BLOCK-VERIFICATION / count.

#### CONFLICT-057 — Observed behavioral reference
- **Statement A:** "there is currently **NO observed behavioral reference** — source is the sole authority." — `JEI\PORTING\ASSUMPTIONS.md`, item 3.
- **Statement B:** "Client: **user-tested, works fine** (per user 2026-10-09…)" — `PORTING_LOG.md` §Tests; "client user-tested OK." — `STATE.md` §Current phase.
- **Why conflict:** "NO observed behavioral reference" vs a user-tested behavioral reference.
- **Investigation:** Confirm the `STATE.md` note that `ASSUMPTIONS.md` #3 was updated.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-058 — "100% implemented" vs "Slice 7 excluded / MP unverified"
- **Statement A:** "Slices 1–6 implement **100% of rows** marked port/adapt/reimplement/drop (F00–F20); slice 7 verifies all." — `PORT_PLAN.md` §Coverage statement (Phase 3 gate).
- **Statement B:** "- Slice 7 (excluded by instruction)… MP transfer/cheat paths UNVERIFIED…" — `PORTING_LOG.md` §Remaining / not done.
- **Why conflict:** "100% implemented" vs excluded/unverified paths.
- **Investigation:** Reconcile coverage statement with slice-7 exclusion.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-059 — Deploy path / run mods vs release test
- **Statement A:** "deploy dir for release-jar tests: `…\PrismLauncher\instances\1.8.9\minecraft\mods`." — `PORT_PLAN.md` header.
- **Statement B:** "release-jar Prism test" listed as **not done** — `PORTING_LOG.md` §Remaining / not done; `JEI\JEI-1.8.9\run\mods` is empty.
- **Why conflict:** A declared release-jar test deploy path vs the release test being not done.
- **Investigation:** Confirm whether any jar was ever placed in the release mods dir.
- **Severity:** BLOCK-VERIFICATION.

---

## 1.9 Extra Utilities
*Extra Utilities 1.2.12 on MC 1.7.10 → 1.8.9. Files under `extrautilities-1.8.9\`.*

#### CONFLICT-060 — M12/M13 verification status (three-way)
- **Statement A:** "All user-verified in game." — `extrautilities-1.8.9\PORTING_STATUS.md` → `# Porting Status` (line 4).
- **Statement B:** rows 39–44 status column "committed, unverified" — `extrautilities-1.8.9\FEATURES.md` → `# Feature Parity`; `PORTING_LOG.md` §Milestone 12 §Tests: "In-game verification PENDING user retest of all five fixes"; §Milestone 13 §Tests: "In-game verification PENDING". Also `PORTING_STATUS.md` line 26 self-contradicts: "committed unverified per user order, deployed jar `8D76009E…517C89E6`; user-verified (per 2026-11-27 all-milestones confirmation)."
- **Why conflict:** "All user-verified" vs "committed, unverified" vs "PENDING".
- **Investigation:** Confirm whether the 2026-11-27 all-milestones confirmation exists; check git `e7bba42` ("committed unverified per user order").
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-061 — Remaining file count
- **Statement A:** "rest of the 484-file source tree (~450 files)" — `extrautilities-1.8.9\PORTING_STATUS.md` → `# Porting Status` (line 32).
- **Statement B:** "Everything else (~430 files)" — `extrautilities-1.8.9\FEATURES.md` → `# Feature Parity` (line 46). (Measured: `extra utilities 1.7.10 decompiled` contains 527 `.java` files.)
- **Why conflict:** 430 vs ~450 vs 484.
- **Investigation:** Re-count the source tree; reconcile the three figures.
- **Severity:** count / DOC-QUALITY.

#### CONFLICT-062 — M3 shading verdict
- **Statement A:** "Shading issue CLOSED as environmental" — `extrautilities-1.8.9\PORTING_LOG.md` → `## Milestone 3f -- Pixel verdict: no defect, experiment reverted` (line 378).
- **Statement B:** "User rejected the 'no defect' verdict and ordered: backport the spike RENDERING from Extra Utilities 2" — `PORTING_LOG.md` → `## Milestone 3g -- XU2 rendering backport` (line 382).
- **Why conflict:** CLOSED as no-defect vs user rejected that verdict.
- **Investigation:** Read M3f/M3g in sequence.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-063 — Drum third-person roll
- **Statement A:** "Also dropped the third-person 170 roll (the drum is vertically symmetric; the verified reference port uses 0)." — `PORTING_LOG.md` → `## Milestone 15` fix round 12 (line 1464).
- **Statement B:** "Fix: roll 0 -> 170 in `DrumItemModel.PERSPECTIVE` (vanilla/spike parity)." — `PORTING_LOG.md` → `## Milestone 15` fix round 13 (line 1486); `RENDERING.md` → `## Drum (M15)`: "That entry carries the vanilla block roll 170 (not 0)".
- **Why conflict:** roll 0 vs roll 170.
- **Investigation:** Open extraction `03_rendering_tesr.md` RENDER-014 (records the contradiction).
- **Severity:** BLOCK-CORRECTNESS (render orientation).

#### CONFLICT-064 — Spike render path
- **Statement A:** "ISBRH + IItemRenderer → TESR-only world (`getRenderType -1`)" — `PORTING_LOG.md` → `## Milestone 3` item 2 (line 213).
- **Statement B:** "`getRenderType` → 3" — `PORTING_LOG.md` → `## Milestone 3b` (line 285).
- **Why conflict:** renderType -1 vs 3.
- **Investigation:** Confirm final spike render path.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-065 — XU network stack "stays unported" vs used
- **Statement A:** "the XU packet stack stays unported (chat prints locally instead) -- except a minimal `SimpleNetworkWrapper` … the first and only network use." — `extrautilities-1.8.9\ARCHITECTURE.md` (lines 22–26).
- **Statement B:** "XU packet stack -> MessageAngelWings on the port's SimpleNetworkWrapper (trading precedent, second use)". — `PORTING_LOG.md` → `## Milestone 14` item 2 (lines 1315–1316).
- **Why conflict:** "first and only" vs "second use".
- **Investigation:** Enumerate `SimpleNetworkWrapper` registrations.
- **Severity:** DOC-QUALITY.

#### CONFLICT-066 — FEATURES "not ported by design" vs "not started"
- **Statement A:** spike sword "excluded, logged | not ported by design" — `FEATURES.md` (line 17).
- **Statement B:** "Everything else (~430 files) … not started" — `FEATURES.md` (line 46).
- **Why conflict:** The boundary between deliberately-excluded and merely-unstarted is asserted inconsistently.
- **Investigation:** Reconcile the FEATURES classification.
- **Severity:** DOC-QUALITY.

---

## 1.10 Mekanism
*Mekanism 1.7.10 / original author's unreleased 1.8.9 branch → 1.8.9. Files under `mekanism\PORTING\` + `mekanism\Mekanism-1.8.9\`.*

#### CONFLICT-067 — Asset linter existence
- **Statement A:** "Asset linter — **not yet written** (needed for Phase 5 step 7)." — `mekanism\PORTING\TEST_MATRIX.md` §"Automated checks available now".
- **Statement B:** "`powershell ... PORTING\asset-lint.ps1` … Currently: **0 missing** (372 JSON files)." — `BUILD_AND_DEPLOY.md` §"Asset linter (Phase 5 step 7)"; `PORTING_LOG.md` FIX-6: "Built the **asset linter** (`PORTING/asset-lint.ps1`) ...".
- **Why conflict:** Not-written vs built-and-run.
- **Investigation:** Confirm `PORTING\asset-lint.ps1` exists.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-068 — `/mk version` presence
- **Statement A:** "`/mk version` casts sender to EntityPlayer" — `FEATURE_LEDGER.md`, row A24.
- **Statement B:** "removed `/mk version|latest|news`" — `PORTING_LOG.md`, FIX-9.
- **Why conflict:** Present vs removed.
- **Investigation:** Search source for the `/mk version` command.
- **Severity:** DOC-QUALITY.

#### CONFLICT-069 — Deployment / test stage
- **Statement A:** "**First user-visible deployment** for in-game testing." — `PORTING_STATUS.md` §"In progress".
- **Statement B:** `STATE.md` §"What works right now (evidence)": "Release jars produced and **deployed to the Prism instance**"; Blockers lists P0-7/P0-8 as "in-game verified" / "user-confirmed fixed".
- **Why conflict:** First deployment vs already deployed and verified.
- **Investigation:** Reconcile `PORTING_STATUS.md` with `STATE.md`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-070 — Count of P0 fixes
- **Statement A:** "**4 P0 crash fixes** + 3 build fixes (see PORTING_LOG.md)." — `PORTING_STATUS.md` §"Completed".
- **Statement B:** `PORTING_STATUS.md` §"Known bugs / issues": lists P0-1 through P0-9 (nine P0 items).
- **Why conflict:** 4 vs nine.
- **Investigation:** Recount the P0 rows.
- **Severity:** count / BLOCK-VERIFICATION.

#### CONFLICT-071 — 1.8.9 development doc states 1.7.10
- **Statement A:** "Mekanism is developed for Minecraft 1.7.10 using Minecraft Forge." — `mekanism\Mekanism-1.8.9\docs\Development.md`, line 3.
- **Statement B:** "# Mekanism for Minecraft 1.8.9 #" — `mekanism\Mekanism-1.8.9\README.md`, line 1.
- **Why conflict:** The 1.8.9 tree's own dev doc describes 1.7.10.
- **Investigation:** Confirm `Development.md` is a byte-identical copy of the 1.7.10 doc (Appendix B).
- **Severity:** DOC-QUALITY.

#### CONFLICT-072 — Gradle version
- **Statement A:** "Gradle - Version 1.12 is known to work". — `mekanism\Mekanism-1.8.9\docs\Development.md` §"Prerequisites".
- **Statement B:** "Gradle: 2.7 (wrapper, copied from `..\1.8.9fix`)". — `mekanism\PORTING\BUILD_AND_DEPLOY.md` §"Environment".
- **Why conflict:** Gradle 1.12 vs 2.7.
- **Investigation:** Confirm the port builds with the 2.7 wrapper.
- **Severity:** DOC-QUALITY.

#### CONFLICT-073 — STATE "last updated" vs content
- **Statement A:** "Last updated: 2026-11-14 (Phase 0/1 recon + first P0 crash-fix pass)". — `mekanism\PORTING\STATE.md`, line 3.
- **Statement B:** Same file §"Blockers / open P0 items": describes FIX-7/FIX-8 as user-verified and FIX-9 done — content beyond "first P0 crash-fix pass".
- **Why conflict:** Header date/scope is behind its own body.
- **Investigation:** Re-stamp the header.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-074 — Crash evidence jar vs documented deploy artifact
- **Statement A:** "`MekanismAll-<ver>.jar` is the combined dev jar and is **not** deployed." — `BUILD_AND_DEPLOY.md` §"Build".
- **Statement B:** `mekanism\Mekanism-1.8.9\run\crash-reports\crash-2026-11-14_11.56.18-server.txt` (and others): loaded mod list shows `Mekanism{9.0.1} … (MekanismAll-1.8.9-9.0.1.homebaked.jar)` plus `MekanismGenerators`/`MekanismTools` from the same combined jar.
- **Why conflict:** A jar said "not deployed" is shown loaded in crash reports.
- **Investigation:** Confirm which jar produced the crash report.
- **Severity:** PROVENANCE / BLOCK-VERIFICATION.

#### CONFLICT-075 — SOURCE_VERSION cell ambiguity
- **Statement A:** "`SOURCE_VERSION (A)` | 1.7.10 (reference) → **continuation target already 1.8.9**" — `ASSUMPTIONS.md`, table.
- **Statement B:** (Same row.) One cell holds both the original and the target as the "source version".
- **Why conflict:** The SOURCE_VERSION field is self-ambiguous.
- **Investigation:** Split original vs target version fields.
- **Severity:** DOC-QUALITY.

---

## 1.11 offhand
*Offhand Backport: vanilla 1.9 → 1.8.9. Files under `offhand\`.*

#### CONFLICT-076 — Commit state of M2/M3/M4
- **Statement A:** `offhand\PORTING_STATUS.md` §Milestones: "[in progress → awaiting commit approval] M2..."; "[in progress → awaiting final smoke + commit approval] M3..."; "[in progress → awaiting compact gameplay round + commit approval] M4...".
- **Statement B:** `PORTING_LOG.md` §M2: "...committed as bd646e5."; §M3: "M3 committed as e7a0368."; §M4: "M4 COMMITTED on user approval (2026-09-27)".
- **Why conflict:** Pending commit approval vs committed.
- **Investigation:** Confirm commits `bd646e5` / `e7a0368`.
- **Severity:** PROVENANCE.

#### CONFLICT-077 — Whether mixin code exists
- **Statement A:** `PORTING_STATUS.md` §Known open items: "No mixin code yet; MixinBooteryarn/published-jar wiring lands with M2."
- **Statement B:** `PORTING_LOG.md` §M2–§M5: mixins exist and were proven applied ("APPLY mixins.offhand.json:MixinInventoryPlayer ... -> InventoryPlayer"; "all 6 mixins apply").
- **Why conflict:** "No mixin code yet" vs 6 mixins applied.
- **Investigation:** Inspect the offhand source/mixins config.
- **Severity:** BLOCK-CORRECTNESS / PROVENANCE.

#### CONFLICT-078 — Whether 1.9 authority was inspected
- **Statement A:** `PORTING_STATUS.md` §Known open items: "Vanilla 1.9 source authority not yet inspected locally (1.9 NBT slot id, GUI coords, swap-key default, container indices)."
- **Statement B:** `PORTING_LOG.md` §M2: "1.9 AUTHORITY OBTAINED (2026-09-27...)" plus §M3/M4 primary-source readings.
- **Why conflict:** Not inspected vs obtained.
- **Investigation:** Reconcile `PORTING_STATUS.md` with the log.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-079 — Whether M5 rendering is "Deferred" vs in progress/proven
- **Statement A:** `offhand\FEATURES.md` §Deferred: "First/third-person offhand rendering (M5), remaining sync hardening (M6)."
- **Statement B:** `PORTING_LOG.md` §M5: "third-person FIXED (user-confirmed)"; "BOTH HANDS RENDER in FPV".
- **Why conflict:** Deferred vs fixed/confirmed.
- **Investigation:** Confirm M5 rendering outcome.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-080 — Whether M4 is done vs awaiting commit approval
- **Statement A:** `FEATURES.md` §Done: "M4 Survival inventory slot ..." listed as done.
- **Statement B:** `PORTING_STATUS.md` §Milestones: M4 "[in progress → awaiting compact gameplay round + commit approval]".
- **Why conflict:** Done vs in progress.
- **Investigation:** Reconcile `FEATURES.md` with `PORTING_STATUS.md`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-081 — Texture-override pixel descriptions differ
- **Statement A:** `RENDERING.md` §M4: "Override = 1.8.9 base + 1.9's exact (75,7)-(170,78) block pasted at identical coords (2531/2531 px...)."
- **Statement B:** `PORTING_LOG.md` §M4: "Override = 1.8.9 png + 1.9's exact 18x18 block pasted at (76,61) (322/324 px changed ...)" — vs later in same §M4: "1.9's full crafting block (x75..170 y7..78 = exactly the 2531-px ...)".
- **Why conflict:** 18×18 block at (76,61) vs full (75,7)-(170,78) block.
- **Investigation:** Open extraction `09_items_inventory_equipment.md` ITEM-005 (records the contradiction).
- **Severity:** DOC-QUALITY (both claim a working result).

#### CONFLICT-082 — GUI slot art: not code-drawn frames vs code-drawn frame
- **Statement A:** `RENDERING.md` §Strategy per feature: "GUI slot art: vanilla-texture override (see M4 below), not code-drawn frames."
- **Statement B:** `PORTING_LOG.md` §M5: "HUD slot via Post(HOTBAR) with code-drawn frame".
- **Why conflict:** Not code-drawn vs code-drawn.
- **Investigation:** Open extraction `10_gui_containers.md` GUI-002.
- **Severity:** DOC-QUALITY.

#### CONFLICT-083 — Correctness of refmap requirement
- **Statement A:** `PORTING_LOG.md` §M2 item 2: "@Shadow player declaration keeps MCP name, so the refmap field entry is load-bearing."
- **Statement B:** `PORTING_LOG.md` §M2 Failure 2 fix: "refmap deleted entirely; mixin is now SRG-direct + refmap-less".
- **Why conflict:** The refmap entry is load-bearing vs the refmap was deleted.
- **Investigation:** Open extraction `08_mixins_asm_at.md` MIXIN-002/003 (§Open Questions item 2 notes the contradictory note).
- **Severity:** BLOCK-CORRECTNESS.

---

## 1.12 1.8.9fix (Legacy Fixer)
*Backport of mezz/NoPotionShift → 1.8.9; Forge 1855 baseline → 2318. Files under `1.8.9fix\`.*

#### CONFLICT-084 — "No ASM, no coremod" vs documented coremod exception
- **Statement A:** `1.8.9fix\docs\ARCHITECTURE.md` §Basics: "No ASM, no coremod."; §Why no ASM: "Normal Forge hooks fully solve the problem."
- **Statement B:** `1.8.9fix\docs\CHANGELOG.md` §1.0.0 last bullets: "(Held-item fixes are the documented coremod exception — no event reaches those points.)"
- **Why conflict:** No coremod vs a documented coremod exception.
- **Investigation:** Open extraction `08_mixins_asm_at.md` MIXIN-013 (records the contradiction).
- **Severity:** BLOCK-CORRECTNESS / scope.

#### CONFLICT-085 — Two fixes vs held-item coremod presence in the changelog
- **Statement A:** `1.8.9fix\README.md` §Fixes included: only "World-join flicker fix" and "No-potion-shift backport".
- **Statement B:** `1.8.9fix\docs\CHANGELOG.md` §1.0.0: extensive held-item coremod history retained ("History below retained for the record.").
- **Why conflict:** README lists two fixes; changelog documents a third (removed) coremod.
- **Investigation:** Reconcile README scope with CHANGELOG history.
- **Severity:** DOC-QUALITY.

#### CONFLICT-086 — Release state: unreleased vs deployed
- **Statement A:** `1.8.9fix\docs\CHANGELOG.md`: heading "## 1.0.0 (unreleased)".
- **Statement B:** `1.8.9fix\docs\CHECKPOINTS.md` §2026-09-19 — REMOVED: "Deployed build/libs/LegacyFixer-1.8.9-1.0.0.jar (DF4A3F9A) to Prism 1.8.9(6)/mods. Done."
- **Why conflict:** Unreleased vs deployed.
- **Investigation:** Confirm which was deployed.
- **Severity:** PROVENANCE.

#### CONFLICT-087 — Jar/mod name in tests
- **Statement A:** `1.8.9fix\docs\TESTING.md` §Recorded live results: "WorldJoinFix-1.8.9-1.0.0.jar" and "WorldJoinFix 1.0.0 (cancel-only)".
- **Statement B:** `1.8.9fix\docs\CHECKPOINTS.md` §2026-09-13 — renamed / §2026-09-19: "LegacyFixer-1.8.9-1.0.0.jar".
- **Why conflict:** Two different mod/jar names.
- **Investigation:** Confirm the current build name.
- **Severity:** PROVENANCE.

#### CONFLICT-088 — Held-item feature: "CLOSED v8 ships" vs "REMOVED"
- **Statement A:** `1.8.9fix\docs\CHECKPOINTS.md` §2026-09-19 — CLOSED: "Held-item saga CLOSED ... v8 dark seams gone — the original complaint fixed. ... No further geometry work planned."
- **Statement B:** `CHECKPOINTS.md` §2026-09-19 — REMOVED: "REMOVED held-item coremod per user; mod back to 2 event fixes"; `CHANGELOG.md`: "Held-item render fix REMOVED (user decision)".
- **Why conflict:** Closed/shipping vs removed.
- **Investigation:** Read the two same-day checkpoints in order.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-089 — Potion-shift tested vs untested
- **Statement A:** `CHANGELOG.md`: potion backport listed among included fixes; `README.md`: listed under "Fixes included".
- **Statement B:** `CHECKPOINTS.md` §2026-09-18 — bow-lines / gap-seal follow-up: "PotionShiftGuard (untested live)".
- **Why conflict:** Included fix vs untested live.
- **Investigation:** Confirm live test status. Extraction `12_vanilla_api_traps.md` API-007 also notes untested.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-090 — World-join status "complete" vs matrix unrun
- **Statement A:** `CHECKPOINTS.md` §2026-09-13 — final: "Current state: Complete except user-deferred in-game matrix."
- **Statement B:** `TESTING.md` §Recorded live results v2: "Full T1-T11 matrix still not run item-by-item."
- **Why conflict:** "Complete" vs matrix not run.
- **Investigation:** Reconcile the two.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-091 — Coremod necessity framing
- **Statement A:** `ARCHITECTURE.md` §Basics: "No ASM, no coremod."
- **Statement B:** `CHANGELOG.md`: coremod production fix described ("Coremod production fix: transformers run before FML's runtime deobfuscation...") as part of 1.0.0 history (now removed).
- **Why conflict:** Same as CONFLICT-084, restated for the production-fix narrative.
- **Investigation:** Confirm all coremod code was removed.
- **Severity:** DOC-QUALITY / scope.

---

## 1.13 OpenBlocks
*OpenBlocks 1.7.4 / 0.11.4 from MC 1.12.2 → 1.8.9 (build Forge 1722; runtime 2318). Files under `openblocks\OpenBlocks-1.8.9\docs\`.*

#### CONFLICT-092 — OpenModsLib wiring: undecided vs decided
- **Statement A:** `ARCHITECTURE.md` → `## Open`: "(2026-09-11) How the 1.8.9 project consumes OpenModsLib is UNDECIDED ... Options: (a) port ... (b) compatibility shim, (c) small local equivalents per feature."
- **Statement B:** `ARCHITECTURE.md` → `## Decided`: "NO OpenModsLib port (§9: per-feature local equivalents)."; `KNOWN_ISSUES.md` #1: "Closed 2026-09-12".
- **Why conflict:** Undecided vs decided.
- **Investigation:** Resolve `## Open` against `## Decided`.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-093 — Scaffold: nonexistent vs scaffolded
- **Statement A:** `ARCHITECTURE.md` → `## Open`: "(2026-09-11) 1.8.9 project scaffold ... does not exist yet — created with the first feature port."
- **Statement B:** `KNOWN_ISSUES.md` #2: "Scaffolded with Hang Glider: builds, reobfs, deploys, pushed to GitHub | Closed 2026-09-12".
- **Why conflict:** Does not exist vs scaffolded.
- **Investigation:** Resolve `## Open` against `KNOWN_ISSUES.md` #2.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-094 — PORT_STATUS header internal contradiction (build size)
- **Statement A:** "**Last successful build:** `OpenBlocks-1.8.9-1.0.0.jar` (581,416 bytes …) — BUILD SUCCESSFUL 2026-09-19 ...".
- **Statement B:** "**Last deployment:** same JAR copied … — 2026-09-29; rebuilt + redeployed 2026-10-29 after GUI background darkening fix (581,390 bytes)".
- **Why conflict:** The "same JAR" is 581,416 bytes for build but 581,390 bytes for the rebuild/deploy — the deployment is not the same artifact.
- **Investigation:** Confirm deployed jar hash/size.
- **Severity:** PROVENANCE / count.

#### CONFLICT-095 — "no open problems" vs KNOWN_ISSUES #8 / FEATURES
- **Statement A:** `PORT_STATUS.md` "Current problem: none — no open problems".
- **Statement B:** `KNOWN_ISSUES.md` #8: "FIXED 2026-10-29 — rebuild deployed" (not user-verified); `FEATURES.md` Auto Anvil entry: "deployed, awaiting retest."
- **Why conflict:** No open problems vs an unverified fix / awaiting retest.
- **Investigation:** Reconcile the problem register.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-096 — Last push vs last known-good commit
- **Statement A:** `PORT_STATUS.md`: "Last push 2026-09-13 (`9e4e580` …)".
- **Statement B:** `PORT_STATUS.md`: "Last known-good Git commit: `9e357ce`" (two different hashes presented as current/last).
- **Why conflict:** Two different "last" commit hashes.
- **Investigation:** Confirm which commit is HEAD/known-good.
- **Severity:** PROVENANCE.

#### CONFLICT-097 — Duplicated/degenerate "Next exact action" list
- **Statement A/B:** `PORT_STATUS.md` "Next exact action" (lines 38–50) is numbered 1,2,2,2,3 in sequence — internally inconsistent ordering.
- **Why conflict:** Duplicate numbering within one list.
- **Investigation:** Re-number/deduplicate.
- **Severity:** DOC-QUALITY.

#### CONFLICT-098 — Hang Glider MRL `#inventory` theory vs disproven
- **Statement A:** `PORTING_LOG.md` §"2026-09-11 — Feature: Hang Glider (fix loop 1 …)" item b: "1.8.9 resolves item model FILES from the registered variant-name strings, and `ModelResourceLocation.toString()` form (`name#inventory`) breaks file lookup."
- **Statement B:** `PORTING_LOG.md` §"2026-09-11 — Feature: Hang Glider (bake mechanism VERIFIED …)" item 2: "The old 'MRL `#inventory` strings break file lookup (no `#` stripping)' theory is WRONG."; `ARCHITECTURE.md` → `### Hang Glider` item 4: "CORRECTION (2026-09-11, supersedes the old `#`-poisoning claim …)".
- **Why conflict:** Theory vs its explicit disproof.
- **Investigation:** Extraction `02_models_blockstates_textures.md` MODEL-024 records it; confirm Forge `ModelBakery.java.patch` strips `#`.
- **Severity:** DOC-QUALITY (superseded, but retained).

#### CONFLICT-099 — Fan: 1.8.X exception vs no-1.8-branches rule
- **Statement A:** `ARCHITECTURE.md` → `## Standing constraints`: "The historical OpenBlocks/OpenModsLib 1.8 branches must NOT be consulted or used."
- **Statement B:** `ARCHITECTURE.md` → `### Fan`: "rendering is taken from OpenBlocks 1.8.X (`OpenMods/OpenBlocks@1.8.X`) — a user-authorized, fan-only exception to the no-1.8-branches rule."
- **Why conflict:** A blanket prohibition vs an explicit exception.
- **Investigation:** Confirm the user authorization for the exception.
- **Severity:** PROVENANCE / DOC-QUALITY.

#### CONFLICT-100 — Deployment-path inconsistency
- **Statement A:** `PORTING_LOG.md` early entries say `1.8.9(6)/minecraft/mods`.
- **Statement B:** `PORT_STATUS.md` says "new PrismLauncher instance path" — two instance paths referenced without a reconciling statement.
- **Why conflict:** Two deploy targets.
- **Investigation:** Confirm the current Prism instance.
- **Severity:** PROVENANCE.

#### CONFLICT-101 — Build vs runtime Forge version
- **Statement A:** `ARCHITECTURE.md` → `### Hang Glider`: "we BUILD against 1722".
- **Statement B:** `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 4 …)`: runtime ground truth used is 2318.
- **Why conflict:** Build Forge 1722 vs runtime 2318 without reconciliation.
- **Investigation:** Confirm build vs runtime Forge for the port.
- **Severity:** PROVENANCE.

#### CONFLICT-102 — Survival hand-hiding confirmed vs unproven
- **Statement A:** `FEATURES.md` → `## COMPLETED`: Hang Glider "Post-completion survival hand-hiding fix … user-confirmed FIXED 2026-09-12".
- **Statement B:** `PORTING_LOG.md` survival-hand-hiding entry (dated 2026-09-12) describes the mechanism as unproven; Tank COMPLETED entry confirms it "fixed now" the same day (two same-day records, not reconciled).
- **Why conflict:** Confirmed vs unproven.
- **Investigation:** Read the same-day entries; confirm the fix.
- **Severity:** BLOCK-VERIFICATION.

---

## 1.14 Refined Storage — Tree A
*Refined Storage 0.7.19 on MC 1.9.4 → 1.8.9. Files under `refined storage\refined storage 1.8.9\`.*

#### CONFLICT-103 — Message/packet count 17 vs 19
- **Statement A:** "| 17 packets + GuiHandler 17 IDs | network/GUI | ported, tested |" — `refined storage\refined storage 1.8.9\FEATURES.md` → `# FEATURES — parity vs 0.7.19 (COMPLETE, user-verified)`; `ARCHITECTURE.md`: "17 packets"; `PORTING_LOG.md` §M06: "6 messages (all 17 now registered)".
- **Statement B:** "Port complete: 20 blocks / 10 items / 18 TEs / **19 messages** / 17 GUIs / JEI / Drawers." — `PORTING_STATUS.md` → `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`.
- **Why conflict:** 17 vs 19 messages.
- **Investigation:** Count registered messages. Extraction `01_build_toolchain_reobf.md` §Open Questions 5 records it unresolved.
- **Severity:** count / BLOCK-VERIFICATION.

#### CONFLICT-104 — StorageDrawers/MFR integration status
- **Statement A:** `ARCHITECTURE.md` → `# ARCHITECTURE — Refined Storage 0.7.19 (source, preserved)`: "DROPPED per user: StorageDrawers `DrawerStorage`, MFR `DeepStorageUnitStorage`."
- **Statement B:** `PORTING_STATUS.md` / M09 line: "M09 Storage Drawers compat (vendored API, DrawerStorage, restored branches) — build GREEN, deployed, gameplay test pending".
- **Why conflict:** Dropped vs restored.
- **Investigation:** Open `PORTING_LOG.md` §M09. Extraction `06_energy_capabilities_compat.md` COMPAT-002 records it.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-105 — "Port complete" vs per-milestone "gameplay test pending"
- **Statement A:** "Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers." — `PORTING_STATUS.md`.
- **Statement B:** `[x] M03 … gameplay test pending`, `M04 … gameplay test pending`, `M06 …`, `M07 …`, `M09 …`, `M10 …` (same file).
- **Why conflict:** "Port complete" vs six milestones' gameplay tests pending.
- **Investigation:** Maintain a single gameplay-test status per milestone.
- **Severity:** BLOCK-VERIFICATION.

---

## 1.15 Refined Storage — Tree B
*Refined Storage 1.4.21 on MC 1.11.2 → 1.8.9 (branch `main` tracks `github Wasad12/RefinedStorageUnofficial`). Files under `refined storage porting project\PORTING\`.*

#### CONFLICT-106 — Slice 5 committed vs uncommitted
- **Statement A:** `PORTING_STATUS.md` title: "Slice 5 HANDOFF — **uncommitted tree**, drive disks unverified"; §In progress: "TREE IS DIRTY (15 java + 2 json, uncommitted since c8f39a9)".
- **Statement B:** Same file §In progress line 134: "COMMITTED 2026-10-09 as 74194a5 `port(slice-5+energy+jei)…`".
- **Why conflict:** Uncommitted vs committed.
- **Investigation:** Confirm commit `74194a5`.
- **Severity:** PROVENANCE.

#### CONFLICT-107 — "Not started: Slice 5" vs in progress/deployed
- **Statement A:** `PORTING_STATUS.md` §Not started: "Slice 5 (meshes/TESR/tinting), Slice 6 …".
- **Statement B:** `STATE.md` §Current phase: "Phase 4, Slice 5 IN PROGRESS (built + deployed mapped…)".
- **Why conflict:** Not started vs in progress.
- **Investigation:** Reconcile the two sections.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-108 — Current deployed jar identity (multiple hashes)
- **Statement A:** `PORTING_STATUS.md` title/§In progress: "Deployed SHA256 …91A7EC4E… (1,572,134 bytes)".
- **Statement B:** Same §In progress later lines: "Redeployed SHA256 9D8E64E2…", then "79CB3EE2…", "CBAE450A…", "CAE426E2…", "BF8B7E23…", "055D4833…", "CCDBF4FD… (1,583,678 bytes)".
- **Why conflict:** The header's "current" jar is superseded by later builds within the same section.
- **Investigation:** Confirm the deployed jar/hash on disk (audit BUILD-020).
- **Severity:** PROVENANCE / count.

#### CONFLICT-109 — JEI status: dropped vs restored
- **Statement A:** `STATE.md` §User decisions (2026-10-05): "Integrations (JEI/Tesla/MCMultiPart/OC): DROP all."; `FEATURE_LEDGER.md` L7.1: "JEI … drop".
- **Statement B:** `DEPENDENCIES.md` → `# DEPENDENCIES.md (Slice 1)`: "JEI 4.5.0 | … | RESTORED 2026-10-09 as soft-dep"; `PORTING_STATUS.md` "JEI SUPPORT (NEW SCOPE) 2026-10-09".
- **Why conflict:** Dropped vs restored.
- **Investigation:** Confirm the JEI soft-dep in the final build.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-110 — Tree A vs Tree B source/repository authority
- **Statement A:** Tree A: source "Refined Storage 0.7.19 (1.9.4 → 1.8.9)", pushed to `github.com/Wasad12/RefinedStorage-1.8.9 (master)`.
- **Statement B:** Tree B: source "1.4.21 on MC 1.11.2", `branch main tracks github Wasad12/RefinedStorageUnofficial`.
- **Why conflict:** Two independent ports target the same MC "Refined Storage" output from different sources and different repositories; no doc names the authoritative one.
- **Investigation:** Confirm which repository/branch is authoritative (do not merge).
- **Severity:** PROVENANCE (cross-copy).

#### CONFLICT-111 — Capabilities risk closed vs left open
- **Statement A:** `STATE.md` §Top 5 risks item 1 says capability API "UNVERIFIED".
- **Statement B:** `API_DELTA.md` §C1/§Gate asserts "No P0/P1 API unmapped at class level" and "`common.capabilities.*` EXISTS"; `ASSUMPTIONS.md` §Non-blocking notes.
- **Why conflict:** UNVERIFIED vs asserted complete.
- **Investigation:** Extraction `06_energy_capabilities_compat.md` §Open Questions confirms the initial "UNVERIFIED" risk was never explicitly closed.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-112 — Plan approval status
- **Statement A:** `PORT_PLAN.md` → `# PORT_PLAN.md — v1 (Phase 3; approval pending)`.
- **Statement B:** `STATE.md` §Decisions 2026-10-05 (plan gate): "Plan v1 APPROVED, Slice 1 started."
- **Why conflict:** Approval pending vs approved.
- **Investigation:** Confirm the plan gate decision.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-113 — Slice-2/3+4 test status
- **Statement A:** `STATE.md` §Slices 3+4a+4b evidence (2026-10-08, deployed, user test pending).
- **Statement B:** `PORTING_STATUS.md` §Completed (slices 3+4a+4b combined): "USER-VERIFIED in Prism … and COMMITTED."
- **Why conflict:** Test pending vs user-verified.
- **Investigation:** Reconcile with the commit record.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-114 — Energy decision "TBD/pending" vs decided
- **Statement A:** `PORT_PLAN.md`: "energy = mod-local + RF-1.8 bridge (OPTION A, **pending user confirm**)"; `API_DELTA.md` §Gate: "L7.4 energy decision (user call at plan gate)".
- **Statement B:** `STATE.md` §Decisions 2026-10-05: "Energy: OPTION A … Plan v1 APPROVED."
- **Why conflict:** Pending vs decided.
- **Investigation:** Confirm the energy decision.
- **Severity:** DOC-QUALITY / status-date.

---

## 1.16 Thermal Expansion — Copy A (Classic)
*TE 2.4.6.0 / CoFH Core 1.5.2.5 on MC 1.5.2 → 1.8.9. Files under `thermal expansion classic\`.*

#### CONFLICT-115 — Slice 6 pending vs closed
- **Statement A:** `STATE.md` §Next action: "**Slice 6 (Fluids) is awaiting the user's client test.**"
- **Statement B:** `STATE.md` §Gate status: "**Phase 4 slice 6 - client (user) | PASS (user client test 2026-11-30 … slice 6 CLOSED …)**"; header "Last updated: 2026-11-20" vs the 2026-11-30 closure inside.
- **Why conflict:** Awaiting test vs PASSED/CLOSED.
- **Investigation:** Reconcile §Next action with §Gate status.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-116 — "baked models cannot blend"
- **Statement A:** `RENDERING.md` §Energy cell: "Opaque also makes the placed block match the item icon **(baked models cannot blend)**."
- **Statement B:** `STATE.md` §Reference notes: "**"baked models cannot blend" is false** (the block layer's alpha test is what differs)."
- **Why conflict:** Asserted vs declared false.
- **Investigation:** Confirm the alpha-test mechanism.
- **Severity:** BLOCK-CORRECTNESS / DOC-QUALITY.

#### CONFLICT-117 — Machine block rendering (TESR vs baked)
- **Statement A:** `PORTING_LOG.md` `S1-D4`: "the machine block is drawn by a TESR (`RenderMachine`), and the block model is `builtin/entity`".
- **Statement B:** `RENDERING.md` §Machine block: "Rendering intent is preserved with the 1.8.9 pipeline … (`thermalexpansion.render.MachineModel` …)" (baked model, no TESR); `CF1-3` deletes `RenderMachine`.
- **Why conflict:** TESR vs baked model.
- **Investigation:** Confirm `CF1-2`/`CF1-3` (baked model, TESR deleted).
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-118 — Energy API collision
- **Statement A:** `S1-D1`: local namespace kept "instead of preserving the shaded `buildcraft.api.power` package. Reason: … would collide on the classpath".
- **Statement B:** `S2-D7`: "the collision fear was unfounded … The shaded `buildcraft.api.power` types are back." (`S1-D1` is struck through but its text remains alongside `S2-D7`.)
- **Why conflict:** Collision real vs unfounded.
- **Investigation:** Confirm final package layout.
- **Severity:** DOC-QUALITY (superseded, retained).

#### CONFLICT-119 — Slice 6 smoke assertion count
- **Statement A:** `evidence\slice6_smoke_summary.txt`: "asserts_matched=7 **(expected 6)**".
- **Statement B:** `TEST_MATRIX.md` §Slice 6: "`asserts_matched=7`, 0 exceptions" (reported as PASS with no "expected" mention).
- **Why conflict:** Expected 6 vs matched 7; one records a deviation the other omits.
- **Investigation:** Re-read the smoke summary; confirm whether 7 is expected.
- **Severity:** count / BLOCK-VERIFICATION.

#### CONFLICT-120 — CoFH Core / framework completion
- **Statement A:** `FEATURES.md`: "CoFH Core framework | adapted | **done** (slice 1; grows per slice)"; "TE base block/tile classes | adapted | **done** (slice 1…)".
- **Statement B:** `FEATURE_LEDGER.md` §CoFH Core foundation: rows C01..C17 mostly "**not-started**"; §Thermal Expansion framework rows T01..T10/T14/T16/T17/T19/T20 "**not-started**".
- **Why conflict:** "done" vs "not-started".
- **Investigation:** Reconcile `FEATURES.md` with `FEATURE_LEDGER.md`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-121 — Deploy target
- **Statement A:** `HANDOFF.md` §Where things are / `STATE.md` §Environment / `PORT_PLAN.md` §Rules: `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods`.
- **Statement B:** Copy B `PORTING_STATUS.md` D13: `PrismLauncher instances\1.8.9\` ("Older doc references to `1.8.9(6)` were stale").
- **Why conflict:** Different instance paths across copies.
- **Investigation:** Confirm per-copy deploy target.
- **Severity:** PROVENANCE (cross-copy).

---

## 1.17 Thermal Expansion — Copy B (archive / Thermal Series)
*TE 1.7.10R4.1.5 (4.1.5) on MC 1.7.10 → 1.8.9. Files under `archive\thermal series\`.*

#### CONFLICT-122 — Energy cell synchronisation described two ways
- **Statement A:** `ARCHITECTURE.md` §13.3: "GUI sync: vanilla `ICrafting.sendProgressBarUpdate` shorts, 16 indices … 3+4=energy lo/hi (**capacity FIRST …**)".
- **Statement B:** `SESSION_HANDOFF.md` §6: "S31 progress bars truncate to short: capacity+energy split across 4 bars, capacity first; full live map is now **16 bars**" vs `PORTING_STATUS.md` §3/§13: "bars **20-25**" 16-bit pairing.
- **Why conflict:** 16 bars vs "bars 20–25".
- **Investigation:** Extraction `12_vanilla_api_traps.md` API-012 records it; recount the live bar map.
- **Severity:** count / BLOCK-VERIFICATION.

#### CONFLICT-123 — Dynamo status
- **Statement A:** `FEATURES.md` §Dynamos: "[x] **COMPLETE** (milestone, deployed + built, pending user test loop)".
- **Statement B:** `RENDERING.md` §R2: "[~] **IMPLEMENTED** (built + jar-verified, pending user test loop)"; `PORTING_STATUS.md` §1: "Dynamo build SHA256 **pending user verification**".
- **Why conflict:** COMPLETE vs IMPLEMENTED vs pending verification.
- **Investigation:** Confirm the dynamo user test.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-124 — "no feature may begin" stale rule vs completed work
- **Statement A:** `PORTING_STATUS.md` §4: "No other feature may begin until the Pulverizer is implemented, tested, visually verified, polished, documented, and committed (user directive)."
- **Statement B:** `PORTING_STATUS.md` §1: thirteen machines + device family + dynamos already committed.
- **Why conflict:** Prohibition vs already-completed features.
- **Investigation:** Remove/retire the obsolete rule (no edit here).
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-125 — Deploy instance inside PORTING_LOG vs PORTING_STATUS
- **Statement A:** `PORTING_LOG.md` §"Session 2": deployed to "`PrismLauncher/instances/1.8.9(6)/minecraft/mods/`".
- **Statement B:** `PORTING_STATUS.md` D13: "Deploy/test instance is PrismLauncher `instances\1.8.9\` … Older doc references to `1.8.9(6)` were stale."
- **Why conflict:** 1.8.9(6) vs 1.8.9 (later override of earlier statement, not marked in the log).
- **Investigation:** Confirm the deploy instance.
- **Severity:** PROVENANCE.

#### CONFLICT-126 — FIX_SUMMARY fix vs PORTING_STATUS fix
- **Statement A:** `FIX_SUMMARY.md` §Verification: "BUILD SUCCESSFUL" and "User confirmed: 'it worked'"; describes reflection fallbacks in `TileMachineBase.applyClientEnergy()`.
- **Statement B:** `PORTING_STATUS.md` §6 records the same class ("ActuallyAdditions RF-API classpath crash (`EnergyStorage.setCapacity` NoSuchMethodError)") as resolved via "own `EnergyStorageAdv` subclass".
- **Why conflict:** Two different stated fixes for the same classpath symptom.
- **Investigation:** Extraction `06_energy_capabilities_compat.md` ENERGY-005 vs ENERGY-010; confirm which fix is in the shipped jar.
- **Severity:** BLOCK-CORRECTNESS.

---

## 1.18 Thermal Expansion — cross-copy
*Copy A (1.5.2-based) vs Copy B (1.7.10-based).*

#### CONFLICT-127 — Cross-copy mod version / upstream source
- **Statement A:** Copy A `ASSUMPTIONS.md`: MOD_ID "v2.4.6.0 + CoFH Core v1.5.2.5"; SOURCE_VERSION "1.5.2".
- **Statement B:** Copy B `ARCHITECTURE.md` §1: "v1.7.10R4.1.5"; `DEPENDENCIES.md`: "TE 4.1.5".
- **Why conflict:** Two different upstream versions/sources claimed for the same mod name.
- **Investigation:** Confirm which copy is authoritative (no doc does). Appendix B confirms they are **not** duplicates.
- **Severity:** PROVENANCE (cross-copy).

#### CONFLICT-128 — Copy A target instance vs Copy B target instance
- **Statement A:** Copy A uses Prism `1.8.9(1)` (CONFLICT-121).
- **Statement B:** Copy B uses Prism `1.8.9` / historically `1.8.9(6)` (CONFLICT-121/125).
- **Why conflict:** The two competing ports deploy to different instances with no arbitration doc.
- **Investigation:** Record which instance each copy targets; decide authority separately.
- **Severity:** PROVENANCE (cross-copy; see also CONFLICT-157).

---

## 1.19 AE1 1.8.9
*AE1 rv14.dev2 on MC 1.5.2 → 1.8.9. Files under `archive\Applied Energistics 1\AE-1.8.9\`.*

#### CONFLICT-129 — Current artifact size / class-count / SHA
- **Statement A:** `AE-1.8.9\README.md` H2 "Status": "Current artifact: `build/libs/AppliedEnergistics-1.8.9-rv14.dev2.jar`, 203 classes, 415,086 bytes, SHA256 `B9B822E9…`".
- **Statement B:** `AE-1.8.9\PORTING\STATE.md` H2 "HANDOFF": "213 classes, 441,981 bytes, SHA256 `42D60FBD…`"; `PORTING_STATUS.md` H2 "Next": "Current artifact: 213 classes, 441,981 bytes, SHA256 `42D60FBD...6435C`".
- **Why conflict:** 203 classes/415,086 B vs 213 classes/441,981 B; two different SHA256.
- **Investigation:** Confirm the built artifact on disk (hash/size/class count).
- **Severity:** count / PROVENANCE.

#### CONFLICT-130 — What the current client retest covers
- **Statement A:** `STATE.md` H2 "HANDOFF": "**waiting for the user's combined client retest after client fix 4**."
- **Statement B:** `TEST_MATRIX.md` H2 "Slice status" (slice 5 client): "PENDING (retest after fix 5, with slice 4)"; `PORTING_STATUS.md` H2 "Next": "**User client retest of slices 4 and 5 together after client fix 3**."
- **Why conflict:** fix 4 vs fix 5 vs fix 3.
- **Investigation:** Confirm the current fix level.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-131 — Deployed-hash to verify on resume (STATE internal)
- **Statement A:** `STATE.md` H2 "HANDOFF"/"Current work item": SHA `42D60FBD...6435C`, 213 classes, 441,981 bytes.
- **Statement B:** `STATE.md` H2 "New-session resume checklist" item 2: "Verify the deployed artifact hash still matches the source jar (`6C0444BD...D14C8`, 422,610 bytes)."
- **Why conflict:** Two different hashes/sizes for the "deployed" jar.
- **Investigation:** Confirm the deployed jar identity.
- **Severity:** PROVENANCE / count.

#### CONFLICT-132 — Slice-5 artifact history (STATE internal)
- **Statement A:** `STATE.md` H3 "Slice 5": build "201 classes, 406,209 bytes, SHA256 `2FCC317A...D492`" then "*(Superseded by client fix 2: 205 classes, 422,610 bytes, `6C0444BD...D14C8`.)*".
- **Statement B:** "Current work item" states the deployed jar is fix 5, 213 classes.
- **Why conflict:** Multiple live numbers despite a self-labelled supersession.
- **Investigation:** Keep only the current artifact line.
- **Severity:** count / DOC-QUALITY.

#### CONFLICT-133 — FINAL_REPORT next steps vs actual progress
- **Statement A:** `FINAL_REPORT.md` H2 "Recommended next steps": "1. Close Phase 2 for slice 1. 2. Implement slice 1 (scaffold) and deploy for the first client check."
- **Statement B:** `STATE.md` H3 "Slice 1": "**CLOSED / CLIENT-VERIFIED** (user, 2026-11-28 …)".
- **Why conflict:** Next steps at slice 1 vs slice 1 already closed.
- **Investigation:** `FINAL_REPORT.md` is IN PROGRESS/not final (audit §Q).
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-134 — PORTING_STATUS "Next" fix number vs its own artifact/known-bugs
- **Statement A:** `PORTING_STATUS.md` H2 "Next": "User client retest of slices 4 and 5 together after client fix 3."
- **Statement B:** Same file H2 "Known bugs" lists "Client fix 5 deployed and awaiting retest" and H2 "Next" gives the 213-class `42D60FBD...` artifact (fix-5 era).
- **Why conflict:** fix 3 vs fix 5.
- **Investigation:** Reconcile within the file.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-135 — Cable rendering approach (slice3a internal)
- **Statement A:** `AE-1.8.9\PORTING\evidence\slice3a_summary.txt` §"IMPLEMENTATION NOTES": "Cables use a TESR (blockMultiA render type 2) because 1.8.9 cannot dispatch ISBRH per metadata."
- **Statement B:** Same file §"6. CLIENT FIX 1 - BAKED MODELS": "Removed RenderCable, RenderController and TESRRenderHelper; removed the ClientRegistry bindings and the render type 2."
- **Why conflict:** TESR approach vs its removal (in-file supersession, not banner-marked at the first statement).
- **Investigation:** Confirm the baked-model fix is final.
- **Severity:** DOC-QUALITY / BLOCK-VERIFICATION.

#### CONFLICT-136 — Slice-5 summary self-supersession vs file status
- **Statement A:** `AE-1.8.9\PORTING\evidence\slice5_summary.txt`: "Status: CODE DONE / CLIENT-VERIFIED-PENDING".
- **Statement B:** Same file: "NOTE: this file records the first slice-5 build. Client fix 1 supersedes it".
- **Why conflict:** Status vs self-declared supersession.
- **Investigation:** Confirm current slice-5 status.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-137 — Source version naming
- **Statement A:** Task framing / inventory describes `ae1\port-1.7.10` as "AE1 1.7.10 port".
- **Statement B:** `ae1\port-1.7.10\PORTING\PORTING_STATUS.md` H1 "AE1 1.6.4 -> 1.7.10"; `STATE.md` H1 "(1.6.4 / rv14.finale3) -> 1.7.10".
- **Why conflict:** Described as a 1.7.10 port but the source is 1.6.4 (target 1.7.10).
- **Investigation:** Confirm the source/target pair.
- **Severity:** PROVENANCE.

#### CONFLICT-138 — Client verification of Phase 0
- **Statement A:** `STATE.md` "Phase gate table": "0 Preflight | **PASSED** (client row user-deferred)".
- **Statement B:** `TEST_MATRIX.md` H2 "Client rows and status": "Phase 0 scaffold reaches main menu | UNVERIFIED-CLIENT (user)".
- **Why conflict:** PASSED vs UNVERIFIED-CLIENT.
- **Investigation:** Confirm whether the client row was ever verified.
- **Severity:** BLOCK-VERIFICATION.

---

## 1.20 AE1 1.7.10
*AE1 1.6.4 → 1.7.10. Files under `ae1\port-1.7.10\PORTING\`.*

#### CONFLICT-139 — Slice 2–9 status
- **Statement A:** `PORTING_STATUS.md` §Not started (lines 23–24): "Slices 2-9 (registries/gameplay/storage/GUIs/crafting/spatial/recipes)."
- **Statement B:** `STATE.md` §Slice 3 (line 77): "Slice 3 (deployed, server-verified)" and §Phase gate (line 14): "slice 2 quartz/multi-block/items code-complete and SERVER-VERIFIED".
- **Why conflict:** Not started vs deployed/server-verified.
- **Investigation:** Reconcile `PORTING_STATUS.md` with `STATE.md`.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-140 — Phase 0 smoke status
- **Statement A:** `PORTING_STATUS.md` §In progress (line 13): "Phase 0 dedicated smoke evidence (two runs, same world)."
- **Statement B:** `STATE.md` §Phase gate (line 10): Phase 0 "**PASSED** ... dedicated smoke PASS (2 runs, same world)".
- **Why conflict:** In progress vs passed.
- **Investigation:** Reconcile.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-141 — Slice-3 artifact hash
- **Statement A:** `STATE.md` §Slice 3 (lines 89–92): "Artifact SHA-256 `d56e03a7...` after client crash fix 3-1 ... Prism copy hash matches."
- **Statement B:** `evidence\slice3_artifact.txt`: "sha256=d229f08fe576ec55dd8fb45af45e9b51a702b4bf2db6a5dbc40a7816d451bbf9"; `TEST_MATRIX.md` §Slice 3 (line 84) cites `evidence/slice3_build1.txt`; `PORTING_LOG.md` §Slice 3 (line 99) SHA `d229f08f...`, then fix 3-1 `d56e03a7...`, 3-2 `af78fbe7...`, 3-3 `88e7f8a4...`.
- **Why conflict:** STATE labels `d56e03a7` as *the* slice-3 artifact; evidence records `d229f08f` for slice 3.
- **Investigation:** Confirm which hash corresponds to which build.
- **Severity:** PROVENANCE / count.

#### CONFLICT-142 — Ledger summary vs per-row statuses (stub terminology)
- **Statement A:** `FEATURE_LEDGER.md` §Summary (line 10): strategy counts "| 547 | 55 | 199 | 293 | 450 | 18 | 29 | 50 |" (port 450, adapt 18, reimplement 29, stub 50).
- **Statement B:** Status column parse shows only `SERVER-VERIFIED` (43) and `NOT-STARTED` (504); **no row carries status `STUBBED`**, though 50 rows use strategy `stub` (a different axis); docs describe integrations as "stubbed" — terminology collision.
- **Why conflict:** "stub" as strategy vs "stubbed" as status/description.
- **Investigation:** Clarify the two axes in the ledger.
- **Severity:** DOC-QUALITY / count.

#### CONFLICT-143 — Known bugs: none vs crashes recorded
- **Statement A:** `PORTING_STATUS.md` §Known bugs (line 29): "None yet in the port; the scaffold has no gameplay behaviour."
- **Statement B:** `PORTING_LOG.md` records multiple client/server crashes and fixes (sections 3-1/3-2/3-3).
- **Why conflict:** None vs multiple crashes.
- **Investigation:** Reconcile with the log.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-144 — Slice-3 state completeness (predates fixes)
- **Statement A:** `STATE.md` ends slice 3 at fix 3-1 (`d56e03a7`, line 90) and §Next action is "User client test of slice 3".
- **Statement B:** `PORTING_LOG.md` records fixes 3-2 (`af78fbe7`) and 3-3 (`88e7f8a4`) after that artifact.
- **Why conflict:** STATE appears to predate the later fixes.
- **Investigation:** Re-read the log tail; update STATE.
- **Severity:** status-date / DOC-QUALITY.

---

## 1.21 Logistics Pipes
*LP 1.5.2 → 1.8.9. Plan only. Files under `lp\`.*

#### CONFLICT-145 — Integration status: dropped vs per-proxy recommendations
- **Statement A:** `LP_1.8.9_PORT_DELTA.md` §4 (lines 179–181): "**DECISION (confirmed): every optional-mod integration is dropped.** Only BuildCraft and LP itself remain."
- **Statement B:** §4 table (lines 183–194) still lists per-proxy recommendations "port with **S1/S3**", "verify, then port", "port alongside your IC2C", etc.
- **Why conflict:** Dropped vs port-recommendations.
- **Investigation:** Reconcile §4 narrative with its table.
- **Severity:** DOC-QUALITY / scope.

#### CONFLICT-146 — Documented count arithmetic
- **Statement A:** §10.3 (line 335): "Run total removed: **~80 files** ... Source drops **628 → ~548**."
- **Statement B:** The enumerated buckets in §10.1 (17) + §10.2 (lists 1+6+6+3+2+2+5+2+2) + §10.3 (28 dummy + 8 asm) do not arithmetically total 80 as written (the doc itself notes "− 2 edited" and "5 module/pipe/gui families counted above").
- **Why conflict:** Stated total vs sum of buckets.
- **Investigation:** Recompute the removal count.
- **Severity:** count / DOC-QUALITY.

---

## 1.22 Tinkers' Construct + Mantle
*TCon 1.7.10 mod `1.8.8` (Forge 10.13.3.1399) + Mantle 1.7.10 `0.3.2` → 1.8.9. File `tinkers construct\BACKPORT_STATUS.md`.*

#### CONFLICT-147 — Feature status vs "In Progress"/"Investigation"
- **Statement A:** `BACKPORT_STATUS.md` §In Progress (lines 53–55): "Startup/baseline only. No code modified. No feature work started."
- **Statement B:** §Current Feature (line 43): "Status: implemented, compiled, deployed."; §Investigation (lines 59–64): "Baseline only (first session) ... No feature investigation yet." then documents "Feature 1 ... status: IMPLEMENTED"; §Completed Features (line 51): "**(none — first feature in test)**".
- **Why conflict:** "No feature work started" vs "implemented/deployed"; "Completed (none)" vs deployed feature.
- **Investigation:** Reconcile the In Progress/Investigation baseline text with the status sections.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-148 — Mantle Maven dependency
- **Statement A:** §Investigation (lines 192–200): "Local Maven (required wiring ...)" and "TCon `build.gradle` lists `mavenLocal()` FIRST so the backport wins over remote upstream."
- **Statement B:** Same paragraph (line 199) and §Mantle embedding (lines 204–221): "SUPERSEDED ... the Mantle Maven dependency is removed; TCon builds standalone."
- **Why conflict:** Maven required vs superseded/removed.
- **Investigation:** Confirm final build wiring. Extraction `06_energy_capabilities_compat.md` §Limitations notes it self-contradicts.
- **Severity:** BLOCK-CORRECTNESS / PROVENANCE.

#### CONFLICT-149 — Mantle tree existence
- **Statement A:** §Source trees (lines 17–22) lists `Mantle-1.7.10\` (89 java) and marks `Mantle-1.8.9\` as "**DELETED**".
- **Statement B:** §Files Changed (lines 234–248) reports edits to "Mantle-1.8.9: `src/.../CraftingItem.java` (new), `build.gradle`" — i.e., the deleted tree is still cited as edited.
- **Why conflict:** Deleted vs edited.
- **Investigation:** List the Mantle tree contents.
- **Severity:** PROVENANCE / DOC-QUALITY.

---

## 1.23 brainstorming (Rust 1.8.9 reimplementation)
*From-scratch Rust reimplementation of MC 1.8.9 (worldgen + perf). Files under `brainstorming\`.*

#### CONFLICT-150 — Horizon commit hash
- **Statement A:** `plan.md` §14: "a shallow sparse clone of these paths is at **`vendor/horizon`** (commit `0e5055d`, gitignored)."
- **Statement B:** `docs\horizon-reuse.md`: "**Commit taken:** `2f8e8b7` (2026-11-21)."; `handoff.md` `## Environment`: "`vendor/horizon` (commit `2f8e8b7`, LGPL, gitignored)".
- **Why conflict:** Two different commit hashes.
- **Investigation:** Confirm the actual `vendor/horizon` commit.
- **Severity:** PROVENANCE.

#### CONFLICT-151 — Crate count / membership
- **Statement A:** `README.md` §Status: "Workspace scaffolded (11 crates)".
- **Statement B:** `docs\ARCHITECTURE.md` `# Architecture (scaffold)` table lists **10** crates (no `mc-perf`); `handoff.md` `## Session log`, session 1: "scaffolded the 10-crate workspace".
- **Why conflict:** 11 vs 10 crates.
- **Investigation:** List the workspace members.
- **Severity:** count / DOC-QUALITY.

#### CONFLICT-152 — `math_parity` line count
- **Statement A:** `plan.md` §15: "`math_parity` green: 492 lines match".
- **Statement B:** `handoff.md` `## How to verify`: "`math_parity` 493 (incl. the full `SIN_TABLE` hash)".
- **Why conflict:** 492 vs 493.
- **Investigation:** Re-run/inspect the harness.
- **Severity:** count.

#### CONFLICT-153 — Tools status
- **Statement A:** `tools\README.md`: "Not copied yet; M0 adapts them to our paths and jar layout."
- **Statement B:** `handoff.md` `## Session log` sessions 31/31b/31c: `tools\_parity_cache.py`, `tools\parity.py`, `tools\perf_baseline.py` described as already built/used.
- **Why conflict:** Not copied vs built/used.
- **Investigation:** Reconcile `tools/README.md` with the session log.
- **Severity:** DOC-QUALITY / status-date.

#### CONFLICT-154 — Oracle harness list / count
- **Statement A:** `oracle\README.md`: "so far: random_parity, noise_parity, noise_batch_parity, biome_layer_parity, terrain_parity, caves_parity, worldgen_parity, structures_parity, jhash_parity, loot_parity, mineshaft_placement_parity, temple_placement_parity, decoration_parity, math_parity." (14)
- **Statement B:** `README.md` §Status / `handoff.md` `## How to verify`: 19 harnesses (adds `monument_placement_parity`, `nether_placement_parity`, `village_placement_parity`, `stronghold_placement_parity`, `populate_parity`).
- **Why conflict:** 14 vs 19.
- **Investigation:** Enumerate harnesses on disk.
- **Severity:** count / DOC-QUALITY.

#### CONFLICT-155 — Horizon reuse taken vs not taken
- **Statement A:** `plan.md` §14 heading/§9: "Horizon Components to Reuse / Adapt"; §14.2 "Crates — take (medium depth)".
- **Statement B:** `docs\horizon-performance-reuse.md` §"Current reality": "We copy **no Horizon runtime code today**." (`plan.md` §14 line 265 also states "Today we reuse no Horizon runtime code yet.")
- **Why conflict:** "take" vs "copy no Horizon runtime code today".
- **Investigation:** Confirm current reuse status.
- **Severity:** PROVENANCE / DOC-QUALITY.

#### CONFLICT-156 — `worldgen` bug-for-bug vs "without implementation defects"
- **Statement A:** `plan.md` §16.3: "**Worldgen stays bug-for-bug** — same seed → same terrain (fixing a worldgen bug breaks seeds/saves/servers)."
- **Statement B:** `plan.md` §1: "a **superior 1.8.9** … **without the implementation defects**"; §16.1: "**Implementation defects** … **Always fix** (invisible)."
- **Why conflict:** Whether worldgen defects are fixable is asserted both ways.
- **Investigation:** Extraction `11_worldgen_determinism_traps.md` WORLDGEN-008 records it as an unresolved policy tension; define a single policy.
- **Severity:** BLOCK-CORRECTNESS (determinism policy).

#### CONFLICT-157 — `worldgen_seed` gate timing
- **Statement A:** `plan.md` §11 "Gate C — `worldgen_seed` (first meaningful milestone)" describes it as the Day/Week-2 milestone.
- **Statement B:** `handoff.md` `## At a glance`: M1 `worldgen_seed` still "in progress" (session 32), with residuals.
- **Why conflict:** Planned early milestone vs still in progress.
- **Investigation:** Compare roadmap intent with actual status (not resolved).
- **Severity:** status-date / DOC-QUALITY.

---
---

# PART 2 — CROSS-CUTTING CONFLICTS (span copies / categories)

## 2.1 Competing ports & cross-copy authority

#### CONFLICT-158 — Refined Storage: which tree/repo is authoritative
- **Statement A:** Tree A source "Refined Storage 0.7.19 (1.9.4 → 1.8.9)", repo `github.com/Wasad12/RefinedStorage-1.8.9 (master)`.
- **Statement B:** Tree B source "1.4.21 on MC 1.11.2", branch `main` tracks `github Wasad12/RefinedStorageUnofficial`.
- **Why conflict:** Same target (MC 1.8.9 "Refined Storage"), two independent codebases/sources/repos; no doc names the authority.
- **Investigation:** Confirm which repository/branch is authoritative; do not merge. (Also per-mod CONFLICT-103/110.)
- **Severity:** PROVENANCE (BLOCK-DISTRIBUTION if shipped).

#### CONFLICT-159 — Thermal Expansion: classic vs archive authoritative
- **Statement A:** Copy A TE 2.4.6.0 / CoFH 1.5.2.5 (1.5.2-based); Copy B TE 4.1.5 (1.7.10-based).
- **Statement B:** Both target MC 1.8.9 with independent status; no arbitration doc.
- **Why conflict:** Two versions claim the same mod identity; CONFLICT-127/128.
- **Investigation:** Record which is authoritative and why.
- **Severity:** PROVENANCE.

#### CONFLICT-160 — IC2 Classic 1.7.10 vs 1.10.2 authority
- **Statement A:** `ic2 classic\` ports 1.7.10 (JAR 1.2.6) → 1.8.9.
- **Statement B:** `porting ic2c to 1.8.9 project\` ports 1.10.2 (v2.6.800) → 1.8.9 (also serves as "reference/authority" for the 1.7.10 line's `RENDERING_MIGRATION.md`).
- **Why conflict:** Two independent ports share lessons but no cross-reference justifies using one as the other's authority.
- **Investigation:** Name the authoritative port per line; verify the "reference" claim.
- **Severity:** PROVENANCE (also CONFLICT-162).

#### CONFLICT-161 — Archive vs live snapshot: `archive\ic2 classic\`
- **Statement A:** `archive\ic2 classic\` looks live (same filenames/headings).
- **Statement B:** Appendix B (05/07 inventory): it is a **byte-identical snapshot** of `ic2 classic\` except `PORTING_LOG.md` (archive 142,706 B / live 147,445 B) and `KNOWN_ISSUES.md` (archive 31,769 B / live 32,549 B) — live is newer.
- **Why conflict:** An archive copy is not labelled as an archive; it can be mistaken for the live tree.
- **Investigation:** Add a snapshot banner/index (no edit here); confirm which is current.
- **Severity:** PROVENANCE.

#### CONFLICT-162 — Cross-project TESR/baked claim (IC2)
- **Statement A:** `ic2 classic\RENDERING_MIGRATION.md` line 6–8: "Reference (authority): `...\porting ic2c to 1.8.9 project` ... Verified: it has **zero** `bindTileEntitySpecialRenderer` calls."
- **Statement B:** `porting ic2c to 1.8.9 project\PORTING\RENDERING.md` §Strategy summary: "Machines/generators with moving parts, lights, animated gauges | TESR | **TESR** (`ClientRegistry.bindTileEntitySpecialRenderer`)".
- **Why conflict:** "zero bindTileEntitySpecialRenderer" vs "machines = TESR (bindTileEntitySpecialRenderer)".
- **Investigation:** Open both RENDERING docs; confirm which backport is the authority.
- **Severity:** BLOCK-CORRECTNESS / PROVENANCE.

## 2.2 Verification-state conflicts ("user-verified" vs "pending"; "PORT DONE" vs "AWAITING")

#### CONFLICT-163 — Cross-mod "user-verified" inflation vs pending
- **Statement A (claimed user-verified):** Extra Utilities `PORTING_STATUS.md` "All user-verified in game."; Baubles `PORTING_STATUS.md` "PORT DONE"; Friendly Chests `PORT_STATUS.md` "ALL CHECKS PASSED"; Refined Storage A "COMPLETE, user-verified"; OpenBlocks "no open problems"; JEI `FEATURE_LEDGER.md` "client-verified by user".
- **Statement B (pending/untested):** Extra Utilities `FEATURES.md` "committed, unverified" + `PORTING_LOG.md` M12/M13 "PENDING"; Baubles `PORTING_LOG.md` M3a/M3b "AWAITING USER TEST"; Friendly Chests `PORT_STATUS.md` "awaiting user runtime test"; JEI `TEST_MATRIX.md` all rows "untested"; OpenBlocks `KNOWN_ISSUES.md` #8 "not user-verified"; RS A per-milestone "gameplay test pending".
- **Why conflict:** The corpus asserts both a verified completion and an outstanding user test for the same features.
- **Investigation:** Enumerate every `USER-ATTESTED`/`CONTESTED` completion and run reproducible checks (inventory §8.3 item 8). Per-mod: CONFLICT-010/012, 016, 026, 041, 060, 069, 079, 095, 105, 113, 115, 123, 138.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-164 — Port status vs per-slice gates inside single projects
- **Statement A:** Project-level "PORT DONE"/"COMPLETE" banners.
- **Statement B:** Slice/milestone gates still open (RS A six milestones; BuildCraft slice 13/14; IC2 M12; AE1 client rows).
- **Why conflict:** A project cannot be complete while its own gated slices are open.
- **Investigation:** Adopt a single status vocabulary with evidence links (inventory §8.1 item 2).
- **Severity:** BLOCK-VERIFICATION.

## 2.3 Count / hash conflicts

#### CONFLICT-165 — Count conflicts across the corpus
- **Refined Storage messages:** 17 vs 19 (CONFLICT-103).
- **JEI AT entries:** 6 vs 7 (CONFLICT-056).
- **Extra Utilities remaining files:** ~430 vs ~450 vs 484, actual 527 (CONFLICT-061).
- **BuildCraft API delta:** "464-class … NOT STARTED" vs "complete" (CONFLICT-050).
- **Mekanism P0 fixes:** 4 vs nine (CONFLICT-070).
- **Thermal B bars:** 16 vs "bars 20–25" (CONFLICT-122).
- **AE1 class/size:** 203/415,086 vs 213/441,981 (CONFLICT-129).
- **brainstorming crates:** 11 vs 10 (CONFLICT-151); harnesses 14 vs 19 (CONFLICT-154); `math_parity` 492 vs 493 (CONFLICT-152).
- **LP files removed:** "~80" vs buckets (CONFLICT-146).
- **Why conflict:** Multiple documents give incompatible counts for the same artifact.
- **Investigation:** Re-count from disk/artifacts or regenerate the evidence index (inventory §8.3 item 9).
- **Severity:** count / BLOCK-VERIFICATION.

#### CONFLICT-166 — Deployed jar / hash conflicts
- **IC2 1.7.10 last deployed:** `B3850939` vs `12190A73` (CONFLICT-037).
- **IC2 1.7.10 M10 jar:** `B6D5849F` vs `B3850939` (CONFLICT-036).
- **AE1 1.8.9:** `42D60FBD` vs `6C0444BD` vs README `B9B822E9` (CONFLICT-129/131).
- **AE1 1.7.10 slice 3:** `d56e03a7` vs `d229f08f` (CONFLICT-141).
- **RS B:** at least eight successive SHA256 in one section (CONFLICT-108).
- **OpenBlocks:** 581,416 vs 581,390 bytes (CONFLICT-094).
- **Actually Additions:** r28 vs r31 (CONFLICT-008).
- **Why conflict:** "current/deployed" jar is represented by different hashes/sizes.
- **Investigation:** Confirm the actual deployed artifact per mod (inventory §8.1/§8.3; extraction BUILD-016/BUILD-020).
- **Severity:** PROVENANCE / BLOCK-VERIFICATION.

## 2.4 Status-date conflicts and stale headers

#### CONFLICT-167 — Dated "CURRENT"/"Last updated" headers on superseded content
- **Statement A:** Headers asserting currency: DartCraft `PORTING_STATUS.md` "(2026-10-04)" with 2026-11-30/12-03 content (CONFLICT-033); Mekanism `STATE.md` "Last updated: 2026-11-14" with later fixes (CONFLICT-073); Thermal A `STATE.md` "Last updated: 2026-11-20" with a 2026-11-30 closure (CONFLICT-115); IC2 `PORTING_STATUS.md`/`HANDOFF.md` "CURRENT" blocks (CONFLICT-038/039); OpenBlocks `## Open` sections marked resolved elsewhere (CONFLICT-092/093); AE1 `STATE.md` resume checklist (CONFLICT-131/144).
- **Statement B:** The body/other docs record later events that the header does not reflect.
- **Why conflict:** A stale header implies a false current state.
- **Investigation:** Re-stamp or add `SUPERSEDED — see …` banners (inventory §8.1 item 1).
- **Severity:** DOC-QUALITY → BLOCK-VERIFICATION when consumed as status.

#### CONFLICT-168 — Apparent resets in append-only logs (competing "current" baselines)
- **Statement A:** Historical baselines retained in logs (e.g. brainstorming session entries "10-crate"/"73 total"/"115 total"; RS A two `## M01` blocks; RS B STATE vs PORTING_STATUS).
- **Statement B:** Current counts differ.
- **Why conflict:** Append-only history encodes superseded baselines without a pointer, which read as competing current state.
- **Investigation:** Keep a single current-baseline pointer; do not delete history (inventory §6.1 item 12).
- **Severity:** DOC-QUALITY.

## 2.5 Missing-evidence conflicts (docs citing absent files)

#### CONFLICT-169 — Dangling evidence references
- **Statement A:** Docs cite evidence paths: Actually Additions `evidence/smoke-server-last.log` (CONFLICT-004); Thermal A `TEST_MATRIX.md` `.ps1`/`.log` files absent (only `.txt` present); AE1 `TEST_MATRIX.md`/`FINAL_REPORT.md` cite `slice2_smoke.txt`, `slice3_smoke.txt`, `artifact_*.txt`, `*_registry/nbt/behaviour/packets/logaudit/world.txt`, `client_*` that do not exist (lp-tinkers-ae1 §Executive item 7); JEI release-jar Prism test not done (CONFLICT-059).
- **Statement B:** The referenced files are absent on disk.
- **Why conflict:** A citation to an absent artifact cannot support the claim.
- **Investigation:** Regenerate or amend the evidence index; add a validator that fails on dangling paths (inventory §8.1 item 3; §8.3 item 9).
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-170 — Cited-but-unavailable tooling/source trees
- **Statement A:** Extraction `01_build_toolchain_reobf.md` §Open Questions 8: AE1 `tools\build_verify.ps1` / `smoke_server.ps1` / `deploy_to_prism.ps1` are cited by `_audit\ae1-189.md`.
- **Statement B:** The `AE-1.8.9\PORTING\` tree is not present in the audited workspace; contents/pass criteria could not be verified.
- **Why conflict:** Cited tooling cannot be inspected.
- **Investigation:** Locate the AE1 port tree or mark the citation unresolvable.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-171 — OpenBlocks references deleted model files
- **Statement A:** `ARCHITECTURE.md` → `### Fan` retains the first render-path description and references `FanBlockModel`, `FanRenderState`, `fan.json`/`fan_frame.json`/`fan_blades.json`.
- **Statement B:** The 1.8.X approach replaced it; the referenced files are deleted.
- **Why conflict:** A doc cites artifacts no longer present.
- **Investigation:** Confirm file deletion; banner the obsolete description.
- **Severity:** DOC-QUALITY / missing-evidence.

## 2.6 Contradictions noted inside extraction records

#### CONFLICT-172 — `clean` semantics contradiction (extraction)
- **Statement A:** "IC2 Classic `KNOWN_ISSUES.md` §Build hygiene says 'run `clean` + full `build`' before every deploy"; Refined Storage's fix says "`gradlew clean` + `build` + EXPLICIT `reobfJar`".
- **Statement B:** "ActuallyAdditions, Thermal Expansion, BuildCraft, Friendly Chests forbid bare `gradlew clean` (it destroys `build/tmp/recompileMc`)."
- **Why conflict:** Whether `clean` is safe is unresolved.
- **Investigation:** Determine whether IC2's "clean" means `gradlew clean` or manual build-dir deletion. — `staging\extractions\01_build_toolchain_reobf.md` §Open Questions 3.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-173 — RF/cofh classpath collision (extraction)
- **Statement A:** "Refined Storage TREE B proved AA's newer cofh RF (`1.8.9R1.2.0B1`) wins the classpath alphabetically and removed `setCapacity(int)`".
- **Statement B:** "TREE A's `ASSUMPTIONS.md` says 'the earlier "classpath collision" worry was unfounded'."
- **Why conflict:** Opposite conclusions about the same mechanism.
- **Investigation:** Reproduce with AA present. — `staging\extractions\01_build_toolchain_reobf.md` §Open Questions 6; `06_energy_capabilities_compat.md` §Open Questions.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-174 — ForgeGradle version string drift (extraction)
- **Statement A:** "Refined Storage build-proof says 'ForgeGradle 2.1.3'".
- **Statement B:** "JEI/other docs say 'ForgeGradle 2.1'/'2.1-SNAPSHOT'."
- **Why conflict:** Whether the sub-version changes reobf behaviour is not established.
- **Investigation:** Pin and confirm the actual ForgeGradle version. — `staging\extractions\01_build_toolchain_reobf.md` §Open Questions 7.
- **Severity:** BLOCK-CORRECTNESS / PROVENANCE.

#### CONFLICT-175 — `setupDecompWorkspace` policy (extraction)
- **Statement A:** "Forbidden in most ports".
- **Statement B:** "Friendly Chests ran `setupDecompWorkspace --offline: BUILD SUCCESSFUL (8m53s)` and JEI ran it offline with 'zero downloads'."
- **Why conflict:** Whether it is safe when MC sources are present or absent is not reconciled.
- **Investigation:** Determine the safe condition. — `staging\extractions\01_build_toolchain_reobf.md` §Open Questions 4.
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-176 — Mixin refmap format / load-bearing note (extraction)
- **Statement A:** "CleanMix 0.7.2 rejects classic refmaps, yet 1.10.2-era Mixin setups use them."
- **Statement B:** "The docs also retain a contradictory 'refmap field entry is load-bearing' note."
- **Why conflict:** Which Mixin/CleanMix versions accept which format is not established.
- **Investigation:** Test against CleanMix 0.7.2. — `staging\extractions\08_mixins_asm_at.md` §Open Questions 2 (cf. CONFLICT-083).
- **Severity:** BLOCK-CORRECTNESS.

#### CONFLICT-177 — TE energy-bar count (extraction)
- **Statement A:** "Thermal Expansion's own docs contradict the total bar count (16 vs 'bars 20–25')".
- **Statement B:** "only the capacity-first 16-bit split is consistent across sources."
- **Why conflict:** Which bar map is authoritative.
- **Investigation:** Enumerate the live bar map. — `staging\extractions\12_vanilla_api_traps.md` API-012 (cf. CONFLICT-122).
- **Severity:** count / BLOCK-VERIFICATION.

#### CONFLICT-178 — Actually Additions FMLMissingMappings rename (extraction)
- **Statement A:** "one set plans a mass rename with `FMLMissingMappings` remaps".
- **Statement B:** "another (self-marked REVOKED) cancels the rename and therefore needs no remap table."
- **Why conflict:** Whether the rename happened at all is contradictory; no remap table content is quoted.
- **Investigation:** Confirm from source/registry. — `staging\extractions\07_tileentity_worlddata.md` TE-014 §Open Questions 5 (cf. CONFLICT-005/007).
- **Severity:** BLOCK-CORRECTNESS (world load).

#### CONFLICT-179 — StorageDrawers Tree A vs Tree B (extraction)
- **Statement A:** "Tree A `ARCHITECTURE.md` still says StorageDrawers was 'DROPPED'".
- **Statement B:** "`PORTING_LOG.md` M09 says restored"; "Tree B and Tree A disagree (Tree B dropped; Tree A restored). No cross-tree transfer."
- **Why conflict:** Two trees reach opposite integration postures.
- **Investigation:** Confirm each tree independently. — `staging\extractions\06_energy_capabilities_compat.md` COMPAT-002 §Limitations (cf. CONFLICT-104).
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-180 — Tinkers Mantle story (extraction)
- **Statement A:** "`BACKPORT_STATUS.md` §Investigation says Maven is required".
- **Statement B:** It is superseded by "Mantle embedding completed; standalone build" — self-contradicting.
- **Why conflict:** Maven required vs embedded standalone.
- **Investigation:** Confirm the final Mantle wiring. — `staging\extractions\06_energy_capabilities_compat.md` §Limitations (cf. CONFLICT-148).
- **Severity:** BLOCK-CORRECTNESS / PROVENANCE.

#### CONFLICT-181 — Extra Utilities three-way verification (extraction)
- **Statement A:** "`PORTING_LOG.md`/`PORTING_STATUS.md`" assert user verification.
- **Statement B:** "the audit records a three-way verification contradiction for later milestones"; "'committed, unverified' vs 'All user-verified' conflict ... is left unresolved."
- **Why conflict:** Same as CONFLICT-060, restated at extraction level.
- **Investigation:** Confirm the 2026-11-27 confirmation. — `staging\extractions\06_energy_capabilities_compat.md` §Limitations line 1230/1238.
- **Severity:** BLOCK-VERIFICATION.

#### CONFLICT-182 — Nested `AttachCapabilitiesEvent.Item` asymmetry (extraction)
- **Statement A:** "`ARCHITECTURE.md` §adaptations item 3 calls the nested-Item subscription 'provably never fires'".
- **Statement B:** "the log itself marks unresolved"; "Root cause of the nested-subscription asymmetry is explicitly unresolved."
- **Why conflict:** Provable vs unresolved (cf. CONFLICT-011).
- **Investigation:** Reproduce a probe. — `staging\extractions\04_registration_lifecycle_events.md` REG-012 §Limitations.
- **Severity:** BLOCK-CORRECTNESS.

---

## Summary Table

| Conflict | Mod | Type | Blocking? | Investigation |
|---|---|---|---|---|
| CONFLICT-001 | Actually Additions | Status | Verification | Compare `PORTING_STATUS.md` §Status vs `STATE.md`/`SLICE.md` |
| CONFLICT-002 | Actually Additions | Status/Phase | Verification | Reconcile `FINAL_REPORT.md` header vs `STATE.md` gate table |
| CONFLICT-003 | Actually Additions | Status | Verification | Check gate 0c client rows |
| CONFLICT-004 | Actually Additions | Evidence | Verification | Regenerate `smoke-server-last.log` |
| CONFLICT-005 | Actually Additions | Naming/save | Correctness | Determine current naming decision |
| CONFLICT-006 | Actually Additions | Doc | Doc-quality | Enumerate pending decisions |
| CONFLICT-007 | Actually Additions | Save-compat | Correctness | Confirm mission params / TE-014 |
| CONFLICT-008 | Actually Additions | Version/hash | Provenance | Confirm deployed jar r28 vs r31 |
| CONFLICT-009 | Actually Additions | Doc | Doc-quality | Search for `(BLOCKING)` markers |
| CONFLICT-010 | Baubles | Status | Verification | Reconcile PORT DONE vs AWAITING |
| CONFLICT-011 | Baubles | Mechanism | Correctness | Reproduce Item-attach probe (REG-012) |
| CONFLICT-012 | Baubles | Verification | Verification | Reconcile FEATURES intro vs rows |
| CONFLICT-013 | Baubles | Count/parity | Doc-quality | Confirm 8 slots / user directive |
| CONFLICT-014 | Baubles | API | Doc-quality | Check additive slot enum |
| CONFLICT-015 | Baubles | Doc | Doc-quality | Reconcile M4 remainder vs M3a |
| CONFLICT-016 | Friendly Chests | Status | Verification | Reconcile awaiting test vs ALL PASSED |
| CONFLICT-017 | Friendly Chests | Provenance | Provenance | Confirm test instance (6 vs 9) |
| CONFLICT-018 | Friendly Chests | Architecture | Verification | Open ARCHITECTURE §5 vs PORT_STATUS |
| CONFLICT-019 | Friendly Chests | Migration | Correctness | Read Session 8/9; confirm register bug |
| CONFLICT-020 | Friendly Chests | Verification | Correctness | Test correctFacing/shouldRefresh/StateMap |
| CONFLICT-021 | Friendly Chests | Scope | Correctness | Enumerate 1.8.9 ASM targets |
| CONFLICT-022 | DartCraft | Doc | Doc-quality | Confirm M01_FEASIBILITY.md exists |
| CONFLICT-023 | DartCraft | Commit | Provenance | Confirm `milestone 01` |
| CONFLICT-024 | DartCraft | Commit | Provenance | Confirm `milestone 02` |
| CONFLICT-025 | DartCraft | Commit/status | Provenance | Confirm `milestone 03` |
| CONFLICT-026 | DartCraft | Status | Verification | Reconcile PORTING_STATUS vs TESTING |
| CONFLICT-027 | DartCraft | Bug | Correctness | Open KNOWN_ISSUES #9 |
| CONFLICT-028 | DartCraft | Dependency | Provenance | Confirm BC API jar present |
| CONFLICT-029 | DartCraft | Dependency | Provenance | Read M12 §1 UPDATE |
| CONFLICT-030 | DartCraft | Commit | Provenance | Confirm `milestone 05` |
| CONFLICT-031 | DartCraft | Rendering | Verification | Open M08 UPDATE + DEVIATIONS #18 |
| CONFLICT-032 | DartCraft | Doc | Doc-quality | Reconcile KNOWN_ISSUES §Open labels |
| CONFLICT-033 | DartCraft | Status-date | Doc-quality | Re-stamp PORTING_STATUS header |
| CONFLICT-034 | DartCraft | Commit | Provenance | Confirm M08–M10 commits |
| CONFLICT-035 | IC2 Classic 1.7.10 | Status | Verification | Open KNOWN_ISSUES §M12 vs PORTING_STATUS |
| CONFLICT-036 | IC2 Classic 1.7.10 | Status/hash | Verification | Determine accepted polish build |
| CONFLICT-037 | IC2 Classic 1.7.10 | Hash | Provenance | Confirm deployed jar hash |
| CONFLICT-038 | IC2 Classic 1.7.10 | Status-date | Doc-quality | Refresh reading-order pointer |
| CONFLICT-039 | IC2 Classic 1.7.10 | Status | Verification | Identify CURRENT HANDOFF block |
| CONFLICT-040 | IC2 Classic 1.7.10 | Count/smoke | Verification | Inspect M12 run log |
| CONFLICT-041 | IC2 Classic 1.10.2 | Verification | Verification | Reconcile FEATURES vs TEST_MATRIX L-010/11 |
| CONFLICT-042 | IC2 Classic 1.10.2 | Verification | Verification | Reconcile ledger L-000 with gate |
| CONFLICT-043 | IC2 Classic 1.10.2 | Bug list | Verification | Reconcile bug register with hotfix table |
| CONFLICT-044 | BuildCraft | Status | Verification | Resolve complete vs slice 13 open |
| CONFLICT-045 | BuildCraft | Release | Verification/Provenance | Reconcile FINAL_REPORT vs slice 13/14 |
| CONFLICT-046 | BuildCraft | Status | Verification | Reconcile slice-13 docs |
| CONFLICT-047 | BuildCraft | Status | Verification | Open slice9gh_closure.txt |
| CONFLICT-048 | BuildCraft | Status | Verification | Reconcile ledger vs PORT_PLAN |
| CONFLICT-049 | BuildCraft | Status | Verification | Compare Phase 3 vs Next Move |
| CONFLICT-050 | BuildCraft | API/count | Verification | Reconcile Gate Status vs API_DELTA |
| CONFLICT-051 | BuildCraft | Toolchain | Doc-quality | Confirm authoritative README |
| CONFLICT-052 | BuildCraft | Verification | Verification | Confirm slice-7 user retest |
| CONFLICT-053 | JEI | API | Correctness | Verify `getRecipes()` in 1.8.9 registry |
| CONFLICT-054 | JEI | Build | Verification | Re-read compile logs |
| CONFLICT-055 | JEI | Verification | Verification | Confirm matrix vs ledger status |
| CONFLICT-056 | JEI | Count/AT | Verification | Open jei_at.cfg + server log |
| CONFLICT-057 | JEI | Verification | Verification | Confirm ASSUMPTIONS #3 update |
| CONFLICT-058 | JEI | Scope | Verification | Reconcile coverage vs slice-7 exclusion |
| CONFLICT-059 | JEI | Evidence | Verification | Confirm release-jar Prism test |
| CONFLICT-060 | Extra Utilities | Verification | Verification | Confirm 2026-11-27 confirmation; git e7bba42 |
| CONFLICT-061 | Extra Utilities | Count | Count | Re-count source tree |
| CONFLICT-062 | Extra Utilities | Rendering | Verification | Read M3f/M3g |
| CONFLICT-063 | Extra Utilities | Rendering | Correctness | Confirm drum roll (RENDER-014) |
| CONFLICT-064 | Extra Utilities | Rendering | Correctness | Confirm spike render path |
| CONFLICT-065 | Extra Utilities | Doc | Doc-quality | Enumerate SimpleNetworkWrapper uses |
| CONFLICT-066 | Extra Utilities | Doc | Doc-quality | Reconcile FEATURES classification |
| CONFLICT-067 | Mekanism | Evidence | Verification | Confirm asset-lint.ps1 exists |
| CONFLICT-068 | Mekanism | Feature | Doc-quality | Search `/mk version` command |
| CONFLICT-069 | Mekanism | Status | Verification | Reconcile PORTING_STATUS vs STATE |
| CONFLICT-070 | Mekanism | Count | Count | Recount P0 rows |
| CONFLICT-071 | Mekanism | Doc | Doc-quality | Confirm Development.md duplicate |
| CONFLICT-072 | Mekanism | Toolchain | Doc-quality | Confirm Gradle 2.7 wrapper |
| CONFLICT-073 | Mekanism | Status-date | Doc-quality | Re-stamp STATE header |
| CONFLICT-074 | Mekanism | Provenance | Verification | Confirm jar in crash report |
| CONFLICT-075 | Mekanism | Doc | Doc-quality | Split SOURCE_VERSION cell |
| CONFLICT-076 | offhand | Commit | Provenance | Confirm commits bd646e5/e7a0368 |
| CONFLICT-077 | offhand | Mixin/status | Correctness/Provenance | Inspect mixin source |
| CONFLICT-078 | offhand | Verification | Verification | Reconcile 1.9 authority status |
| CONFLICT-079 | offhand | Rendering | Verification | Confirm M5 rendering outcome |
| CONFLICT-080 | offhand | Status | Verification | Reconcile FEATURES vs PORTING_STATUS |
| CONFLICT-081 | offhand | Doc | Doc-quality | Open ITEM-005 |
| CONFLICT-082 | offhand | Doc | Doc-quality | Open GUI-002 |
| CONFLICT-083 | offhand | Mixin/refmap | Correctness | Open MIXIN-002/003 |
| CONFLICT-084 | 1.8.9fix | ASM/scope | Correctness | Open MIXIN-013 |
| CONFLICT-085 | 1.8.9fix | Doc | Doc-quality | Reconcile README vs CHANGELOG |
| CONFLICT-086 | 1.8.9fix | Release | Provenance | Confirm deployment |
| CONFLICT-087 | 1.8.9fix | Name | Provenance | Confirm current build name |
| CONFLICT-088 | 1.8.9fix | Feature | Verification | Read two 2026-09-19 checkpoints |
| CONFLICT-089 | 1.8.9fix | Verification | Verification | Confirm PotionShift live test |
| CONFLICT-090 | 1.8.9fix | Verification | Verification | Reconcile complete vs matrix unrun |
| CONFLICT-091 | 1.8.9fix | ASM | Doc-quality | Confirm coremod removal |
| CONFLICT-092 | OpenBlocks | Status | Doc-quality | Resolve ## Open vs ## Decided |
| CONFLICT-093 | OpenBlocks | Status | Doc-quality | Resolve ## Open vs KNOWN_ISSUES #2 |
| CONFLICT-094 | OpenBlocks | Hash | Provenance | Confirm deployed jar size/hash |
| CONFLICT-095 | OpenBlocks | Bug list | Verification | Reconcile problem register |
| CONFLICT-096 | OpenBlocks | Provenance | Provenance | Confirm last/known-good commit |
| CONFLICT-097 | OpenBlocks | Doc | Doc-quality | Deduplicate Next-action list |
| CONFLICT-098 | OpenBlocks | Doc | Doc-quality | Open MODEL-024 |
| CONFLICT-099 | OpenBlocks | Provenance | Provenance | Confirm user authorization |
| CONFLICT-100 | OpenBlocks | Provenance | Provenance | Confirm deploy instance |
| CONFLICT-101 | OpenBlocks | Provenance | Provenance | Confirm build vs runtime Forge |
| CONFLICT-102 | OpenBlocks | Verification | Verification | Read same-day entries |
| CONFLICT-103 | Refined Storage A | Count | Verification | Count registered messages |
| CONFLICT-104 | Refined Storage A | Integration | Verification | Open M09 |
| CONFLICT-105 | Refined Storage A | Status | Verification | Per-milestone gameplay tests |
| CONFLICT-106 | Refined Storage B | Commit | Provenance | Confirm commit 74194a5 |
| CONFLICT-107 | Refined Storage B | Status | Verification | Reconcile Not-started vs In-progress |
| CONFLICT-108 | Refined Storage B | Hash | Provenance | Confirm deployed jar |
| CONFLICT-109 | Refined Storage B | Integration | Verification | Confirm JEI soft-dep |
| CONFLICT-110 | Refined Storage A/B | Authority | Provenance | Confirm authoritative repo/branch |
| CONFLICT-111 | Refined Storage B | Verification | Verification | Close capabilities risk |
| CONFLICT-112 | Refined Storage B | Approval | Doc-quality | Confirm plan gate |
| CONFLICT-113 | Refined Storage B | Verification | Verification | Reconcile test pending vs verified |
| CONFLICT-114 | Refined Storage B | Decision | Doc-quality | Confirm energy decision |
| CONFLICT-115 | Thermal A | Status | Verification | Reconcile Next action vs Gate status |
| CONFLICT-116 | Thermal A | Rendering | Correctness | Confirm alpha-test mechanism |
| CONFLICT-117 | Thermal A | Rendering | Verification | Confirm CF1-2/CF1-3 |
| CONFLICT-118 | Thermal A | API | Doc-quality | Confirm package layout |
| CONFLICT-119 | Thermal A | Count/smoke | Verification | Re-read smoke summary |
| CONFLICT-120 | Thermal A | Verification | Verification | Reconcile FEATURES vs FEATURE_LEDGER |
| CONFLICT-121 | Thermal A/B | Provenance | Provenance | Confirm per-copy instance |
| CONFLICT-122 | Thermal B | Count | Verification | Recount live bar map (API-012) |
| CONFLICT-123 | Thermal B | Status | Verification | Confirm dynamo user test |
| CONFLICT-124 | Thermal B | Status-date | Doc-quality | Retire obsolete rule |
| CONFLICT-125 | Thermal B | Provenance | Provenance | Confirm deploy instance |
| CONFLICT-126 | Thermal B | Correctness | Correctness | Confirm shipped energy fix |
| CONFLICT-127 | Thermal A/B | Version | Provenance | Confirm copy authority |
| CONFLICT-128 | Thermal A/B | Provenance | Provenance | Record per-copy instance |
| CONFLICT-129 | AE1 1.8.9 | Count/hash | Count/Provenance | Confirm built artifact |
| CONFLICT-130 | AE1 1.8.9 | Verification | Verification | Confirm current fix level |
| CONFLICT-131 | AE1 1.8.9 | Hash | Provenance | Confirm deployed jar |
| CONFLICT-132 | AE1 1.8.9 | Count | Doc-quality | Keep one artifact line |
| CONFLICT-133 | AE1 1.8.9 | Status-date | Doc-quality | Update FINAL_REPORT |
| CONFLICT-134 | AE1 1.8.9 | Verification | Verification | Reconcile fix 3 vs 5 |
| CONFLICT-135 | AE1 1.8.9 | Rendering | Verification | Confirm baked fix final |
| CONFLICT-136 | AE1 1.8.9 | Status-date | Doc-quality | Confirm slice-5 status |
| CONFLICT-137 | AE1 1.8.9 / 1.7.10 | Version | Provenance | Confirm source/target pair |
| CONFLICT-138 | AE1 1.8.9 | Verification | Verification | Confirm Phase 0 client row |
| CONFLICT-139 | AE1 1.7.10 | Status | Verification | Reconcile PORTING_STATUS vs STATE |
| CONFLICT-140 | AE1 1.7.10 | Status | Verification | Reconcile Phase 0 smoke |
| CONFLICT-141 | AE1 1.7.10 | Hash | Provenance | Confirm slice-3 hash |
| CONFLICT-142 | AE1 1.7.10 | Count/terminology | Doc-quality | Clarify ledger axes |
| CONFLICT-143 | AE1 1.7.10 | Bug list | Verification | Reconcile known bugs vs log |
| CONFLICT-144 | AE1 1.7.10 | Status-date | Doc-quality | Update STATE |
| CONFLICT-145 | Logistics Pipes | Scope | Doc-quality | Reconcile §4 narrative vs table |
| CONFLICT-146 | Logistics Pipes | Count | Count | Recompute removal count |
| CONFLICT-147 | Tinkers | Status | Verification | Reconcile baseline vs status sections |
| CONFLICT-148 | Tinkers | Build/dep | Correctness/Provenance | Confirm Mantle wiring |
| CONFLICT-149 | Tinkers | Provenance | Provenance | List Mantle tree |
| CONFLICT-150 | brainstorming | Provenance | Provenance | Confirm vendor/horizon commit |
| CONFLICT-151 | brainstorming | Count | Doc-quality | List workspace crates |
| CONFLICT-152 | brainstorming | Count | Count | Inspect math_parity |
| CONFLICT-153 | brainstorming | Doc | Doc-quality | Reconcile tools README vs log |
| CONFLICT-154 | brainstorming | Count | Count | Enumerate harnesses |
| CONFLICT-155 | brainstorming | Provenance | Provenance | Confirm Horizon reuse status |
| CONFLICT-156 | brainstorming | Policy | Correctness | Define worldgen policy (WORLDGEN-008) |
| CONFLICT-157 | brainstorming | Status-date | Doc-quality | Compare roadmap vs status |
| CONFLICT-158 | Refined Storage A/B | Authority | Provenance | Confirm authoritative repo |
| CONFLICT-159 | Thermal A/B | Authority | Provenance | Confirm authoritative copy |
| CONFLICT-160 | IC2 1.7.10/1.10.2 | Authority | Provenance | Name authoritative port per line |
| CONFLICT-161 | IC2 archive/live | Provenance | Provenance | Label snapshot; confirm current |
| CONFLICT-162 | IC2 cross-project | Rendering/authority | Correctness/Provenance | Reconcile TESR claims |
| CONFLICT-163 | Cross-mod | Verification | Verification | Enumerate + run checks |
| CONFLICT-164 | Cross-mod | Status | Verification | Single status vocabulary |
| CONFLICT-165 | Cross-mod | Count | Count/Verification | Re-count / evidence index |
| CONFLICT-166 | Cross-mod | Hash | Provenance/Verification | Confirm deployed artifacts |
| CONFLICT-167 | Cross-mod | Status-date | Doc-quality | Banner stale headers |
| CONFLICT-168 | Cross-mod | Status-date | Doc-quality | Single current-baseline pointer |
| CONFLICT-169 | Cross-mod | Evidence | Verification | Regenerate/amend evidence index |
| CONFLICT-170 | AE1/cross | Evidence | Verification | Locate AE1 tooling tree |
| CONFLICT-171 | OpenBlocks | Evidence | Doc-quality | Confirm deleted model files |
| CONFLICT-172 | Cross (extraction) | Toolchain | Correctness | Resolve clean semantics |
| CONFLICT-173 | Cross (extraction) | Classpath | Correctness | Reproduce RF collision |
| CONFLICT-174 | Cross (extraction) | Toolchain | Correctness/Provenance | Pin ForgeGradle version |
| CONFLICT-175 | Cross (extraction) | Toolchain | Correctness | Define setupDecompWorkspace policy |
| CONFLICT-176 | Cross (extraction) | Mixin | Correctness | Test CleanMix refmap formats |
| CONFLICT-177 | Cross (extraction) | Count | Verification | Enumerate TE bar map |
| CONFLICT-178 | Cross (extraction) | Save-compat | Correctness | Confirm AA rename |
| CONFLICT-179 | Cross (extraction) | Integration | Verification | Confirm StorageDrawers per tree |
| CONFLICT-180 | Cross (extraction) | Build/dep | Correctness/Provenance | Confirm Tinkers Mantle wiring |
| CONFLICT-181 | Cross (extraction) | Verification | Verification | Confirm EU user verification |
| CONFLICT-182 | Cross (extraction) | Mechanism | Correctness | Reproduce Baubles attach probe |

---

## Investigation Needed (prioritised)

> Ordered by risk to correctness first, then verification, then provenance/distribution. None is resolved here.

### P0 — Correctness (does the port actually work?)
1. **CONFLICT-053** JEI `getRecipes()` present vs absent — verify against the 1.8.9 `BrewingRecipeRegistry`.
2. **CONFLICT-011 / CONFLICT-182** Baubles nested `AttachCapabilitiesEvent.Item` "provably never fires" vs "unresolved" — reproduce the probe.
3. **CONFLICT-019** Friendly Chests `register(Class)` migration never executed — confirm migration runs.
4. **CONFLICT-027** DartCraft infuser "no bug found" vs re-opened #9 — confirm the shipped fix.
5. **CONFLICT-084 / CONFLICT-091** 1.8.9fix "No ASM, no coremod" vs coremod exception — confirm all coremod code removed.
6. **CONFLICT-116 / CONFLICT-117** Thermal A "baked models cannot blend" and machine TESR-vs-baked — confirm final render path.
7. **CONFLICT-126** Thermal B energy fix: reflection vs `EnergyStorageAdv` — confirm the shipped fix.
8. **CONFLICT-156** brainstorming bug-for-bug worldgen vs "fix implementation defects" — define the determinism policy.
9. **CONFLICT-083 / CONFLICT-176** offhand refmap load-bearing vs SRG-direct refmap-less — confirm the shipped mixin config.
10. **CONFLICT-005 / CONFLICT-007 / CONFLICT-178** Actually Additions naming/save-compat rename — confirm the actual registry/save state.
11. **CONFLICT-077** offhand "No mixin code yet" vs 6 mixins applied — inspect the source.
12. **CONFLICT-162** IC2 cross-project "zero TESR binds" vs "machines = TESR" — reconcile against source.
13. **CONFLICT-172 / CONFLICT-173 / CONFLICT-174 / CONFLICT-175** toolchain contradictions (`clean`, RF classpath, ForgeGradle version, `setupDecompWorkspace`).

### P1 — Verification (can the port be signed off?)
14. **CONFLICT-163** cross-mod "user-verified" vs "pending" — enumerate and run reproducible user/client checks.
15. **CONFLICT-164** project "complete" vs open slices — establish one status per project.
16. **CONFLICT-010 / CONFLICT-012** Baubles PORT DONE vs AWAITING; "All user-verified" vs code-verified.
17. **CONFLICT-016** Friendly Chests "awaiting runtime test" vs "ALL CHECKS PASSED".
18. **CONFLICT-060 / CONFLICT-181** Extra Utilities M12/M13 three-way verification conflict.
19. **CONFLICT-055** JEI all rows untested vs client-verified.
20. **CONFLICT-067 / CONFLICT-069 / CONFLICT-074** Mekanism asset linter, deployment stage, crash-jar contradiction.
21. **CONFLICT-041 / CONFLICT-042 / CONFLICT-043** IC2 1.10.2 rendering-core / L-000 / hotfix contradictions.
22. **CONFLICT-105** Refined Storage A "Port complete" vs six gameplay tests pending.
23. **CONFLICT-138 / CONFLICT-139 / CONFLICT-140** AE1 Phase 0 client row; AE1 1.7.10 slice/phase status.
24. **CONFLICT-147** Tinkers feature "implemented" vs "no feature work started".
25. **CONFLICT-095 / CONFLICT-102** OpenBlocks no-open-problems vs #8; survival hand-hiding.
26. **CONFLICT-130 / CONFLICT-134** AE1 client retest fix-level contradiction.
27. **CONFLICT-169 / CONFLICT-170** dangling evidence references; AE1 tooling absent.
28. **CONFLICT-046 / CONFLICT-052** BuildCraft slice-13 deployed vs deferred; slice-7 retest.

### P2 — Provenance / distribution (which source/jar/repo ships?)
29. **CONFLICT-158** Refined Storage A vs B authoritative repo/branch.
30. **CONFLICT-159 / CONFLICT-127 / CONFLICT-128** Thermal classic vs archive authority/version/instance.
31. **CONFLICT-160 / CONFLICT-161** IC2 1.7.10 vs 1.10.2 authority; archive vs live snapshot.
32. **CONFLICT-166** deployed-jar hash conflicts (IC2, AE1, RS B, OpenBlocks, AA).
33. **CONFLICT-108 / CONFLICT-129 / CONFLICT-131 / CONFLICT-141** per-mod deployed artifact identity.
34. **CONFLICT-017 / CONFLICT-100 / CONFLICT-121 / CONFLICT-125** deploy instance conflicts (1.8.9, 1.8.9(1), 1.8.9(6), 1.8.9(9)).
35. **CONFLICT-004 / CONFLICT-059 / CONFLICT-171** missing evidence / deleted referenced files.
36. **CONFLICT-086 / CONFLICT-087** 1.8.9fix release/deploy name and state.
37. **CONFLICT-023–025 / CONFLICT-030 / CONFLICT-034 / CONFLICT-076 / CONFLICT-106** commit-state conflicts.

### P3 — Documentation quality (labels / dates / counts)
38. **CONFLICT-001–009, 022, 032, 033, 038, 051, 065–068, 071–075, 081, 085, 087, 092–098, 124, 133, 142, 144–146, 151–155, 157, 167, 168** stale headers, duplicated labels, count/terminology defects.
39. **CONFLICT-165** global count reconciliation; **CONFLICT-142** ledger-axis terminology.
40. **CONFLICT-006, 009** minor in-file inconsistencies.

---
*End of register. This file is the only artifact written; all source documents were read-only. No conflict was resolved, and no winner was selected.*
