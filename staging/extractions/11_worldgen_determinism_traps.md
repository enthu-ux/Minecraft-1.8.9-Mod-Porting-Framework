# Extraction — World-generation determinism traps (prefix `WORLDGEN-`)

Scope: reusable world-generation determinism knowledge for a universal Minecraft 1.8.9 mod-porting
framework, extracted read-only. The dominant source is the `brainstorming` project (a from-scratch Rust
re-implementation of **vanilla** MC 1.8.9 that makes "exact RNG order" its spec and validates against a
real-game Java oracle). Vanilla-traps are recorded as that project documented them about **vanilla
1.8.9**, not independently re-verified here. Mod-specific worldgen (Extra Utilities, Actually Additions,
BuildCraft) is separate.

All citations give exact path + heading. Where a root cause is not established, the template's exact
sentence is used.

Framing: "Vanilla 1.8.9 is the specification, down to the order of random calls." — `brainstorming\AGENTS.md`
(cit. `staging\_audit\brainstorming.md` §K.1). The project separates **worldgen (stays bug-for-bug)** from
"implementation defects (fix)"; that tension is unresolved in its own docs (see WORLDGEN-008).

---

# WORLDGEN-001 — Java `HashMap` iteration order is a live parity dependency
## Origin
- Original mod: Vanilla Minecraft (studied by the `brainstorming` project)
- Original Minecraft version: 1.8.9
- Target Minecraft version: 1.8.9 (from-scratch Rust rewrite)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads / decisions` → "Java `HashMap` iteration order is a live parity dependency"
## Problem
Two consumers of Java `HashMap` iteration order change generated output: structure placement and enchantment selection.
## Root Cause
Java `HashMap` iteration order depends on spread hash, doubling resize, `treeifyBin` early resize (9th colliding key), and `Integer`/`Long` hash codes. — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Open threads`.
Consumers:
- `EnchantmentHelper.mapEnchantmentData` — a `HashMap<Integer, EnchantmentData>` whose iteration order decides chest-book draws. The map is filled in **id order** but read in **HashMap order**.
- `MapGenStructure.structureMap` (Long chunk keys) — **only single-start chunks are well defined**.
## Incorrect Approaches
- Relying on map insertion order in the port.
- Expecting structure placement to be a pure function of `(seed, chunk)` when two starts meet one box.
## Correct Solution
- Model Java `HashMap` order (`mc-core::jhash`), including the 9th-colliding-key `treeifyBin` early resize; actual treeification (8+ entries in a bin at capacity ≥ 64) is deliberately **not** modelled and the docs rely on no bin reaching 8 in the modelled maps. — `brainstorming\handoff.md` `## Open threads`.
- Structure placement corpora use **single-start** chunks; the port keeps a deterministic (chunk-coordinate) order and does not try to replicate the history-dependent case. — same heading.
- The structure dump sorts by chunk coordinate ("never rely on map order"). — `brainstorming\handoff.md` §Structure coverage gaps.
## Technical Explanation
`structureMap` iteration order depends on the map's whole history (how many chunks the world has generated, hence capacity/treeification), so two same-seed worlds with different exploration orders can place those chunks differently. Enchantment map order is a fixed function of the id set but not of insertion order.
## Applicability
- Universal: Any Java→other-language port of 1.8.9 worldgen that must match loot/structure output bit-for-bit.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla).
- Mod-specific: No.
## Verification
`mc-core::jhash` verified for "16 insertion orders / 301 keys, including the `treeifyBin` early resize at the 9th colliding key"; `jhash_parity` harness green (per docs). — `brainstorming\handoff.md`; `staging\_audit\brainstorming.md` §K.1.
## Evidence
`brainstorming\handoff.md` `## Open threads` / §§mineshaft/loot; `staging\_audit\brainstorming.md` §K.1/§N.
## Limitations
Treeification is deliberately unmodelled (documented assumption); multi-start/order-dependent boxes are out of scope.

---

# WORLDGEN-002 — Exact RNG draw order and eager evaluation/short-circuit
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Session log`; §G; §M
## Problem
Transcribing generation logic with equivalent-looking control flow draws a different number/order of RNG values, diverging output.
## Root Cause
Vanilla advances one shared RNG per pass; any reorder, extra draw, or removed short-circuit shifts all subsequent draws. `java.util.Random` is an LCG with rejection sampling. — `staging\_audit\brainstorming.md` §K.1.
## Incorrect Approaches
- `WorldGenIceSpike` edge `nextFloat()` must be **short-circuited** (drawing it unconditionally diverges). — §M.
- `WorldGenCanopyTree` second leaf layer off-by-one at `top_y + 1`. — §G.
- `WorldGenDungeons` empty-range bug `(3..=-1).rev()` never ran → fixed to `(-1..=3).rev()` (Rust range semantics). — §G/§M.
- `Mineshaft corridor chests` roll enchantment RNG before anything else; reordering changes loot. — `brainstorming\handoff.md` loot section.
## Correct Solution
- Reproduce draw counts and short-circuits exactly; keep the per-pass shared `Random`.
- `TerrainGen::populate_chunk` runs the four covering passes in `ChunkProviderGenerate.populate`'s order on **one** shared world and **one** per-pass `Random`: structures (mineshaft → village → stronghold → temple → monument) → water lake → lava lake → dungeons → `BiomeGenBase.decorate` → freeze/snow. — `brainstorming\handoff.md` `## Open threads / decisions` bullet "`populate` stages + full driver (session 32)".
## Technical Explanation
Because all draws come from one LCG state, output is a deterministic function of the exact sequence; "equivalent" refactors are not equivalent.
## Applicability
- Universal: All deterministic worldgen.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Harness-caught (the noise harness "caught a real accumulate-vs-clear bug"; canopy/spike fixed and parity-green). — `staging\_audit\brainstorming.md` §G.
## Evidence
`staging\_audit\brainstorming.md` §G/§M/K.1; `brainstorming\handoff.md` loot/populate sections.
## Limitations
Coverage gaps exist (see WORLDGEN-016).

