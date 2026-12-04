# TESTING — IC2 Classic (1.7.10 line)

Source of record: `ic2 classic\TESTING.md`, `scripts\evidence\smoke-*.txt`, `KNOWN_ISSUES.md`, `HANDOFF.md`, and audit `staging\_audit\ic2-classic.md` §J.1. Verification labels follow `docs\core\VALIDATION_AND_TESTING.md` §2: compile → `BUILD_VERIFIED`; server boot → `SERVER_VERIFIED`; user client report → `USER_ATTESTED`. **Status is reported separately from verification.**

## Build results
- Target/environment fixed: MC 1.8.9 + Forge 11.15.1.2318, `stable_22`, JDK 8 (`TESTING.md` §Environment; `TARGET_ENVIRONMENT.md` §2).
- Standard checklist of 10 items (`TESTING.md` §Standard checklist).
- Reobf gate: wide two-direction `javap` + MCP-name absence; smoke reports `[PASS] reobf SRG clean` (`smoke-20261130-115415.txt`; `BUILD-005`/`BUILD-006`).
- Evidence label for the above: `BUILD_VERIFIED`.

## Runtime testing (client/server)
- **The user is the client verifier; the assistant never runs the client** (`HANDOFF.md` §4 rule 4: "Never claim in-game verification you didn't do"). Therefore all client results are `USER_ATTESTED`.
- Parity method: expected values from `reference/decompiled-1.7.10/`; screenshot vs decompiled transform math (`TESTING.md` §Parity method).
- **M12 user test: deployed `3D159342…`, "USER TEST PENDING"** (`TESTING.md` §M12; `KNOWN_ISSUES.md` §M12). Not accepted.
- M09: documented "full M09 gameplay pass ... no new issues, M09 declared complete" (`TESTING.md` §M09; `KNOWN_ISSUES.md` §M09). Label `USER_ATTESTED`.
- M10: source docs conflict — `KNOWN_ISSUES.md` §M10 "user-tested ... ACCEPTED" vs `TESTING.md` §M10 "USER RETEST PENDING" (`staging\07` CONFLICT-036). Not resolved.

## Dedicated server testing
- Server smoke via `gradlew runServer` reaching `Done`; evidence files `ic2 classic\scripts\evidence\smoke-*.txt` (8 files, 2026-11-29/30).
- Representative checks (`smoke-20261130-115415.txt`): `[PASS] reobf SRG clean`; `[PASS] classes present classes=681`; `[PASS] no probe/test classes probe=0`; `[PASS] sounds present ogg=62`.
- M12 smoke result: "smoke Done (2.364s) AFTER deploy (M12 run 1 of 2)" (`KNOWN_ISSUES.md` §M12) — this is the contradictory half of "no smoke / 0 of 2 runs" (`staging\07` CONFLICT-040).
- Evidence label: `SERVER_VERIFIED` (boot only — never gameplay; `VALIDATION_AND_TESTING.md` §2).
- **Caveat recorded in the audit:** `staging\00_DOCUMENTATION_INVENTORY.md` §3 notes the 1.7.10 IC2 line is among mods whose server verification is scripted but which lacks a dedicated-server test entry in the master table; the per-port `TESTING.md`/evidence logs are the authoritative record.

## Regression tests
- No automated in-client regression harness is documented; parity relies on the user's manual checklist + screenshot comparison (`TESTING.md` §Parity method).
- Recurring regression classes guarded by ritual, not tests: stale MCP/MIXED reobf jars; texture-slice stride/up-row; JSON parent/display/stub errors; wrong bake registry name (`KNOWN_ISSUES.md`; audit §M).

## Known testing gaps
- M12 client test pending (`USER TEST PENDING`).
- M10 retest conflict unresolved.
- Many M04 behaviors remain untested (EU numbers, overvoltage, detector/splitter/transformer, foam, luminator light, hoppers, drops, MP sync) (`KNOWN_ISSUES.md` §M04).
- M13 is feasibility-only; no runtime test.
- M14/M15 not started — no tests.
- The `archive\ic2 classic\` snapshot is byte-identical except `PORTING_LOG.md`/`KNOWN_ISSUES.md`; its smoke evidence is the same set (`staging\00_DOCUMENTATION_INVENTORY.md` §2.3).

> Testing results describe evidence strength only. Completion is **not** claimed: M12 is pending, M13 is a verdict, M14/M15 not started (see `STATUS.md`). The corpus contains **no agent-run client test** (`staging\extractions\00_INDEX.md` §5).
