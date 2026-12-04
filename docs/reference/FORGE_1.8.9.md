# FORGE_1.8.9
### Forge 11.15.1.2318 technical reference (authority rank 2)

- **Target:** Minecraft 1.8.9, **Forge 11.15.1.2318**, MCP `stable_22`, ForgeGradle 2.1, Gradle 2.7, JDK 8.
- **Authority:** verified target environment. This file owns **Forge-only** API facts. Vanilla facts → `MINECRAFT_1.8.9.md`; symbol discovery → `MAPPINGS_AND_API_DISCOVERY.md`.
- **Evidence:** record IDs in `staging/extractions/`. Status labels per `docs/core/VALIDATION_AND_TESTING.md`.
- **Rule:** do not apply modern Forge (1.12+/1.16+) knowledge here. Only 1.8.9-verified facts; gaps flagged.

---

## 1. Mod lifecycle & entry

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `@Mod` class needs a **public** constructor | FML `JavaAdapter` reflection requires it. | `REG-010` | runtime crash→fix |
| Lifecycle via `@Mod.EventHandler` methods | `@PreInit`/`@Init`/`@PostInit`/`@ServerStarting` are gone; `FMLModContainer.gatherAnnotations` scans only `@Mod.EventHandler`; take the matching `FML*Event` parameter. | `REG-009` | `[V]` vs `Mod.java` |
| Two event systems | FML lifecycle events delivered to `@Mod.EventHandler`; Forge gameplay events on `MinecraftForge.EVENT_BUS`. | `REG-008` | project rule |
| `required-after:Forge@[11.15.1.2318,)` | The Forge mod id is capital-`Forge` (`ForgeModContainer.meta.modId = "Forge"`); dependency lookup is **case-sensitive** (lowercase `forge` fails). | `API-001` | runtime load failure→fix |

## 2. Registries (1.8.9 model)

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| No `RegistryEvent.Register<Block/Item>` | 1.9+. Register during **preInit**. | `REG-011` | `[V]` absent |
| No `IForgeRegistry` / `IForgeRegistryEntry` | 1.9+. 1.8.9 uses `RegistryNamespaced` + per-object `getRegistryName()` (returns `String`). | `REG-016`, `API-009` | `[V]` |
| Registration API | `GameRegistry.registerBlock` / `registerItem` + `block.setRegistryName(name)`; the name is **lowercase** and template-prefixed by the active mod id (`GameData.addPrefix`). | `REG-015` | `[V]` |
| Model binding | `ModelLoader.setCustomModelResourceLocation` at the **end of preInit**; there is no `ModelRegistryEvent`. Use `GameRegistry.findItem` inside preInit. | `MODEL-020`, `API-003`, `REG-004` | `[V]` |
| `@ObjectHolder` | Classes are **force-loaded** in preInit (`ObjectHolderRegistry.findObjectHolders` → `Class.forName(name, true, cl)`), so static initialisers run and any client-only member crashes the dedicated server. Field **injection happens after preInit** (fields are null during preInit). | `REG-002`, `REG-004` | `[V]`, server log |
| Duplicate registry id | Rejected — duplicate TE id throws `IllegalArgumentException: Duplicate id` at `GameRegistry.registerTileEntity`. | `REG-017`, `TE-001` | server boot |
| Registry-name migration | `FMLMissingMappingsEvent` + `MissingMapping.remap(Item/Block)` available for save-compat when renaming. | `REG-014`, `TE-014` | `[V]` |

## 3. Event bus

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `EventBus.register(Class)` silently registers **nothing** | It inspects the `Class` object, finds no `@SubscribeEvent`, and no-ops without error. Register an **instance** with instance `@SubscribeEvent` methods. | `REG-007`, `MIXIN-010` | runtime "Migrated" lines |
| Events expose **public fields**, not getters | e.g. `WorldEvent.world`, `ConfigChangedEvent.modID`, `GuiOpenEvent.gui`, `PlaySoundEvent`. `event.getWorld()` etc. do not exist. | `API-010` | `[V]` via `javap` |
| Capability attach asymmetry | Subscribing to the nested `AttachCapabilitiesEvent.Item` did **not fire** in one port; subscribing to the parent `AttachCapabilitiesEvent` + `instanceof Item` worked. **Exact mechanism `UNRESOLVED`.** | `REG-012`, `ITEM-009` | `PARTIALLY_VERIFIED` (probe-driven) |
| `Capability` has no `cast()` in 1.8.9 | Use an unchecked `(T)` cast. | `REG-013`, `ITEM-010` | `[V]` absent |