---

# WORLDGEN-003 — Biome-cache index transposition: caves `x + z*16` vs surface `z + x*16`
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Done so far (parity + perf)`; §G; §M
## Problem
Cave/ravine biome lookup reads the wrong biome cell relative to the surface pass.
## Root Cause
"Caves/ravines read biomes at `x + z*16` while the surface pass reads the same array transposed (`z + x*16`)." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Done so far`.
## Incorrect Approaches
- Assuming one canonical index; using a single indexing helper for both passes.
## Correct Solution
- Transcribe both indexing forms verbatim (surface `z + x*16`; caves/ravines `x + z*16`). — same headings.
## Technical Explanation
The biome array used by the terrain pass and the one cached for the cave pass are transposed relative to each other; vanilla is internally inconsistent, and parity requires reproducing the inconsistency.
## Applicability
- Universal: 1.8.9 terrain/cave generation.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Fixed and recorded (session 7 area / "Done so far"); parity-green per docs.
## Evidence
`staging\_audit\brainstorming.md` §K.1/§G/§M; `brainstorming\handoff.md` `## Done so far`.
## Limitations
None documented.

---

# WORLDGEN-004 — Cave vs ravine liquid and metadata differences
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Done so far (parity + perf)`
## Problem
Caves and ravines fill liquids / replace floor blocks differently.
## Root Cause
"Caves fill below y=11 with `Blocks.lava` (id 11), ravines with `Blocks.flowing_lava` (id 10); caves strip meta off the replaced floor, ravines keep it." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Done so far`.
## Incorrect Approaches
- Treating cave and ravine carve passes as sharing the same fill/meta rule.
## Correct Solution
- Reproduce per-pass: cave → lava id 11 + strip floor meta; ravine → flowing_lava id 10 + keep floor meta. — same headings.
- "cover** `caves_parity` misses [the case] 'ravines writing a top block and caves stripping the meta off a mesa floor'" — transcribed and pinned by a spec unit test `mesa_floor_top_block_differs_between_caves_and_ravines`, but no corpus chunk reaches them. — `brainstorming\handoff.md` Cave/ravine coverage gap.
## Technical Explanation
The two carve passes have separate hard-coded replacement paths; lava/flowing-lava ids differ and meta handling differs.
## Applicability
- Universal: 1.8.9 cave/ravine generation.
- Minecraft-version-specific: 1.8.9 ids 10/11 and meta-carrying floor rule.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Documented ("## Done so far"). Two branches have unit tests but no corpus coverage.
## Evidence
`staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` `## Done so far` / Cave/ravine coverage gap.
## Limitations
Corpus gap: a mesa-with-cave-carved-grass-floor chunk would close it.

---

# WORLDGEN-005 — Height map = `1 +` highest block with `getLightOpacity() != 0`; pre-decoration
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads` → "Height map / biome array notes"
## Problem
Reproducing the chunk height map and deciding which block states count as opaque.
## Root Cause
"The height map is built by `Chunk.generateSkylightMap`, i.e. it is `1 +` the highest block with `getLightOpacity() != 0` (water/ice are opaque-ish, lava/snow layers are not)." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Height map notes.
## Incorrect Approaches
- Using a hand-rolled "solid block" predicate instead of `getLightOpacity() != 0`.
## Correct Solution
- Use the light-opacity rule and the dumped `chunk::light_opacity` table + material-air set (dumped from the live game by `BlockTableOracle`; re-run if the block set changes). — `brainstorming\handoff.md` Height map notes.
- Note scope: `heightMapMinimum` and the skylight/block-light arrays are **not ported yet** (belong to `light_parity`); `worldgen_parity` compares the **pre-decoration** `provideChunk` chunk. — same heading.
## Technical Explanation
`generateSkylightMap` scans each column top-down for the first block whose light opacity is non-zero; layers such as snow/lava have opacity 0 and are skipped.
## Applicability
- Universal: Any 1.8.9 chunk-height/skylight reproduction.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Table dumped from live game; `worldgen_parity` (canonical chunk: blocks + biome array + height map) green per docs.
## Evidence
`staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Height map notes.
## Limitations
Skylight/block-light arrays and `heightMapMinimum` not ported at the audited state.

---

