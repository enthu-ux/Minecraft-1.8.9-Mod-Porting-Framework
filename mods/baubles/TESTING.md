# TESTING — Baubles
## Build results
- Method documented: `gradlew build --offline` (JDK 8) + two-direction `javap` reobf checks + jar SHA256 verify-before/after deploy (`PORTING_LOG.md` §M1/M2/M3b verification evidence).
- M1/M2/M3a/M3b builds reported GREEN (`PORTING_STATUS.md`; `PORTING_LOG.md`).
- Verification label for builds: `BUILD_VERIFIED` (`docs/core/VALIDATION_AND_TESTING.md` §2).

## Runtime testing (client/server)
- Test instance: Prism `1.8.9(9)` (Forge 2318) (`PORTING_LOG.md` header).
- M2 smoke: mod loads, `/baubles help|view|clear`, ring in Tools creative tab, right-click equip, haste effect, death-drop, keepInventory respect (`PORTING_LOG.md` §M2 deployment).
- Save/load (relog persistence) user-tested during M3b (`FEATURES.md` end note).
- Results claimed: equip + haste `USER_ATTESTED`; M1/M2/M3a/M3b "Approved" (`PORTING_STATUS.md`); most `FEATURES.md` rows "VERIFIED" but three are only "code-verified".
- Note: `PORTING_LOG.md` M3a/M3b headings say "AWAITING USER TEST" while `PORTING_STATUS.md` marks them Approved (CONFLICT-010).

## Dedicated server testing
- No real dedicated-server test is documented. `FEATURES.md` end note claims server safety from a single-player integrated-server load + `@SideOnly`, not a dedicated server (`staging/_audit/baubles-friendlychests.md` §H; `staging/00_DOCUMENTATION_INVENTORY.md` §3). Label accordingly: not `SERVER_VERIFIED`.

## Regression tests
- None documented as an automated suite. Recurring manual evidence procedures: SHA256 before/after copy with no Gradle between verify and deploy; two-direction `javap` at M1/M2/M3b (`staging/_audit/baubles-friendlychests.md` §N; `docs/core/VALIDATION_AND_TESTING.md` §3–§4).

## Known testing gaps
- Config GUI, clone on death/dimension, slot sync — "code-verified" only (`FEATURES.md`; §O).
- Attach mechanism unresolved; no proof artifact for the "provably never fires" claim (`REG-012`).
- No agent-run client test exists in the corpus; the ceiling is `USER_ATTESTED` (`docs/core/VALIDATION_AND_TESTING.md` §2).
- Old 7-slot NBT loadability "verified by inspection", not a runtime save/load test (`ITEM-008`; `staging/_audit/baubles-friendlychests.md` §O).
