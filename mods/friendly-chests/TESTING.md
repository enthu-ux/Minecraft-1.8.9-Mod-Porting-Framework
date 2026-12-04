# TESTING — Friendly Chests
## Build results
- Toolchain & commands: `setupDecompWorkspace --offline` BUILD SUCCESSFUL (8m53s); `build --offline` BUILD SUCCESSFUL (`docs/PORT_STATUS.md` §Build status).
- Artifact: `build/libs/Friendly-Chests-1.8.9-0.1.0.jar` (37233 bytes) + sources JAR; "Manifest verified (FMLCorePlugin/ContainsFMLMod/FMLAT), classes + META-INF AT verified" (`docs/PORT_STATUS.md` §Build status).
- Deployed to `PrismLauncher\instances\1.8.9(9)\minecraft\mods\` (verified, no conflicts) (`docs/PORT_STATUS.md` §Build status).
- Label: `BUILD_VERIFIED` (`docs/core/VALIDATION_AND_TESTING.md` §2).

## Runtime testing (client/server)
- Latest runtime test: "User-verified 2026-09-13: doubles place + render correctly, sneak-place keeps chests individual, no crashes. No auto-merge of adjacent singles." (`docs/PORT_STATUS.md` §Latest test result) — `USER_ATTESTED`.
- Migration: "Migration verified on clean fixture (22 chests, doubles intact, singles identical, facings kept, no errors). Trapped chests verified by user. Break-one-half verified by user (survivor works as single)." (`docs/PORT_STATUS.md` §Latest test result; `PORTING_LOG.md` §Session 11).
- Clean-fixture recipe used (jar removed while placing, then re-added) (`PORTING_LOG.md` §Session 10/§Session 11).
- Session 12: "Full matrix green: placement, sneak-individual, no auto-merge, doubles render+open, migration, trapped, break-half, no crashes. Awaiting explicit feature sign-off."
- Note: `PORT_STATUS.md` §Current feature still says "awaiting user runtime test"; test instance conflict `1.8.9(6)` vs `1.8.9(9)` (CONFLICT-016/017).

## Dedicated server testing
- No dedicated-server test is cited; testing was client/user in the Prism instance (`staging/00_DOCUMENTATION_INVENTORY.md` §3 lists Friendly Chests among mods with no server test). Not `SERVER_VERIFIED`.

## Regression tests
- No automated suite. Migration verification used a backup-world + controlled retest recipe across Sessions 9/10; clean fixture used in Sessions 10/11 ("Migrated 2+6+3+7+1+1+1+1 = 22 chests across 8 chunks").
- AT verification: FML log "Loaded 3 rules" (`PORTING_LOG.md` §Session 6/§Session 7; `MIXIN-011`).

## Known testing gaps
- `correctFacing`, `shouldRefresh`, client `StateMap` ignore — explicitly open (`docs/KNOWN_ISSUES.md`; CONFLICT-020).
- Migration residual risks (a)(b)(c) unverified edge cases (`docs/KNOWN_ISSUES.md` item 7).
- `PORT_STATUS.md` §Build status statements are inspection claims, not runtime-validated (`staging/_audit/baubles-friendlychests.md` §O).
- Build house rule: never run bare `clean` (would nuke `build/tmp/recompileMc`); build with `$env:JAVA_HOME = "<jdk8>"; .\gradlew.bat build --offline` (`docs/PORT_STATUS.md` §Next action; `BUILD-008`).
- No git repo verifiable; `PORT_STATUS.md` §Git checkpoint assumes one.
