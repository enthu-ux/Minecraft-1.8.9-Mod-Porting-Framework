# Documentation Audit — `brainstorming` project

Scope: read-only audit of the prose documentation under `C:\Users\wassi\Desktop\minecraft mods\brainstorming\`.
No existing file was modified. `target\`, `.local\`, `crates\*` source, `fixtures\`, `logs\` were **not** read
(only `crates\*\Cargo.toml` manifest names were read, as instructed).

Audit date basis: repository state as written in the docs (latest session log entry: `2026-11-27 session 32`).

---

## A. Document Inventory Table

Sizes are bytes and physical line count (`Get-Content .Count`). Paths are relative to `minecraft mods\`.

| Path | Purpose / type | Size | Notes |
|---|---|---|---|
| `brainstorming\README.md` | Project overview / status / build entry (prose) | 3,376 B / 60 lines | Header `# Minecraft 1.8.9 - Rust Reimplementation`; status bullets with harness list |
| `brainstorming\plan.md` | Master plan (goals, production line, architecture, roadmap, parity policy) | 35,156 B / 441 lines | 17 numbered sections |
| `brainstorming\handoff.md` | Living handoff status + append-only session log | 102,666 B / 1,146 lines | Largest doc; per-session history |
| `brainstorming\AGENTS.md` | Agent/project rules (prose) | 2,701 B / 57 lines | `# Project rules (agents)` |
| `brainstorming\deviations.toml` | Machine-readable deviation registry | 858 B / 17 lines | All entries commented out |
| `brainstorming\docs\ARCHITECTURE.md` | Crate map + gates + rendering/lighting | 1,892 B / 34 lines | `# Architecture (scaffold)` |
| `brainstorming\docs\deviations.md` | Human deviation registry | 1,468 B / 39 lines | `# Intended Deviations Registry` |
| `brainstorming\docs\horizon-performance-reuse.md` | Horizon performance reuse ledger | 8,311 B / 141 lines | `# Horizon performance reuse (tracked ledger)` |
| `brainstorming\docs\horizon-reuse.md` | What was taken from Horizon | 5,234 B / 106 lines | `# Horizon reuse notes (tracked record)` |
| `brainstorming\docs\performance-baselines.md` | Recorded benchmark numbers | 3,300 B / 56 lines | `# Performance baselines (recorded)` |
| `brainstorming\docs\performance-contract.md` | Performance architecture contract | 4,895 B / 87 lines | `# Performance architecture contract` |
| `brainstorming\docs\PHILOSOPHY.md` | Engineering philosophy | 6,269 B / 119 lines | `# Engineering Philosophy (adopted from Horizon)` |
| `brainstorming\fixtures\README.md` | Fixtures folder note | 211 B / 5 lines | `# Fixtures` |
| `brainstorming\oracle\README.md` | Oracle driver-mod note | 626 B / 12 lines | `# Oracle (Java 1.8.9)` |
| `brainstorming\tools\README.md` | Tools folder note | 423 B / 11 lines | `# Tools` |
| `brainstorming\crates\mc-core\Cargo.toml` | Manifest (name only) | — | `name = "mc-core"` |
| `brainstorming\crates\mc-perf\Cargo.toml` | Manifest (name only) | — | `name = "mc-perf"` |
| `brainstorming\crates\mc-nbt\Cargo.toml` | Manifest (name only) | — | `name = "mc-nbt"` |
| `brainstorming\crates\mc-proto\Cargo.toml` | Manifest (name only) | — | `name = "mc-proto"` |
| `brainstorming\crates\mc-worldgen\Cargo.toml` | Manifest (name only) | — | `name = "mc-worldgen"`; deps `mc-core`, `mc-perf` |
| `brainstorming\crates\mc-world\Cargo.toml` | Manifest (name only) | — | `name = "mc-world"`; deps `mc-core`, `mc-nbt`, `mc-worldgen` |
| `brainstorming\crates\mc-entity\Cargo.toml` | Manifest (name only) | — | `name = "mc-entity"`; deps `mc-core`, `mc-world` |
| `brainstorming\crates\mc-server\Cargo.toml` | Manifest (name only) | — | `name = "mc-server"` |
| `brainstorming\crates\mc-client\Cargo.toml` | Manifest (name only) | — | `name = "mc-client"` |
| `brainstorming\crates\mc-render\Cargo.toml` | Manifest (name only) | — | `name = "mc-render"` |
| `brainstorming\crates\mc-assets\Cargo.toml` | Manifest (name only) | — | `name = "mc-assets"` |

There is **no** `research-lock.json`, `vendor\tools\NOTES.md`, `scripts\verify.ps1`, `docs\parity-workflow.md`,
or `.claude\skills\vanilla-parity\SKILL.md` in the audited set (referenced in docs but outside the read scope).

---

## B. Project Facts

- **Name.** `# Minecraft 1.8.9 - Rust Reimplementation` — `brainstorming\README.md`, heading (title).
  Git remote recorded as `enthu-ux/rusted_mc` (`brainstorming\handoff.md`, "Environment" section).
