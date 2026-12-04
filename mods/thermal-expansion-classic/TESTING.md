# TESTING — Thermal Expansion (Copy A, "classic")

> Copy A: TE 2.4.6.0 + CoFH Core 1.5.2.5, MC 1.5.2 → 1.8.9. Source tree `thermal expansion classic\`.
> Audit `staging\_audit\thermal-expansion.md` §J. Status claims are separated from verification labels
> (`docs\core\VALIDATION_AND_TESTING.md` §2). No agent-run client test exists in the corpus.

## Build results
- Phase 0 toolchain gate: "build green; artifact verified"; jar 830,798 B, SHA256 `8C1582E6…` (`TEST_MATRIX.md` `P0.1`) — audit §J.
- Per-slice final jar hashes recorded (e.g. slice 6 final 1,062,806 B, SHA256 `4844538C…`) — `STATE.md` §Gate status; `PORTING_STATUS.md` §Completed.
- Build/deploy: one jar carries both mod containers; deploy target `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods`; verify the Prism hash — `HANDOFF.md` §Constraints; `PORT_PLAN.md` §Rules.
- **Verification label (per docs):** `BUILD_VERIFIED`.

## Runtime testing (client/server)
- **No agent-run client test exists** in the corpus; client results are `USER_ATTESTED` (user PrismLauncher rounds) — `staging\00` §3; `docs\core\VALIDATION_AND_TESTING.md` §2.
- Harness: scripted `runServer` server smokes with assertions; "Never `runClient`, `setupDecompWorkspace`, or `gradlew clean`" — `HANDOFF.md` §Constraints.
- Slice-by-slice user client verifications (as documented): Slice 1 (2026-11-15), Slice 2 (2026-11-16), Slice 3 (2026-11-16), Slice 4 (2026-11-20), Slice 5 (2026-11-20), Slice 6 (2026-11-30) — `PORTING_STATUS.md` §Completed.
- MJ interop: `mj_compat_smoke_summary.txt` `MJ_COMPAT_PASS=True` — audit §J.
- **Verification label:** `USER_ATTESTED`.
- Contradiction: `STATE.md` §Next action "awaiting the user's client test" vs §Gate status "PASS … slice 6 CLOSED" — `staging\07` CONFLICT-115; not resolved here.

## Dedicated server testing
- `TEST_MATRIX.md` results (all PASS unless noted): Phase 0 `P0.1`; slice 1 `S1.1`–`S1.17`; slice 2 `S2.1`–`S2.14` (incl. MJ interop); slice 3 `S3.1`–`S3.24`; slice 4 `S4.1`–`S4.14`; slice 5 `S5.1`–`S5.15`; slice 6 `S6.1`–`S6.15` — audit §J.
- Evidence summaries confirm: slice1 `sand_output_assert=True`, `exceptions=0`; slice2 same; slice3 both engines `sand_output_assert=True`; slice4 `block_placements=4`, `asserts_matched=6`; slice5 `block_placements=11`, `asserts_matched=10`; slice6 `block_placements=4`, `asserts_matched=7`; `mj_compat_smoke_summary.txt` `MJ_COMPAT_PASS=True` — audit §J.
- **Verification label:** `SERVER_VERIFIED` (per docs).

## Regression tests
- **NOT STATED** as a distinct regression suite. The `TEST_MATRIX.md` per-slice rows serve as the matrix; restart round-trips `S1.8`/`S2.5`/`S3.7` are recorded "PARTIAL (… full restart round-trip pending)" — audit §F/§J.

## Known testing gaps
- Cited `evidence\*.ps1`/`.log`/phase files are absent; only `.txt` summaries/commands present — audit §A/§Q.
- `TEST_MATRIX.md` `S1.7` (secondary-output chance) and `S3.16` (BuildCraft interop) are "NOT ASSERTED" — audit §F.
- Slice 6 smoke "expected 6" vs matched 7 unresolved — `staging\07` CONFLICT-119.
- No agent-run client test; visual results are `USER_ATTESTED` only — `staging\00` §3.
- Framework references: `docs\core\VALIDATION_AND_TESTING.md` §3/§4/§5/§7; `docs\core\PORTING_WORKFLOW.md` §8.
