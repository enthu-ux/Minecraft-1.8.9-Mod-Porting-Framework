# TESTING — 1.8.9fix (Legacy Fixer)

## Build results

- **Offline build:** `gradlew build --offline` SUCCESS; retarget to Forge 2318 confirmed ("gradlew build --offline SUCCESS on 2318"). [audit §D; `CHANGELOG.md`]
- **Post-removal build:** after deleting the coremod, `gradlew build --offline` success; jar contents verified — "holds exactly JoinGuard/JoinHoldScreen/LegacyFixerMod/PotionShiftGuard, manifest has no FMLCorePlugin". [audit §D; `MIXIN-013`]
- **Artifact:** `build/libs/LegacyFixer-1.8.9-1.0.0.jar` (truncated hash `DF4A3F9A`) deployed to Prism `1.8.9(6)/mods`. [audit §B/§D]
- **Held-item (removed) harness:** offline BakeTest / TxTest with triple-namespace verification ("DO NOT COMMIT" harness). [audit §J/§N; `MIXIN-012`]

## Runtime testing (client/server)

This is a **client-side** mod; tests are in-game manual. Labels per `docs/core/VALIDATION_AND_TESTING.md` §2.

| Area | Result (as documented) | Evidence |
|---|---|---|
| World-join fix v1 (cancel-only) | "Main menu did NOT flash"; "Result: PASS on the reported bug" | audit §D/§J; `API-006` |
| World-join fix v2 (hold screen) | "PASS … 'really fixed it'" (user) | audit §D/§J; `API-006` |
| Held-item v8 | "v8 dark seams gone — the original complaint fixed" (then feature removed) | audit §D/§J; `MIXIN-013` |
| Potion-shift P1–P5 matrix | **blank** — `Actual:`/`Result:` empty; "untested live" | audit §E/§J; `API-007` |
| Join matrix T1–T11 | **not run item-by-item**; "user skipped 2026-09-13" | audit §E/§J |
| Disconnect/failure paths | "verified by construction + branch audit" (not live) | audit §O |

The potion-shift backport has **no runtime/user evidence** in the sources read — `UNVERIFIED`. "User-verified" elsewhere is `USER_ATTESTED` (`VALIDATION_AND_TESTING.md` §2).

## Dedicated server testing

- **Not applicable / `NOT STATED`.** The mod is `@SideOnly(Side.CLIENT)` with `acceptableRemoteVersions = "*"`; no dedicated-server smoke is documented. [audit §B/§I]

## Regression tests

- **A/B mod-removed baseline** at identical angles established that the residual held-item gaps are pre-existing, not a regression. [audit §J]
- **Production-log evidence** established the multi-tick handshake window and the coremod's two "patched ItemLayerModel…" lines. [audit §J/§N; `MIXIN-012`]
- **Source-level review of transitions** where in-game automation was impossible ("Automation limits"). [audit §J]

## Known testing gaps

- P1–P5 potion-shift matrix blank; potion fix untested live (`API-007`).
- T1–T11 join matrix not run item-by-item; T3 (double-click) covered "by design" but unrun. [audit §E/§O]
- No CI / automated testing; **manual in-game only**. [audit §E]
- Multiplayer edge cases documented as unaffected but not exhaustively tested. [audit §H; `API-006`]
- Held-item work is moot (feature removed); its harness was explicitly "DO NOT COMMIT". [audit §J]
- Framework-level: no agent client test exists in the corpus, so client outcomes remain `USER_ATTESTED` (`VALIDATION_AND_TESTING.md` §2).
