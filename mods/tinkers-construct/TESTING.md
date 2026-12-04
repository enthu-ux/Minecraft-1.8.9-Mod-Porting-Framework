# TESTING — Tinkers' Construct + Mantle

> Only Feature 1 has been built and tested. Record status and verification separately.

## Build results
- `gradlew build` **SUCCESSFUL after 8 compile errors** fixed (§Build lines 286–288).
- Jar: `TinkersConstruct-1.8.9/build/libs/TConstruct-1.8.9-2.2.1.DEV.5cb9d67.jar` (§Build line 290); one subsequent compile error fixed (line 294).
- **Label:** `BUILD_VERIFIED` (compile + jar), per `docs/core/VALIDATION_AND_TESTING.md`. **Not** a runtime test.

## Runtime testing (client/server)
Test-fix rounds 1–4 (§Testing lines 305–386):
- **Round 1** (`DEV.35f6634`): 5 symptoms; knapsack model/icon/huge-hand (missing `super`), player position, blue-tint guard; some **UNVERIFIED** (lines 362–386).
- **Round 2:** knapsack model **FIXED**, player position **FIXED**; blue tint root cause diagnosed, **UNVERIFIED** (lines 339–357).
- **Round 3:** brightening **VERIFIED fixed — user confirmed** (line 336); full `GlStateManager` conversion of all three ported files (lines 331–334).
- **Round 4:** armor-slot ghost icons; fix "**UNVERIFIED — user to confirm**" (lines 307–317, 316).
- **Client nature:** only user attestation, no agent client run. Ceiling is `USER_ATTESTED` (`docs/core/VALIDATION_AND_TESTING.md` §2).

## Dedicated server testing
- **NOT STATED** — no dedicated-server smoke is recorded for the Tinkers backport (audit §J).

## Regression tests
- **NOT STATED** — no formal regression suite; retest checklists instead (lines 358–360, 384–386, 401–402).

## Known testing gaps
- Armor-slot ghost icons and blue-tint flash not confirmed.
- Knapsack GUI persistence + death drops; potion-offset alignment; smeltery/tool GUI regression untested (§Current Feature lines 46–47).
- Round-1 lighting guard not confirmed (line 383).
- No dedicated-server smoke; no agent client test (corpus-wide).

## Retest checklist (from source)
`BACKPORT_STATUS.md` lines 358–360, 384–386, 401–402 (retest items); open with `docs/core/PORTING_WORKFLOW.md` §6 handoff discipline. Feature-status arbitration: `staging/07` CONFLICT-147.
