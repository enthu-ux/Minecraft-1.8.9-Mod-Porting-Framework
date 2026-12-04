# TARGET_ENVIRONMENT
### Minecraft 1.8.9 Mod Porting Framework — the verified target baseline

- **Status:** populated from the approved architecture (`staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md`).
- **Evidence base:** `staging/extractions/` (records `BUILD-001`, `REG-*`, `API-*`, `MODEL-*`, `RENDER-*`, `TE-*`, `NET-*`, `ENERGY-*`, `COMPAT-*`), `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md`, `staging/02_SUBSYSTEM_PATTERNS.md`.
- **Scope:** the authoritative statement of *what the target is* and *what the target does and does not have*. Deeper per-API detail lives in `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, and `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`; this document defines the baseline and the capability map, and owns the absent-API list.
- **Unresolved items are marked** `UNRESOLVED`; no fact is invented.

---

## 1. Purpose

The verified target environment is **authority rank 2** for implementation details (`SOURCE_AUTHORITY.md`). This document pins that environment so every port builds against the same baseline and knows which capabilities exist, which do not, and where to find the detail.

## 2. The baseline (default target)

| Component | Value |
|---|---|
| Minecraft | **1.8.9** |
| Forge | **11.15.1.2318** (`1.8.9-11.15.1.2318-1.8.9`) |
| MCP mappings | **`stable_22`** |
| JDK | **8** |
| ForgeGradle | **2.1** (FG 2.1.3 observed) |
| Gradle | **2.7** (wrapper) |
| `runDir` | `run` |
| source/target compatibility | 1.8 |
| Source encoding | UTF-8 (required; `BUILD-014`) |

Evidence: `BUILD-001` (toolchain pinning), corroborated as the recurring contract across Actually Additions, Baubles, Friendly Chests, DartCraft, IC2 Classic, OpenBlocks, offhand, Refined Storage. Environment verification: `BUILD-012` (offline), `BUILD-014` (encoding), `BUILD-016` (hash receipt).

**Do not silently change the baseline.** A different target is only valid if the project explicitly documents it as a deviation (see §7).

## 3. What "verified target environment" means

The target is *verified* when its concrete facts have been established by authority rank 2/3 (`SOURCE_AUTHORITY.md` §9): reading the decompiled/mapped 1.8.9 sources, `javap` on target classes, and the `stable_22` mappings. Practical setup:

- A mapped/decompiled 1.8.9 source tree (the corpus used a shared tree, `drum-port-1.8.9/build/tmp/recompileMc/sources`).
- `joined.srg` + `stable_22` `methods.csv`/`fields.csv` for descriptor/SRG resolution.
- An **offline** dependency mirror (`file://` local Maven, e.g. `PORTING/localrepo` / `local-maven/`) because upstream repositories are dead or http-only and Gradle 2.7 cannot reuse cache metadata written by newer Gradle (`BUILD-012`).

## 4. Target capability map

Each row names a capability, its 1.8.9 status, and the authoritative record IDs. **The per-API mechanics live in the `docs/reference/*` documents; this list is the index.**