- **Purpose (quoted).** "A from-scratch Rust rewrite of Minecraft: Java Edition 1.8.9 — a **superior 1.8.9**:
  vanilla-faithful by default, with curated fixes, clean internals, and Horizon-class performance."
  — `brainstorming\README.md`, section `## Status` / intro.
  Also `plan.md` `## 1. Goal`: "Rewrite **Minecraft: Java Edition 1.8.9** from scratch in Rust …
  while staying **vanilla-faithful and interoperable by default**."
- **Minecraft version behavior targeted.** 1.8.9, protocol 47, Anvil worlds. `plan.md` `## 1. Goal`:
  "vanilla **protocol 47** and **Anvil world** compatibility". `README.md` §Status: "1.8.9 jars,
  clean vanilla decompile, MCP stable_22, protocol data."
- **Status (quoted).** `brainstorming\handoff.md`, section `## At a glance`:
  "**Milestone:** M1 `worldgen_seed` (in progress)." and `## At a glance`: "**Baseline:** `scripts/verify.ps1`
  -> **19/19** harnesses, **136** unit tests, fmt clean".
  `brainstorming\README.md`, section `## Status`: "Workspace scaffolded (11 crates); `cargo test` and
  `cargo fmt --check` are green (136 tests)." and "Next: close the residual full-chunk gaps and claim Gate C".
- **Verification caveat.** These are documentation claims; this audit did not run any harness, build, or
  `scripts/verify.ps1`. Per the project's own rule (`docs\PHILOSOPHY.md` `## 10. Report validated scope,
  never claim 100%`), the docs state partial scope only.

---

## C. Implemented Subsystems (crates/modules)

Crate roles per `brainstorming\docs\ARCHITECTURE.md`, section `# Architecture (scaffold)` (table lists 10
crates; `mc-perf` is present on disk (`brainstorming\crates\mc-perf\Cargo.toml`) and in `plan.md` §8 but
is **not** in the ARCHITECTURE table — see P/Q):

| Crate | Role (as documented) | Depends on (ARCHITECTURE.md) |
|---|---|---|
| `mc-core` | "Java-compatible math/RNG/hash + shared types" | — |
| `mc-nbt` | "NBT read/write" | mc-core |
| `mc-proto` | "Protocol 47 framing/compression/encryption/packets" | mc-core, mc-nbt |
| `mc-worldgen` | "Deterministic world generation" | mc-core |
| `mc-world` | "Chunk storage, blocks, light, ticks" | mc-core, mc-nbt, mc-worldgen |
| `mc-entity` | "Entities, physics, AI, spawning" | mc-core, mc-world |
| `mc-server` | "Authoritative tick loop" | mc-core, mc-world, mc-entity, mc-proto |
| `mc-render` | "wgpu (Vulkan) renderer, meshing, culling" | mc-core, mc-world, mc-assets |
| `mc-assets` | "Read assets from own client jar" | mc-core |
| `mc-client` | "Prediction, input, camera, integrated server" | all of the above |
| `mc-perf` | (not in ARCHITECTURE table) spans/Stats/work/alloc — `plan.md` §15 "Perf substrate" | — |

Actually-implemented modules (per `handoff.md` `## Current state` and `## Done so far (parity + perf)`):

- `mc-core::random` — "exact `java.util.Random`".
- `mc-core::jmath` — "`MathHelper` sin/cos table + floor/clamp/denormalize"; `SIN_TABLE` pinned bit-exact.
- `mc-core::jhash` — "`java.util.HashMap` iteration order".
- `mc-worldgen::noise`, `::layer`, `::terrain`, `::cave`, `::chunk`, `::mapgen`, `::structure`
  (`mineshaft`, `scattered`, `monument`, `netherbridge`, `village`, `stronghold`, plus `placement`,
  `monument_placement`, `netherbridge_placement`, `village_placement`, `stronghold_placement`),
  `::loot`, `::decorate` (+ `decorate\blocks`, `decorate\trees`), `::populate`.
- `mc-perf` — spans, `Stats`, `work::par_chunks_mut`, `alloc::CountingAllocator`.

Not implemented (scaffold only, per docs): protocol/packets (`mc-proto`), chunk storage/light/tick
(`mc-world`), entities/physics/AI (`mc-entity`), server tick loop, client, renderer, assets. Lighting
engine is a **planned rewrite** (`docs\ARCHITECTURE.md` `## Lighting engine`), not implemented.

---

## D. Completed Milestones

Per `handoff.md` `## Done so far (parity + perf)` and `## At a glance`, and `plan.md` §15/§11:

- **M0 — Production line (done, per docs).** Inputs downloaded/hash-checked; 11-crate workspace;
  `cargo test` + `fmt` green; harness loop proven. `README.md` §Status first bullets.
- **M1 — `worldgen_seed` (in progress).** Parity-gated pieces listed green:
  19 harnesses: `random_parity`, `noise_parity`, `noise_batch_parity`, `biome_layer_parity`,
  `terrain_parity`, `math_parity`, `caves_parity`, `worldgen_parity`, `structures_parity`, `jhash_parity`,
  `loot_parity`, `mineshaft_placement_parity`, `temple_placement_parity`, `monument_placement_parity`,
  `decoration_parity`, `nether_placement_parity`, `village_placement_parity`,
  `stronghold_placement_parity`, `populate_parity` — `README.md` §Status and `handoff.md` `## How to verify`.
