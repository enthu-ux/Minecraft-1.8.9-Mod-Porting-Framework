# IMPLEMENTATION_NOTES — Thermal Expansion (Copy A, "classic")

> Copy A: TE 2.4.6.0 + CoFH Core 1.5.2.5, MC 1.5.2 → 1.8.9. Source tree `thermal expansion classic\`.
> Audit `staging\_audit\thermal-expansion.md`; records cited by ID from `staging\extractions\`.

## Important implementation details
- One jar carries both mod containers (`CoFHCore` + `ThermalExpansion`) — `ARCHITECTURE.md` §"One jar, two mod containers"; `PORT_PLAN.md` §Rules.
- Registry model: numeric id + 4-bit metadata → registry name + `IBlockState` + `IProperty`; machine type as `IProperty<Integer>`; facing property — `ARCHITECTURE.md` §Registry model.
- Tile entities: `updateEntity()` → `ITickable.update()`; coords → `pos`; description packet → `SPacketUpdateTileEntity` — `ARCHITECTURE.md` §Tile entities.
- Networking: `SimpleNetworkWrapper` on channel "CoFH"; CoFH packet id space preserved; main-thread scheduling — `ARCHITECTURE.md` §Networking; `S1-D3`; `NET-001`/`NET-002`.
- GUI energy/fluid sync: `ICrafting.sendProgressBarUpdate` is 16-bit; split large values capacity-first across bar indices and reassemble client-side — `S6-D3`; `NET-005`; `docs\subsystems\NETWORKING.md`.
- Rendering: baked machine model + TESR; energy-cell/tesseract frame is a 12-quad hollow shell (outer + 6 inner plates); core UVs copied verbatim from `CCModel.generateBlock` — `RENDERING.md` §Energy cell/§Tesseracts; `RENDER-012`.
- Textures: never register the same texture file twice; share one sprite object between keys that resolve to the same file — `RENDERING.md` §Known deviations; `CF2-9`; `MODEL-014`.
- Block item vs plain item icons: 1.5.2 drew block items via the ISBRH `renderInventoryBlock` (per-type sprite + core), plain items via `IItemRenderer.renderItem` — audit §K.

## Target API differences (1.8.9 vs source 1.5.2)
- `cpw.mods.fml.*` → `net.minecraftforge.fml.*`; `ForgeDirection` → `EnumFacing`; 4-bit metadata → `IBlockState`/`IProperty` — `API_DELTA.md` §General; `REG-009`; `REG-015`.
- `@NetworkMod` / `Packet250CustomPayload` → `SimpleNetworkWrapper` — `API_DELTA.md` §General; `NET-001`.
- `net.minecraftforge.liquids` package gone → Forge fluid API; `ITankContainer.fill(int,..)` overloads dropped; `canFill`/`canDrain` added — `API_DELTA.md` §Fluids; `S3-D1`/`S6-D5`.
- `IIcon`/`registerIcons`/`RenderBlocks`/ISBRH replaced by baked models + TESR / smart model — `ARCHITECTURE.md` §Rendering; `RENDER-001`/`RENDER-002`.
- `BlockContainer.getRenderType()` defaults to `-1` (block invisible); override to `3` — `CF1-2`; `RENDER-002`.
- Item model scalar `"scale"` must be a JsonArray (1.9+ scalar form rejected) — `MODEL-019`; `CF1-1`/`S1-F1`.
- Flat item parent must be `builtin/generated`, never `item/generated` (1.9+) — `MODEL-002`; `S6-F1-1`.
- Forge fluid/custom blockstates silently ignore `custom` without `"forge_marker": 1` (every fluid loaded as water) — `MODEL-015`; `S6-F1-3`.
- Multi-frame texture (height ≠ width) must ship `.png.mcmeta` (`{"animation":{}}`) — `MODEL-013`; `MODEL-012`.
- `ItemStack.stackTagCompound` is private → use accessors (CoFH `setTagInfo` helper updated) — `API-011`; audit §K.
- Render type `2` is the legacy chest path; `LayerHeldItem` adds a 0.375 scale to `renderType == 2` ItemBlocks (do not double-apply) — `ITEM-015`; `RENDER-014`; `S3-F4-1`.
- `OreDictionary.getOres` returns `List`, not `ArrayList`; Forge `Configuration` retained (same class in 1.8.9) — `API_DELTA.md` §General.
- `1.5.2` `cofh.block.BlockFluidClassic` was upstreamed into Forge — `PORTING_LOG.md` `S6-D1`.

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- Rules: `docs\core\PORTING_PRINCIPLES.md` (R-F1/R-F2/R-I1), `docs\core\TARGET_ENVIRONMENT.md` §4, `docs\core\VALIDATION_AND_TESTING.md` §2/§3, `docs\core\SOURCE_AUTHORITY.md` §7.
- Reference: `docs\reference\MINECRAFT_1.8.9.md`, `docs\reference\FORGE_1.8.9.md`, `docs\reference\MAPPINGS_AND_API_DISCOVERY.md`.
- Subsystems: `docs\subsystems\MODELS_AND_TEXTURES.md` (`MODEL-012/013/015/019`), `docs\subsystems\RENDERING.md` (`RENDER-012`, `ITEM-011/015`), `docs\subsystems\ENERGY_AND_CAPABILITIES.md` (`ENERGY-009`), `docs\subsystems\NETWORKING.md` (`NET-005`), `docs\subsystems\GUI_AND_CONTAINERS.md` (`NET-005`/`GUI-005`), `docs\subsystems\ITEMS_AND_INVENTORY.md` (`ITEM-011`/`ITEM-015`).
- Extraction records cited above: `NET-005`, `MODEL-012`, `MODEL-013`, `MODEL-014`, `MODEL-015`, `MODEL-019`, `RENDER-002`, `RENDER-012`, `RENDER-022`, `ITEM-011`, `ITEM-015`, `ENERGY-009`, `REG-009`, `REG-015`, `API-011`.

## Port-specific workarounds (labelled as workarounds)
- **WORKAROUND:** Hardened Glass uses a direct-craft stand-in because the Induction Smelter is not implemented (`S6-D7`) — `PORTING_STATUS.md` §Blocked.
- **Documented stub:** BuildCraft item-pipe insertion "stays stubbed" until the plugin slice (`S5-D6`) — `PORTING_LOG.md`.
- **Faithfulness (not a workaround):** `PowerProviderTesseract` double-inversion preserved verbatim (`S5-D8`); `PowerProviderAdv.configure(0, 2, …)` semantics preserved verbatim — `API_DELTA.md` §Energy.
- **Superseded / unresolved:** `S1-D1` local-namespace energy decision was superseded by `S2-D7` (shaded `buildcraft.api.power` restored; "collision fear was unfounded"); both texts remain — do not resolve (`staging\07` CONFLICT-118).