# WORLDGEN-006 — Structure grid-placement seeds and biome gates
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads` (structures); scattered/monument/village/stronghold sections
## Problem
Reproducing which chunks spawn a structure.
## Root Cause
Grid placement is a pure function of the world seed with fixed per-structure constants:
- `MapGenScatteredFeature` grid seed `14357617`.
- Ocean monument grid seed `10387313`.
- Village grid seed `10387312`.
- Stronghold ring `(1.25*spread + nextDouble()) * 32*spread` at 120° steps.
— `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md`.
## Incorrect Approaches
- Using the same constant for every structure, or omitting the biome gate.
## Correct Solution
- `World.setRandomSeed(gx, gz, 14357617)` for scattered features, then biome at `chunk*16+8` decides desert/jungle/swamp. — `brainstorming\handoff.md` Scattered features (ported).
- Monument: `World.setRandomSeed(gx, gz, 10387313)` + deep-ocean biome + `areBiomesViable(.., 29, {ocean, deepOcean, river, frozenOcean, frozenRiver})`. — Monument section.
- Village: `World.setRandomSeed(gx, gz, 10387312)` + `areBiomesViable(.., 0, {plains, desert, savanna})`. — Village section.
- Stronghold: lazily computed 3-position ring, refined by `WorldChunkManager.findBiomePosition(.., 112, {biomes with minHeight > 0}, rand)`. — Stronghold section.
## Technical Explanation
`setRandomSeed` hashes `(gx, gz, seed)` into a per-chunk grid RNG used to offset the structure within the grid cell; the biome gate rejects most candidates but the draw still occurs.
## Applicability
- Universal: 1.8.9 structure placement parity.
- Minecraft-version-specific: 1.8.9 constants.
- Forge-version-specific: N/A.
- Mod-specific: Mod-added structures should adopt their own well-chosen seeds and gates (mod-specific).
## Verification
`structures_parity` (all six structure layouts, 96 starts) green per docs.
## Evidence
`staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` structure sections.
## Limitations
Nether fortress uses a different mechanism (`hellRNG`, no biome lookup) — see WORLDGEN-014.

---

# WORLDGEN-007 — Block id / metadata traps (documented transcription errors)
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: §G; §M ("Wrong block id / metadata constants (repeated)")
## Problem
Transcribing wrong block ids/metadata constants during worldgen/structure ports.
## Root Cause
Human transcription of numeric ids/metas. — `staging\_audit\brainstorming.md` §M.
## Incorrect Approaches
- `stone_stairs` transcribed as 109; actually 67. — §G.
- `BlockSilverfish.EnumType.STONEBRICK` meta 0; actually 2. — §G.
- White wool meta 0; actually 15. — §G.
- Torch meta mapping E=1/W=2/S=3/N=4. — §G.
- Village fields use **still water id 9** (not flowing). — §G.
- Orange `~ORANGE & 15` = 1, blue = 11; sandstone `DEFAULT/CHISELED/SMOOTH` = 0/1/2; stair default meta 3. — §K.1.
## Correct Solution
- "Dump tables from the live game" (`BlockTableOracle`, `MaterialTableOracle`, `BiomeDecorTableOracle`) rather than transcribing. — `staging\_audit\brainstorming.md` §N.
- Use `javap`/bytecode as truth when mapped names are ambiguous. — §N.
## Technical Explanation
Vanilla ids/metas are not self-documenting and differ from later versions; the only reliable source is the live game table.
## Applicability
- Universal: Any 1.8.9 id/meta transcription.
- Minecraft-version-specific: 1.8.9 ids/metas.
- Forge-version-specific: N/A.
- Mod-specific: Mod ids/metas are mod-specific.
## Verification
Each listed trap was corrected to a parity-green state per the session log.
## Evidence
`staging\_audit\brainstorming.md` §G/§K.1/§M.
## Limitations
The list is not exhaustive; it is the set the project happened to hit.

---

# WORLDGEN-008 — Bug-for-bug worldgen vs "fixing implementation defects" (unresolved policy tension)
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\plan.md`; `staging\_audit\brainstorming.md`
- Relevant section: plan §1, §16.1, §16.3; audit §P7
## Problem
Should worldgen bugs be preserved or fixed?
## Root Cause
The project's own documents state two conflicting policies. — `staging\_audit\brainstorming.md` §P7.
## Incorrect Approaches (documented conflicting positions)
- `plan.md` §16.3: "**Worldgen stays bug-for-bug** — same seed → same terrain (fixing a worldgen bug breaks seeds/saves/servers)."
- `plan.md` §1: "a **superior 1.8.9** … **without the implementation defects**"; §16.1: "**Implementation defects** … **Always fix** (invisible)."
— both quoted in `staging\_audit\brainstorming.md` §P7 ("the docs do not reconcile whether worldgen defects are fixable").
## Correct Solution
Not resolved in the documentation. For a porting framework, the safe default is to treat seed-visible worldgen as bug-for-bug and confine any fix to a registered, opt-in deviation (the project's Deviation Registry is currently empty). — `staging\_audit\brainstorming.md` §F.1/§P7.
## Technical Explanation
Fixing a seed-visible worldgen bug changes the generated world for a given seed, breaking save/seed/server continuity; invisible defects (allocation, perf) are safe to fix.
## Applicability
- Universal: Language/runtime rewrites of worldgen.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
No resolution documented.
## Evidence
`staging\_audit\brainstorming.md` §F.1/§P7; `brainstorming\plan.md` §1/§16.1/§16.3.
## Limitations
This is a **contradiction preserved, not resolved**; do not present either policy as settled.

---

# WORLDGEN-009 — Structure phases: registration writes no blocks; `populate` writes on a different RNG stream
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads` → "Structure phases (important)"
## Problem
Assuming `provideChunk` writes structure blocks, or reusing the same RNG stream for layout and placement.
## Root Cause
`provideChunk` only *registers* structures; blocks come from `populate` → `generateStructure` → `addComponentParts`, which uses a **different** RNG stream (`rand.setSeed(worldSeed)`, then two `nextLong()/2*2+1` draws, then `x*a + z*b ^ seed`). — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Structure phases.
## Incorrect Approaches
- Testing structure blocks against the chunk-generation output.
- Importing layout RNG state into the placement pass.
## Correct Solution
- Treat layout and placement as independently testable; `generateStructure`'s box is `(chunk << 4) + 8` (a start is reported by a *neighbouring* chunk). — `brainstorming\handoff.md` Structure phases / Scattered features.
- `MapGenStructure.generateStructure`'s four covering passes are `(cx-1,cz-1)`, `(cx-1,cz)`, `(cx,cz-1)`, `(cx,cz)`. — `brainstorming\handoff.md` Mineshaft placement scope.
## Technical Explanation
The populate RNG is a fresh per-pass `Random` seeded from the world seed; structure registration happens during terrain generation with the chunk RNG.
## Applicability
- Universal: 1.8.9 structure generation.
- Minecraft-version-specific: 1.8.9 (`chunk<<4)+8` box, populate stream).
- Forge-version-specific: N/A.
- Mod-specific: Mod structures follow the same pattern.
## Verification
`structures_parity` and per-structure placement harnesses green per docs.
## Evidence
`staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Structure phases.
## Limitations
`spawnerPlaced` (`hps`) is only ever set during block placement, so layout corpora always have `hps=0`.

