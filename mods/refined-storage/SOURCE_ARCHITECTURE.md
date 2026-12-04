# SOURCE_ARCHITECTURE — Refined Storage (Tree A)

## Original mod architecture
- Source: Refined Storage 0.7.19 on MC 1.9.4 (`refined storage\refined storage 1.9.4\`) (audit §B).
- Entry point: `RefinedStorage` (`@Mod`) → `CommonProxy` / `ClientProxy` / `ServerProxy` (audit §C, §I; `ARCHITECTURE.md`).
- Registry surface: `RefinedStorageBlocks` (20 blocks), `RefinedStorageItems` (10 items); 18 tile entities (audit §C, `ARCHITECTURE.md`).
- Networking: `SimpleNetworkWrapper` messages. Count reported inconsistently — `ARCHITECTURE.md`/`FEATURES.md` say 17 packets; `PORTING_STATUS.md` says 19 messages (audit §P.1; `UQ-BUILD-5`).
- GUI surface: `GuiHandler` + `RefinedStorageGui` IDs 0–16 (17 GUI IDs) (audit §C).
- Integration points: JEI plugin (`M07`); Storage Drawers compat (`M09`); MFR `DeepStorageUnit` explicitly excluded (audit §C, §E; `COMPAT-002`/`COMPAT-003`/`COMPAT-004`).
- 1.8.9 adaptation rule (as documented): "preserve all of the above; smallest mechanical change only" (audit §I; `ARCHITECTURE.md`).

## Important classes and systems
Per `PORTING_LOG.md` milestone headings (audit §C):
- Foundation: `block/BlockBase`, casing/quartz blocks + items, `item/ItemBase`, `TileBase`, registries, recipes, models.
- Network foundation: `api/*` (17 files), `tile/config/*`, `cofh/api/*` RF vendored.
- Controller core: slaves, controller/grid/relay, backend, containers, 4 messages.
- Cable + crafter/transmitter blocks.
- Grid behavior + 7 messages + Grid/crafting-settings GUIs.
- Remaining 11 machines + items + solderer registry + 13 GUIs + full `GuiHandler`.
- JEI support; `ProcessingPatternEncoder`; Storage Drawers compat; 1.2.x monitor rework + crafting preview.
- Documented inventory: "20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers"; parity audit counts "218 classes" (audit §D).

## Dependencies (required/optional/embedded; licenses)
Per `DEPENDENCIES.md` and audit §B/K (`ENERGY-008`):
- Required: Minecraft 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, ForgeGradle 2.1, Gradle 2.7.
- Embedded/vendored: RedstoneFlux API 1.8 (`cofh.api.energy`) vendored from source, whitespace-identical to `RedstoneFlux-API-1.8-master`; **LGPLv3**, attribution kept (`ENERGY-008`).
- Optional (`M09`): Storage Drawers API vendored from source (`com.jaquadro` tree, 51/51 files) (`COMPAT-002`).
- JEI: `deobfCompile mezz.jei:jei_1.8.9:2.28.18.186` (provided scope; never shaded) (`COMPAT-004`).
- Excluded per user decision: MFR `DeepStorageUnit` API (`DeepStorageUnitStorage`) (`COMPAT-003`).
- Licence: Refined Storage MIT (`LICENSE.md`; audit §A).

## Mechanics and data flow
- Controller-centric storage network: controller / grid / relay + storage backends; slaves wired to controller; `api/*` defines the network interfaces (audit §C).
- Energy: mod-local energy plus the vendored RF-1.8 bridge; RF treated as core, "kept (core, not dropped)" (audit §I, `PORTING_LOG.md` `## Incompatibility register`; `ENERGY-002`).
- Sync: `SimpleNetworkWrapper` messages (grid behavior, crafting settings, monitor) (audit §C).
- No fluids in the 0.7.19 port ("port has no fluids"), so the 1.2.x monitor rework was item-only (audit §K.33; `PORTING_LOG.md` `## M10`).
- Source quirks preserved (by design): "processor-gated recipes need solderer progression"; "crafting_upgrade ModelBakery quirk (source-faithful)" (audit §F, `PORTING_STATUS.md`).

## Important source locations
- Original source (read-only): `refined storage\refined storage 1.9.4\` (audit §A, §B).
- Port target tree: `refined storage\refined storage 1.8.9\` (docs `PORTING_STATUS.md`, `PORTING_LOG.md`, `ARCHITECTURE.md`, `FEATURES.md`, `DEPENDENCIES.md`, `RENDERING.md`) (audit §A).
- Vendored RF API reference copy: `refined storage\RedstoneFlux-API-1.8-master\` (audit §A, K.26).
