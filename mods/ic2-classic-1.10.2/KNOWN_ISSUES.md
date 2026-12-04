# KNOWN_ISSUES — IC2 Classic (1.10.2 line)

Source of record: `...\PORTING\AUDIT.md` (§Fixed by this audit + deferrals), `PORTING_STATUS.md`, `STATE.md`, `PORTING_LOG.md`, `...\scripts\MANUAL_CLIENT_TEST.md`, and audit `staging\_audit\ic2-classic.md` §F.2/§G.2/§H.2. Not resolved here; contradictions reference `staging\07_DOCUMENTATION_CONFLICTS.md`.

## Existing bugs
- `...\PORTING\PORTING_STATUS.md` §Known bugs reads **"none open."** (CONFLICT-043).
- **But** `...\scripts\MANUAL_CLIENT_TEST.md` headlines two hotfixes as **"SERVER-VERIFIED, awaiting client re-test"**: "Hotfix - crop black-patch rendering (L-024a)" and "Hotfix - crop right-click NPE (L-024a)". A reactor-chamber hotfix entry also reads "Client re-test pending." (`PORTING_STATUS.md`; CONFLICT-043).
- `AUDIT.md` §Result: "the only new decl diff remains `ItemDisplayIcon` missing `ICustomModeledItem`."
- Open-but-tracked: L-024a slice "SERVER-VERIFIED, awaiting client test."

## Known root causes
- **Thermal Generator** missing "AM Heat"/"EU/tick" readout (#1) — `AUDIT.md`.
- **`IClickable` fluid fill never wired** (#2) — `AUDIT.md`.
- **Fluid still sprites not stitched** (#3) — `AUDIT.md`.
- **GUI tooltips not drawn** (#4) — `AUDIT.md`.
- **Thermal hot-block overlay missing** (#5) — `AUDIT.md`.
- **`SlotReactor` reactor never assigned** (#6, source bug) — `AUDIT.md`.
- **L-003 network substitution removal** (#7) — `AUDIT.md`.
- **Missing base `TileEntityBlock` registration → NBT save failure** (#8, source bug) — `AUDIT.md`; extraction `TE-020`.
- **Unsigned Bit8/16/24 network decode** (#9) — `AUDIT.md`.
- **Reactor-chamber chunk-load recursion `StackOverflowError`** — fixed (`PORTING_STATUS.md` §Done; extraction `TE-009` context).
- **1c rev3 swapped `isVertical`/`isHorizontal` MCP axis helpers** — fixed (`STATE.md`; audit §G.2).
- **Audio rev2 channel storm, rev3 `ISound` re-play crash, rev5 live volume** — fixed (`STATE.md`).
- **World-join machine-face flicker; frozen GUIs; machine sound-upgrade no-op; machine loop sound sticking; crop right-click NPE/black-patch/atlas-bleed/Ctrl-reveal** — fixed/hotfixed (`PORTING_STATUS.md` §Done + hotfix entries).

## Failed fixes
- The pre-audit state had the nine numbered defects above ("Fixed by this audit"); the audit records that fix set as its outcome (`AUDIT.md`).
- FG 2.1 in-build reobf no-op and run-task repack are recurring failure modes; the working remedy is the explicit reobf + deploy-before-smoke ritual (`BUILD-002`/`BUILD-004`). The exact internal mechanism is **not established** (`staging\06_UNRESOLVED_QUESTIONS.md` UQ-BUILD-1/2).
- No baked-vs-TESR reversal is recorded for this line (unlike the 1.7.10 line's `RENDER-020`); this line keeps `ModelCable`/`ISmartBlockModel`.

## Unresolved problems
- **Rendering-core status:** `FEATURES.md` "Rendering core ... done (client-verified)" vs `TEST_MATRIX.md` "L-010 ... todo / L-011 ... todo" (CONFLICT-041).
- **L-000 scaffold:** `FEATURE_LEDGER.md` "todo" vs slide gate "Slice 1 DONE" (CONFLICT-042).
- **`getRecipes()`-class API verifications** (`EntityBoat.Type`, JEI/Waila/Baubles surfaces, `FluidStack` accessors) remain **TO VERIFY** (`API_DELTA.md` §2).
- **Assumptions still open:** A-02 (no live 1.10.2 reference), A-07 (SAVE COMPAT = no, ASSUMED), A-14 (client rows `UNVERIFIED-CLIENT`).
- **Deferred:** `ChunkUpdater` (`ARCHITECTURE.md` §N).
- **Cross-project TESR claim** (zero-TESR vs machines=TESR) remains unresolved (CONFLICT-009).

> Status vs verification: items in `AUDIT.md` were triaged FIXED/DEFERRED by the post-slice audit; "FIXED" is `BUILD_VERIFIED`/`SERVER_VERIFIED` at most unless a client test is recorded. Labels per `docs\core\VALIDATION_AND_TESTING.md` §2. See `TESTING.md`.