- **Sub-milestone 1d (structure layouts) complete** — `handoff.md` `## Session log`, session 18:
  "**`1d` structure layouts are complete**".
- **Decoration complete** — `handoff.md`, session 23: "**Decoration is complete**".
- **All six structure generators layout + block placement parity** — `handoff.md`, session 30:
  "**All six structure generators now have layout + block placement parity.**"
- **Full `populate` pipeline ported** — `handoff.md`, session 32; `plan.md` §11 "Note (session 32)".
- **P0 perf substrate** — `handoff.md` `## Current state`: "**Performance (P0 substrate done)**".

---

## E. Remaining / Incomplete Milestones

- **Gate C / M1 close.** `README.md` §Status: "Next: close the residual full-chunk gaps and claim Gate C".
  `handoff.md` `## At a glance` names the residuals: "the deferred `onBlockAdded` effects (a non-remote
  oracle drops unsupported mineshaft torches), the pre-existing decoration coverage gap (a
  lava-spring/cascade fixture), and a 1-block ore-edge case."
- **M2–M8** (`plan.md` §10 roadmap) — protocol 47, physics+first frames, real world lighting/meshing,
  entities/AI, interaction/redstone, UI, parity+perf pass: NOT STATED as started. `handoff.md`
  `## Next steps` item 2 (`light_parity`) and item 3 ("P0 remainder (when a binary exists)") are the
  only forward items listed beyond Gate C.
- **`light_parity`** — `handoff.md` `## Next steps`: "Starts once `mc-world` chunks exist."
- **Block-update/tick subsystem** (`tick_parity`) — deferred; `handoff.md` `## Open threads`:
  "block-update semantics are outside the placement port".
- **P0 remainder** — `handoff.md` `## Next steps` item 3: "install `mc-perf::alloc::CountingAllocator`
  (and mimalloc) in the game/server binary; adopt `horizon-threads` … CI perf gate." Requires a running binary.
- **Fixes layer** — `handoff.md` `## Open threads`: "Decided but not built: the curated **fixes layer**".
- **Sound assets** — `handoff.md` `## Open threads`: "External **sound** assets not downloaded".

---

## F. Known Bugs / Deviations

### F.1 Registered deviations (registry entries)
- `brainstorming\deviations.toml` (whole file) — every entry is commented out; file header:
  "# The parity harness treats listed ids as expected; anything not listed must match vanilla."
- `brainstorming\docs\deviations.md`, section `## Entries`:
  "_None yet._ (Seed candidates are listed in `plan.md` §16.5.)"
  ⇒ **No registered deviations exist.** NOT STATED: any implemented deviation.

### F.2 Known residual bugs / coverage gaps (unported behavior)
From `handoff.md` `## Open threads / decisions` and `## Session log` (session 32):
- **`onBlockAdded` not ported.** `handoff.md` `## Open threads`: "`Chunk.setBlockState` ends by calling
  `Block.onBlockAdded`, so vanilla reshapes each placed rail (`BlockRailBase.updateState`… ) and drops an
  unsupported torch (`BlockTorch.checkForDrop` -> `setBlockToAir`)." Session 32: "non-remote
  `onBlockAdded` drops a mineshaft torch the port writes (seed 12345 (-48,-48))".
- **Lava-spring/cascade coverage gap.** `handoff.md` session 22: "a lava spring next to water triggers
  `checkForMixing` (obsidian/cobblestone) whose flag-3 set cascades into neighbouring static lava … that
  fixture (seed -7 chunk (-48,-48)) is excluded". Session 32 restates it.
- **1-block ore-edge diff.** `handoff.md` session 32: "a 1-block ore edge on a few chunks (seed 0/12345
  (512,512), seed -7 (100,-50))."
- **Multi-start / order-dependent structure boxes not replicated.** `handoff.md` `## Open threads`:
  "vanilla's iteration order depends on the map's whole history … it is *not* a function of (seed, chunk)".
- **Coverage gaps explicitly recorded:** `handoff.md` `## Open threads` — `terrain_parity` does not
  exercise `ice` or `red_sandstone`; `caves_parity` misses "ravines writing a top block and caves stripping
  the meta off a mesa floor"; heightmap/skylight arrays "are **not** ported yet".
- **`nextGaussian` / `MathHelper.atan2` deferred.** `handoff.md` `## Open threads`: "`nextGaussian` needs
  Java `StrictMath.log` (fdlibm) via `jmath` … `MathHelper.atan2` (fdlibm tables) is also deferred".

### F.3 Bugs caught & recorded (see G for the fixes)

---

## G. Previously Solved Problems

Harness- or reflection-caught bugs fixed, with citations (`handoff.md` `## Session log`):

- Accumulate-vs-clear noise bug — session 1: "the noise harness caught a real accumulate-vs-clear bug".
- `GenLayerHills.field_151628_d` unseeded top Zooms — session 2; restated `## Open threads`
  "Biome-layer gotcha (verified by reflection)".