## 4. Client/server separation (Forge enforcement)

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| FML `SideTransformer` | A `@SideOnly(CLIENT)` **class** loaded on the SERVER throws `RuntimeException`; a `@SideOnly(CLIENT)` **field/method** is removed on the server. Removing a static field does **not** clean the `<clinit>` `<putstatic>` → `NoSuchFieldError`. | `REG-001`, `REG-003`, `MIXIN-016` | `[V]`, crashes |
| `@ObjectHolder` force-load amplifies the risk | See §2. Keep client types out of common/`@ObjectHolder` classes. | `REG-002`, `REG-006`, `MODEL-009` | server log |
| Removed client method → `NoSuchMethodError` on server | e.g. `IBlockAccess.getCombinedLight` is `@SideOnly(CLIENT)`; route through a side-aware proxy. | `REG-005` | `BUILD`/server |
| `ModelResourceLocation` / `IStateMapper` are client-only | Do not construct them eagerly in common code. | `MODEL-009`, `REG-006` | `[V]` |
| Use `getEffectiveSide()` | `FMLCommonHandler.getSide()` is physical. | `API-015`, `TE-008` | runtime |

## 5. Networking (`SimpleNetworkWrapper`)

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `SimpleNetworkWrapper` replaces the legacy stack | `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload` removed. One channel; `registerMessage(handler, IMessage.class, discriminator, Side)`. | `NET-001` | `BUILD` (`javap`) |
| Discriminators are per-channel and must be unique per type | They are encoded globally per channel (`SimpleNetworkWrapper`), not per side. Register fresh discriminators in preInit; do not reuse legacy numeric ids. | `NET-008` | `BUILD` |
| Handlers run on the netty thread | Schedule world/GUI work with `MinecraftServer.addScheduledTask` (server) or `Minecraft.addScheduledTask` (client), chosen by `MessageContext.side`. | `NET-002`, `NET-007` | `BUILD` + `USER` |
| TE description packet | `TileEntity.getDescriptionPacket()` → `S35PacketUpdateTileEntity`; `onDataPacket` → `readFromNBT`. 1.8.9 has no `getUpdateTag`/`handleUpdateTag`. The S35 handler applies data but does **not** re-render — mark the range for render update on live change. | `NET-004`, `TE-004`, `NET-009` | `[V]`/deploy |
| No server `addScheduledTask` on 1.7.10 | A 1.7.10-target fact (AE1): use a tick-drained queue. Not a 1.8.9 issue. | `NET-003` | doc-level |

## 6. Capabilities

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| Capability API present | `forge.common.capabilities.*`: `CapabilityManager`, `@CapabilityInject`, `ICapabilityProvider` all present. | `REG-013`, `ENERGY-007` | `[V]` |
| No `Capability.cast()` | See §3. | `REG-013` | `[V]` |
| `ITEM_HANDLER_CAPABILITY` registered but **not attached to players** | Forge 1.8.9 only registers it; `player.getCapability(ITEM_HANDLER_CAPABILITY)` returns null. Wrap the player inventory (`new PlayerMainInvWrapper(player.inventory)`). | `ENERGY-007`, `GUI-006` | deploy-verified |
| Capability attach to items | See the parent-event workaround in §3. | `REG-012` | `PARTIALLY_VERIFIED` |

## 7. Energy (target-relevant)

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| Forge Energy (`net.minecraftforge.energy.*`, `CapabilityEnergy`) does **not exist** in 1.8.9 | Arrived 1.9. Substitute the vendored CoFH RedstoneFlux (`cofh.api.energy`) or a mod-local model. | `ENERGY-002` | `[V]` |
| `cofh.api.energy` is not shipped by the ForgeGradle `api` source set | FG 2.1 `api` output is compile-only and not packed into the jar; a runtime-required API needs its own source set packed into the jar. | `ENERGY-001`, `BUILD-013` | server boot |
| Cross-mod RF classpath hazard | All mods share one classloader; the first copy of `cofh.api.energy` on the classpath wins. Newer/older copies can differ (`setCapacity(int)` removed; interface hierarchy inverted). Decouple storage from the API base; declare the full interface set. | `ENERGY-003`, `ENERGY-004`, `COMPAT-008` | hash-verified; retest pending |

