# TESTING — Thermal Expansion (Copy B, "archive / Thermal Series")

> Copy B: TE 1.7.10R4.1.5 (4.1.5), MC 1.7.10 → 1.8.9. Source tree `archive\thermal series\`.
> Audit `staging\_audit\thermal-expansion.md` §J. Status claims are separated from verification labels
> (`docs\core\VALIDATION_AND_TESTING.md` §2). No agent-run client test exists in the corpus.

## Build results
- Build artifact: `build/libs/ThermalExpansion-1.8.9R0.1.0.jar` — `PORTING_STATUS.md` §10.
- `gradlew build` runs `reobfJar`; jar-content audit + hash before deploy — `PORTING_STATUS.md` §10; `SESSION_HANDOFF.md` header.
- **Verification label (per docs):** `BUILD_VERIFIED`.

## Runtime testing (client/server)
- **No agent-run client test exists** in the corpus; client results are `USER_ATTESTED`. User PrismLauncher game rounds are "PRIMARY evidence" — `SESSION_HANDOFF.md` §4/§6. Screenshots under `ThermalExpansion-1.8.9/run/screenshots/` — `RENDERING.md` header.
- `runClient` PARKED throughout (D7) — `SESSION_HANDOFF.md` §4.
- Documented user results: Pulverizer user-verified; NEI handler user-verified 2026-09-11; Energy Cells user-verified + committed 2026-10-24 (`2739ba6`); Dyanmo family pending user test loop — `PORTING_STATUS.md` §1–§3.
- `FIX_SUMMARY.md` energy GUI sync: user confirmed "it worked" (single-issue snapshot; no version/date) — `FIX_SUMMARY.md` §Verification; audit §Q.
- **Verification label:** `USER_ATTESTED`.

## Dedicated server testing
- Multiple "temp probe" dedicated-server runs, each deleted after the run — `PORTING_STATUS.md` §11:
  - Pulverizer 82/82; Furnace 21/21; Sawmill 30/30; Smelter 39/39; Crucible 51/51; Transposer 52/52; Precipitator/Extruder 68/68; Accumulator/Charger 43/43; Assembler/Insolator 80/80; Device 70/70.
- Reproduction gotchas recorded: "placed tiles tick naturally AND manually (2× speed — gate exact-math asserts to fixed N jobs)"; "bars tests need a FakePlayer-capturing listener" — `SESSION_HANDOFF.md` §6.
- **Verification label:** `SERVER_VERIFIED` (per docs).

## Regression tests
- **NOT STATED** as a distinct regression suite. The per-machine "temp probe" rounds above function as the regression evidence. No automated regression harness is documented.

## Known testing gaps
- Dynamo family "pending user test loop" — `PORTING_STATUS.md` §3; `staging\07` CONFLICT-123 (COMPLETE vs IMPLEMENTED).
- White-dot shimmer unresolved (documented-open) — `PORTING_STATUS.md` §5.
- No agent-run client test; client results are `USER_ATTESTED` only — `staging\00` §3.
- `FIX_SUMMARY.md` is a single-issue snapshot with no version or date — audit §Q.
- 5 runtime crash reports present but not referenced in prose — audit §F.
- Bar-count mismatch across docs (16 vs 20–25) leaves the GUI-sync test scope ambiguous — `staging\07` CONFLICT-122.
- Framework references: `docs\core\VALIDATION_AND_TESTING.md` §3/§4/§5/§7/§9; `docs\core\PORTING_WORKFLOW.md` §8.
