# 02 — SUBSYSTEM PATTERNS
### Cross-mod relationship analysis — Category C (Subsystem Patterns)

- **Scope:** reusable technical approaches organised by subsystem: Rendering; Blocks & items; Tile entities; Networking; GUI & containers; World generation; Energy systems; Registries; Events; Configuration; Client/server separation; Compatibility.
- **Inputs:** the 216 extraction records (`staging/extractions/`, IDs cited inline), `staging/_audit/` reports, original port docs.
- **Analysis only; no implementation and no final documentation.**
- Each pattern gives: originating mods (+ source→1.8.9), the original problem, root-cause comparison, solution comparison, equivalence verdict, differences/limitations, verification, and cross-referenced candidate IDs from `01_UNIVERSAL_CANDIDATES.md`.

**Equivalence vocabulary:** `ENGINE-EQUIVALENT` · `FUNCTIONALLY-EQUIVALENT` · `ANALOGOUS` · `PROVISIONAL` (see 01 §0).
Verification is reported as the *documented* level (compile ≠ runtime).

---

## 1. Rendering

| Pattern | Records | Mods (source→1.8.9) | Equivalence | Verification |
|---|---|---|---|---|
| Static → baked; dynamic → TESR/smart model (no ISBRH) | RENDER-001 | EU (1.7.10), Thermal (1.5.2/1.7.10), OpenBlocks (1.12.2), IC2 (1.10.2) | ENGINE-EQUIVALENT | user-verified (docs) |
| `BlockContainer.getRenderType()` default `-1` → override `3` | RENDER-002 | OpenBlocks, EU, AE1 | ENGINE-EQUIVALENT | javap + user-verified |
| TESR-only blocks ship no blockstate; `builtin/entity` | RENDER-003 | IC2 (both) | ENGINE-EQUIVALENT | in-game batches |
| `ISmartBlockModel`/`getExtendedState` for neighbour/state geometry | RENDER-004 | IC2, OpenBlocks, Thermal, BuildCraft, RS, AE1 | ENGINE-EQUIVALENT | partial (jar; user pending) |
| Bake keyed by blockstate location; registry name must match | RENDER-005 / U-009 | IC2, RS, BuildCraft | FUNCTIONALLY-EQUIVALENT | user report + fix |
| `GlStateManager` + lighting/alpha restore | RENDER-006 / U-024 | BuildCraft, IC2, AA, EU | ENGINE-EQUIVALENT | client-verified (docs) |
| `FastTESR` uses `WorldRenderer` signature on 1.8.9 | RENDER-007 | OpenBlocks (1.12.2) | ENGINE-EQUIVALENT | javap + user-verified |
| Vertex formats: BLOCK POS/COLOR/TEX/LIGHTMAP (no NORMAL); ITEM adds NORMAL+PADDING | RENDER-008 | IC2, AA, RS, OpenBlocks | ENGINE-EQUIVALENT | in-game fixes |
| No per-quad diffuse opt-out; `FaceBakery` values; `ao=false` | RENDER-009 / ITEM-016 | IC2, EU, Thermal | ENGINE-EQUIVALENT | partial |
| Opaque TESR cells store 0 light → per-face neighbour light | RENDER-010 | IC2 | version-specific | in-game (docs) |
| Multi-pass renderers: port every pass | RENDER-011 | AE1, Thermal | ENGINE-EQUIVALENT | AE1 pending retest; TE user-verified |
| Coplanar overlay z-fight → panel+overlay / inset | RENDER-012 | AE1, Thermal | FUNCTIONALLY-EQUIVALENT | partial |
| Entity renderer registration via `IRenderFactory` in client preInit | RENDER-013 | BuildCraft, OpenBlocks, IC2 | ENGINE-EQUIVALENT | client-verified |
| `RendererLivingEntity` flip roll 170 | RENDER-014 / ITEM-014 | EU | geometry-specific | user-verified |
| Render layers / alpha / translucency | RENDER-015 / U-023 | EU, Thermal, OpenBlocks | ENGINE-EQUIVALENT | user-verified |
| `isGlobalRenderer()` absent → `RenderWorldLastEvent` | RENDER-016 / TE-003 | AA (1.11.2) | version-specific | build-verified; client unverified |
| Texture stitch: explicit `TextureStitchEvent.Pre`; no duplicate sprite | RENDER-019 / U-007 | OpenBlocks, Thermal | ENGINE-EQUIVALENT | user-verified |
| Baked cable migration rejected in-game (keep TESR) | RENDER-020 | IC2 | REJECTED (first attempt) | rejected; later retried |
| TESR frame-late flicker during chunk rebuild | RENDER-021 | Thermal (1.7.10) | version-specific | user-verified after structural fix |
| Animated strips need `.png.mcmeta`; atlas rejects non-square | RENDER-022 / MODEL-012/013 | Thermal, BuildCraft | ENGINE-EQUIVALENT | user-verified |