> Cross-mod solutions (RF vendoring, `EnergyStorageAdv`) belong in `docs/subsystems/ENERGY_AND_CAPABILITIES.md`; this file records only the Forge facts.

## 8. Multipart, mixins, access transformers, coremods

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| 1.8.9 uses **MCMultiPart**, not `ForgeMultipart` | A partially-migrated multipart layer leaves stale dependency descriptors (e.g. `etc/core/dependancies.info`) that trigger downloads; remove them. | `COMPAT-001` | server boot |
| Access transformers | Applied via the `FMLAT` manifest entry; `META-INF/*_at.cfg`; `minecraft { accessTransformer ... }` applies at deobf time. ATs reference SRG names that change with MCP mappings → re-derive against `stable_22`. | `MIXIN-014`, `MIXIN-015`, `BUILD-018` | `BUILD`/runtime |
| Coremod manifest | `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` (when the jar also has an `@Mod`). Coremod transformers run **before** FML runtime deobfuscation. | `MIXIN-012`, `MIXIN-015` | harness/runtime |
| Mixin on Gradle 2.7 | No Mixin annotation processor; MixinBooter ships no compile-time AP; CleanMix 0.7.2 rejects classic owner-keyed refmaps → use **SRG-direct, refmap-less** mixins (`remap=false`). | `MIXIN-001`, `MIXIN-002`, `BUILD-015` | `BUILD` + mixin apply log |
| Reobf & annotations | FG 2.1 reobf converts **code** references to SRG but leaves **annotation strings** untouched (verified via `javap -v`). | `MIXIN-003` | `[V]` |
| Biomes registered by name | 1.5.2 numeric biome ids collide on 1.8.9's biome registry; register by name and write the effective id back to config. | `WORLDGEN-019` | user client PASS |

## 9. Entity / rendering registration

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `RenderingRegistry.registerEntityRenderingHandler(Class, IRenderFactory)` | Register during client preInit. | `RENDER-013` | `[V]` |
| `IStateMapper` / `ModelLoader.setCustomStateMapper` | Exists on 1.8.9 (client-only); used to map non-standard registry names to a clean asset domain. | `MODEL-008`, `MODEL-009` | `[V]` |

## 10. Compatibility hooks

| Fact | Detail | Evidence | Status |
|---|---|---|---|
| `Loader.isModLoaded` | Guard optional integrations; keep bodies reflective/no-op and try-caught. | `COMPAT-006` | `BUILD`; runtime `PARTIALLY_VERIFIED` |
| Hard dependency gate | A hard `required-after:mixinbooter` produces a clean missing-dependency screen rather than a `ClassCastException`. | `MIXIN-007` | runtime |

## 11. Known missing verification

- `AttachCapabilitiesEvent.Item` asymmetry — `UNRESOLVED`.
- Whether the RF decoupling/interface-set fix restores full interop — retests pending (`ENERGY-003/004`).
- `PartSidedPipe`/`Gas`/`InfuseType` client-only members risk (`RISK-1`, Mekanism) — monitoring.
- `setupDecompWorkspace` policy — contradictory across docs (`staging/07`).

## 12. References

- `MINECRAFT_1.8.9.md`, `MAPPINGS_AND_API_DISCOVERY.md`.
- `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`, `EVENTS.md`, `CLIENT_SERVER_SEPARATION.md`, `NETWORKING.md`, `ENERGY_AND_CAPABILITIES.md`, `MIXINS_AND_ACCESS_TRANSFORMERS.md`, `COMPATIBILITY.md`.
- `staging/extractions/04_registration_lifecycle_events.md`, `05_networking_sync.md`, `06_energy_capabilities_compat.md`, `08_mixins_asm_at.md`, `12_vanilla_api_traps.md`.