- Mesa cache (`Random(0)`), orange-loop `+2`, `ChunkPrimer` x/z transposition — session 7 / `## Done so far`.
- `getHorizontalIndex` order (`SOUTH 0, WEST 1, NORTH 2, EAST 3`) — session 9.
- `Cross`'s never-set `coordBaseMode` — session 9.
- `generateStructure` box `(chunk << 4) + 8` — session 13.
- `getAverageGroundLevel` = `seaLevel + 1` = **64** not 63 — session 24.
- Ocean-monument room offset `(getXWithOffset(9,22), minY, getZWithOffset(9,22))`; entry room must be
  marked `chosen` — session 27.
- `Blocks.stone_stairs` is id **67** not 109 — session 26.
- `BlockSilverfish.EnumType.STONEBRICK` is meta **2** not 0 — session 30.
- Village: fields use still water (id 9), torch meta E=1/W=2/S=3/N=4, white wool meta 15 — session 29.
- `WorldGenCanopyTree` second leaf layer at `top_y + 1`; `WorldGenIceSpike` edge `nextFloat()` must be
  short-circuited — session 23.
- Dungeon empty Rust range `(3..=-1).rev()` never ran → fixed to `(-1..=3).rev()` — session 32.
- `f64::sin` mis-reduction exactly at `PI` (`SIN_TABLE[32768]`) — session 32; `jmath` pins the entry.
- `enchantment` `canApplyTogether` asymmetry (silk touch ↔ fortune) — session 12.

---

## H. Unresolved Technical Questions / Assumptions / Risks

From `handoff.md` `## Open threads / decisions` and `plan.md` §12/§13:

- **`nextGaussian`/`atan2` need fdlibm Java semantics** — deferred, unresolved dependency.
- **History-dependent structure placement** cannot be made a function of `(seed, chunk)` — port chooses
  deterministic order instead; question of whether vanilla exploration-order dependence matters.
- **Performance targets are aspirations** — `plan.md` §13: "Relative to Horizon (aspiration, not a gate)".
- **Risks table** (`plan.md` §12): "AI transliterates Java", "AI writes clean-but-wrong code",
  "'1:1' drifts silently", "Perf regresses invisibly", "Decompiler/bytecode ambiguity",
  "Forge patches mislead ports", "LGPL contamination", "Assets/legal", "Motivation (solo, long)".
- **No running binary yet** — P0 remainder blocked on it (`handoff.md` `## Next steps` item 3).
- **Toolchain gotcha** — `handoff.md` `## Environment`: "w64devkit lacks `libgcc_eh.a`; we copied Rust's
  into it (re-copy if re-extracted)."
- **Windows console mangles non-ASCII** — `handoff.md` `## Environment`.
- **Many budgets `TBD`** — `docs\performance-contract.md` §3 (meshing, lighting, startup, world join).

---

## I. Architecture Decisions

- **Deterministic single-threaded tick; parallelism only for rendering/meshing/lighting/I/O.**
  `docs\ARCHITECTURE.md` opening paragraph; `plan.md` §7 "Threading model".
- **Two gates per module: parity + performance.** `docs\ARCHITECTURE.md` opening; `plan.md` §7.
- **Port semantics, not structure; data-oriented (SoA / arenas / indices); zero hot-path allocation.**
  `plan.md` §7 ("Port semantics, not structure", "Data-oriented", "Allocation policy").
- **Integer parity / wrapping arithmetic** (`plan.md` §7 "Integer parity").
- **Exact Java semantics where observable** — Random LCG, `MathHelper` sin/cos, `ChunkPos` hashing,
  Java `HashMap` order (`plan.md` §7).
- **Rendering backend: Vulkan via `wgpu`, no OpenGL/LWJGL** — `plan.md` §13 "Rendering backend";
  `docs\ARCHITECTURE.md` `## Rendering backend`.
- **Lighting engine: clean rewrite, not a 1.8.9 port** — `plan.md` §13 "Lighting"; `docs\ARCHITECTURE.md`
  `## Lighting engine`.
- **Oracle route: dev-only Forge 1.8.9 driver mod** — `plan.md` §6.2, §13 "Locked decisions";
  `oracle\README.md`.
- **Mappings: MCP `stable_22`** — `plan.md` §13 "Locked decisions".
- **Horizon reuse depth: medium; LGPL isolation in `mc-horizon-*`/`vendor\`** — `plan.md` §9/§13/§14;
  `docs\horizon-performance-reuse.md` §"Two rules".
- **Deviation Registry is the only allowed observable divergence** — `plan.md` §16;
  `docs\deviations.md`.
- **Layers: engine/platform/app; lower never depends on higher** — `docs\PHILOSOPHY.md` §5.

---

## J. Testing / Oracle Methodology

- **Oracle = real game only, never decompiled source.** `plan.md` §5: "The **oracle** always runs the real
  jars, never the decompiled source." `oracle\README.md`: "Dev-only Forge 1.8.9 driver mod that **only
  calls** the real game code".
- **Harness shape = Java oracle vs Rust probe, compared.** `docs\PHILOSOPHY.md` §2: "a Java oracle against
  the game, a Rust probe against us, compared."
- **Determinism.** `plan.md` §6.3: "fixed seeds, fixed time/weather, fixed camera, fixed input; every
  result records jar hash + fixture hash."
- **Port ledger both directions** — `plan.md` §6.4; `tools\README.md`.
- **Run command.** `AGENTS.md` `## Verify`: `powershell … scripts/verify.ps1`; caches oracle and probe
  outputs (`tools\_parity_cache.py`); `-Fresh`, `-Jobs N`.