### 4.1 Present on 1.8.9 (use them)
- **Forge registry via `GameRegistry`** + `setRegistryName`; lowercase names; `GameData` mod-id prefixing (`REG-015`).
- **Capability API** (`forge.common.capabilities.*`, `CapabilityManager`, `@CapabilityInject`, `ICapabilityProvider`) (`REG-013`, `ENERGY-007`).
- **`@ObjectHolder`** (with force-load and post-preInit injection — see 4.3) (`REG-002`, `REG-004`).
- **Two event systems**: FML lifecycle events (`@Mod.EventHandler`) and `MinecraftForge.EVENT_BUS` gameplay events (`REG-008`).
- **`SimpleNetworkWrapper` / `IMessage` / `IMessageHandler` / `MessageContext`** + `addScheduledTask` (`NET-001`, `NET-002`, `NET-012`-class).
- **Access transformers** (`FMLAT`, `META-INF/*_at.cfg`) and coremods (`FMLCorePlugin`) (`MIXIN-014`, `MIXIN-015`).
- **`ISmartBlockModel` + `getExtendedState`**, `ModelBakeEvent`, `ModelLoader`, `IStateMapper`, `ModelResourceLocation` (client-only) (`MODEL-007`, `MODEL-008`, `MODEL-009`, `RENDER-004`).
- **TESR**, **`FastTESR`** (with `WorldRenderer` signature), **`GlStateManager`**, **`RenderingRegistry.registerEntityRenderingHandler`** (`RENDER-006`, `RENDER-007`, `RENDER-013`).
- **`FMLMissingMappingsEvent` / `MissingMapping.remap`** for registry-name migration (`REG-014`).
- **`TileEntity` `getDescriptionPacket` → `S35PacketUpdateTileEntity`** sync (`TE-004`, `NET-004`).
- **`MCMultiPart`** (the 1.8.9 multipart library) (`COMPAT-001`).
- **`ICrafting.sendProgressBarUpdate`** (short-width channel) (`API-012`).
- **Biome registry** (register biomes by name) (`WORLDGEN-019`).

### 4.2 Absent on 1.8.9 (do not assume; adapt)
| Absent API / feature | Arrived | Consequence | Record |
|---|---|---|---|
| Forge Energy (`net.minecraftforge.energy.*`, `CapabilityEnergy`) | 1.9 | substitute RF / mod-local energy | `ENERGY-002` |
| `RegistryEvent.Register<Block/Item>` | 1.9 | register during preInit | `REG-011` |
| `IForgeRegistry` / `IForgeRegistryEntry` | 1.9 | use `GameRegistry` + String names | `REG-016` |
| `ModelRegistryEvent` | 1.9 | bind models end of preInit | `API-003` |
| `ItemStack.isEmpty()` / `ItemStack.EMPTY` / `NonNullList` | 1.9 | `null` = empty | `API-002` |
| `ItemColors` / `BlockColors` registries | 1.9 | `getColorFromItemStack` / `colorMultiplier` | `ITEM-018` |
| `Capability.cast()` | later | unchecked `(T)` cast | `REG-013`, `ITEM-010` |
| `getUpdateTag` / `handleUpdateTag` | 1.9 | chunk NBT / `S35` only | `TE-005`, `NET-009` |
| `PotionShiftEvent` | 1.9 | no event; alternate handling | `API-007` |
| `IIcon` / `ISimpleBlockRenderingHandler` / `IItemRenderer` / per-feature `renderId*` | removed before 1.8.9 | JSON models + TESR/smart model | `RENDER-001` |
| `getTextureType()` (single atlas instead) | removed | all textures share one atlas | `MODEL-011` |
| legacy `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload` | removed | `SimpleNetworkWrapper` | `NET-001` |
| `ITextComponent`/`TextComponentString`/`TextFormatting` names | 1.9 | use `IChatComponent`/`ChatComponentText`/`EnumChatFormatting` | `API-016` |
| `hasWorld()` / `getContainer(...)` | renamed | `hasWorldObj()` / `getLockableContainer` | `TE-006` |
| public `TileEntity.worldObj` | protected | use `getWorld()` | `TE-019` |
| `getWorldTime()` as total time | split | use `getTotalWorldTime()` | `TE-007`, `API-013` |
| `getRegistryName()` returning `ResourceLocation` | later | returns `String` | `API-009` |

> **Note:** "Arrived 1.9" values are the *reason* the API is absent; they are not a claim about 1.9 implementation. Treat the **absence on 1.8.9** (`[V]`-verified in the extract) as the fact.

