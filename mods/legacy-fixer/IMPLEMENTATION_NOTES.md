# IMPLEMENTATION_NOTES — 1.8.9fix (Legacy Fixer)

## Important implementation details

- **JoinGuard (world-join flicker):** one cancellable `@SubscribeEvent` on `GuiOpenEvent`. It swaps a transient, never-before-shown fresh `GuiMainMenu` for `JoinHoldScreen` while the old screen is a join-flow screen and the integrated server is alive. A `WeakHashMap` "seen menus" identity set distinguishes transient opens from legitimate ones. [audit §C/§N; `API-006`]
- **JoinHoldScreen:** neutral `GuiScreen` subclass; no buttons; ESC swallowed; `doesGuiPauseGame()==false`; shows `menu.loadingLevel` ("Loading world") on the dirt background so the multi-tick window reads as loading. [audit §C; `API-006`]
- **PotionShiftGuard:** `InitGuiEvent.Post` re-centers `guiLeft` to `(width - xSize) / 2` for the first frame (including dependents created at shifted coordinates, e.g. the creative `searchField` and page buttons moved by the same delta); `TickEvent.ClientTickEvent END` re-centers after vanilla's per-tick shift and before the next render/input. Reflection via `ObfuscationReflectionHelper` on `guiLeft`/`field_147003_i`, `xSize`/`field_146999_f`, `searchField`/`field_147062_A`; failures log and skip, never crash. [audit §C/§I; `API-007`]
- **Entrypoint:** `LegacyFixerMod` registers handlers on `MinecraftForge.EVENT_BUS` in `preInit`, client side. [audit §C]
- **Interception point:** `GuiOpenEvent` fires post null-substitution, pre `currentScreen` assignment — the exact place to cancel without leaving a black screen. [audit §K; `API-006`]

## Target API differences (1.8.9 vs source)

- **No `PotionShiftEvent`** in 1.8.9 (absent in both Forge 11.15.1.1855 and 2318), so the 1.9+ "cancel the event" idiom cannot be used; the shift is undone after the fact (`API-007`).
- **`displayGuiScreen(null)` substitution** is vanilla 1.8.9 behaviour (`Minecraft.java:962-965`), identical in 1855 and 2318; vanilla code is identical between the two Forge builds — only Forge patches differ. [audit §K; `API-006`]
- **1.8.9 event fields are public fields, not getters** (`API-010`; `docs/reference/FORGE_1.8.9.md` §3).
- **Reflection targets** are the SRG names above; `menu.loadingLevel` = "Loading world"; `getIntegratedServer()` is public (`Minecraft.java:2892`). [audit §K]
- Coremod hazard (historical): FML coremod transformers run **before** FML runtime deobfuscation — matching on MCP/SRG names silently no-ops in production. [audit §K; `MIXIN-012`]

## Reusable framework references (docs/core, docs/reference, docs/subsystems)

- `docs/core/PORTING_PRINCIPLES.md` §2 (principles 1–8), §3 (applicability).
- `docs/core/SOURCE_AUTHORITY.md` §2/§3 (authority ranks; rank 4 = evidence not truth).
- `docs/core/TARGET_ENVIRONMENT.md` §2 (baseline), §3 (verified target).
- `docs/core/VALIDATION_AND_TESTING.md` §2 (taxonomy; "user-verified" = `USER_ATTESTED`), §3–§4.
- `docs/reference/FORGE_1.8.9.md` §3 (event bus), §4 (client/server separation), §8 (mixins/AT/coremods); `docs/reference/MINECRAFT_1.8.9.md` §5 (GUIs/containers).
- `docs/subsystems/EVENTS.md` (event-bus usage, side-safe handlers); `docs/subsystems/GUI_AND_CONTAINERS.md` §2.1 (screen); `docs/subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md` §5 (coremods — the removal case); `docs/subsystems/CLIENT_SERVER_SEPARATION.md`.

## Port-specific workarounds (labelled as workarounds)

- **(WORKAROUND) Event interception instead of ASM** to stop the menu substitution: the substitution "guarantees something renders" and must **not** be removed; the fix only filters the transient. [audit §I; `API-006`]
- **(WORKAROUND) Neutral hold screen** rather than cancel-only, to cover the multi-tick window. [audit §G; `API-006`]
- **(WORKAROUND) Reflection re-center** for the absent `PotionShiftEvent`; failures log and skip. [audit §I; `API-007`]
- **(REMOVED / not a shipped workaround) Held-item coremod** — built with a triple-namespace matcher (MCP/SRG/obf) + always-on outcome logging, then deleted along with `FMLCorePlugin` and launchwrapper/ASM deps. [audit §C; `MIXIN-012`/`013`]
- **(DISCIPLINE) Production-log evidence + A/B mod-removed baseline** at identical angles to separate a regression from a pre-existing pipeline look. [audit §N]