**Notable comparison — TESR vs baked (RENDER-001/004/020/021):**
- *Problem:* 1.8.9 removed `ISimpleBlockRenderingHandler`/`IItemRenderer`/per-feature `renderId*`; static geometry should bake; dynamic geometry cannot read the TE from a static baked model.
- *Root causes:* identical (no state argument on `IBakedModel`; no custom render types). Thermal's frame-late flicker is a distinct TESR-vs-chunk-pipeline limit → forced a `BakedMachineModel` (`ISmartBlockModel` over `ExtendedBlockState`).
- *Solutions:* EU "baked models, no TESR" for static; IC2/OpenBlocks/Thermal/RS/AE1 use `ISmartBlockModel`/`getExtendedState` for dynamic. IC2's first baked-cable attempt was **rejected in-game** (RENDER-020) then succeeded via the 1.10.2 port's working mechanism — the same mod, two different outcomes → **do not treat "baked cable" as universally good or bad**.
- *Equivalence:* `ENGINE-EQUIVALENT` for the selection rule; the migration outcome is **instance-specific**.
- *Conflicts:* IC2's own docs disagree on whether the backport has "zero TESRs" vs "machines = TESR" (see 07).

**Thin area (see 06):** exact reason 1.8.9 needs `GlStateManager` caching is **not established** (RENDER-006/007).

---

