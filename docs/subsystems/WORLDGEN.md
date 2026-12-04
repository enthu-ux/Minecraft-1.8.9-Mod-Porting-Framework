# WORLDGEN
### Subsystem: deterministic world generation and biome registration

- **Owns:** worldgen recipe and the determinism rules. **Behavioural vanilla facts** from `MINECRAFT_1.8.9.md` §7.
- **Evidence:** `staging/extractions/11_worldgen_determinism_traps.md` (`WORLDGEN-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.
- **Note:** the determinism facts come from a **from-scratch reimplementation studied against real 1.8.9 jars**, not a Forge mod. They are vanilla behavioural facts; a Forge mod that must match vanilla output should follow them. Do not treat the reimplementation's choices as mod-port universal patterns.

## 1. Decision tree

```
Mod worldgen (ores/plants/structures)?
  └─ Register biome by NAME, not numeric id; write effective id back to config   [WORLDGEN-019]
     Avoid cascading/recursive chunk generation while generating a chunk         [WORLDGEN-018]
Must match vanilla output bit-for-bit?
  └─ Preserve RNG draw order, HashMap order, index transposition, structure seeds
     Never "fix" a seed-visible worldgen bug without a registered deviation      [WORLDGEN-008]
Structure placement?
  └─ layout (provideChunk registers) vs populate (writes, different RNG stream)  [WORLDGEN-009]
```

## 2. Recipes

### 2.1 Mod worldgen
- 1.5.2 numeric biome ids collide on the 1.8.9 biome registry; register biomes by name and relocate defaults, writing the effective id back to config (`WORLDGEN-019`).
- Do not trigger chunk generation while generating a chunk (upstream AA fixed cascading/recursive lush-cave generation) (`WORLDGEN-018`).
- Mod crops/plants: port to the 1.8.9 plant API (`canSustainPlant`, `grow`, `canUseBonemeal`); the `BlockBush.canPlaceBlockAt` path demands `canSustainPlant` (`WORLDGEN-017`).

### 2.2 Determinism (vanilla parity)
- Preserve exact RNG draw counts and short-circuits (`WORLDGEN-002`).
- Model Java `HashMap` iteration order where it affects output (loot, structure order) (`WORLDGEN-001`).
- Preserve the biome-cache index transposition (`WORLDGEN-003`).
- Preserve cave-vs-ravine liquid/meta differences (`WORLDGEN-004`).
- Height map follows the `getLightOpacity()!=0` rule, pre-decoration (`WORLDGEN-005`).
- Use the correct structure grid seeds and biome gates (`WORLDGEN-006`).
- Keep structure layout and placement on separate RNG streams (`WORLDGEN-009`).
- Mesa cache is `Random(0)` per JVM; run one seed per JVM in an oracle (`WORLDGEN-010`).
- Nether fortress shares `hellRNG` across chunks (`WORLDGEN-014`).
- Village `sizeable`/`RightTurn`→`LeftTurn`; placement is order-dependent (`WORLDGEN-013`).
- Biome array is a linear `(byte)` copy at `x + z*16`; compare pre-decoration (`WORLDGEN-012`).
- fdlibm math: `MathHelper.SIN_TABLE` is fdlibm (host `sin` differs at `PI`); `nextGaussian` needs `StrictMath.log` (`WORLDGEN-011`, `WORLDGEN-020`).

### 2.3 Oracle methodology
- Run the **real jars**, not decompiled source, as the oracle; compare a Java oracle against the port probe with fixed seeds and fixed chunks (`WORLDGEN-015`).

## 3. Failure cases / policy

| Issue | Cause | Record |
|---|---|---|
| Cascading/recursive generation | worldgen triggers chunk generation | `WORLDGEN-018` |
| Biome id collision | numeric ids on a registry | `WORLDGEN-019` |
| Terrain diverges | extra/reordered RNG draw, map order, index transposition | `WORLDGEN-001/002/003` |
| Structure blocks missing | tested against `provideChunk` (registration only) | `WORLDGEN-009` |
| Torch/rail not reshaped | `onBlockAdded` not ported | `WORLDGEN-016` |
| **Policy tension** "bug-for-bug" vs "fix defects" | conflicting project policy | `WORLDGEN-008` (`UNRESOLVED`) |

## 4. Verification

- Vanilla determinism facts → oracle harnesses (`USER`/harness per the project; the audit did not re-run them).
- Mod worldgen: EU Ender Lily → `USER`; BuildCraft biomes → user client PASS; AA worldgen → **not started** (`UNVERIFIED`).

## 5. Missing verification

- `WORLDGEN-008` policy — `UNRESOLVED`.
- `f64::sin`/`cos` exactness for the stronghold corpus — assumption.
- Several truths (Mesa, cave/ravine) are documented with limited corpus coverage.

## 6. References

- `docs/reference/MINECRAFT_1.8.9.md` §7; `docs/reference/FORGE_1.8.9.md` §8 (biome registration).
- `staging/extractions/11_worldgen_determinism_traps.md`.
- `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` (brainstorming is a from-scratch project, not a mod).
