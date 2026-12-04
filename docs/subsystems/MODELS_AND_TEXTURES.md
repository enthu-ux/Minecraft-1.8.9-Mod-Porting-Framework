# MODELS_AND_TEXTURES
### Subsystem: JSON models, blockstates, texture stitching, and asset layout

- **Owns:** asset authoring/baking recipe. **Facts** from `MINECRAFT_1.8.9.md` §2 (model rules) and `FORGE_1.8.9.md` §2 (model binding / `IStateMapper`).
- **Evidence:** `staging/extractions/02_models_blockstates_textures.md` (`MODEL-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.
- **Rule:** the engine facts are not restated here; this file is the how-to plus failure cases.

## 1. Decision tree

```
Item flat?         → parent "builtin/generated" + explicit display
Item 3D (block)?   → elements-only (no parent) + explicit display; render type 3
Block cube?        → parent "block/cube"
Variant/texture child → parent only (no elements)
Fluid/custom blockstate → add "forge_marker": 1
Texture not referenced by JSON (lazily baked)? → register at TextureStitchEvent.Pre
Animated strip (h≠w)? → ship .png.mcmeta {"animation":{}}
```

## 2. Recipes

### 2.1 Author a model
- Geometry models: `elements` only. Variant/texture children: `parent` only. **Never both** (`MODEL-001`).
- Flat item: `"parent": "builtin/generated"` (`item/generated` absent) (`MODEL-002`).
- Cube: `"parent": "block/cube"` (`block/block`/`cube` absent) (`MODEL-003`).
- `"scale"` must be an array (`[0.55,0.55,0.55]`) (`MODEL-019`).
- Write JSON without a BOM and with dot decimals (`MODEL-026`).

### 2.2 Blockstate
- `"model"` values are relative to `models/block/`; do not write the `block/` segment (`MODEL-005`).
- Enumerate **every** active variant combination (`MODEL-006`).
- Add `"forge_marker": 1` for `custom` fluid data (`MODEL-015`).

### 2.3 Bake registration
- Bind item models at the **end of preInit** (`MODEL-020`).
- Install dynamic models in `ModelBakeEvent` against the **blockstate MRL** (`MODEL-007`).
- `registerItemVariants`/`addVariantName` for every mesh-returnable MRL (`MODEL-021`).
- A custom `StateMap` can suppress the `inventory` variant → items become missingno; ensure the item path still resolves (`MODEL-022`, `PARTIALLY_VERIFIED`).
- `IModel.bake` returns `IFlexibleBakedModel` (`MODEL-023`, `PARTIALLY_VERIFIED`).

### 2.4 Textures / atlas
- One atlas for blocks+items; register non-JSON textures on `TextureStitchEvent.Pre` (`MODEL-011`, `RENDER-019`).
- Never register the same file twice via distinct `ResourceLocation` objects (`MODEL-014`).
- Square sprites; strips need `.png.mcmeta` (`MODEL-012`, `MODEL-013`).
- Asset domain must equal the lowercased mod id; filenames case-sensitive (`MODEL-010`).
- Run the **asset lint** before deploy: every registered block/item/variant → blockstate+model+texture+lang exist; report orphans too (`MODEL-016`, `U-017`).

## 3. Failure cases (rejected approaches)

| Failure | Cause | Record |
|---|---|---|
| `found both` parse error | `parent` + `elements` in one file | `MODEL-001`, `RENDER-017` |
| `item/generated` FileNotFound / missingno | parent does not exist on 1.8.9 | `MODEL-002`, `RENDER-018` |
| missingno (all models) | `"scale": 0.55` scalar | `MODEL-019` |
| all fluids are water | `custom` without `forge_marker` | `MODEL-015` |
| item wrong in hand | absent `display` / identity transform | `MODEL-018` |
| sprite orphaned (zero-area) | same file registered twice | `MODEL-014` |
| lazily-baked texture absent | not registered at `TextureStitchEvent.Pre` | `MODEL-011`, `RENDER-019` |
| `broken aspect ratio` | non-square strip without `.mcmeta` | `MODEL-012/013` |
| `missingno` on Windows only | case/domain mismatch hidden by case-insensitive FS | `MODEL-010` |
| doubled `block/block/...` | wrote `block/` in a blockstate `model` | `MODEL-005` |

## 4. Verification

- Model parser rules are engine-level and independently observed in ≥5 ports → `[V]`.
- Held/inventory transforms: `USER` (in-game appearance).
- `MODEL-022`/`MODEL-023` and UV bleed (`MODEL-025`) are `PARTIALLY_VERIFIED`/workaround.

## 5. Missing verification

- `TextureStitchEvent.Pre`-vs-bake ordering not documented.
- Custom `StateMap`→inventory-variant mechanism only conceptual.

## 6. References

- `docs/reference/MINECRAFT_1.8.9.md` §2, §4; `docs/reference/FORGE_1.8.9.md` §2.
- `docs/subsystems/BLOCKS_AND_ITEMS.md`, `RENDERING.md`.
- `staging/extractions/02_models_blockstates_textures.md`.
- `docs/core/VALIDATION_AND_TESTING.md` §5 (asset lint).
