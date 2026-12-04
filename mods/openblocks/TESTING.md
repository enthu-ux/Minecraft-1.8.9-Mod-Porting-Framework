# TESTING — OpenBlocks
## Build results
- Last successful build documented: `OpenBlocks-1.8.9-1.0.0.jar` (581,416 bytes, reobfuscated, stable_22) — BUILD SUCCESSFUL 2026-09-19 (Sponge shapeless-crash fix) (`PORT_STATUS.md` header).
- Last deployment: same JAR copied to the PrismLauncher `minecraft/mods` path; rebuilt + redeployed 2026-10-29 after the GUI background darkening fix (**581,390 bytes**) (`PORT_STATUS.md`; CONFLICT-094 — the "same JAR" sizes differ).
- Build verification: JAR contents checked entry-by-entry; debug audits ("zero hits for TEMPORARY/GLIDERDBG/MODELPROBE/System.out/printStackTrace/TODO across `OpenBlocks-1.8.9/src`") (`PORTING_LOG.md` handoffs).
- Label: `BUILD_VERIFIED` (`docs/core/VALIDATION_AND_TESTING.md` §2).

## Runtime testing (client/server)
- Completion rule: a feature moves to COMPLETED only on explicit user confirmation (`FEATURES.md` intro).
- Deploy/test loop: build `:reobfJar` → copy JAR to the Prism `minecraft/mods` → user test → fix loops (`PORTING_LOG.md`).
- Results asserted: 12 completed items user-confirmed ("All deployed work tested.", `PORT_STATUS.md` header) — `USER_ATTESTED`. Last user test result dated 2026-09-13 (Elevator) while Slimalyzer/JEI are dated 2026-09-19.
- Texture pixel verification: pixel dumps; Java ImageIO ground truth (GDI+/System.Drawing banned) (`PORTING_LOG.md` Fan fix loop 4).
- Debug protocol example: DOLLTRACE (full restart, deploy glider, open inventory, keep mouse still 5s, read `[DOLLTRACE]` lines) (`PORTING_LOG.md` §2026-09-18).

## Dedicated server testing
- No dedicated-server test is cited; `staging/00_DOCUMENTATION_INVENTORY.md` §3 lists OpenBlocks among mods with no server verification. Not `SERVER_VERIFIED`.

## Regression tests
- No automated suite documented; verification is per-feature fix-loop + user test + pixel dumps (`PORTING_LOG.md` throughout). Fan and hang-glider fixes were verified by user screenshots/reports.

## Known testing gaps
- KNOWN_ISSUES #8 not user-verified (2026-10-29 rebuild deployed only); Auto Anvil texture color-bleed "awaiting retest" (`FEATURES.md`).
- Fan render root cause never isolated; no independent re-verification.
- Hang Glider survival hand-hiding mechanism unproven (CONFLICT-102).
- Build target Forge 1722 vs runtime 2318 unreconciled; deployment-path inconsistency (`1.8.9(6)` vs new Prism path) (CONFLICT-100/101).
- Build-context deviation: OpenBlocks builds against Forge **11.15.1.1722** (not the framework baseline 2318) using 2318 as runtime ground truth (`docs/core/TARGET_ENVIRONMENT.md` §6; CONFLICT-101).
