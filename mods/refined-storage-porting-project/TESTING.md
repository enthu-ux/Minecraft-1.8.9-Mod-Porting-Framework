# TESTING — Refined Storage (Tree B)

## Build results
- `evidence\build-proof.log`: "BUILD SUCCESSFUL / Total time: 16.382 secs" on ForgeGradle 2.1.3 (Phase-0 empty-mod build) (audit §J).
- Per-slice builds GREEN with explicit reobf and recorded jar SHA-256s; the reobf iron gate (clean → build → explicit `reobfJar` → boot → explicit `reobfJar` → byte-scan twice → deploy with no Gradle task between) is the standing procedure (audit §J, §N.1; `BUILD-002..007`).
- Recorded jar SHA-256s exist for multiple slices (e.g. grid shift-pull `361E7325C0A0ACAB1F23CDDDD4179C67CFFE1746E1EE3FDF5F721B8D2BF7B710`; JEI-restore build `CCDBF4FD231165619ED848D30D95DC19282242DBE88F87CE0C923EECB60AB0D4`) (audit §J; extraction `06`). Multiple superseding hashes make the *current* deployed identity unresolved (audit §P.6).
- Historical failure artifact: `refinedstorage-1.8.9\errlist.txt` — raw javac errors (e.g. `ItemStack.isEmpty()`, `FluidContainerRegistry`, `NONEXISTENT`); superseded by the later GREEN build (audit §F, §Q.10).
- Label: `BUILD_VERIFIED` (`docs/core/VALIDATION_AND_TESTING.md` §2).

## Runtime testing (client/server)
- Server: `evidence\server-boot.txt`: "[14:25:45] [main/INFO] [FML/]: Forge Mod Loader version 11.15.1.2318 for Minecraft 1.8.9 loading" (audit §J). Label: `SERVER_VERIFIED`.
- Client: `evidence\client-load.txt`: "Bar Finished: Loading took 20.835s" (plus texture/reload bars); user visually verified it running (audit §J). Label: `USER_ATTESTED`.
- Slice 1 evidence: `gradlew build` GREEN; jar 595 classes; Prism deploy SHA256 match True; user-verified "all blocks placeable, all items in creative tab, no missingno" (audit §J).
- Slices 3+4a+4b: numerous user-verified results (filter GUIs open, external storage, grid shift-click both ways, disks in hand) (audit §J). Conflict: `STATE.md` still says "user test pending" (audit §P.11).
- Slice 5: **statically verified only** — "verified statically (bake clean, TRSR math executed offline = sane placements, sync + smart paths confirmed in Forge sources)"; explicitly not in-game (audit §O.11). Drive disks `UNVERIFIED`.

## Dedicated server testing
- Phase 0 gate: "Dedicated server boots (`Done (18.613s)`, evidence/server-boot.txt)" (audit §J). Coverage is the boot path, not per-feature gameplay.
- `TEST_MATRIX.md` (`# TEST_MATRIX.md — v1 (every ledger row → verification + side)`) defines server-side verification per ledger row, but the matrix documents plans; row-level results for Slice 5 / Slice 6 are not shown as complete (audit §E, §J).

## Regression tests
- `TEST_MATRIX.md` maps every ledger row → verification + side; legend: `"user" = you test in the Prism instance I deploy to` (audit §J).
- `L8.1 asset linter`: "Script: registered blocks/items/variants → blockstate+model+texture+lang exist" (audit §J; `MODEL-016`).
- `Phase 5 gates`: "clean build; survival+creative; dedicated server (no client classes); MP 1–2 clients; persistence; log audit; release-jar in real Forge 1.8.9; regression re-run" — NOT STARTED (audit §E).
- No completed regression run beyond the per-slice test entries.

## Known testing gaps
- Drive-disk render never user-confirmed after the fix (audit §O.3; `UQ-BUILD-12`/`UQ-NET-3`).
- Slice 5 claims are offline/static, not in-game (audit §O.11).
- FEATURES marks autocrafting/solderer/energy/fluids/events/security/redstone/wrench only "CODE" (audit §O.2).
- Phase 5 verification, Phase 6 packaging, Multiplayer (MP) tests, and the release-jar Forge test are not started (audit §E).
- JEI restore retest (with and without JEI) pending (`COMPAT-004`; `staging/06` `UQ-ENERGY-7`).
- No runtime baseline of the original 1.11.2 mod was run (audit §O.8).
- No agent-run client test exists in the corpus; the ceiling is `USER_ATTESTED` (`docs/core/VALIDATION_AND_TESTING.md` §5.4).
