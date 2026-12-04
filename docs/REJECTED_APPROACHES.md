# REJECTED_APPROACHES
### Approaches that were tried and did not work

- **Owns:** the live summary of failed/rejected approaches. **Full catalogue (≈130 entries):** `staging/05_REJECTED_APPROACHES.md`.
- Each entry cites record IDs from `staging/extractions/`. Labels: **DEFINITIVE** = rejected at runtime/in-game; **CONDITIONAL** = environment/version/source-specific; **SILENT** = failed without an error.
- This file records failures; it does **not** re-explain the working solution (see the linked subsystem/reference doc).

> Never re-try a DEFINITIVE rejection without new evidence. A CONDITIONAL rejection may work under different conditions — verify first.

## 1. Build / reobf / deployment (`BUILD-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| Trusting `:reobfJar` "ran" | FG 2.1 can silently no-op inside `gradlew build` | explicit `reobfJar` + two-direction `javap` | `BUILD-002` |
| `javap` "`func_` present" as the gate | overrides carry SRG names regardless of remap | require mapped call present **and** MCP names absent | `BUILD-005` |
| Single byte-scan | transient read / failed `javap` scores 0 | scan twice + positive mapped-call check | `BUILD-006` |
| Verify-then-smoke-then-deploy | `runServer`/`runClient` repack `build/libs` unmapped | deploy the verified jar before smoke, no Gradle between | `BUILD-004`, `BUILD-011` |
| Bare `gradlew clean` | destroys reusable decompiled MC sources | delete specific output subdirs | `BUILD-008` |
| Diagnosing code before confirming deployed jar identity | a stale deploy mimics a bug | hash receipt both sides | `BUILD-020` |

## 2. Models / blockstates / assets (`MODEL-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| `parent` + `elements` in one model | parser throws `found both` | geometry `elements` only / children `parent` only | `MODEL-001` |
| `"parent": "item/generated"` | does not exist on 1.8.9 | `builtin/generated` + explicit `display` | `MODEL-002`, `MODEL-018` |
| `block/block` / bare `cube` | do not exist | `block/cube` | `MODEL-003` |
| `"model": "mod:block/foo"` | `block/` auto-prepended → doubled path | write relative to `models/block/` | `MODEL-005` |
| `"scale": 0.55` scalar | JsonArray required | `[0.55,0.55,0.55]` | `MODEL-019` |
| `custom` fluid data without `forge_marker` | vanilla parser drops it (all fluids water) | add `"forge_marker": 1` | `MODEL-015` |
| Registering the same texture file twice | orphans the first sprite | one sprite per file | `MODEL-014` |
| "`#inventory` breaks file lookup" theory | **DISPROVEN** — Forge strips `#.*` | rely on stripping / register variants | `MODEL-024` |
| Missing `.png.mcmeta` on a non-square strip | atlas rejects it | ship `{"animation":{}}` | `MODEL-012/013` |

## 3. Rendering / TESR (`RENDER-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| Baked-cable prototype (1st attempt) | broke thin-neighbour geometry in-game (**root cause not established**) | keep TESR; later retry via `ISmartBlockModel` | `RENDER-020` |
| BLOCK quads with `.normal()` / item order | corrupts POSITION → black slabs | BLOCK `POSITION/COLOR/TEX/LIGHTMAP` | `RENDER-008` |
| Porting newer-version GL code blindly | 1.8.9 caches GL state | `GlStateManager` + restore | `RENDER-006` |
| Per-endpoint TESR for a beam | frustum-culled (`isGlobalRenderer` absent) | `RenderWorldLastEvent` | `RENDER-016` |
| Per-quad diffuse opt-out | does not exist on 1.8.9 | `ao=false` / unshaded quads | `RENDER-009` |
| SOLID layer with transparent trim | opaque seams | CUTOUT/TRANSLUCENT + baked alpha | `RENDER-015` |

## 4. Registration / events / side (`REG-*`, `MIXIN-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| `EventBus.register(SomeHandler.class)` | **SILENT** no-op on 1.8.9 | register an instance | `REG-007`, `MIXIN-010` |
| Nested `AttachCapabilitiesEvent.Item` subscription | never fired (mechanism `UNRESOLVED`) | parent event + `instanceof` | `REG-012`, `ITEM-009` |
| Client-only members in common/`@ObjectHolder` classes | server crash | client proxy | `REG-002/006` |
| `@SideOnly(CLIENT)` static field with initialiser | dangling `<clinit>` `putstatic` | move to client class | `REG-003` |
| `Capability.cast()` | absent on 1.8.9 | unchecked `(T)` cast | `REG-013` |
| Waiting for `RegistryEvent`/`ModelRegistryEvent` | absent on 1.8.9 | register in preInit | `REG-011`, `API-003` |

