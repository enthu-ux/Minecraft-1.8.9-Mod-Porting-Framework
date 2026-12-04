# KNOWN_ISSUES — JustEnoughItems (JEI)

> Documented issues/defects as recorded; all are documentation claims unless tied to a log. Contradictions are preserved, not resolved (`staging/07_DOCUMENTATION_CONFLICTS.md` §1.8). Evidence: `staging/_audit/jei.md` §F/§G/§H/§M/§P; `staging/06_UNRESOLVED_QUESTIONS.md`.

## Existing bugs
Documented behavioural deviations / limitations (accepted deviations unless noted):
1. **Modded brewing recipes not enumerable / only partially shown** — `FEATURE_LEDGER.md` F15 ("vanilla-only brewing tab (modded recipes not enumerable, partial FEATURE-LOSS)"); `PORTING_LOG.md` §Behavioral deviations item 4. *(Conflicts with the S5 claim that the 1.8.9 registry HAS `getRecipes()` — `CONFLICT-053`, unresolved.)*
2. **Keybind Ctrl modifiers lost** (Ctrl+O / Ctrl+F become plain) — `API_DELTA.md` A07; deviation item 1.
3. **Potion-shift overlay suppression dropped** — `API_DELTA.md` A18; deviation item 2.
4. **Tipped-arrow content dropped** — `API_DELTA.md` A09; `FEATURE_LEDGER.md` F13; deviation item 3.
5. **Colours world-independent only** — deviation item 6.
6. **Translator server-side falls back to raw key** — deviation item 7.
7. **Tooltip ignores `ItemStack`** — deviation item 8.
8. **No model-override handling** — deviation item 9.
9. **Fake world render distance hard-coded 8** — deviation item 10.
10. **Dev-environment FML errors (not JEI code):** `The binary patch set is missing…`, `FML appears to be missing any signature data…`, `Error processing element TerminalConsole: CLASS_NOT_FOUND`, `Unable to locate appender Console…` — recur in all 1.8.9 ForgeGradle dev runs (also Phase 0) — `staging/_audit/jei.md` §F.10; `docs/core/VALIDATION_AND_TESTING.md` §9 (whitelist dev noise).
11. **AWT exception on shutdown** — `runServer.log` line 172; `runServer1.log` line 68 — `staging/_audit/jei.md` §F.11.
- No user-facing crash or functional bug is recorded as **open** in the post-port client run; the limitations above are declared deviations (`staging/_audit/jei.md` §F note).

## Known root causes
- **`getRegistryName()` returns `String`** in 1.8.9 → per-site `new ResourceLocation(...)` wraps (6 files) — record `API-009`.
- **Event getters replaced by public fields**, except `BackgroundDrawnEvent.mouseX/mouseY` which are private — `staging/_audit/jei.md` §G.2/§G.3.
- **`mcp.MethodsReturnNonnullByDefault` does not exist** in 1.8.9 → stripped from `package-info.java` — `staging/_audit/jei.md` §G.1.
- **`RenderItem.renderModel` is private** in 1.8.9 → the AT is load-bearing (`MIXIN-014`; `BUILD-018`).
- **`isSpectator()` is abstract** on `EntityPlayer` in 1.8.9 → must be kept — `staging/_audit/jei.md` §G.12.
- **No fluid capability in Forge 2318** → legacy `IFluidContainerItem`/`FluidContainerRegistry` substitution — `API_DELTA.md` A13/A25.
- Root cause of the **`getRecipes()` discrepancy** is not established (docs grep vs later finding); recorded unresolved (`CONFLICT-053`; `MIXIN-014` context).

## Failed fixes
- **Two bad source edits** (GuiEventHandler mouse-body deletion; VanillaPlugin import removal) — both caught immediately and repaired — `PORTING_LOG.md` §Tests.
- **Blanket event-getter→field sweep overshot private fields** (`fixbatch2.ps1` replaced `event.getMouseX()`→`event.mouseX`, failing `compile2.log` "mouseX has private access in `BackgroundDrawnEvent`") → resolved by keeping getters for that event — `staging/_audit/jei.md` §M.2.
- **`FakeClientPlayer` override wrongly dropped**, then restored as required-abstract — `PORTING_LOG.md` §Tests.
- **Iterative `IChunkProvider` stub completion — 4 failing builds for the same anonymous class** (`recreateStructures`, `getLoadedChunkCount`, `getStrongholdGen` missing) — `compile2.log`–`compile4.log`; `staging/_audit/jei.md` §M.1.
- **Repeated per-site arity/type mismatches** for the same API (e.g. `getRegistryName` across 6 files) — `staging/_audit/jei.md` §M.5.

## Unresolved problems
- **MP recipe-transfer / cheat paths UNVERIFIED** — `PORTING_LOG.md` §Remaining.
- **`getRecipes()` present vs absent** — `CONFLICT-053` (unresolved; `staging/06_UNRESOLVED_QUESTIONS.md`).
- **AT entry count 6 vs 7** — `CONFLICT-056`; `MIXIN-014` Open Q 3; UQ-MIXIN-3.
- **"Zero javac warnings" vs deprecation/unchecked notes** — `CONFLICT-054`.
- **TEST_MATRIX all `untested` vs ledger "client-verified by user"** — `CONFLICT-055`.
- **"NO observed behavioral reference" vs "client user-tested"** — `CONFLICT-057`.
- **Release-jar Prism test not done**; `JEI/JEI-1.8.9/run/mods` empty — `CONFLICT-059`.
- **Slice-time verifications partially outstanding** (transfer slot indices; bundled-lib versions; `VersionChecker` IMC no-op) — `API_DELTA.md` §D; `ASSUMPTIONS.md` items 3/8.
- **Commit not made; no git repo**; `mcmod.info` retains `${version}`/`${mcversion}` placeholders — `staging/_audit/jei.md` §A.4/§Q.