- **Canonical serializers** for chunks (blocks+metadata+biome+heightmap), entity state, packets, per-tick
  digest — `plan.md` §14.3.
- **Corpus guards.** Harnesses include "signal" guards — e.g. `handoff.md` `## Done so far`: per-seed
  "vacuity guard", "at least one start" guards, "forward==reverse" order-independence, "single-start" guards.
- **Reflection to pin vanilla state.** e.g. `handoff.md`: biome-layer gotcha "verified by reflection";
  `math_parity` reads `SIN_TABLE` "read from the game by reflection".
- **Dump-from-game tables instead of transcribing.** `BlockTableOracle`, `MaterialTableOracle`,
  `BiomeDecorTableOracle` (`handoff.md` sessions 8, 19, 20).
- **Guarded-mirror oracle by mode.** `handoff.md` session 19 / `## Open threads` "Decoration (1e/1f)".
- **Perf harness is manual, env-gated** — `handoff.md` `## How to verify`: `tools/perf_baseline.py`
  "is **manual** (not part of `verify`)"; `MC_SPANS`, `MC_ALLOC_COUNT`, `MC_WORKERS`.
- **NOT STATED:** any end-to-end/protocol/render/physics harness actually implemented (only worldgen-side
  harnesses are green).

---

## K. Reusable Technical Knowledge

All findings below are **as documented by this project about vanilla 1.8.9** (or about Horizon), not
independently verified by this audit.

### K.1 General Minecraft 1.8.9 / version-specific quirks (most reusable)
- **Exact RNG order is the spec.** `plan.md` §7: "`java.util.Random` LCG + rejection sampling"; `AGENTS.md`:
  "Vanilla 1.8.9 is the specification, down to the order of random calls."
- **`java.util.HashMap` iteration order is a live parity dependency** — spread hash, doubling resize,
  `treeifyBin` early resize (9th colliding key), `Integer`/`Long` hash codes. `handoff.md` `## Open threads`
  "Java `HashMap` iteration order is a live parity dependency."
- **Biome-cache index transposition.** Caves/ravines read biomes at `x + z*16` while the surface pass reads
  `z + x*16`. `handoff.md` `## Done so far (parity + perf)`.
- **Cave vs ravine liquid/meta differences.** Caves fill below y=11 with `Blocks.lava` (id 11), ravines with
  `Blocks.flowing_lava` (id 10); caves strip meta off the replaced floor, ravines keep it. `handoff.md`
  `## Done so far`.
- **Height map = `1 +` highest block with `getLightOpacity() != 0`** (water/ice count; lava/snow layers do
  not). `handoff.md` `## Open threads` "Height map / biome array notes".
- **Biome array is a linear (non-transposed) copy of generation biome ids**, `(byte) biomeID`, index `x + z*16`.
  `handoff.md` session 8.
- **Structure registration writes no blocks; `populate` writes them on a different RNG stream.**
  `handoff.md` `## Open threads` "Structure phases (important)".
- **`generateStructure` box is `(chunk << 4) + 8`.** `handoff.md` session 13.
- **`WorldProvider.getAverageGroundLevel()` = `seaLevel + 1` = 64.** `handoff.md` session 24.
- **`EnumFacing.getHorizontalIndex()` order is `SOUTH 0, WEST 1, NORTH 2, EAST 3`.** `handoff.md` session 9.
- **`MapGenScatteredFeature` grid seed `14357617`; monument `10387313`; village `10387312`; stronghold ring
  `(1.25*spread + nextDouble())*32*spread` at 120°.** `handoff.md` `## Open threads` (structures).
- **Grid-placement seeds and biome gates** for scattered feature, monument, village (`handoff.md`).
- **Water/lava springs one-step tick semantics; static-liquid flag-3 neighbour conversion.**
  `handoff.md` session 22 / `## Open threads` "Springs".
- **Freeze/snow pass incl. `getFloatTemperature` altitude/temperature-noise correction.** `handoff.md` session 32.
- **`WorldGenLakes`, `WorldGenDungeons`, `SpawnerAnimals.performWorldGenSpawning` skipped (entities only).**
  `handoff.md` session 32.
- **Mesa cache: `BiomeGenMesa` caches per-world noise from `Random(0)` on a fresh JVM; one seed per JVM.**
  `handoff.md` `## Open threads` "Mesa cache quirk".
- **`MathHelper.SIN_TABLE` is fdlibm; Rust `f64::sin` differs at `sin(PI)` (index 32768).**
  `handoff.md` session 32.