---

# WORLDGEN-010 — Mesa cache: `Random(0)` per-world noise, one seed per JVM
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads` → "Mesa cache quirk"
## Problem
Mesa biome colour banding noise differs run-to-run / seed-to-seed.
## Root Cause
"`BiomeGenMesa` caches its per-world noise on first use with the *previous* `field_150622_aD` (0 on a fresh JVM), so `aE`/`aF` come from `Random(0)`." — `brainstorming\handoff.md` Mesa cache quirk. `func_150619_a`'s orange-band loop increments the index by `nextInt(5)+2` (documented elsewhere as "+2 step"). — same / `staging\_audit\brainstorming.md` §K.1.
## Incorrect Approaches
- Running multiple seeds per JVM in the oracle and expecting one canonical cache state.
## Correct Solution
- Run **one seed per JVM** for the Mesa per-world cache; `TerrainOracle` does this. — `brainstorming\handoff.md` Mesa cache quirk.
- Reproduce `func_150619_a`'s orange-loop `nextInt(5)+2` step. — `staging\_audit\brainstorming.md` §K.1.
## Technical Explanation
The per-world cache is a static/field value that is only initialised once per JVM, so the first world's seed (or 0) leaks into subsequent worlds in the same process.
## Applicability
- Universal: Mesa generation parity.
- Minecraft-version-specific: 1.8.9 `BiomeGenMesa`.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Documented; `TerrainOracle` one-per-JVM workaround described.
## Evidence
`brainstorming\handoff.md` `## Open threads` Mesa cache quirk; `staging\_audit\brainstorming.md` §K.1/§O.
## Limitations
The `Random(0)` model is an assumption the docs state matches vanilla only by running one seed per JVM (`staging\_audit\brainstorming.md` §O).

---

