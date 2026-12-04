# TESTING — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> Server tests are scripted/evidenced; client results are user statements. A server test never implies a client pass.

## Build results
- Offline build green (tools: `tools\build_verify.ps1`); NEVER `gradlew clean` / `runClient` / `setupDecompWorkspace` (`README.md` Build/Test/Deploy; audit §J).
- **Label:** `BUILD_VERIFIED`.

## Runtime testing (client/server)
Verification model: **SRV** (automated headless) vs **CLI** (user Prism `1.8.9(1)`) (`TEST_MATRIX.md` H1/legend).
- **Smart server smoke** — boot, registration probe (`ae_probe`), placement/tick, behaviour, persistence (stop/restart), log audit; commands fed via `runServer` stdin (`TEST_MATRIX.md` "Smart server smoke").
- **Slice status** (`TEST_MATRIX.md` H2 "Slice status"):
  - slice 1: PASS/PASS (user 2026-11-28, "i dont see any issues").
  - slice 2: PASS/PASS (user "all good"; glass retest PENDING).
  - slice 3a: PASS/PASS; slice 3b: PASS/PASS.
  - slice 4: **"PASS (asset lint, self-test PASS…)" / "PENDING (retest after fix 5)"**.
  - slice 5: **"PASS (… final artifact 213 classes, `42D60FBD…6435C`)" / "PENDING"**.
- **Client rows:** "Phase 0 scaffold reaches main menu | UNVERIFIED-CLIENT (user)"; "Every future slice client row | UNVERIFIED-CLIENT until user reports" (`TEST_MATRIX.md` Client rows).
- **Client retest checklist (slices 4 + 5, current artifact)** — 15 numbered items (`STATE.md` H2).

## Dedicated server testing
- Server self-tests PASS: "SLICE4 SELFTEST: PASS"; "Slice 5: request/response/extract/insert/tile-int byte round-trips PASS" (`PORTING_LOG.md`).
- Evidence run logs: `evidence\run_server_*.console.log` / `.latest.log` / `.stdin.log`; harness `evidence\run_server_smoke.ps1`; `commands_*.txt`.
- **Label:** `SERVER_VERIFIED` for slices 1–5.

## Regression tests
- Server self-test harnesses per slice (Slice4SelfTest; slice-5 round-trips).
- No formal regression suite recorded; single-player grid regression captured by "Root-cause fix 3b-4".

## Known testing gaps
- **Client verification entirely user-driven**: slices 1–3b `USER_ATTESTED`; slices 4+5 **client PENDING**; Phase 0 client row `UNVERIFIED-CLIENT` (**CONFLICT-138**).
- **Artifact identity conflicts** mean the "current" jar for retest is ambiguous (**CONFLICT-129/131/132**).
- Slices 6–11 untested; deferred rendering items untested; integrations unverified.
- No agent-run client test (corpus-wide ceiling = `USER_ATTESTED`).

## Framework reference
Labels/ritual per `docs/core/VALIDATION_AND_TESTING.md`; evidence IDs `BUILD-011`, `BUILD-016`, `BUILD-020`; `staging/07` CONFLICT-129/130/138.