- **`Chunk.setBlockState` calls `Block.onBlockAdded`** → rail reshaping/torch drop (`handoff.md` `## Open threads`).
- **Block id/meta traps (documented):** `stone_stairs`=67; `BlockSilverfish.STONEBRICK` meta=2; white wool
  meta=15; torch meta E=1/W=2/S=3/N=4; fields use still water id 9; orange `~ORANGE & 15`=1, blue=11;
  sandstone `DEFAULT/CHISELED/SMOOTH`=0/1/2; stair default meta 3 (`handoff.md` sessions 25–30).
- **`BlockLeaves`/`BlockLog.breakBlock` flag nearby leaves `CHECK_DECAY` (meta bit 8).**
  `handoff.md` session 21 / `## Open threads` "`breakBlock`".
- **Mineshaft corridor chests roll enchantment RNG via `Items.enchanted_book.getRandom` →
  `buildEnchantmentList` → `mapEnchantmentData`.** `handoff.md` session 10.
- **`EnchantmentHelper.buildEnchantmentList` fills in id order but reads in HashMap order; `canApplyTogether`
  is asymmetric.** `handoff.md` session 12 / `## Open threads`.
- **Villages require `StructureStart::sizeable` (>2 non-road pieces); `RightTurn` weight produces a
  `LeftTurn` (SHRT never produced).** `handoff.md` sessions 17/18.
- **Nether fortress `hellRNG` is shared across chunks (not fresh per chunk).** `handoff.md` `## Open threads`.

### K.2 General Forge (if any)
- Only the **oracle driver mod** uses Forge: "Forge 1.8.9 MDK … for the oracle driver mod" (`plan.md` §15).
- The secondary source tree is "**Forge-patched** (978 / 1,641 files reference `net.minecraftforge`)",
  and the rule is: "**port the vanilla branch**; ignore `net.minecraftforge.*` hooks" (`plan.md` §6.1).
  ⇒ Reusable general-Forge knowledge (API/registration/events): NOT STATED in these docs.

### K.3 Engine / infrastructure (Horizon, version-agnostic)
- Reusable design/architecture (not code): culling, arenas, `SharedFrames`, thread pools, `io_pool`,
  streaming/pregeneration, wgpu device layer — `docs\horizon-performance-reuse.md` §§1–7.
- Reuse is **not yet realized**: "We copy **no Horizon runtime code today**"
  (`docs\horizon-performance-reuse.md` §"Current reality"). Proposed, not verified.
- Horizon's own headline numbers: "3.5x start, 38% over Sodium, 47.8 ms/tick @ 50 bots"
  (`docs\horizon-performance-reuse.md` §"Current reality").