# WORLDGEN-011 — `MathHelper.SIN_TABLE` is fdlibm; `f64::sin` differs at `PI` (index 32768)
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads / decisions` bullet "`math_parity` / `SIN_TABLE` (session 32)"
## Problem
A single ore cell flips because `sin(PI)` mis-reduces in the port's math library.
## Root Cause
"the table was built with Rust's `f64::sin`, which on this target mis-reduces exactly at `PI` (returns 1.2246064e-16 vs Java fdlibm's 1.2246469e-16). Only index 32768 differed; `MathHelper.sin` lookups near `PI` (the `WorldGenMinable` ellipsoid at `t -> 1`) flipped one ore cell." — `brainstorming\handoff.md` `math_parity`/`SIN_TABLE`.
## Incorrect Approaches
- Assuming the host math library's `sin` is bit-identical to Java `MathHelper` (fdlibm).
## Correct Solution
- Pin the differing `SIN_TABLE` entry; compare an FNV-1a hash of the **whole** 65536-entry `MathHelper.SIN_TABLE` (read from the game by reflection). — same heading.
- `nextGaussian` needs Java `StrictMath.log` (fdlibm) via `jmath`; `MathHelper.atan2` (fdlibm tables) is also deferred. — `brainstorming\handoff.md` Open threads.
## Technical Explanation
`MathHelper` uses a precomputed 65536-entry sine table plus fdlibm reduction; a ULP difference at a boundary index changes a rounded lookup used by `WorldGenMinable`.
## Applicability
- Universal: Any worldgen math port to a non-Java runtime.
- Minecraft-version-specific: 1.8.9 `MathHelper`.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
`math_parity` compares the full table hash; parity-green per docs. The sin table was "a latent bug, not the cause of the residual 1-block ore diff".
## Evidence
`brainstorming\handoff.md` `math_parity`/`SIN_TABLE`; `staging\_audit\brainstorming.md` §G/§K.1.
## Limitations
A separate 1-block ore-edge diff remained open (see WORLDGEN-016).

---

# WORLDGEN-012 — Biome array is a linear copy at `x + z*16`; `worldgen_parity` compares pre-decoration
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: session 8; `## Open threads` → "Height map / biome array notes"
## Problem
Reproducing the chunk biome byte array and the comparison scope.
## Root Cause
"the chunk **biome array** is a *linear* copy of that same (non-transposed) array, `(byte) biomeID`, index `x + z*16`." — `staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` line 213 area.
## Incorrect Approaches
- Assuming the biome array shares the surface pass's transposed indexing.
## Correct Solution
- Store a linear `(byte) biomeID` array at `x + z*16`.
- `worldgen_parity` compares the **pre-decoration** `provideChunk` chunk; Gate C waits for structures + decoration. — `brainstorming\handoff.md` Height map/biome array notes.
## Technical Explanation
The chunk's stored biome array is a byte copy of the generation biome ids in a fixed linear order, distinct from the transposed cache the surface pass reads.
## Applicability
- Universal: 1.8.9 chunk serialization/biome.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Session 8; `worldgen_parity` green per docs.
## Evidence
`staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Height map/biome array notes.
## Limitations
Decorated/final chunk comparison is a later gate.

---

# WORLDGEN-013 — Village `sizeable` rule, `RightTurn`→`LeftTurn` quirk, and placement order-dependence
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: Village (ported); §K.1
## Problem
Reproducing village viability and piece layout/placement.
## Root Cause
- "Villages require `StructureStart::sizeable` (>2 non-road pieces); `RightTurn` weight produces a `LeftTurn` (SHRT never produced)." — `staging\_audit\brainstorming.md` §K.1.
- A piece caches `HPos` (average ground level, `seaLevel + 1` = 64) on the first pass that meets it, so placement can be order-dependent. — `brainstorming\handoff.md` Villages.
## Incorrect Approaches
- Expecting `SHRT` ("straight right turn") to be produced.
- Assuming village placement is order-independent.
## Correct Solution
- Mirror `isSizeableStructure` (>2 non-road pieces) and the `RightTurn`→`LeftTurn` dispatch. — same headings.
- The port uses a fixed pass order; one fixture compares against the oracle in that order, the other three require forward==reverse. — `brainstorming\handoff.md` Villages.
- Grid seed 10387312 + `areBiomesViable(.., 0, {plains, desert, savanna})` (see WORLDGEN-006).
## Technical Explanation
`HPos` is latched on first meeting then offsets the box, so the same start's placement depends on which covering pass meets it first; vanilla's chunk-load order is not a pure `(seed, chunk)` function.
## Applicability
- Universal: 1.8.9 village generation.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
`village_placement_parity` (4 fixtures × 6 chunks, 2,059 blocks) green per docs; 12/13 piece kinds exercised (`Well`/`ViW` unreachable).
## Evidence
`staging\_audit\brainstorming.md` §K.1; `brainstorming\handoff.md` Villages.
## Limitations
Order-dependent boxes are only single-start/order-independent fixtures.

---

# WORLDGEN-014 — Nether fortress `hellRNG` is shared across chunks (not fresh per chunk)
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads` (nether fortress)
## Problem
Deterministic nether fortress placement parity.
## Root Cause
"`ChunkProviderHell.populate` reuses the shared `hellRNG` (not a fresh per-chunk `Random`), so `hell_populate_rand` replays `provideChunk`'s fixed draw pattern (3 `nextDouble` per column, then two short-circuited `nextInt(5)` per y) without terrain; vanilla's real state also depends on chunk-load history." — `brainstorming\handoff.md` Nether fortresses.
`canSpawnStructureAtCoords` re-seeds the `MapGenBase` stream with `(chunk>>4) ^ ((chunk>>4)<<4) ^ worldSeed` (no biome lookup). — same heading.
## Incorrect Approaches
- Modelling the fortress pass as a fresh per-chunk `Random`.
## Correct Solution
- The corpus uses the canonical generate-then-populate sequence (the same scoping choice as the mineshaft `structureMap` order). — same heading.
- `Entrance`'s `forceBlockUpdateTick(flowing_lava)` is block-update semantics — the port writes the lava and the oracle neutralises the tick. — same heading.
## Technical Explanation
`hellRNG` is a long-lived `Random` on `ChunkProviderHell`, advanced by terrain generation, so its state depends on how many chunks were generated before populate runs.
## Applicability
- Universal: 1.8.9 nether generation.
- Minecraft-version-specific: 1.8.9 `ChunkProviderHell`.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
`nether_placement_parity` (3 seeds × 6 chunks, 10,531 blocks) green per docs; 15 piece kinds exercised. Nether terrain unported — synthetic base used.
## Evidence
`brainstorming\handoff.md` Nether fortresses; `staging\_audit\brainstorming.md` §K.1.
## Limitations
Synthetic nether base (bedrock y=0, netherrack y=1..39, air above); bodies never call `isLiquidInStructureBoundingBox`.

---

