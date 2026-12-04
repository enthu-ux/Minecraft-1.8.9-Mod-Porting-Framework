# IMPLEMENTATION_NOTES — Logistics Pipes

> **There is no LP implementation.** These notes are the *plan's* mapping from source API to the
> 1.8.9 target, restated from the delta/matrix with record IDs. Nothing here has been executed.

## Important implementation details
- **Volume estimates (source):** LP = 628 Java files; `ForgeDirection` 103/514, `Icon` 46, network 147 (126 packets), `cpw.mods.fml` 150/281, `GL11` 51/460, proxies 49 (`LP_1.8.9_PORT_DELTA.md` Appendix A, lines 354–367).
- **The port is mechanical by design** (§0, lines 33–34); risk framing (§9, lines 265–272): uniform sweeps S1/S4/S5/S6 are the bulk but mechanical; "hard-but-bounded" = icon/model migration (46 files) and liquid migration (23 files); "Architecture: **none required**".
- **No implementation artifacts exist** in `lp\` (audit §B/§C); no `src`, `build.gradle`, or jar.

## Target API differences (1.8.9 vs source)
Each item is *planned* (source-verified in the matrix §A/§C where noted). Verification handling follows `docs/core/VALIDATION_AND_TESTING.md`.
- **Direction:** `ForgeDirection` → `EnumFacing`; BC port already did this (623 `EnumFacing`, 11 stray `ForgeDirection`) — "copy its direction helpers" (§1 S1, lines 47–48). Record `TE-019`-adjacent; general rule `R-A1`/`R-B1`.
- **Icon/model:** `Icon`→`TextureAtlasSprite`, `IconRegister`→`TextureMap`, `registerSprite(ResourceLocation)` (§1 S2; matrix §A #3–6). Record `MODEL-005` (blockstate refs relative to `models/block/`).
- **Liquids:** `LiquidStack`→`FluidStack`, `ITankContainer`→`IFluidHandler` (§1 S3; matrix §A #7–8).
- **Networking:** `Packet250CustomPayload`/`IPacketHandler` gone → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`/`MessageContext` (§1 S4; matrix §A #9–10) — records `NET-001`, `NET-002`.
- **FML moves:** `cpw.mods.fml.*`→`net.minecraftforge.fml.*`; `@ForgeSubscribe`→`@SubscribeEvent`; tick handlers→`TickEvent.*` (§1 S5; matrix §A #21–23). Record `REG-009` (`@PreInit`/`@Init`/`@PostInit`→`@Mod.EventHandler`).
- **World/TE:** `TileEntity.worldObj` is `protected` in 1.8.9 → use `getWorld()`; `hasWorldObj()` replaces `hasWorld()` (§1 S9; `LP_1.8.9_VERIFICATION_MATRIX.md` §B C4). Extraction record **`TE-019`** (`staging/extractions/07_tileentity_worlddata.md`).
- **Time:** `world.getWorldTime()` is time-of-day; use `getTotalWorldTime()` for intervals (§8, line 259; matrix §A #26). Record `TE-007`/`API-013`.
- **Rendering:** no `VertexBuffer` in 1.8.9; `Tessellator.getInstance().getWorldRenderer().begin(...)/endVertex()` + `Tessellator.draw()` (§1 S6; matrix §A #12–15); `GL11` → `GlStateManager` (1.8.9 caches GL state; record `RENDER-006`).
- **Models:** `"elements":[]` invalid; a model needs `elements` XOR `parent`; `parent` resolves under `models/`; UTF-8 BOM rejected; non-square atlas textures rejected; `EnumWorldBlockLayer` cutout needed for transparency (§8, lines 254–258) — records `MODEL-001`, `MODEL-002`, `MODEL-012`.
- **Registration:** `LanguageRegistry` still present but `@Deprecated` (§1 S7; matrix §B C3); `PlayerInteractEvent.Action` still used, `EnumHand`/`EnumActionResult` are 1.9+ (§1 S5; matrix §B C1).
- **Verify-only (source-compatible, not assumed):** `ISidedInventory`, `IInventory`, `NBTTagCompound` (§1 S8, line 107).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
LP is a 1.5.2→1.8.9 port, so the 1.5.2 delta is the authority for mapping intent (`staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.1). Refer to, do not duplicate:
- `docs/core/TARGET_ENVIRONMENT.md` — 1.8.9 baseline + absent-API list (`IIcon`, `ISimpleBlockRenderingHandler`, `IItemRenderer`; Forge Energy absent; `RegistryEvent` absent).
- `docs/core/SOURCE_AUTHORITY.md` — behaviour from source, implementation from target; deviation/conflict policy.
- `docs/core/VALIDATION_AND_TESTING.md` — build/reobf/deploy ritual and verification labels.
- `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.
- `docs/subsystems/NETWORKING.md` (`SimpleNetworkWrapper`, `addScheduledTask`), `MODELS_AND_TEXTURES.md`, `RENDERING.md`, `TILE_ENTITIES_AND_DATA.md`, `BLOCKS_AND_ITEMS.md`, `COMMON_MIGRATION_PROBLEMS.md`.
- Extraction IDs: `TE-019`, `MODEL-005`, `NET-001`, `NET-002`, `RENDER-006`, `REG-009`, `API-013`, `TE-007`.

## Port-specific workarounds (labelled as workarounds)
- **None** — no implementation exists, so no workarounds have been made. *(The plan reuses BC-port patterns rather than workarounds: direction helpers §1 S1; liquid reference `PipeTransportLiquids` §1 S3; networking shell §1 S4; metadata→properties + `IStateMapper` §8.)*
- **Rejected/removed by plan:** the ASM coremod (§5, lines 201–212) — recorded as removed, not a workaround.