### 4.3 Present but with non-obvious behaviour (traps)
- **`@ObjectHolder` classes are force-loaded** (static initialisers run) → any client-only member crashes the dedicated server (`REG-002`); injection happens **after** preInit (`REG-004`).
- **Static `@SideOnly(CLIENT)` field** removed by `SideTransformer` leaves a dangling `<clinit>` `putstatic` (`REG-003`).
- **`BlockContainer.getRenderType()` defaults to `-1`** (invisible); override to `3` for a baked model (`RENDER-002`).
- **`EventBus.register(Class)` silently registers nothing** (`REG-007`, `MIXIN-010`).
- **Network handlers run off the game thread** (`NET-002`, `NET-007`).
- **Baked models cannot read a TE**; dynamic geometry needs `ISmartBlockModel`/TESR (`RENDER-004`).
- **Duplicate TE id throws** at registration (`REG-017`, `TE-001`).
- **Events expose public fields, not getters** (`API-010`).
- **`ItemStack.stackTagCompound` is private** (`API-011`).
- **`sendProgressBarUpdate` is 16-bit** (`API-012`).
- **The Forge mod id is capital-`Forge`** and lookup is case-sensitive (`API-001`).
- **Resource/registry/lang names are case-sensitive**; asset domain must equal the lowercased mod id (`MODEL-010`, `MODEL-017`, `API-004`).

## 5. Server environment

- The **dedicated server** must load every common class. `SideTransformer` enforces this by rejecting `@SideOnly(CLIENT)` classes and stripping annotated members (`REG-001`, `REG-005`).
- **A dedicated-server smoke is mandatory** before claiming client/server safety (`R-D5`; procedure in `VALIDATION_AND_TESTING.md`).
- Server-side sync uses `S35` description packets and the NBT carried by chunk packets (`TE-004`, `TE-005`).

## 6. Mods that explicitly deviate from the baseline

Recorded deviations (do not copy silently):
- **OpenBlocks** built against Forge **11.15.1.1722** while using **2318** as runtime ground truth (`staging/00` §3; `staging/07`).
- **AE1 1.7.10** project targets **1.7.10 / Forge 10.13.4.1614**, not 1.8.9 (`staging/04_MOD_SPECIFIC_KNOWLEDGE.md`).
- **BuildCraft source README** claims Java 11 for the 1.5.2 source, unrelated to the 1.8.9 port (`staging/07`).
- **brainstorming** is a from-scratch reimplementation, not a Forge mod (`staging/04`).

Any new deviation must be documented in the mod's own documentation (`mods/<mod>/`, e.g. `DECISIONS.md`) with the reason and evidence.

## 7. How to change the target (policy)

Only as an **explicit, documented deviation**:
1. State the new target and why the baseline cannot be used.
2. Re-verify the environment under authority rank 2/3 (`SOURCE_AUTHORITY.md` §9).
3. Re-derive the capability map (§4) and access transformers (`BUILD-018`).
4. Record the deviation and its evidence.

Do **not** upgrade "quietly" or mix targets across a port.

## 8. Unresolved / not yet established

- Exact internals of the FG 2.1 `:reobfJar` no-op and the run-task repack are `UNRESOLVED` (behaviour is documented; mechanism is not).
- The decompile pipeline detail (`joined.srg` + CSVs → SpecialSource → Vineflower, `BUILD-022`) is single-source `UNVERIFIED`.
- `setupDecompWorkspace` policy is contradictory across docs (`staging/07`).
- `TextureStitchEvent.Pre`-vs-bake ordering is documented only conceptually (`staging/06`).

## 9. References

- `SOURCE_AUTHORITY.md` — target as authority rank 2.
- `PORTING_PRINCIPLES.md` §4.F/§4.G — rules that depend on these facts.
- `VALIDATION_AND_TESTING.md` — how to set up and verify the environment.
- `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` — target-version facts and source→target deltas.
- `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md` — the per-API detail.

*Populated from the approved architecture; no technical fact invented. Unresolved items marked.*
