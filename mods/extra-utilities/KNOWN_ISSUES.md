# KNOWN_ISSUES — Extra Utilities

> Documented issues as recorded; all are documentation claims unless tied to a log. Contradictions preserved, not resolved (`staging/07_DOCUMENTATION_CONFLICTS.md` §1.9). Evidence: `staging/_audit/extrautilities.md` §F/§G/§H/§M/§O/§P.

## Existing bugs
- `PORTING_STATUS.md` line 33: "**Known bugs: none open.**" (no bug-tracker/issue section exists in any doc — record as NOT STATED beyond the items below).
- **Preserved-but-not-fixed source quirks** (explicitly called out, per §5 policy):
  - `arrayContain` self-compare; `getMaxSlots` returns 1728 in both branches; `ItemSorter` self-comparisons — `PORTING_LOG.md` M2 §Preserved quirks line 168.
  - `itemSorter` missing-`return` quirk preserved verbatim — `PORTING_LOG.md` M1 line 60.
  - `getNerfVisor` quirk (both branches 1.0, preserved) — `PORTING_LOG.md` M11 line 952.
  - Ender-Lily "leaves drop at the ALTAR pos -- preserved bug" — `PORTING_LOG.md` M12 line 1055.
  - `ExtraUtils|Rain` / `XU|Flying` PlayerPersisted keys preserved — `PORTING_LOG.md` M9a/M14.
- **Deferred open verification (not stated as bugs but unresolved):** M12 "In-game verification PENDING user retest of all five fixes" (line 1242); M13 "In-game verification PENDING" (line 1288); M01 enderman/spawner live checks (lines 108–110) — `staging/_audit/extrautilities.md` §F.

## Known root causes
- **M01 missing-model magenta cube** → asset-domain mismatch `assets/extrautils/` ≠ modid `extrautilities` → moved to `assets/extrautilities/` — `PORTING_LOG.md` §Fix 2026-10-02 (`MODEL-010`).
- **M3 magenta mounting faces** → carrier cubes use `block/cube`, north = base sprite — `PORTING_LOG.md` M3c.
- **M3h held spikes upside-down** → third-person roll 0 → 170 — `PORTING_LOG.md` M3h (`RENDER-014`).
- **M3i dark inventory spikes** → item quads carry unshaded white (no per-quad diffuse opt-out in 1.8.9) — `PORTING_LOG.md` M3i (`RENDER-009`/`ITEM-016`).
- **M3j pick-block missingno** → register item models for metas 0–11 — `PORTING_LOG.md` M3j (`ITEM-017`).
- **M3k pick-block duplication** → canonical damage 0 `getPickBlock` — `PORTING_LOG.md` M3k (`API-008`).
- **M3l enchanted pick gives plain spike** → `getDescriptionPacket`/`onDataPacket` TE sync — `PORTING_LOG.md` M3l (`TE-004`).
- **M10a side-PNG white seams** → CUTOUT layer — `PORTING_LOG.md` M10a (`RENDER-015`).
- **M10d dark horizon at conveyor lip** → `isOpaqueCube`/`isFullCube` false — `PORTING_LOG.md` M10d.
- **M12 infinite ingot craft / missingno / registration regression / stale `registerItemVariants`** → fix rounds 1–9 — `PORTING_LOG.md` M12 (`MODEL-027`).
- **M14 wings never render** → re-home to a 1.8.9 render layer (because `RenderPlayerEvent.Specials.Post` is never posted in 1.8.9 forgeSrc) — `PORTING_LOG.md` M14 fix round 10.
- **M15 filled-drum-shows-empty / roll** → `builder.setQuadColored()` tint preservation; roll 170 — `PORTING_LOG.md` M15 fix rounds 11–13.
- **M3 tunnel shading** → "CLOSED as environmental" via pixel measurement; verdict later rejected by user (XU2 backport) — `PORTING_LOG.md` M3f/M3g (`CONFLICT-062`).
- Root cause of OpenBlocks-style empty-drop class of issue is not relevant here; EU drum persistence is documented as fixed (record `TE-011`).

## Failed fixes
- **M3 tunnel-shading "no defect" verdict** — experiment reverted, then user rejected the verdict and ordered the XU2 rendering backport (M3f → M3g) — `staging/_audit/extrautilities.md` §G/§P3.
- **`hasTileEntity` always true** — originally treated as a safe equivalence, later reverted as lower fidelity (M3 item 3 → M3b) — `staging/_audit/extrautilities.md` §O.
- **`getRenderType` −1 (TESR-only)** vs final `getRenderType` 3 — internal contradiction between M3 item 2 and M3b — `CONFLICT-064`.
- **M15 third-person roll round 12 dropped 170 → round 13 restored 170** — `CONFLICT-063`.
- **Recurring item-perspective transform failures** (M3h, M12 round 1, M15 rounds 11 & 13) and **baked vertex-colour overwrite** (M3i, M15 round 12) — `staging/_audit/extrautilities.md` §M.
- **Transparent-trim-on-SOLID** mistake documented twice (M4 fix, M10a fix) — §M.
- **Per-meta item-model registration** repeated (M3j, M12 round 4) — §M.

## Unresolved problems
- **M12/M13 verification** three-way conflict — `CONFLICT-060`; no later commit marks `e7bba42` verified.
- **Remaining count** 430 vs ~450 vs 484 (measured 527 `.java`) — `CONFLICT-061`.
- **Drum third-person roll 0 vs 170** — `CONFLICT-063` (`RENDER-014`).
- **Spike `getRenderType` −1 vs 3** — `CONFLICT-064`.
- **M3 shading verdict** — `CONFLICT-062`.
- **XU network "first and only" vs "second use"** — `CONFLICT-065` (DOC-QUALITY).
- **FEATURES "not ported by design" vs "not started"** — `CONFLICT-066`.
- **`sendUsePacket` dropped** — unverified assumption (`NET-006`); residual risk if client/server paths differ.
- **Standalone RF behaviour** asserted but not tested — `DEPENDENCIES.md` lines 5–10.
- **M01 enderman/spawner exemption** live verification — `staging/_audit/extrautilities.md` §H.
- **No dedicated-server test anywhere**; deployment identity is a jar SHA + "Prism copy hash matches" — §H.
- **`DEPENDENCIES.md` asset manifest is internally duplicated** (lines 21–22) — drift risk — `§L`/`§Q`.