# WORLDGEN-015 — Oracle / parity-harness methodology (Java oracle vs port probe)
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\plan.md`, `brainstorming\AGENTS.md`, `brainstorming\oracle\README.md`, `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: audit §J "Testing / Oracle Methodology"; audit §N "Repeated Solutions"
## Problem
How to prove a worldgen re-implementation matches vanilla exactly.
## Root Cause
Not a bug; recorded as reusable methodology.
## Incorrect Approaches
- Reading decompiled source as the oracle ("The **oracle** always runs the real jars, never the decompiled source."). — `staging\_audit\brainstorming.md` §J.
## Correct Solution
- "The **oracle** always runs the real jars, never the decompiled source." — `plan.md` §5 / `oracle\README.md`.
- Harness shape: "a Java oracle against the game, a Rust probe against us, compared." — `docs\PHILOSOPHY.md` §2.
- Determinism: "fixed seeds, fixed time/weather, fixed camera, fixed input; every result records jar hash + fixture hash." — `plan.md` §6.3.
- Dump-from-game tables (`BlockTableOracle`, `MaterialTableOracle`, `BiomeDecorTableOracle`) instead of transcribing. — `handoff.md` sessions 8/19/20.
- Reflection to pin real engine state (`SIN_TABLE`, biome layer, effective decorator). — `handoff.md` sessions 2/20/23/32.
- Guards: per-seed "vacuity guard", "at least one start", "forward==reverse" order-independence, "single-start" guards. — audit §J.
- Headless-world oracle: `TerrainOracle` builds a real `World` via a tiny subclass + stub `ISaveHandler`, `WorldProviderSurface`, `new WorldInfo(new WorldSettings(seed, GameType.CREATIVE, false, false, WorldType.DEFAULT)...)`; `provider.registerWorld(world)` wires the biome manager. — `brainstorming\handoff.md` Headless-world oracle.
- Canonicate serializers for chunks (blocks+metadata+biome+heightmap), entity state, packets, per-tick digest. — `plan.md` §14.3.
- Run command + caching: `scripts/verify.ps1` (`-Fresh`, `-Jobs N`); `tools/_parity_cache.py` caches oracle+probe stdout. — `brainstorming\AGENTS.md` `## Verify`; audit §J.
## Technical Explanation
The oracle is the ground truth process; the probe is the port; a harness reports the first differing coordinate. Cache both halves keyed by source + jar + argv + env for a fast loop.
## Applicability
- Universal: Any deterministic worldgen port.
- Minecraft-version-specific: 1.8.9 (the oracle mod is a Forge 1.8.9 dev-only driver).
- Forge-version-specific: The oracle driver uses Forge 1.8.9 MDK.
- Mod-specific: No.
## Verification
19 harnesses reported green (`README.md` §Status; `handoff.md` `## How to verify`); the audit did not re-run them.
## Evidence
`staging\_audit\brainstorming.md` §J/§N; `brainstorming\plan.md` §§5/6.3/14.3; `brainstorming\AGENTS.md`; `brainstorming\handoff.md` technique sections.
## Limitations
All harness counts are documentation-asserted; no end-to-end render/protocol/physics harness exists (`staging\_audit\brainstorming.md` §J).

---

# WORLDGEN-016 — Residual worldgen gaps: `onBlockAdded`, lava-spring cascade, 1-block ore edge
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads`; `## populate stages` (residual gaps)
## Problem
Known remaining divergences between the port's `populate` output and vanilla.
## Root Cause
- `onBlockAdded` not ported: "`Chunk.setBlockState` ends by calling `Block.onBlockAdded`, so vanilla reshapes each placed rail (`BlockRailBase.updateState`) and drops an unsupported torch (`BlockTorch.checkForDrop` → `setBlockToAir`)." — `brainstorming\handoff.md` Open threads.
- Lava-spring/cascade coverage gap: "a lava spring next to water triggers `checkForMixing` (obsidian/cobblestone) whose flag-3 set cascades into neighbouring static lava … that fixture (seed -7 chunk (-48,-48)) is excluded". — session 22 / Open threads.
- 1-block ore-edge diff: "a 1-block ore edge on a few chunks (seed 0/12345 (512,512), seed -7 (100,-50))." — session 32.
## Incorrect Approaches
- Silently dropping the differing chunks from the corpus (the project instead lists them explicitly).
## Correct Solution
- Keep the exact chunks (8 × 3 seeds) and list excluded chunks explicitly; close the gaps by porting the block-update subsystem (`tick_parity`). — `brainstorming\handoff.md` `## Open threads / decisions` bullet "`populate` stages + full driver (session 32)".
## Technical Explanation
These are block-update/tick semantics or rare edge cases outside the placement port; they require the block-update subsystem.
## Applicability
- Universal: Full-chunk mismatch debugging.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
The gaps are documented; `populate_parity` is green except these excluded chunks.
## Evidence
`brainstorming\handoff.md` Open threads / populate stages; `staging\_audit\brainstorming.md` §F.2.
## Limitations
The 1-block ore-edge diff's cause is still open ("still open" in the session-32 note).

---