## 5. Networking (`NET-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| Mutating GUI/world from the netty handler | client NPE / disconnect | `addScheduledTask` | `NET-007`, `GUI-003` |
| Reusing legacy numeric packet ids as discriminators | not unique per channel | fresh discriminators; legacy id as payload | `NET-008` |
| Relying on chunk NBT alone for live state | client never updates | `S35` + render-range update | `NET-009` |
| "Assume `sendUsePacket` is needed" | single-mod assumption (`UNVERIFIED`) | verify per mod | `NET-006` |

## 6. Energy / capabilities / compat (`ENERGY-*`, `COMPAT-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| Subclassing cofh `EnergyStorage` directly | version-unstable; another mod's newer copy wins the classpath | `EnergyStorageAdv` (decoupled) + full interface set | `ENERGY-003/004/010` |
| `getField()` reflection for protected energy fields | **WORKAROUND that silently fails** | decouple, or `getDeclaredField` | `ENERGY-005` |
| Encoding a 32-bit value on one progress bar | short truncation | split lo/hi, capacity first | `API-012`, `NET-005`, `GUI-005` |
| Shipping a runtime-required API in the FG `api` set | not on runtime/in jar | dedicated source set packed into the jar | `ENERGY-001`, `BUILD-013` |
| Direct references to an optional mod's types | `NoClassDefFoundError` when absent | `isModLoaded` + compat stubs | `COMPAT-006` |
| Leaving ForgeMultipart descriptors | stale download attempt | MCMultiPart; remove descriptor | `COMPAT-001` |

## 7. TileEntities / world data (`TE-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| `shouldRefresh` = `getBlock() != getBlock()` | misses same-block upgrades | identity-property comparison | `TE-002` |
| Reading `getBlockMetadata()` on the client | render-stripped meta | AT the raw field | `TE-013`, `MIXIN-011` |
| `getMetaFromState` returning a constant | collapses states → corruption | bijective mapping | `TE-013` |
| Probing neighbours without a chunk guard | `StackOverflowError` | `chunkExists` + lazy rebuild | `TE-009` |
| Registering a TE twice | `IllegalArgumentException: Duplicate id` | register once | `TE-001`, `REG-017` |

## 8. Mixins / ASM / AT (`MIXIN-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| Classic owner-keyed refmap on CleanMix 0.7.2 | `Invalid REFMAP JSON` | SRG-direct, refmap-less, `remap=false` | `MIXIN-002`, `BUILD-015` |
| Matching MCP/SRG names in a coremod | transformers run **before** runtime deobf → silent no-op | cover all three namespaces | `MIXIN-012` |
| A mixin extending its own target | startup crash | extend the superclass | `MIXIN-005` |
| `@Invoker`/`@Accessor` for a superclass member | only target-declared members resolve | second mixin + interface forwarder | `MIXIN-004` |
| Held-item coremod geometry sealing (v1–v9) | "each seal bought a new artifact"; residual gaps pre-existing | event fixes; coremod removed | `MIXIN-013` |

## 9. Items / GUI / worldgen (`ITEM-*`, `GUI-*`, `WORLDGEN-*`)

| Rejected approach | Why it failed | Use instead | Record |
|---|---|---|---|
| Unified inventory index for offhand | armor math `getSizeInventory()-1-k` | additive storage (size stays 40) | `ITEM-001/002` |
| Roll 0 on asymmetric held blocks | inverted/unlit in third person | roll 170 (geometry-dependent) | `ITEM-014`, `RENDER-014` |
| Hand-rolled GUI tab framework | did not match; user rejected | copy the real framework | `GUI-004` |
| `drawDefaultBackground()` + super | double dim | let super dim | `GUI-001` |
| `getPickBlock` returning full-meta drops | strict `isItemUsed` match fails | canonical stack | `API-008` |
| Worldgen triggering chunk generation | cascading/recursive generation | guard generation | `WORLDGEN-018` |

## 10. Silent failures (always check for these)

`register(Class)` (`REG-007`), baked textures not stitched (`RENDER-019`), `getField()` reflection (`ENERGY-005`), dev-env log noise mistaken for failure (`BUILD-017`), coremod before deobf (`MIXIN-012`), and a stale deployed jar (`BUILD-020`).

## References

- Full catalogue: `staging/05_REJECTED_APPROACHES.md`.
- Rules: `docs/core/PORTING_PRINCIPLES.md` (R-A3, R-B2).
- Owning subsystem/reference docs linked per row.
