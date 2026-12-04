# SOURCE_ARCHITECTURE — Baubles
## Original mod architecture
Baubles 1.5.2 (1.12.2) adds wearable "bauble" slots to the player inventory, backed by a Forge player capability. The 1.8.9 port mirrors the source package layout (`staging/_audit/baubles-friendlychests.md` §C; `baubles/Baubles 1.8.9/ARCHITECTURE.md` §Modules). Upstream README describes "a mod api that adds 7 bauble slots to the players inventory"; the port ships 8 (deliberate, user-directed — see below and CONFLICT-013).

## Important classes and systems
- `baubles.api` — `BaubleType`, `IBauble`, `BaublesApi`, `inv/BaublesInventoryWrapper`, `cap/*`, `render/IRenderBauble` (`ARCHITECTURE.md` §Modules).
- `baubles.common` — `@Mod` class `Baubles`, `CommonProxy`, `ClientProxy`, `Config`, `container/`, `event/`, `network/`, `items/ItemRing` (`ARCHITECTURE.md` §Modules).
- `baubles.client` — `ClientEventHandler`, `BaublesRenderLayer`, `gui/` (`ARCHITECTURE.md` §Modules).
- Capability storage + sync: baubles live in a Forge player capability `BaublesContainer` (an `ItemStackHandler` with change flags), persisted as `Items`/`Size` NBT, cloned on death/dimension, synced per slot (`ARCHITECTURE.md` §Key design points).
- Network: open-GUI packets C→S, slot sync S→C; `/baubles` command (view/clear/help + aliases) (`ARCHITECTURE.md` §Modules; `FEATURES.md`).

## Dependencies (required/optional/embedded; licenses)
- Required runtime: Forge for 1.8.9; dependency string must use capital-`Forge` (`API-001`; `DEPENDENCIES.md` §Required).
- Build toolchain: JDK 8, ForgeGradle 2.1, Gradle 2.7 (`DEPENDENCIES.md` §Build toolchain; machine-specific JDK path documented there).
- Embedded/optional addons: `baubles.api` is the public surface used by addons; IC2 Classic bundles `baubles.api` in its JAR (`staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §7).
- License: no LICENSE file in the tree; README states CC BY-NC-SA 3.0; "the port adds none" (`staging/_audit/baubles-friendlychests.md` §A; `DEPENDENCIES.md`).

## Mechanics and data flow
- Items opt in via the `IBauble` item capability, auto-wrapped for `instanceof IBauble` at LOWEST priority (`ARCHITECTURE.md` §Key design points; `REG-012`/`ITEM-009`).
- Container = vanilla inventory + 4 armor slots + bauble column(s) + main + hotbar; shift-click routing uses source logic with 1.8.9 slot math (`ARCHITECTURE.md` §Key design points).
- 1.8.9 adaptations: no `EntityEquipmentSlot`/offhand → armor via int-index vanilla pattern, shield slot dropped and its GUI position (96,62) reused by the user-directed 8th ring slot; 8 slots (`BAUBLE_SLOTS=8`, `RING(1,2,7)`, `TRINKET(0..7)`, `SlotBauble(7)`) (`ARCHITECTURE.md` §1.8.9 adaptations items 1–2; `ITEM-008`).

## Important source locations
- `baubles/Baubles 1.8.9/PORTING_LOG.md` (primary log), `ARCHITECTURE.md`, `FEATURES.md`, `RENDERING.md`, `DEPENDENCIES.md`, `PORTING_STATUS.md`.
- Read-only source: `baubles/Baubles 1.12.2/` (README + changelog).
- Shared 1.8.9 ground-truth decompiled tree cited by both this mod and Friendly Chests: `drum-port-1.8.9/build/tmp/recompileMc/sources` (`staging/_audit/baubles-friendlychests.md` cross-mod notes).
- Audits: `staging/_audit/baubles-friendlychests.md` §C/§I/§K.