## 2. Blocks and items

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| `parent` XOR `elements` | MODEL-001 / U-005 | BuildCraft, IC2, Thermal, AA, AE1, OpenBlocks, RS, EU | ENGINE-EQUIVALENT | VERIFIED (parser rejection) |
| Flat items `builtin/generated` (`item/generated` absent) | MODEL-002 / U-005 | AA, AE1, OpenBlocks, RS | ENGINE-EQUIVALENT | VERIFIED |
| `block/cube` (not `block/block`/`cube`) | MODEL-003 | OpenBlocks, IC2, AA | ENGINE-EQUIVALENT | VERIFIED |
| Sub-cube item models elements-only | MODEL-004 | IC2 (both) | pattern | VERIFIED |
| Blockstate `model` refs relative to `models/block/` (double-`block/` bug) | MODEL-005 | AE1, BuildCraft, AA | ENGINE-EQUIVALENT | VERIFIED (named Forge method) |
| Enumerate every variant combination | MODEL-006 | OpenBlocks | ENGINE-EQUIVALENT | VERIFIED |
| Explicit `display` transforms | MODEL-018 / RENDER-018 / U-006 | 8 mods | ENGINE-EQUIVALENT (mechanism) | user-verified |
| `"scale"` must be a JsonArray | MODEL-019 | Thermal | ENGINE-EQUIVALENT | VERIFIED |
| Model bind at end of preInit (no `ModelRegistryEvent`) | MODEL-020 / API-003 | OpenBlocks, Baubles, DartCraft, Thermal | ENGINE-EQUIVALENT | VERIFIED |
| `registerItemVariants` for every mesh MRL | MODEL-021 / U-009 | RS, OpenBlocks | FUNCTIONALLY-EQUIVALENT | VERIFIED |
| custom `StateMap` suppresses `inventory` variant | MODEL-022 | RS | version-specific | PARTIALLY |
| `IModel.bake` returns `IFlexibleBakedModel` | MODEL-023 | RS | ENGINE-EQUIVALENT | PARTIALLY |
| Item file resolution / `#inventory` stripping / `accepts()` prefix | MODEL-024 | OpenBlocks, RS | partial | **REJECTED theory** (#-poisoning) + partial fix |
| UV/atlas bleed: `uvLocked=false` + half-texel inset | MODEL-025 | IC2 | workaround | PARTIALLY |
| JSON encoding: BOM, comma decimals, missing `uv` | MODEL-026 | BuildCraft | ENGINE-EQUIVALENT | VERIFIED |
| Stale/duplicate registrations regress assets | MODEL-027 | EU, BuildCraft | ENGINE-EQUIVALENT | PARTIALLY |
| Item model per-meta cache / damageable metadata collapse | ITEM-017 | EU, Thermal | ENGINE-EQUIVALENT | VERIFIED |
| Item colour: no `ItemColors`/`BlockColors`; use `getColorFromItemStack`/`colorMultiplier` | ITEM-018 | JEI, IC2, RS, Thermal | ENGINE-EQUIVALENT | VERIFIED |
| `RenderItem` overwrites baked vertex colours | ITEM-011 | Thermal, EU, RS | ENGINE-EQUIVALENT | VERIFIED |
| Held roll 170 / `LayerHeldItem` 0.375 | ITEM-014/015 | EU, AE1, IC2, Thermal | geometry-specific | VERIFIED |
| Offhand additive storage / NBT slot 150 / armor math | ITEM-001,002,003 | offhand (1.9) | 1.9→1.8.9-specific | VERIFIED |
| Baubles 8th slot / capability attach | ITEM-008,009 | Baubles (1.12.2) | mod-specific | partial |

**Notable comparison — item orientation (`display`):** OpenBlocks spent **four** fix loops chasing a non-existent `item/generated` parent before reaching the `builtin/generated`+explicit-`display` conclusion (RENDER-018/U-006). This is an individually documented failure of the "looks like 1.12.2" assumption; the fix is corroborated by AE1/RS/EU/IC2.

**Conflict:** OpenBlocks' early "MRL `#inventory` breaks file lookup" theory is explicitly marked **WRONG** (MODEL-024) and is preserved as a rejected approach (→ 05).

---

## 3. Tile entities

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| Duplicate TE id → hard crash | TE-001 | Mekanism | ENGINE-EQUIVALENT | server boot |
| `shouldRefresh` identity-property rule | TE-002 | Mekanism, Friendly Chests | ENGINE-EQUIVALENT | runtime (user) |
| TE sync via `S35` description packet | TE-004 / U-022 | EU, RS, AA | ENGINE-EQUIVALENT | user / deploy |
| Chunk packets carry only `writeToNBT`; no update-tag | TE-005 / U-022 | RS | ENGINE-EQUIVALENT | deploy-verified |
| Renames: `hasWorldObj`, `getLockableContainer` | TE-006 | Friendly Chests | version-specific | compile-fixed |
| `getWorldTime` vs `getTotalWorldTime` | TE-007 / U-015 | BuildCraft, Thermal | ENGINE-EQUIVALENT | BUILD + smoke |
| `getEffectiveSide()` single-player fix | TE-008 / API-015 | AE1, IC2 | ENGINE-EQUIVALENT | runtime |
| Chunk-load recursion guard | TE-009 / U-021 | AE1 (1.7.10), IC2 (1.8.9) | ANALOGOUS | smoke |
| NBT id as registry-name String → save-compat no | TE-010 | AE1, RS | version-specific | doc/deploy |
| Contents-on-pickup persistence | TE-011 | EU, OpenBlocks | ANALOGOUS | user-verified (EU) |
| Registry/TE-id preservation | TE-012 | Mekanism, AE1, EU, Friendly Chests | policy | mixed |
| `getStateFromMeta`/`getMetaFromState` bijectivity | TE-013 | AA, Thermal, Friendly Chests | ENGINE-EQUIVALENT | fixed + user PASS |
| `FMLMissingMappings` on rename | TE-014 | AA | **conflict** | plan-level only |
| Comparator formula from source | TE-015 | EU | mod-specific | user-verified |
| Capability attach to TE/player | TE-016 / ENERGY-007 / REG-012 | RS, Baubles | partial | partial |
| Ghost tile shadowing restored TE | TE-017 | DartCraft | ENGINE-EQUIVALENT | user PASS |
| `validate()` must call `super.validate()` | TE-018 | EU | ENGINE-EQUIVALENT | BUILD |
| `worldObj` protected → `getWorld()` | TE-019 | LP (plan) | version-specific | doc-level |
| Missing base TE registration | TE-020 | IC2 (1.10.2) | checklist | audit-level |

**Notable comparison — metadata preservation (TE-013):** Thermal's non-bijective `getMetaFromState` corrupted chunk data; Friendly Chests read render-stripped `getBlockMetadata()` on the client. Different symptoms, same root class (metadata must be bijective and read via the correct accessor). Solutions converge. `ENGINE-EQUIVALENT`.

**Conflict:** AA `FMLMissingMappings` — one doc plans a mass rename with a remap table; another (self-marked REVOKED) cancels it and says no table is needed (TE-014/REG-014 → 07).

---

## 4. Networking

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| `SimpleNetworkWrapper` replaces legacy packet stack | NET-001 / U-012 | BuildCraft, DartCraft, AE1, Thermal | ENGINE-EQUIVALENT | BUILD (javap) |
| Handlers off game thread → `addScheduledTask` | NET-002 / U-012 | BuildCraft, DartCraft, AE1, Thermal, offhand, Mekanism | ENGINE-EQUIVALENT | BUILD + user |
| 1.7.10 has no server `addScheduledTask` → tick queue | NET-003 | AE1 (target 1.7.10) | target-specific | doc-level |
| TE description packet `S35` | NET-004 / TE-004 | EU, AE1, Thermal, Baubles, BuildCraft | ENGINE-EQUIVALENT | javap + user |
| GUI bar sync truncated to `short` | NET-005 / API-012 / GUI-005 | Thermal, IC2 | ENGINE-EQUIVALENT | harness at 120000 RF |
| `sendUsePacket` dropped | NET-006 | EU | single-mod | **UNVERIFIED** |
| Off-thread GUI mutation → NPE | NET-007 / GUI-003 | Mekanism | ENGINE-EQUIVALENT | user-verified |
| Fresh discriminators; one class per legacy packet | NET-008 | DartCraft | ENGINE-EQUIVALENT | BUILD |
| Server→client: chunk NBT only; S35 no re-render | NET-009 | RS | ENGINE-EQUIVALENT | deploy-verified |
| Client-only types out of common/packet classes | NET-010 / U-010 | Mekanism | ENGINE-EQUIVALENT | BUILD/server |

**Notable comparison — thread safety (NET-002/007, GUI-003):** BuildCraft schedules via `CoreProxy.schedulePacketTask`; Mekanism schedules via `Minecraft.addScheduledTask` in `ClientProxy.handleTeleporterUpdate`. Same rule, different call sites → `FUNCTIONALLY-EQUIVALENT`. The 1.7.10 AE1 exception (NET-003) is a **target-version** boundary.

**Unresolved:** NET-006 (`sendUsePacket` dropped) is a single-mod decision the audit classifies as an **unverified assumption** (→ 06).

---

## 5. GUI and containers

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| `GuiContainer` self-dims; avoid double `drawDefaultBackground()` | GUI-001 / API-005 | Baubles | ENGINE-EQUIVALENT | screenshot; parity reasoning |
| GUI texture flood-fill / slot-art replacement | GUI-002 | Baubles, offhand, Tinkers | ANALOGOUS | pixel-measured |
| GUI button update off netty thread → NPE | GUI-003 / NET-007 | Mekanism | ENGINE-EQUIVALENT | user-verified |
| Copy the real tab framework, don't approximate | GUI-004 | DartCraft | lesson | BUILD; user verdict pending |
| Progress-bar `short` truncation (client view) | GUI-005 / NET-005 / API-012 | Thermal | ENGINE-EQUIVALENT | harness + smoke |
| Shift-pull: no player `ITEM_HANDLER_CAPABILITY` | GUI-006 / ENERGY-007 | RS | ENGINE-EQUIVALENT | deploy-verified |
| Port the canvas/layout, not just slot coords | GUI-007 | offhand | ENGINE-EQUIVALENT | user-verified |
| Container slot indices / shift-click routing | GUI-008 | offhand, RS | ANALOGOUS | partial |
| BFS/graph discovery guard | GUI-009 / TE-009 | BuildCraft, AE1, IC2 | ANALOGOUS | BC verified; AE1 stack-overflow fix |

**Notable comparison — 1.8.9 GUI API surface (API-014):** Baubles/IC2 had to replace `getGuiLeft()`, `renderHoveredToolTip()`, 4-arg `drawButton`, and the `onPickupFromSlot` return type; `Slot` fields and container indices differ. `ENGINE-EQUIVALENT` API-version facts.

---

## 6. World generation

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| HashMap iteration order is a parity dependency | WORLDGEN-001 | brainstorming (vanilla 1.8.9) | language-specific | jhash_parity green (docs) |
| RNG draw order / short-circuits | WORLDGEN-002 | brainstorming | ENGINE-EQUIVALENT | harness-caught |
| Biome-cache index transposition | WORLDGEN-003 | brainstorming | ENGINE-EQUIVALENT | parity green |
| Cave vs ravine liquid/meta | WORLDGEN-004 | brainstorming | ENGINE-EQUIVALENT | unit tests, no corpus |
| Height map = `1+` highest `getLightOpacity()!=0`, pre-decoration | WORLDGEN-005 | brainstorming | ENGINE-EQUIVALENT | table dumped live |
| Structure grid seeds + biome gates | WORLDGEN-006 | brainstorming | ENGINE-EQUIVALENT | structures_parity green |
| Block id/meta transcription traps | WORLDGEN-007 | brainstorming | ENGINE-EQUIVALENT | corrected to parity |
| Bug-for-bug worldgen vs fixing defects | WORLDGEN-008 | brainstorming | **unresolved policy** | none |
| Structure phases / populate RNG stream | WORLDGEN-009 | brainstorming | ENGINE-EQUIVALENT | harness green |
| Mesa `Random(0)` per-JVM cache | WORLDGEN-010 | brainstorming | ENGINE-EQUIVALENT | documented |
| fdlibm `SIN_TABLE`/`atan2`/`cos/sin` precision | WORLDGEN-011/020 | brainstorming | language-specific | math_parity (fdlibm) / assumption (f64) |
| Biome array linear at `x+z*16` | WORLDGEN-012 | brainstorming | ENGINE-EQUIVALENT | parity green |
| Village sizeable / RightTurn→LeftTurn / order dependence | WORLDGEN-013 | brainstorming | ENGINE-EQUIVALENT | village parity green |
| Nether fortress shared `hellRNG` | WORLDGEN-014 | brainstorming | ENGINE-EQUIVALENT | nether parity green |
| Oracle/parity-harness methodology | WORLDGEN-015 | brainstorming | methodology | 19 harnesses (docs) |
| Residual gaps: `onBlockAdded`, lava cascade, 1-block ore | WORLDGEN-016 | brainstorming | ENGINE-EQUIVALENT | gaps documented |
| Ender Lily End worldgen + loot | WORLDGEN-017 | EU (1.7.10) | mod-specific | user-verified |
| AA lush-caves cascading/recursive gen | WORLDGEN-018 | AA (1.11.2) | mod-specific | **not started** |
| BuildCraft oil/spring + biome registry relocation | WORLDGEN-019 | BuildCraft (1.5.2) | version-specific | user client PASS |
| `nextGaussian` fdlibm deferred | WORLDGEN-020 | brainstorming | language-specific | assumption |

**Notable comparison — determinism vs mod worldgen:** The `brainstorming` records are about a **from-scratch reimplementation** whose goal is bit-for-bit parity with Java; the mod records (EU/AA/BuildCraft) are about **behaviour ports** where upstream fixes are the authority. These are different problems (WORLDGEN-008 is the explicit policy tension) and must **not** be merged. The oracle methodology (WORLDGEN-015) is the main reusable export.

**Conflict:** `brainstorming` states both "worldgen stays bug-for-bug" and "without implementation defects" (WORLDGEN-008 → 07).

---

## 7. Energy systems

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| `cofh.api.energy` not shipped by FG `api` set | ENERGY-001 / BUILD-013 | Mekanism | ENGINE-EQUIVALENT | server boot |
| Forge Energy absent in 1.8.9 → RF/mod-local | ENERGY-002 / U-016 | AA, RS, EU, Thermal | ENGINE-EQUIVALENT | BUILD |
| Cross-mod RF classpath clash removes `setCapacity(int)` | ENERGY-003 / COMPAT-008 | RS-B vs AA | version-specific | hash-verified; retest pending |
| RF interface hierarchy inversion | ENERGY-004 | RS-B | version-specific | hash-verified |
| Reflection fallback (WORKAROUND) | ENERGY-005 | Thermal-B | workaround | user "it worked" |
| NBT capacity-before-energy | ENERGY-006 | AA, Thermal-B | ENGINE-EQUIVALENT | design/listed |
| Player lacks item-handler capability | ENERGY-007 / GUI-006 | RS-B | ENGINE-EQUIVALENT | deploy-verified |
| Vendored RF under LGPLv3 (attribution) | ENERGY-008 | RS, EU, Mekanism, Thermal | policy | LICENSE record |
| Shaded BuildCraft namespace for MJ identity | ENERGY-009 | Thermal-A | integration | MJ_COMPAT_PASS |
| `EnergyStorageAdv` decoupled local base | ENERGY-010 / U-016 | RS-B, AA, Thermal-B | FUNCTIONALLY-EQUIVALENT | BUILD + deploy |

**Notable comparison — the three "fix the RF clash" approaches:**
1. **Decouple** (`EnergyStorageAdv`, no cofh references) — RS-B/AA. Cleanest; still ships RF interop via stable interfaces.
2. **Declare the full interface set** (`IEnergyHandler`+`IEnergyReceiver`+`IEnergyProvider`) — RS-B sink fix. Handles hierarchy inversion.
3. **Reflection fallback** — Thermal-B `FIX_SUMMARY.md`. Explicitly a **WORKAROUND**; uses `getDeclaredField` after `getField()` failed.

These are **not** equivalent; the docs disagree on which shipped for Thermal-B (→ 05/07). Additional investigation needed: confirm the deployed Thermal-B fix and test interop with ActuallyAdditions.

---

## 8. Registries

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| No `RegistryEvent.Register` → register in preInit | REG-011 / U-011 | Baubles, AA | ENGINE-EQUIVALENT | verified absent |
| `GameRegistry`+`setRegistryName`, lowercase | REG-015 | AA, BuildCraft, AE1, Thermal | ENGINE-EQUIVALENT | `[V]` |
| `@ObjectHolder` injection after preInit | REG-004 | Baubles | ENGINE-EQUIVALENT | BUILD |
| `@ObjectHolder` force-load / side leakage | REG-001/002/003/006 | Mekanism, IC2 | ENGINE-EQUIVALENT | server logs |
| No `IForgeRegistryEntry`/`IForgeRegistry` | REG-016 | IC2, AA | ENGINE-EQUIVALENT | `[V]` |
| Duplicate TE id | REG-017 / TE-001 | Mekanism | ENGINE-EQUIVALENT | server boot |
| `FMLMissingMappings`/`MissingMapping.remap` | REG-014 / TE-014 | AA | **conflict** | plan-level |
| Registry-name preservation policy | TE-012 | AE1, Mekanism, EU | policy | mixed |

---

## 9. Events

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| Two buses: FML lifecycle vs `MinecraftForge.EVENT_BUS` | REG-008 | AE1 (cross-cutting) | ENGINE-EQUIVALENT | project rule |
| `@Mod.EventHandler` replaces `@PreInit` etc. | REG-009 | BuildCraft, Thermal, AE1 | ENGINE-EQUIVALENT | verified vs `Mod.java` |
| Public `@Mod` constructor required | REG-010 | Friendly Chests | ENGINE-EQUIVALENT | runtime crash→fix |
| `register(Class)` silently no-op → register an instance | REG-007 / MIXIN-010 | Friendly Chests | ENGINE-EQUIVALENT | runtime "Migrated" lines |
| Nested `AttachCapabilitiesEvent.Item` never fires | REG-012 / ITEM-009 | Baubles | **root cause unresolved** | probe-driven |
| `Capability.cast()` absent | REG-013 / ITEM-010 | Baubles | ENGINE-EQUIVALENT | verified absent |
| Events expose fields, not getters | API-010 / U-014 | Baubles, JEI, Thermal, BuildCraft | ENGINE-EQUIVALENT | javap |
| `SideTransformer` class/field/method semantics | REG-001/003/005 / MIXIN-016 | Mekanism, BuildCraft | ENGINE-EQUIVALENT | source-verified |

**Notable comparison — event registration (`register(Class)`):** Friendly Chests' migration never ran for an entire session because `EventBus.register(Class)` inspects `Class`'s methods and finds no `@SubscribeEvent`. This is an `ENGINE-EQUIVALENT` 1.8.9 fact, corroborated by Mekanism/Baubles' instance-based registration. It is one of the clearest "silent failure" traps in the corpus.

---

## 10. Configuration

**Documentation is thin and scattered.** No dedicated extraction record exists for configuration. The only documented configuration-related material is:

- **Config-flag guarded integrations** (COMPAT-004/006): integration bodies gated behind `Loader.isModLoaded(...)` AND a per-module config flag (DartCraft `M12_FEASIBILITY.md`).
- **Config-key preservation as identity** (TE-012): AE1/IC2 policy to keep config keys identical to source.
- **Biome-id write-back to config** (WORLDGEN-019): BuildCraft relocates defaults 160/161→126/127 and writes the effective ID back to config.
- **Removal of updater/network config** (Mekanism P0-9): Dropbox/update/donator/auto-updater code removed per user request.

**Status:** `PROVISIONAL` / effectively a **documentation gap** (→ 06). If the framework needs configuration guidance, it must be derived from source code, not from these docs. Additional investigation: read each port's `@Mod` config handling and `Configuration` usage directly.

---

## 11. Client/server separation

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| Side-safe proxies; client-only code out of common | U-010 / REG-001–006 | Mekanism, IC2, BuildCraft, Baubles | ENGINE-EQUIVALENT | server logs |
| `ModelResourceLocation`/`IStateMapper` client-only | MODEL-009 / REG-006 | Mekanism, IC2 | ENGINE-EQUIVALENT | server crash |
| `@SideOnly`-stripped method absent server-side → proxy | REG-005 | BuildCraft | ENGINE-EQUIVALENT | BUILD/server |
| Client-only types out of packet/common classes | NET-010 | Mekanism | ENGINE-EQUIVALENT | BUILD |
| Physical vs effective side | TE-008 / API-015 | AE1, IC2 | ENGINE-EQUIVALENT | runtime |
| Dedicated-server vs integrated-server validity | (audit-wide) | BuildCraft, IC2, JEI, Mekanism, Thermal, AA, AE1 | methodology | server smokes |

**Notable comparison:** Every mod with a server smoke caught side bugs that compile alone would not (Mekanism FIX-1/2, IC2 rev1 smoke crash, BuildCraft `getCombinedLight` `NoSuchMethodError`). The reusable rule is: **run a dedicated-server smoke before claiming client/server separation**. Several mods (Baubles, Friendly Chests, EU, DartCraft, OpenBlocks) did **not** → a gap (→ 06).

---

## 12. Compatibility

| Pattern | Records | Mods | Equivalence | Verification |
|---|---|---|---|---|
| `isModLoaded` + reflective/no-op stubs | COMPAT-006 / U-020 | DartCraft, AA, Thermal | FUNCTIONALLY-EQUIVALENT | BUILD; runtime partial |
| Vendoring/embedding APIs | COMPAT-002/007 / ENERGY-008 | RS, Tinkers/Mantle, IC2, AA, EU | policy | BUILD |
| ForgeMultipart→MCMultiPart migration; stale dep | COMPAT-001 | Mekanism | version-specific | server boot |
| RF classpath clash | COMPAT-008 / ENERGY-003/004 | RS-B vs AA, TE-B | version-specific | hash-verified |
| Soft JEI integration (drop→restore) | COMPAT-004 | RS, AA, Thermal, DartCraft | ENGINE-EQUIVALENT | BUILD; deploy |
| Drop Tesla/MCMP/OC/CommonCapabilities | COMPAT-005 | RS-B, AA, DartCraft | policy | BUILD |
| MFR DSU exclusion | COMPAT-003 | RS | policy | BUILD |
| Multipart/hook omissions | COMPAT-009 | EU | policy | BUILD; **conflict** |
| Bundled RF/baubles.api/IC2 API | COMPAT-007 / ENERGY-008 | RS, IC2, Tinkers, AA | policy | BUILD |
| Shaded BuildCraft namespace (MJ identity) | ENERGY-009 | Thermal-A | integration | MJ_COMPAT_PASS |

**Notable comparison — vendoring vs soft-dependency:** Mods split into two documented strategies: (a) **vendor/embed** when the API is unavailable offline and required at runtime (RF, Mantle, baubles.api, StorageDrawers); (b) **soft-depend + guard** when the integration is optional (JEI, Tesla). Both are user-visible decisions with license implications (LGPLv3 attribution). The RF classpath clash (COMPAT-008) is the direct hazard of strategy (a) and is the strongest cross-mod integration lesson.

---

## 13. Cross-subsystem notes and thin areas

- **Strongest cross-mod patterns** (≥4 independent mods, corroborated root causes): U-001/002/003/004 (build), U-005/006 (models), U-010/011 (registration/side), U-012 (networking), U-013 (ItemStack), U-016 (energy), U-022 (TE sync).
- **Thin areas:** Configuration (§10), `TextureStitchEvent.Pre` bake ordering, `StateMap`→inventory-variant mechanism, first-person offhand placement, `GlStateManager` caching *cause*, `MixinBooter` internals, LP (plan-only), AA worldgen (not started).
- **Not cross-mod-transferable by construction:** offhand slot/armor/`storeItemStack` specifics; Baubles 8th-slot deviation; Tinkers Mantle embedding; per-mod RF versions; per-mod BFS orders.
- **Methodology (reusable):** dedicated-server smoke before client claims; asset lint; two-direction `javap`; hash receipts; oracle-vs-probe parity harness (brainstorming).

## 14. Contradiction index (see `07_DOCUMENTATION_CONFLICTS.md`)

- AA `FMLMissingMappings` rename vs REVOKED (TE-014/REG-014).
- Mekanism asset-linter "not written" vs "0 missing" (U-017).
- IC2 "zero TESR" vs "machines = TESR" (RENDER-020 area).
- Thermal-B two different RF fixes (ENERGY-005 vs ENERGY-010).
- RS-B RF collision "unfounded" vs version-specific break (ENERGY-003).
- Thermal copy A slice 6 "awaiting" vs "closed" (affects TESR/energy verification).
- EU M12/M13 "user-verified" vs "committed unverified" (affects ITEM/RENDER verification).
- JEI "untested" matrix vs "client-verified" (affects U-014 etc.).
- `clean` semantics (U-003).

## 15. Open questions

- Does the `@ObjectHolder`/`AttachCapabilitiesEvent.Item` asymmetry generalise? If not, U-010's capability branch is mod-specific (→ 06/07).
- Is `TextureStitchEvent.Pre` ordering constrained relative to model bake? (not documented)
- Configuration has no source in the docs; derive from code if needed.
- Which worlds/versions are covered by the "bug-for-bug" policy (WORLDGEN-008)?

*Companion files: `01_UNIVERSAL_CANDIDATES.md` (Category A), `03_VERSION_SPECIFIC_KNOWLEDGE.md` (B/D), `04_MOD_SPECIFIC_KNOWLEDGE.md` (E), `05_REJECTED_APPROACHES.md` (F), `06_UNRESOLVED_QUESTIONS.md` (G), `07_DOCUMENTATION_CONFLICTS.md`.*
