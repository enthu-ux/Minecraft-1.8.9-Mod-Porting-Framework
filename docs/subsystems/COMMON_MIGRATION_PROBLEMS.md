# COMMON_MIGRATION_PROBLEMS
### Cross-cutting migration pitfalls and a pre-flight checklist

- **Owns:** the cross-cutting index of recurring migration problems. It **does not** restate fixes — each row points to the owning document, which holds the authoritative explanation.
- **Evidence:** `staging/extractions/` record IDs; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` for deltas.
- **Use:** scan this before porting a feature; it lists the failures that recur across mods and source versions.

---

## 1. The most common silent failures (highest priority)

| Symptom | Root cause | Owning doc | Record |
|---|---|---|---|
| Handler/migration never runs, no error | `EventBus.register(Class)` is a silent no-op | `subsystems/EVENTS.md` | `REG-007`, `MIXIN-010` |
| Production crash `NoSuchMethodError`/`AbstractMethodError` | stale/unmapped or MIXED reobf jar; inherited-call not remapped | `core/VALIDATION_AND_TESTING.md`, `subsystems/...` | `BUILD-002`–`010` |
| Server crash on a client build | client-only class/member reachable from common/`@ObjectHolder` code | `subsystems/CLIENT_SERVER_SEPARATION.md` | `REG-001`–`006` |
| `missingno` everywhere | `"scale": 0.55` scalar, wrong parent, case/domain mismatch, unregistered variant | `subsystems/MODELS_AND_TEXTURES.md` | `MODEL-002/010/019/021` |
| Block invisible | `BlockContainer.getRenderType()` default `-1` | `subsystems/RENDERING.md` | `RENDER-002` |
| `cofh.api.energy` missing at runtime | FG `api` source set not shipped | `subsystems/ENERGY_AND_CAPABILITIES.md` | `ENERGY-001` |
| Player inventory handler null / shift-pull freeze | `ITEM_HANDLER_CAPABILITY` not attached to players | `subsystems/GUI_AND_CONTAINERS.md` | `GUI-006` |
| Client NPE on GUI open | GUI mutated on the netty thread | `subsystems/NETWORKING.md` | `NET-007` |
| Old worlds lose content | registry rename without `FMLMissingMappings` | `subsystems/REGISTRIES_AND_LIFECYCLE.md` | `REG-014` |

## 2. By source version (target always 1.8.9 unless noted)

See `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` for the full delta list. High-frequency items:

| Source → target | Recurring problems | Owning doc |
|---|---|---|
| **1.5.2 → 1.8.9** | `@PreInit`/`@NetworkMod` removal; `BlockContainer` render type; `getWorldTime`→`getTotalWorldTime`; `ItemStack.stackTagCompound` privacy; removed `IIcon`/ISBRH | `reference/*`, `subsystems/*` |
| **1.6.4 → 1.7.10** | (AE1 only) `GlStateManager` caching; no server `addScheduledTask` | `reference/MINECRAFT_1.8.9.md` note |
| **1.7.10 → 1.8.9** | ForgeMultipart→MCMultiPart; `getRegistryName()` String; absent Forge Energy; model JSON; RF packaging | `reference/FORGE_1.8.9.md` |
| **1.9/1.9.4 → 1.8.9** | absent `ModelRegistryEvent`/`RegistryEvent`; `builtin/generated` parent; offhand layout | `reference/*`, `subsystems/*` |
| **1.10.2 → 1.8.9** | `getRegistryName` String; event fields vs getters; `IChunkProvider`; `getRecipes()` confusion | `reference/MINECRAFT_1.8.9.md` |
| **1.11.2 → 1.8.9** | absent Forge Energy; capabilities attach gaps; snake_case/case issues | `subsystems/ENERGY_AND_CAPABILITIES.md` |
| **1.12.2 → 1.8.9** | no `getStateForPlacement`/`hasWorldObj`; no DataFixers; `register(Class)` no-op; per-mod ASM targets absent | `subsystems/REGISTRIES_AND_LIFECYCLE.md`, `subsystems/EVENTS.md` |

## 3. By category

- **API absence** — always confirm presence via source/`javap`; the absent-API list is owned by `docs/core/TARGET_ENVIRONMENT.md` §4.2.
- **Renames/type changes** — `ItemStack`, `getRegistryName`, `worldObj`, `hasWorldObj`, `getLockableContainer`, text/potion classes, `Slot.onPickupFromSlot` (`reference/MINECRAFT_1.8.9.md`).
- **Model/asset** — `subsystems/MODELS_AND_TEXTURES.md`.
- **Rendering** — `subsystems/RENDERING.md`.
- **Data/TE** — `subsystems/TILE_ENTITIES_AND_DATA.md`.
- **Networking** — `subsystems/NETWORKING.md`.
- **Side safety** — `subsystems/CLIENT_SERVER_SEPARATION.md`.
- **Energy/compat** — `subsystems/ENERGY_AND_CAPABILITIES.md`, `subsystems/COMPATIBILITY.md`.
- **Build/reobf** — `docs/core/VALIDATION_AND_TESTING.md`.

## 4. Pre-flight checklist (before implementing a feature)

- [ ] Locate every API the source uses; classify present / absent / renamed (`reference/MAPPINGS_AND_API_DISCOVERY.md`).
- [ ] Confirm the source's registry names, NBT keys, and formulas (source authority).
- [ ] Decide baked vs TESR vs smart model for any rendering.
- [ ] Plan client/server separation (no client types in common classes).
- [ ] Plan model/asset registration timing (end of preInit).
- [ ] Plan sync (S35 / chunk NBT / scheduled packets).
- [ ] Identify optional integrations and their guards.
- [ ] Add a milestone entry with acceptance criteria and evidence (`core/PORTING_WORKFLOW.md`).

## 5. Rejected approaches to avoid (see `docs/REJECTED_APPROACHES.md` when populated)

- Baked-cable first prototype (`RENDER-020`, `UNRESOLVED` cause).
- The OpenBlocks `#inventory` file-lookup theory (disproven) (`MODEL-024`).
- Hand-written classic refmaps on CleanMix (`MIXIN-002`).
- Direct `getField()` reflection for protected energy fields (workaround) (`ENERGY-005`).
- Coremod held-item geometry sealing ("each seal bought a new artifact") (`MIXIN-013`).
- `register(Class)` event registration (`REG-007`).

## 6. Missing verification / conflicts

- The full conflict register is `staging/07_DOCUMENTATION_CONFLICTS.md`; the live summary is `docs/KNOWN_LIMITATIONS.md`.
- Several verification gaps (RS drive disks, AA client visuals, potion-shift, offhand first-person) are catalogued in `staging/06_UNRESOLVED_QUESTIONS.md`.

## 7. References

- All `docs/reference/*` and `docs/subsystems/*`.
- `docs/core/SOURCE_AUTHORITY.md`, `docs/core/VALIDATION_AND_TESTING.md`.
- `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md`, `staging/07_DOCUMENTATION_CONFLICTS.md`.
