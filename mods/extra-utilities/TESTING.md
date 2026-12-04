# TESTING — Extra Utilities

> Status and verification are kept separate. Labels per `docs/core/VALIDATION_AND_TESTING.md` §2. Evidence: `staging/_audit/extrautilities.md` §H/§J; `staging/00_DOCUMENTATION_INVENTORY.md` §1.1 (#12), §3.

## Build results
- Per-milestone procedure: (1) `gradlew build` GREEN; (2) reobf `javap` verification that vanilla overrides are `func_*` and own/Forge-added methods keep dev names; (3) jar contents inspected for zero test/probe classes; (4) jar SHA256 recorded + "Prism copy hash matches"; (5) in-game user checklist — `PORTING_LOG.md` per-milestone §Tests; `staging/_audit/extrautilities.md` §J.
- Representative (`PORTING_LOG.md`): M1 lines 70–80; M4 lines 492–498; M15 lines 1427–1432 — all build GREEN + reobf verified.
- **Verification label: BUILD_VERIFIED** (compile + reobf `javap`). Compile success is not runtime verification (`docs/core/VALIDATION_AND_TESTING.md` §2).
- Deployed-jar hashes cited per milestone (e.g. M12/M13 `8D76009E…517C89E6`; final drum jar `7B7B6C89…B9559805`) — `PORTING_STATUS.md` lines 4, 26.

## Runtime testing (client/server)
- **All verification is client/in-game (USER_ATTESTED per docs).** Per-milestone results:
  - M1 (lines 70–80): build/reobf green; "PENDING user smoke test" then "M01 user-verified in game 2026-10-02" (line 111).
  - M3 closed (lines 422–426): full checklist; "Shading saga closed as environmental (M3c–M3f)".
  - M4 (501–504), M5 (552–555), M6 (616–619), M7 (668–671), M8 (718–720), M9 (801–805), M10 (921–924), M11 (1025–1028): all "User-verified in game" with enumerated checks.
  - **M12 (line 1242): "In-game verification PENDING user retest of all five fixes + the remaining smoke list".**
  - **M13 (line 1288): "In-game verification PENDING: all 4 states render + name, fill at water, growth ticks, fire/lava/farmland, emptying, both recipes, save/load, full regression."**
  - M14 (1345–1348): "User-verified in game: ring in inventory grants flight, wings render + flap…".
  - M15 (1439–1443): "In-game verification (user-verified 2026-11-27, all pass): both drums render + craft…".
- **M12/M13 verification is CONTESTED** ("All user-verified" `PORTING_STATUS.md` line 4 vs "committed, unverified" `FEATURES.md` rows 39–44 vs "PENDING" `PORTING_LOG.md`; `CONFLICT-060`). **Not resolved.**
- **Client-visual fixes are USER_ATTESTED/self-declared**; the audit could not re-verify any of them (`staging/_audit/extrautilities.md` §O).

## Dedicated server testing
- **No dedicated-server test is documented anywhere** — `staging/00_DOCUMENTATION_INVENTORY.md` §3/§6.1 (#4); `staging/_audit/extrautilities.md` §H.
- `docs/core/VALIDATION_AND_TESTING.md` §5 requires a dedicated-server smoke before claiming server safety; this is an **open gap** for EU.

## Regression tests
- Each milestone lists "full regression" among its in-game checks (e.g. M15 line 1443), but no automated regression suite exists ("no automated tests") — `staging/_audit/extrautilities.md` §J.
- M13's pending list explicitly includes "full regression" as still to run — `PORTING_LOG.md` M13 line 1288.

## Known testing gaps
- **M12/M13 in-game verification PENDING/contested** — `CONFLICT-060`.
- **M01 enderman teleport denial + spawner/cursed-earth exemption** need live verification — `PORTING_LOG.md` §Remaining issues (M01) lines 108–110.
- **No dedicated-server test** — §H.
- **No automated tests**; evidence is client log + user observation — §J.
- **Verification evidence is documentation-asserted**; every "user-verified in game" claim could not be independently confirmed — §O.
- **Deployment identity risk:** all checks rely on jar SHA + "Prism copy hash matches"; a stale-jar false diagnosis class is a known framework hazard (`docs/core/VALIDATION_AND_TESTING.md` §9; `BUILD-019`/`BUILD-020`).
- **Remaining ~450 files entirely untested** (not started) — `PORTING_STATUS.md` line 32 (`CONFLICT-061`).
