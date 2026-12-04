# TESTING — JustEnoughItems (JEI)

> Status and verification are kept separate. Labels per `docs/core/VALIDATION_AND_TESTING.md` §2. Evidence: `staging/_audit/jei.md` §A.2/§D/§E/§J; `staging/00_DOCUMENTATION_INVENTORY.md` §1.1 (#11), §3.

## Build results
- `compileJava --offline`: **99 errors → 0** across `compile1.log` … `compile5.log`; `compile5.log` = `BUILD SUCCESSFUL` — `PORTING_LOG.md` §Tests; `staging/_audit/jei.md` §J.2.
- Full `build --offline` GREEN; explicit reobf; `jei_1.8.9-3.14.8.jar` **467 KB** — `PORTING_LOG.md` §Tests; `build1.log`/`build2.log`.
- Artifact independently corroborated at **467,304 bytes**: `JEI/JEI-1.8.9/build/libs/jei_1.8.9-3.14.8.jar` — `staging/_audit/jei.md` §B.1.
- **Verification label: BUILD_VERIFIED.** (Compile success is never runtime verification — `docs/core/VALIDATION_AND_TESTING.md` §2.)
- Contradiction: "**zero javac warnings**" (`STATE.md` §Current phase) vs "deprecation/unchecked notes" (`PORTING_LOG.md` §Tests; `compile5.log`) — `CONFLICT-054`, not resolved.

## Runtime testing (client/server)
- **Client:** "user-tested, works fine (per user 2026-10-09; no further client probing per instruction)" — `PORTING_LOG.md` §Tests; `STATE.md` §Current phase. **Label: USER_ATTESTED.**
- Log-level corroboration: `run/logs/latest.log` reaches `Starting JEI…`, `Registering plugin: mezz.jei.plugins.vanilla.VanillaPlugin`, `Finished Starting JEI in 1027 ms` — `staging/_audit/jei.md` §B.1/§C. **Startup only** — no log records clicks, search, recipes, transfer, or cheat (`staging/_audit/jei.md` §J.3).
- Contrast: `runClient.log`/`runServer.log` are the **Phase 0 scaffold** runs (`JEI 1.8.9 scaffold alive: toolchain proof only.`), not port evidence — `staging/_audit/jei.md` §A.1/§A.2.

## Dedicated server testing
- "Dedicated server: JEI loads, full lifecycle (Stopping/Stopped delivered), no client-class errors; only standard dev-banner FML ERRORs + hidden-window log4j/AWT noise" — `PORTING_LOG.md` §Tests. **Label: SERVER_VERIFIED.**
- Corroboration: `run/logs/fml-server-latest.log` (19:05) contains the full JEI server lifecycle and `Forge Mod Loader has successfully loaded 4 mods`; AT log `Found 7 rules … jei_at.cfg` — `staging/_audit/jei.md` §B.1/§C.
- `runServer1.log` itself is truncated (log4j appender errors + `BUILD SUCCESSFUL` only) — `staging/_audit/jei.md` §J.3.
- Dev-environment noise is expected (FML binary-patch/signature; log4j/AWT) and is not a build failure — `staging/_audit/jei.md` §F.10/§F.11; `docs/core/VALIDATION_AND_TESTING.md` §9.

## Regression tests
- No regression run is documented. `TEST_MATRIX.md` "Global gates (slice 7, §Phase 5)" (full matrix re-run after each merged slice) remain **not run** — `staging/_audit/jei.md` §E/§J.1.

## Known testing gaps
- **Every one of the 26 `TEST_MATRIX.md` rows is `untested`; no `passed` rows exist** — `staging/_audit/jei.md` §E/§J.3. (Contradicts ledger "client-verified by user" — `CONFLICT-055`.)
- **Release-jar Prism test not done** — `PORTING_LOG.md` §Remaining; `run/mods` empty — `CONFLICT-059`.
- **MP transfer/cheat/handshake UNVERIFIED** — `PORTING_LOG.md` §Remaining.
- **No feature-level client evidence** in any log (clicks/search/recipes/transfer/cheat) — `staging/_audit/jei.md` §J.3.
- **No asset linter run** — Slice 7 outstanding.
- Verification method behind the ledger's "client-verified by user" is not documented anywhere — `staging/_audit/jei.md` §O.