### K.4 Reusable for a mod-porting framework
- Inputs + mapping choice align with the 1.8.9 modding ecosystem: MCP `stable_22` ("matches the 1.8.9
  modding ecosystem", `plan.md` §13).
- The decompile pipeline is documented: "`joined.srg` + `stable_22` CSVs → `joined-mcp.srg` →
  SpecialSource remap → Vineflower decompile" (`plan.md` §15 Notes).
- Secondary source-tree caveats: Forge-patched, partially mapped (376 `func_`, 292 `field_`), not buildable
  (`plan.md` §6.1) — a reusable warning for any porting effort using Forge-patched sources.
- The per-harness quirks list (K.1) is directly reusable as a checklist of behavioral traps.

---

## L. Duplicate Information

- **Harness list / green counts** duplicated in `README.md` §Status, `plan.md` §15, `handoff.md`
  `## At a glance`, `## How to verify`, `## Done so far (parity + perf)`, and `oracle\README.md`.
- **Deviation policy** duplicated in `plan.md` §16, `docs\deviations.md` `## Rules`,
  `deviations.toml` header, `docs\PHILOSOPHY.md` §4.
- **Architecture contract / two gates** duplicated in `plan.md` §7, `docs\ARCHITECTURE.md`,
  `docs\performance-contract.md` §§3–4.
- **Horizon reuse inventory** duplicated in `plan.md` §9/§14, `docs\horizon-reuse.md`,
  `docs\horizon-performance-reuse.md`, `handoff.md` `## Open threads`.
- **Rendering-backend decision** duplicated in `plan.md` §13, `docs\ARCHITECTURE.md`, `handoff.md` `## Open threads`.
- **Lighting decision** duplicated in `plan.md` §7/§13, `docs\ARCHITECTURE.md`, `handoff.md` `## Open threads`,
  `docs\horizon-performance-reuse.md` §8.
- **Session log content** restates status already summarized above it (inherent to append-only log).
- **Oracle description** duplicated in `plan.md` §6.2 and `oracle\README.md`.

---

## M. Repeated Mistakes

Patterns (each instance cited); no defect is asserted beyond what the docs state.

- **Wrong block id / metadata constants (repeated).** `stone_stairs` 67 vs 109 (`handoff.md` session 26);
  monster-egg meta 2 vs 0 (session 30); white wool meta 15, torch meta mapping (session 29);
  orange/blue clay meta (session 25). Class of error: transcribing ids/meta instead of dumping them.
- **RNG draw order / eager evaluation.** `WorldGenIceSpike` edge `nextFloat()` must be short-circuited
  (`handoff.md` session 23); `WorldGenCanopyTree` leaf layer off-by-one (same session).
- **Off-by-one in ground level.** `seaLevel + 1` = 64 not 63 (`handoff.md` session 24).
- **Rust range semantics.** `(3..=-1).rev()` empty range (session 32).
- **Transposed/incorrect array indexing.** Biome-cache `x + z*16` vs `z + x*16` (`handoff.md` `## Done so far`).
- **Library-function divergence assumed exact.** `f64::sin` at `PI` (session 32); fdlibm `Math.cos/sin`
  vs Rust in stronghold ring (`handoff.md` `## Open threads` "Strongholds" caveat).
- **Map/iteration-order dependence.** `structureMap` HashMap order (sessions 9/10); enchantment map order
  (session 11) — both recur as a class of problem tied to Java `HashMap`.

---

## N. Repeated Solutions

- **Harness plus first-differing-coordinate reporting** consistently catches bugs (`plan.md` §6.3;
  `handoff.md` sessions 12, 24, 25, 26, 27, 32, etc.).
- **Dump tables from the live game** (`BlockTableOracle`, `MaterialTableOracle`, `BiomeDecorTableOracle`)
  rather than transcribing (`handoff.md` sessions 8, 19, 20).
- **Reflection to read real engine state** (`SIN_TABLE`, biome layer, effective decorator)
  (`handoff.md` sessions 2, 20, 23, 32).
- **Guarded-mirror oracle isolated by mode** for entangled RNG draws (`handoff.md` session 19 and
  `## Open threads` "Decoration (1e/1f)").
- **Single-start-per-box corpora + forward==reverse guard** for HashMap-order dependence
  (`handoff.md` sessions 13, 18, 24).
- **One seed per JVM** for Mesa per-world cache (`handoff.md` `## Open threads` "Mesa cache quirk").
- **Throwaway `*Scan.java` scripts** in gitignored `.local\` to find fixtures
  (`handoff.md` sessions 14–18, 23).
- **`javap`/bytecode as truth when mapped names are ambiguous** (`plan.md` §6.1; session 13).
- **Cache oracle + probe outputs** to keep the agent loop fast (`handoff.md` sessions 31/31b/31c).

---

## O. Unverified Assumptions

Stated as assumptions/proposals in the docs; not verified by this audit.

- **Vulkan/wgpu swap is player-invisible** because "pixels are gated by the render harness" — but no
  render harness exists (`plan.md` §13; `docs\ARCHITECTURE.md`). Asserted, not demonstrated.
- **Rust `f64::cos/sin` exact for the stronghold corpus** — "a 1-ULP difference could only flip a `round`
  at an exact `.5` boundary" (`handoff.md` `## Open threads` "Strongholds").
- **`treeifyBin` actual treeification deliberately not modelled** (`handoff.md` `## Open threads`
  "Java `HashMap` iteration order"): parity relies on no bin reaching 8 in the modelled maps.
- **Mesa `Random(0)` model** matches vanilla by running one seed per JVM (`handoff.md` `## Open threads`).
- **Performance baselines caveated** — Rust base-terrain-only vs Java `provideChunk`
  (`docs\performance-baselines.md` §"Base terrain, per chunk — 2026-11-21").
- **Relative performance targets** ("≥ 3× vanilla FPS", "memory ≤ 50%") are targets, not measured
  (`plan.md` §13; `docs\performance-contract.md` §3, many `TBD`).
- **"1.8.9 is a lighter game than 26.3"** — stated as an honest caveat, not measured here
  (`plan.md` §13; `docs\horizon-performance-reuse.md` §"Honest caveats").
- **Horizon methods are the right architecture for 1.8.9** — a design bet (`plan.md` §9; PHILOSOPHY).
- **All inputs verified by hash** — docs claim it (`README.md` §Status; `plan.md` §15), not checked here.

---

## P. Contradictory Statements

Both quotes given; **not resolved** per instructions.

1. **Horizon commit hash.**
   - `plan.md` §14: "a shallow sparse clone of these paths is at **`vendor/horizon`** (commit `0e5055d`, gitignored)."
   - `docs\horizon-reuse.md`: "**Commit taken:** `2f8e8b7` (2026-11-21)."
   - `handoff.md` `## Environment`: "`vendor/horizon` (commit `2f8e8b7`, LGPL, gitignored)".
2. **Crate count / membership.**
   - `README.md` §Status: "Workspace scaffolded (11 crates)".
   - `docs\ARCHITECTURE.md` `# Architecture (scaffold)` table: lists **10** crates (no `mc-perf`).
   - `handoff.md` `## Session log`, session 1: "scaffolded the 10-crate workspace".
3. **`math_parity` line count.**
   - `plan.md` §15: "`math_parity` green: 492 lines match".
   - `handoff.md` `## How to verify`: "`math_parity` 493 (incl. the full `SIN_TABLE` hash)".
4. **Tools status.**
   - `tools\README.md`: "Not copied yet; M0 adapts them to our paths and jar layout."
   - `handoff.md` `## Session log` sessions 31/31b/31c: `tools\_parity_cache.py`, `tools\parity.py`,
     `tools\perf_baseline.py` are described as already built/used.
5. **Oracle harness list.**
   - `oracle\README.md`: "so far: random_parity, noise_parity, noise_batch_parity, biome_layer_parity,
     terrain_parity, caves_parity, worldgen_parity, structures_parity, jhash_parity, loot_parity,
     mineshaft_placement_parity, temple_placement_parity, decoration_parity, math_parity." (14)
   - `README.md` §Status / `handoff.md` `## How to verify`: 19 harnesses (adds `monument_placement_parity`,
     `nether_placement_parity`, `village_placement_parity`, `stronghold_placement_parity`, `populate_parity`).
6. **Horizon reuse stated as taken vs not taken.**
   - `plan.md` §14 heading/§9: "Horizon Components to Reuse / Adapt"; `plan.md` §14.2 "Crates — take (medium depth)".
   - `docs\horizon-performance-reuse.md` §"Current reality": "We copy **no Horizon runtime code today**."
     (`plan.md` §14 line 265 also states "Today we reuse no Horizon runtime code yet.")
7. **`worldgen` bug-for-bug vs "without implementation defects".**
   - `plan.md` §16.3: "**Worldgen stays bug-for-bug** — same seed → same terrain (fixing a worldgen bug
     breaks seeds/saves/servers)."
   - `plan.md` §1: "a **superior 1.8.9** … **without the implementation defects**"; §16.1: "**Implementation
     defects** … **Always fix** (invisible)."
   (Reported as-is; the docs do not reconcile whether worldgen defects are fixable.)
