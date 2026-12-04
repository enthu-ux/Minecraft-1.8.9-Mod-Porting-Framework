# IMPLEMENTATION_NOTES — Actually Additions

## Important implementation details
- **Block states:** keep the r26 `PropertyInteger meta` scheme on `BlockBase` (`getStateFromMeta`/`getMetaFromState`); encode 1.11.2 multi-property states into meta. Evidence: `ARCHITECTURE.md` item 1; `API_DELTA.md` §3; staging/03 §A.1.
- **Energy:** `net.minecraftforge.energy` absent → vendored CoFH RF `IEnergyStorage`. `CustomEnergyStorage` "re-applies saved energy *after* level restoration (guard against the classic clamp-on-load bug)". Evidence: `ARCHITECTURE.md` item 2; `ENERGY-002`, `ENERGY-006`.
- **TE sync:** no `getUpdateTag`/`handleUpdateTag`; keep `getDescriptionPacket` → `S35PacketUpdateTileEntity`; expose the 1.11.2 `NBTType` enum on top. Evidence: `ARCHITECTURE.md` item 3; `TE-004`.
- **Networking:** port generic `PacketServerToClient` / `PacketClientToServer` + `IDataHandler` 1:1; delete per-purpose packets. Evidence: `ARCHITECTURE.md` item 4; `NET-001`/`NET-002`.
- **Text:** `IChatComponent` / `ChatComponentText` / `EnumChatFormatting` / `StatCollector`. Evidence: `ARCHITECTURE.md` item 5; `API-016`.
- **Items:** no `EnumHand`, no `ItemStack.EMPTY`; use `StackUtil.isStackEmpty`; `ItemStackHandler` + `SlotItemHandler` unchanged. Evidence: `ARCHITECTURE.md` item 6; `API-002`.
- **Absent APIs:** no Forge `RegistryEvent`, `SoundEvent`, `NonNullList`, `DataParameter`. Evidence: `ARCHITECTURE.md` item 7; `REG-011`, `API-016`.
- **Laser relay beam:** per-endpoint TESR removed; `RenderWorldLastEvent` handler (`RenderLaserEvent`) drawing with `AssetUtil#renderLaser` (0.35 alpha, 0.05 half-width, red, 120-tick spin), both endpoints loaded, midpoint ≤64 blocks. Evidence: `TE-003`; `RENDER-016`; `PORTING_LOG.md` §SLICE 2b.
- **Storage crate (`blockGiantChest`):** AA-specific model/texture; see-through slivers fixed via `isFullCube()` / `isOpaqueCube()` → false; crate break particles ("missingno") fixed by adding `"particle"` to the model. Evidence: `PORTING_LOG.md` §SLICE 2 / §SLICE 2b; audit §G, §M.
- **`MOD_ID` case:** the fork's `ModUtil.MOD_ID` is capitalised `"ActuallyAdditions"`; build localisation keys from `MOD_ID_LOWER`. Evidence: `API-004`; `PORTING_LOG.md` §SLICE 1b.
- **Registry names:** r26 is camelCase (`block_coal_generator` is the 1.11.2 snake_case form); `BlockBase` uses meta. Evidence: `API_DELTA.md` §8; audit §K.

## Target API differences (1.8.9 vs source)
The source→target delta is recorded under `1.11.2 → 1.8.9` in `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.7, citing the AA records:
- **Capabilities:** `common.capabilities.*` exists but the item-handler capability is not attached to players (wrap the player inventory) — `ENERGY-007` / `GUI-006`.
- **Energy:** mod-local + RF bridge (Option A); `EnergyStorageAdv`-style decoupling — `ENERGY-002` / `ENERGY-010`.
- **Text/hand/sound:** `net.minecraft.util.text.*` absent → `IChatComponent` / `ChatComponent*`; no `EnumHand`/offhand; no `SoundEvent` → string names. Evidence: `API-002` / `API-016`.
- **Registry/asset `snake_case` debate:** `FEATURE_LEDGER.md` requires a mass rename + `FMLMissingMappings`, later "REVOKED — user curates". Evidence: `REG-014` / `TE-014` (CONFLICT-005; **not resolved**).
- **`MOD_ID` case bug:** `API-004`.
- **`isGlobalRenderer()` absent → `RenderWorldLastEvent`** (AA laser relay): `RENDER-016`.
- **First-attempt per-endpoint TESR removed:** `RENDER-016` / `TE-003`.
- General target facts (register in preInit, models at end of preInit, `builtin/generated`, `block/cube`, one stitched atlas, S35 sync, 16-bit progress bars) live in `docs/core/TARGET_ENVIRONMENT.md` §4 and `staging/03` §A — referenced, not restated.

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- `docs/core/PORTING_PRINCIPLES.md` — R-A1 (behaviour = source, implementation = target), R-B1 (preserve identity), R-I1 (substitute energy), R-I2 (decouple storage), R-I3 (guard optional integrations), R-I4 (record embedded licences), R-H5 (null empty `ItemStack`), R-F1/R-F2 (models/atlas).
- `docs/core/TARGET_ENVIRONMENT.md` §4.1 (present), §4.2 (absent: Forge Energy, `RegistryEvent`, `ModelRegistryEvent`, `ItemStack.EMPTY`, `NonNullList`, `getUpdateTag`, `IIcon`), §4.3 (traps: `@ObjectHolder` force-load, `BlockContainer` renderType −1).
- `docs/core/SOURCE_AUTHORITY.md` §2/§3 (rank 1 behaviour vs rank 2 implementation).
- `docs/core/VALIDATION_AND_TESTING.md` §2 (labels), §3 (build ritual).
- `docs/reference/FORGE_1.8.9.md` §2 (registries), §5 (networking), §6 (capabilities), §7 (energy).
- `docs/reference/MINECRAFT_1.8.9.md` §1 (ItemStack), §2 (models/textures), §3 (rendering/TESR), §6 (TE data).
- `docs/subsystems/MODELS_AND_TEXTURES.md`, `RENDERING.md`, `ENERGY_AND_CAPABILITIES.md`, `REGISTRIES_AND_LIFECYCLE.md`, `NETWORKING.md`, `TILE_ENTITIES_AND_DATA.md`, `WORLDGEN.md`.

## Port-specific workarounds (labelled as workarounds)
- **`RenderWorldLastEvent` instead of a global TESR** — a substitution forced by the absent `isGlobalRenderer()`; labelled a workaround for a target-version limitation (`TE-003`; `UQ-RENDER-7`). The universal part is "any frustum-independent beam on 1.8.9" (staging/03 §A.4).
- **`MOD_ID_LOWER` localisation key** — workaround for the capitalised fork `MOD_ID` (`API-004`).
- **CoFH RF as the energy model** — a substitution (not a workaround) required by the absent Forge Energy (`ENERGY-002`).
- **93 orphan textures** — a documented baseline condition with no remediation plan stated (audit §F; `MODEL-016`).
- **Preserved r26 names** — the naming decision is self-marked "REVOKED — user curates"; if any rename were executed, an `FMLMissingMappings` table would be required (`REG-014`; CONFLICT-005/007; **not resolved**).
