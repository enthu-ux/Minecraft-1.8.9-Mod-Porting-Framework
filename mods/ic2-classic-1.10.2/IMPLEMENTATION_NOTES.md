# IMPLEMENTATION_NOTES — IC2 Classic (1.10.2 line)

Source of record: `...\PORTING\{ARCHITECTURE,API_DELTA,RENDERING,STATE,AUDIT,ASSUMPTIONS}.md`, `PORTING_LOG.md`, and audit `staging\_audit\ic2-classic.md` §G.2/§I.2/§K/§M/§N.

## Important implementation details
- **Port/adapt/reimplement/stub/drop** per ledger row (`FEATURE_LEDGER.md` §intro).
- **Rendering pipeline ported essentially as-is**; explicitly **do NOT** convert to vanilla JSON models (`ARCHITECTURE.md` §A). Sprite-sheet `SubIcon` + custom `IBakedModel` pipeline.
- **Cables:** `ModelCable implements ISmartBlockModel` + `getExtendedState` (`ARCHITECTURE.md` §L).
- **Machines:** 16 metadata states; facing/active in `getActualState` (`ARCHITECTURE.md` §I).
- **TESR rule:** "never convert a TESR to baked rendering for performance alone" (`RENDERING.md` §intro; `RENDER-001`).
- **Networking:** `@NetworkField` sync via the **ported IC2 `NetworkManager`**; Forge GUI-open bridge; `ChunkUpdater` deferred; `@NetworkField` retention must be **RUNTIME** (`ARCHITECTURE.md` §N).
- **Container sync:** window properties are shorts → split large values into two 16-bit halves (`API-012`/`NET-005`/`GUI-005`).
- **Post-slice structural audit is mandatory:** `scripts\audit_port.ps1` → `audit_decl.txt`/`audit_methods.txt`; every diff triaged FIXED/DEFERRED (`AUDIT.md` §Ritual; `PORT_PLAN.md` §Cross-slice rules).
- **Deploy order:** build → verify jar → copy to Prism → verify hash → smoke LAST (`ASSUMPTIONS.md` A-13; extraction `BUILD-011`).
- **Smoke harness pins `level-seed=1`** for deterministic FLAT spawn (`STATE.md` §Environment facts).

## Target API differences (1.8.9 vs 1.10.2 source)
- `Item.getRegistryName()`/`Block.getRegistryName()` return **String** (not `ResourceLocation`) (`API_DELTA.md` §1.31; `API-009`).
- **Eager client-only `ModelResourceLocation` array** in a server-loaded class → `NoClassDefFoundError`; fix = `Object[]` + lazy construction in `@SideOnly(CLIENT)` methods (`API_DELTA.md` §1.31; `REG-006`).
- `IForgeRegistryEntry`/`IForgeRegistry` do not exist; use `OutputBuffer.writeForgeEntry`/`InputBuffer.readForgeRegistryEntry`; enchant by `effectId` (`API_DELTA.md` §1.26; `REG-016`).
- `net.minecraft.util.math.{BlockPos,AxisAlignedBB}`→`net.minecraft.util.{...}`; `IBlockState` has no `isFullCube()`; `Block.SoundType` via `setStepSound` (`STATE.md` §Key 1.8.9 deltas).
- 1.8.9 derives block-state ids as `blockId << 4 | metadata` (16 states/block) (`STATE.md`).
- `TileEntity.getDescriptionPacket`/`onDataPacket` (`S35PacketUpdateTileEntity`); `markBlockForUpdate` queues it (`NET-004`/`TE-004`).
- `MinecraftServer.getPlayerList()`→`getConfigurationManager()` (`STATE.md`).
- Off-hand/`EnumHand` absent; `ItemStack.EMPTY`→`null`; `stack.stackSize` public field (`API_DELTA.md` §1.2/§1.3; `API-002`).
- Event getters absent (fields): `WorldEvent`/`ConfigChangedEvent`/`GuiOpenEvent`/`PlaySoundEvent` (`API_DELTA.md` §1.13/§1.16/§1.19; `API-010`).
- `!isSimulating()`/`getEffectiveSide()` for single-player machine facing/GUIs (`API_DELTA.md` §1.11; `API-015`/`TE-008`).
- Text/potion constants renamed (`API_DELTA.md` §1.4/§1.12/§1.22; `API-016`).
- Forge Energy absent in 1.8.9 (`ENERGY-002`).

## Reusable framework references (docs/core, docs/reference, docs/subsystems)
- `docs\core\VALIDATION_AND_TESTING.md` — verification taxonomy + build/reobf/deploy ritual.
- `docs\core\PORTING_WORKFLOW.md`, `docs\core\SOURCE_AUTHORITY.md`, `docs\core\TARGET_ENVIRONMENT.md`.
- `docs\reference\MINECRAFT_1.8.9.md`, `docs\reference\FORGE_1.8.9.md`, `docs\reference\MAPPINGS_AND_API_DISCOVERY.md`.
- `docs\subsystems\RENDERING.md`, `MODELS_AND_TEXTURES.md`, `NETWORKING.md`, `REGISTRIES_AND_LIFECYCLE.md`, `CLIENT_SERVER_SEPARATION.md`, `COMMON_MIGRATION_PROBLEMS.md`.
- Extraction records: `REG-006`, `REG-016`, `TE-020`, `API-009`, `API-010`, `API-012`/`NET-005`/`GUI-005`, `API-015`/`TE-008`, `RENDER-001`/`RENDER-004`/`RENDER-011`, `MODEL-007`, `BUILD-002`…`BUILD-007`/`BUILD-011`/`BUILD-016`/`BUILD-017`, `ENERGY-002`.

## Port-specific workarounds (labelled as workarounds)
- **(WORKAROUND)** `Object[]` + lazy `@SideOnly(CLIENT)` construction to avoid the eager `ModelResourceLocation` server crash (`REG-006`).
- **(WORKAROUND)** Null-guard unported item fields (crop right-click NPE; ported as null-safe access) (`PORTING_STATUS.md`; audit §N).
- **(WORKAROUND)** `ao=false` for crossed plant quads; `uvLocked=false` + half-texel UV inset for atlas bleed (`PORTING_STATUS.md` crop black-patch entry; `MODEL-025`).
- **Reobf iron gate (not a workaround, a required ritual):** explicit `gradlew reobfJar` after a full build; `javap` gate on **MCP-name absence** plus a present mapped call; scan twice (`BUILD-002`/`BUILD-005`/`BUILD-006`). FG 2.1 `:reobfJar` inside `gradlew build` can silently no-op.
- **Deploy-before-smoke (required ritual):** `runServer`/`runClient` repack `build/libs` unmapped (`BUILD-004`/`BUILD-011`).
- **No `gradlew clean` destruction:** delete stale build subdirs, not the decompiled MC sources (`BUILD-008`).