8. **`worldgen_seed` gate timing.**
   - `plan.md` §11 "Gate C — `worldgen_seed` (first meaningful milestone)" describes it as the
     Day/Week-2 milestone.
   - `handoff.md` `## At a glance`: M1 `worldgen_seed` is still "in progress" (session 32), with residuals.
   (Roadmap intent vs actual status; not resolved.)

---

## Q. Outdated / Deprecated Docs

- `brainstorming\oracle\README.md` — harness list stops at `math_parity` (14), before the five newer
  placement/populate harnesses. Stale.
- `brainstorming\tools\README.md` — "Not copied yet; M0 adapts them…" contradicts the session-31 tooling
  work (`handoff.md`). Stale.
- `brainstorming\docs\ARCHITECTURE.md` — crate table predates `mc-perf` (10 crates vs 11). Stale.
- `brainstorming\plan.md` §14 — Horizon commit `0e5055d`; `handoff.md`/`horizon-reuse.md` use `2f8e8b7`.
  Stale.
- `brainstorming\plan.md` §15 — `math_parity` "492 lines"; superseded by 493 after the `SIN_TABLE` fix
  (`handoff.md` session 32). Stale.
- `brainstorming\plan.md` §11 "First Two Weeks" — historical planning text; superseded by
  `handoff.md` status. Historical.
- `brainstorming\plan.md` §10 Roadmap — planned milestones M2–M8 have no implementation status attached
  (still prospective).
- `brainstorming\handoff.md` — session log is append-only; older session entries remain and encode
  superseded intermediate baselines (e.g. session 1 "10-crate", session 12 "73 total", session 23
  "115 total") that conflict with current counts. Historical by design.
- `brainstorming\README.md` §Layout / §Build — still lists `oracle/`, `tools/`, `vendor/` etc.; broadly
  current, but the §Status harness count must be kept in sync with `handoff.md` (currently 19).

---

## Executive Summary (≤20 lines)

1. `brainstorming` is "A from-scratch Rust rewrite of Minecraft: Java Edition 1.8.9" — a self-described
   "superior 1.8.9", vanilla-faithful with a (currently empty) Deviation Registry (`README.md`; `plan.md` §§1,16).
2. It is **not** itself an oracle: it validates against real 1.8.9 jars via a dev-only Forge 1.8.9 driver mod
   (`plan.md` §6.2; `oracle\README.md`).
3. Implemented scope is **worldgen parity + perf substrate only**; client/server/protocol/render/entity crates
   are scaffolded but not implemented (`docs\ARCHITECTURE.md`; `handoff.md`).
4. Status: M1 `worldgen_seed` "in progress"; docs claim 19/19 parity harnesses, 136 tests, 11 crates
   (`handoff.md` `## At a glance`; `README.md` §Status).
5. Three residual Gate-C gaps: unported `onBlockAdded` (torch drop), a lava-spring/cascade fixture, a
   1-block ore edge (`handoff.md` `## At a glance`).
6. No registered deviations exist (`deviations.toml`; `docs\deviations.md` `## Entries`).
7. Reusable knowledge is richest in documented vanilla-1.8.9 traps: HashMap order, RNG draw order, biome-cache
   transposition, cave/ravine liquid+meta, height-map opacity rule, structure grid seeds and ids/metas (K.1).
8. Horizon reuse is **planned, not realized** — "We copy no Horizon runtime code today"
   (`docs\horizon-performance-reuse.md` §"Current reality").
9. Documentation is rich but has stale/contradictory spots: Horizon commit, crate count, `math_parity` lines,
   tools/oracle READMEs, bug-for-bug vs no-defects tension (P, Q).
10. No findings should be treated as verified — this audit read prose only and ran nothing.