# WORLDGEN-017 — Extra Utilities Ender Lily: End-dimension worldgen + dungeon loot
## Origin
- Original mod: Extra Utilities (RWTema), 1.2.12
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `extrautilities-1.8.9\PORTING_LOG.md`; `extrautilities-1.8.9\RENDERING.md`; `staging\_audit\extrautilities.md`
- Relevant section: `### M10b -- Ender Lily (8-stage crop, End worldgen, dungeon loot)`
## Problem
Porting a mod crop with dimension-specific worldgen and loot to 1.8.9.
## Root Cause
N/A (feature port; changes are API-level).
## Incorrect Approaches
- `BlockBush.canPlaceBlockAt` in 1.8.9 demands `canSustainPlant`; the first attempt called `super`, which still hit `BlockBush` — fixed to test replaceability directly. — `extrautilities-1.8.9\PORTING_LOG.md` M10b fix saga (1).
- Retrogen `saveData/loadData` carry no `@SubscribeEvent` in source (bus registered, nothing fires) — dead, excluded with evidence. — same heading.
## Correct Solution
- End-dimension worldgen: mature lilies on end stone (plus dungeon chest loot 1-5, 0.03). — same heading.
- `getSeedItem/getCropItem` → `getSeed/getCrop`; `canFertilize/shouldFertilize/fertilize` → `canGrow/canUseBonemeal/grow(World,Random,BlockPos,state)`; age via `state.getValue(AGE)`. — same heading.
- Registry flattened to `enderLily` (a slash breaks 1.8.9 model wiring; lang keys keep the `plant/ender_lilly` spelling). — same heading.
## Technical Explanation
The crop's worldgen places the mature block directly in the End; the port added the 1.8.9 crop API and a flat seed item, with `BlockBush.canPlaceBlockAt` overridden to gate on the source predicate.
## Applicability
- Universal: Mod crops/plants with dimension worldgen.
- Minecraft-version-specific: 1.8.9 `BlockBush`/`IPlantable` (`getPlantMetadata` lost; `getPlant` returns state).
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: Extra Utilities Ender Lily specifics are mod-specific.
## Verification
"User-verified in game: ... lilies plant/grow/pearl on end stone + wild End generation". — `extrautilities-1.8.9\PORTING_LOG.md` `### Tests` (M10).
## Evidence
`extrautilities-1.8.9\PORTING_LOG.md` M10b; `staging\_audit\extrautilities.md` §C/G.
## Limitations
The audit cannot re-verify user-verified claims. `BlockDecoration` magic soils are unported (gated to vanilla soils + water; branch stays wired).

---

# WORLDGEN-018 — Actually Additions worldgen: lush caves (cascading) and black quartz ore
## Origin
- Original mod: Actually Additions
- Original Minecraft version: 1.11.2 (r110); fork base 1.8.9 r26
- Target Minecraft version: 1.8.9
- Source document: `actually additions\ActuallyAdditions-1.11.2\update\changelog.md`; `actually additions\PORTING\PORT_PLAN.md`; `actually additions\PORTING\FEATURES.md`; `staging\_audit\actually-additions.md`
- Relevant section: `## M7 — World: worm, lush caves, villages`; changelog `# 1.11.2-r106`
## Problem
Porting mod worldgen (lush caves, ore, villages) to 1.8.9; upstream had a historical cascading-generation bug.
## Root Cause
Upstream changelog records "Fixed cascading world gen caused by lush caves and plants" and "Fixed recursive chunk generation with lush caves (Barteks2x)" and "Fixed a crash that sometimes occured when lush caves tried to generate through loot chests". — `ActuallyAdditions-1.11.2\update\changelog.md`; `ActuallyAdditions-1.8.9\update\changelog.md`. (These are upstream release notes, not port defects.)
## Incorrect Approaches
- Worldgen that triggers chunk generation while generating a chunk (cascading/recursive generation); upstream fixed this.
## Correct Solution
- Port the *fixed* 1.11.2 (r110) behaviour as the behavioural authority (`PORT_PLAN.md` M7 acceptance: "/summon actuallyadditions:worm; worms spawn from worm item use; lush caves generate ..."). — `actually additions\PORTING\PORT_PLAN.md` M7.
- Ore/world items scope at baseline: "black quartz ore, jam village only" (lush caves, engineer/jam villages, crop fields pending). — `actually additions\PORTING\FEATURES.md` row "Ores & world".
## Technical Explanation
Cascading/recursive generation occurs when generation code causes neighbouring chunks to generate mid-generation, which changes RNG ordering and can recurse; upstream's fix is the reference.
## Applicability
- Universal: Mod worldgen that must not force neighbour chunk generation.
- Minecraft-version-specific: 1.8.9 target; 1.11.2 source.
- Forge-version-specific: Forge 1.8.9 / 1.11.2.
- Mod-specific: AA lush caves/worm/villages are mod-specific.
## Verification
M7 "World (worm, lush caves, villages)" is **not started** at the audited state (`PORTING_STATUS.md`); no worldgen port verification exists.
## Evidence
`actually additions\ActuallyAdditions-1.11.2\update\changelog.md`; `ActuallyAdditions-1.8.9\update\changelog.md`; `actually additions\PORTING\PORT_PLAN.md` M7; `staging\_audit\actually-additions.md` §F.
## Limitations
The "cascading world gen" fix is an upstream note, not a port experience; no AA worldgen was ported at the audited state.

---

