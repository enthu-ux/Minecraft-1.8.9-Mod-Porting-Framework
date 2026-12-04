# SOURCE_ARCHITECTURE — 1.8.9fix (Legacy Fixer)

## Original mod architecture

- A **client-side** 1.8.9 fix mod (`@SideOnly(Side.CLIENT)`, `acceptableRemoteVersions = "*"`), **event-first**, "No ASM, no coremod" for the shipped features. Rule: "fix with events wherever an event reaches the interception point." [audit §I; `1.8.9fix/docs/ARCHITECTURE.md` §Basics/§Why no ASM]
- Two shipped fixes:
  1. **World-join flicker fix** — `JoinGuard` on `GuiOpenEvent` + a neutral `JoinHoldScreen`.
  2. **No-potion-shift backport** — `PotionShiftGuard` via events + reflection.
- A third feature — a held-item render **coremod** — was built (v1–v9) then **removed** by user decision; the mod reverted to the two event fixes. [audit §C/§D; `MIXIN-012`/`013`]

## Important classes and systems

- **`LegacyFixerMod` (entrypoint):** registers handlers on `MinecraftForge.EVENT_BUS` in `preInit`, client side. [audit §C]
- **`JoinGuard`:** `@SubscribeEvent` on `GuiOpenEvent`; cancels a transient `GuiMainMenu` open and **swaps** it for `JoinHoldScreen` while the integrated server is alive and the old screen is a join-flow screen (`GuiSelectWorld`, `GuiCreateWorld`, `GuiOldSaveLoadConfirm`). Uses a `WeakHashMap` "seen menus" identity set to distinguish transient from legitimate opens. [audit §C/§N; `API-006`]
- **`JoinHoldScreen`:** neutral static "Loading world" hold, extends `GuiScreen`, no buttons, ESC swallowed, `doesGuiPauseGame()==false` (`menu.loadingLevel`). [audit §C; `API-006`]
- **`PotionShiftGuard`:** re-centres `guiLeft` via `InitGuiEvent.Post` + `TickEvent.ClientTickEvent END` using `ObfuscationReflectionHelper` (`guiLeft`/`field_147003_i`, `xSize`/`field_146999_f`, `searchField`/`field_147062_A`); re-centres after vanilla's per-tick shift; `hasActivePotionEffects` stays `true` (icons still render at `guiLeft - 124`); reflection failures log and skip, never crash. [audit §C/§I; `API-007`]
- **Held-item render coremod (REMOVED):** coremod files (`BakePort`, `Transformer`, `Coremod`) deleted; `FMLCorePlugin` manifest entry and launchwrapper/ASM deps removed. Resulting jar "holds exactly JoinGuard/JoinHoldScreen/LegacyFixerMod/PotionShiftGuard, manifest has no FMLCorePlugin". [audit §C; `MIXIN-013`]

## Dependencies (required/optional/embedded; licenses)

- **Required:** Minecraft 1.8.9 + Forge 11.15.1.2318; JDK 8; ForgeGradle 2.1; Gradle 2.7; MCP `stable_22` (`1.8.9fix/build.gradle`; `README.md` §Build). [audit §I/§Cross-project]
- **Optional:** `NOT STATED`.
- **Embedded:** none. After the coremod removal there are no launchwrapper/ASM dependencies (`MIXIN-013`).
- **Licenses:** audit excluded `1.8.9fix/LICENSE` as noise; license terms `NOT STATED` here.

## Mechanics and data flow

1. **Join flow (root cause):** `Minecraft.displayGuiScreen(null)` **substitutes a fresh `GuiMainMenu` whenever `theWorld == null`** (`Minecraft.java:962-965`). Single-player join calls `displayGuiScreen(null)` twice while `theWorld == null` (existing world: `GuiSelectWorld.java:182` then `launchIntegratedServer:2335`; new world: `GuiCreateWorld.java:214` then `:2335`), so `currentScreen` becomes a real rendered `GuiMainMenu` mid-transition; the window is multi-tick (local FML handshake = several round-trips). [audit §K; `API-006`]
2. **Interception:** `GuiOpenEvent` is `@Cancelable` and fires after the null-substitution but before `old.onGuiClosed()` / `currentScreen` assignment (`Minecraft.java:971-988`). `JoinGuard` cancels/swaps there; cancelling leaves `currentScreen` unchanged. [audit §K; `API-006`]
3. **Hold screen necessity:** a cancel-only first iteration removed the main-menu flash but exposed a multi-tick gap → the neutral hold screen was required. [audit §G; `API-006`]
4. **Potion shift:** vanilla `InventoryEffectRenderer.updateActivePotionEffects` unconditionally shifts `guiLeft` to centered +60 whenever a rendering potion effect is active; only `GuiInventory` and `GuiContainerCreative` extend it, re-applying the shift every tick from `updateScreen()`. Since 1.8.9 has no `PotionShiftEvent`, `PotionShiftGuard` undoes the shift after the fact each tick. [audit §K; `API-007`]

## Important source locations

- Documentation: `1.8.9fix/README.md`, `1.8.9fix/docs/ARCHITECTURE.md`, `1.8.9fix/docs/CHANGELOG.md`, `1.8.9fix/docs/CHECKPOINTS.md`, `1.8.9fix/docs/INVESTIGATION.md`, `1.8.9fix/docs/TESTING.md`.
- Non-doc artifacts: `1.8.9fix/build.gradle`, `1.8.9fix/src/main/resources/mcmod.info`. [audit §A]
- Audit/extractions: `staging/_audit/offhand-189fix.md` §A–§Q; `API-006`/`007`; `MIXIN-012`/`013`; `staging/04` §16.
- Framework references: `docs/core/TARGET_ENVIRONMENT.md` §2; `docs/core/VALIDATION_AND_TESTING.md` §2; `docs/subsystems/EVENTS.md`; `docs/subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md` §5; `docs/subsystems/GUI_AND_CONTAINERS.md` §2.1; `docs/subsystems/CLIENT_SERVER_SEPARATION.md`; `docs/reference/FORGE_1.8.9.md` §3/§4/§8; `docs/reference/MINECRAFT_1.8.9.md` §5.
- The mod Java sources exist under `1.8.9fix/src/**` but were declared noise (read-only); this document records architecture only. [audit §A]
