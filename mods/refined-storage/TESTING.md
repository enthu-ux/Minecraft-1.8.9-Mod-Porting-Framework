# TESTING — Refined Storage (Tree A)

## Build results
- Per-milestone build evidence recorded inline in `PORTING_LOG.md`: `gradlew build --offline`, a reobf `javap` check, a jar SHA-256, and "Prism copy hash matches" (audit §J, §C). This is the strongest evidence in the tree.
- One recorded build hash: M07 offline build GREEN, jar SHA-256 `11DF3A0227BFC2BDF9CF2D1C4A88F380CBEF8BD0DF906843D0CC21D86B156F8E` (audit §J; extraction `06_energy_capabilities_compat.md` §COMPAT-004).
- Convention/label: `BUILD_VERIFIED` (`docs/core/VALIDATION_AND_TESTING.md` §2). Artifact identity is per-milestone; no single release hash is stated as current.

## Runtime testing (client/server)
- User-tested milestones (label `USER_ATTESTED`): M01 "user-tested PASS", M02 "user smoke PASS", M05 "user-tested", M08 "user-verified" (audit §D, §J).
- M03, M04, M06, M07, M09, M10: "build GREEN, deployed, **gameplay test pending**" (audit §D, §O.1). These remain `UNVERIFIED` at the gameplay level.
- No agent-run client test exists anywhere in the corpus (audit §0.2; `docs/core/VALIDATION_AND_TESTING.md` §5.4). The client ceiling here is `USER_ATTESTED`.

## Dedicated server testing
- NOT STATED. No `runServer` smoke log or dedicated-server boot record is cited for Tree A (audit §J; `staging/00_DOCUMENTATION_INVENTORY.md` §3 cross-cutting observation). Therefore server safety is not `SERVER_VERIFIED`.

## Regression tests
- No `TEST_MATRIX.md` exists for Tree A (`staging/00_DOCUMENTATION_INVENTORY.md` §6.2: "Refined Storage A: … no test matrix"). Regression evidence is the M08 "parity audit" (counts: 20 blocks, 10 items, 18 TEs, 17 messages, 17 GUI IDs, 218 classes) and the "final regression" in the M08 milestone (audit §D).
- No row-by-row regression matrix; specific regression results are NOT STATED.

## Known testing gaps
- No test matrix; no dedicated-server smoke; no reproducible client test artifact (audit §6.2, §J).
- Six of eleven milestones lack gameplay verification (M03/M04/M06/M07/M09/M10) (audit §O.1).
- Packet-count discrepancy unresolved (`UQ-BUILD-5`).
- Integration testing with optional mods (JEI, Storage Drawers) is documented only as build/deploy; no gameplay test is recorded (audit §J, `staging/06` `UQ-ENERGY-7`).