# WORLDGEN-019 — BuildCraft oil/spring world generation and oil-field biomes
## Origin
- Original mod: BuildCraft 3.7.4
- Original Minecraft version: 1.5.2 (Forge 7.8.1.738)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `BuildCraft porting\BuildCraft-1.8.9\PORTING\FEATURE_LEDGER.md`; `BuildCraft porting\...\API_DELTA.md`; `staging\_audit\buildcraft.md`
- Relevant section: `## Slice 3 - Fluid and Oil World-Generation Foundations`
## Problem
Porting mod world generation that used numeric biome ids and a spring/oil-deposit populator to 1.8.9's registry-based biomes.
## Root Cause
1.5.2 allocates biome ids numerically; 1.8.9 uses a biome registry, so source defaults 160/161 collide with registered biome ids. — `staging\_audit\buildcraft.md` §K.4; `API_DELTA.md` item 8.
## Incorrect Approaches
- Keeping the numeric biome ids.
## Correct Solution
- Register biomes by name; relocate defaults 160/161 → 126/127 with write-back of the effective ID to config. — `BuildCraft porting\...\API_DELTA.md` item 8; `FEATURE_LEDGER.md` row "Oil-field biomes ... default 126/127 with relocation".
- Water springs: 2.5% chunk chance, bedrock-to-surface bore. Oil deposits: wells, lakes, spouts, spring; "source surfaceDeviation bug preserved". — `FEATURE_LEDGER.md` §Slice 3 rows.
- Biome replacement layers: `GenLayerAddOilDesert`, `GenLayerAddOilOcean`, `GenLayerBiomeReplacer`, `BiomeInitializer` ported to 1.8.9 `GenLayer`/biome registry. — same heading.
## Technical Explanation
The spring/oil populator and `GenLayer` biome replacement are the worldgen; the numeric-id→registry change is a save/id-stability adaptation.
## Applicability
- Universal: Mod worldgen adding biomes on 1.8.9.
- Minecraft-version-specific: 1.8.9 biome registry.
- Forge-version-specific: Forge 1.8.9.
- Mod-specific: BuildCraft oil/spring specifics.
## Verification
Slice 3 "accepted 2026-10-26" / user client test PASS (`TEST_MATRIX.md` S3-C5). The "surfaceDeviation bug preserved" is an intentional preserved source bug.
## Evidence
`BuildCraft porting\BuildCraft-1.8.9\PORTING\FEATURE_LEDGER.md` §Slice 3; `API_DELTA.md` item 8; `staging\_audit\buildcraft.md` §F/§K.4.
## Limitations
The port preserved a source bug ("surfaceDeviation"); whether that matches the source's worldgen exactly is the port's claim.

---

# WORLDGEN-020 — `nextGaussian`/`MathHelper.atan2` deferred (fdlibm dependency) + precision caveats
## Origin
- Original mod: Vanilla Minecraft (studied by `brainstorming`)
- Source document: `brainstorming\handoff.md`; `staging\_audit\brainstorming.md`
- Relevant section: `## Open threads / decisions`
## Problem
Exact reproduction of `nextGaussian` and `MathHelper.atan2`, and stronghold ring trig.
## Root Cause
"`nextGaussian` needs Java `StrictMath.log` (fdlibm) via `jmath` — same reason Horizon defers it. `MathHelper.atan2` (fdlibm tables) is also deferred until entity physics." — `brainstorming\handoff.md` Open threads.
## Incorrect Approaches
- Using the host language's `log`/`atan2`/`cos`/`sin` and assuming bit-equality.
## Correct Solution
- Defer until the fdlibm-equivalent implementation exists (or pin the differing entries).
- Stronghold ring: the ring uses Java `Math.cos`/`Math.sin` (fdlibm); the port uses Rust's `f64::cos`/`sin`, "which is exact for the corpus (a 1-ULP difference could only flip a `round` at an exact `.5` boundary)." — `brainstorming\handoff.md` Strongholds.
## Technical Explanation
Java's `MathHelper`/`StrictMath` use fdlibm implementations whose rounding can differ by 1 ULP from the host runtime; anywhere a rounded lookup or boundary comparison uses that value, output can flip.
## Applicability
- Universal: Math-sensitive worldgen ports.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A.
- Mod-specific: No.
## Verification
Stronghold corpus parity `forward==reverse` (8,430 blocks) green per docs; the `f64::cos/sin` exactness is stated as an **assumption** (`staging\_audit\brainstorming.md` §O).
## Evidence
`brainstorming\handoff.md` Open threads / Strongholds; `staging\_audit\brainstorming.md` §K.1/§O.
## Limitations
`f64::cos/sin` exactness for the corpus is an unverified assumption; it was not demonstrated for all seeds.

---

## Open Questions
- Bug-for-bug worldgen vs "fix implementation defects" is **unresolved** in `brainstorming\plan.md` §16.3 vs §1/§16.1 (`staging\_audit\brainstorming.md` §P7). Which policy should a universal framework default to?
- The 1-block ore-edge diff (seed 0/12345 (512,512), seed -7 (100,-50)) cause is still open (`brainstorming\handoff.md` session 32).
- `heightMapMinimum` and skylight/block-light arrays are not ported (`brainstorming\handoff.md` Height map notes).
- Corpus coverage gaps: `terrain_parity` does not exercise `ice`/`red_sandstone`; `caves_parity` misses ravine-top-block and mesa-floor-meta cases; the lava-spring/cascade fixture is excluded (`brainstorming\handoff.md` coverage gaps).
- `nextGaussian` and `MathHelper.atan2` are deferred pending an fdlibm `log`/table implementation (`brainstorming\handoff.md` Open threads).
- Actual `HashMap` treeification (8+ entries in a bin at capacity ≥ 64) is deliberately unmodelled; parity relies on no modelled map reaching that state (`brainstorming\handoff.md` Open threads).
- Actually Additions worldgen (M7 worm/lush caves/villages) and the upstream "cascading world gen" fix were not ported at the audited state (`actually additions\PORTING\PORTING_STATUS.md`).
- Whether the Fixed 4.21/`1.4.21` style of source-version assertion elsewhere matters for worldgen parity is out of scope; noted as a general doc-accuracy risk (`staging\_audit\refined-storage.md` §O).
