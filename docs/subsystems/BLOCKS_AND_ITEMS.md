# BLOCKS_AND_ITEMS
### Subsystem: blocks, items, drops, and held/inventory behaviour

- **Owns:** block/item construction and item-held behaviour recipe. **Facts** from `MINECRAFT_1.8.9.md` §1/§3/§4 and `FORGE_1.8.9.md` §2.
- **Evidence:** `staging/extractions/02_models_blockstates_textures.md`, `09_items_inventory_equipment.md`, `07_tileentity_worlddata.md`. Status per `docs/core/VALIDATION_AND_TESTING.md`.

## 1. Decision tree

```
Block visible?             → override getRenderType() = 3 (default -1 = invisible)   [RENDER-002]
Block has a TE renderer?   → renderType 2 + builtin/entity (no blockstate)          [RENDER-003]
Block rendered as an item? → display block + renderType 3; beware LayerHeldItem 0.375 [ITEM-015]
Item flat?                 → builtin/generated + display                              [MODEL-002/018]
Item has subtypes/meta?    → register a model per meta/variant                        [ITEM-017]
Drops carry meta?          → align getPickBlock with the creative-tab stack           [API-008]
Block removed with contents? → persist TE NBT and prefer it in getDrops               [TE-011]
```

## 2. Recipes

### 2.1 Registration
Blocks/items register in preInit (see `REGISTRIES_AND_LIFECYCLE.md`); names lowercase.

### 2.2 Render types
- Override `BlockContainer.getRenderType()` to `3` for a baked block; the default is `-1` (invisible) (`RENDER-002`).
- For a TESR block, use `renderType == 2` and the `builtin/entity` routing; do not invent a normal blockstate (`RENDER-003`).

### 2.3 Held / inventory transforms
- Flat items and 3D block items require an explicit `display` block (`MODEL-018`).
- Third-person block items render inside `RendererLivingEntity` with `scale(-1,-1,1)`; an asymmetric full block needs roll **170**, a symmetric model roll 0 (`RENDER-014`, `ITEM-014`).
- `LayerHeldItem` adds a `0.375` scale to `renderType == 2` ItemBlocks — do not double-apply (`ITEM-015`).

### 2.4 Drops / pick-block
- `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item + damage) + tags. If `getPickBlock` returns a full-meta drop stack while the creative tab holds damage 0, pick-block fails; return a canonical stack (`API-008`).
- For container blocks removed with contents, stash the live TE NBT and prefer it in `getDrops` (`TE-011`).

### 2.5 Subtype items
- Register a model for **every** metadata/variant; the per-meta cache pins meta 0 otherwise (`ITEM-017`).
- A damageable item collapses meta; keep the durability bar via `showDurabilityBar` if desired (`ITEM-017`).

### 2.6 Tinting
- No `ItemColors`/`BlockColors`; use `getColorFromItemStack` (negative = none) / `Block.colorMultiplier` (`ITEM-018`; `ITEM-012` for armour).

## 3. Failure cases

| Failure | Cause | Record |
|---|---|---|
| Block invisible in world | `BlockContainer.getRenderType()` default `-1` | `RENDER-002` |
| Held block mirrored/oversized | render type `2` chest path / double 0.375 | `ITEM-015` |
| Block upside-down in third person | roll 0 on asymmetric geometry | `RENDER-014`, `ITEM-014` |
| Pick-block gives missingno | pick stack meta mismatch vs creative tab | `API-008` |
| Subtype items show meta-0 sprite | only meta 0 model registered | `ITEM-017` |
| Wrong tint on undyed armour | `getColor()` returned non-negative | `ITEM-012` |
| Broken block drops empty | client TE lookup / NBT not stashed | `TE-011` (OpenBlocks root cause `UNRESOLVED`) |

## 4. Verification

- Render-type and transform facts: `[V]` / `USER`.
- Pick-block: `USER` (`API-008`).
- Per-meta registration: `USER` (`ITEM-017`).

## 5. Missing verification

- OpenBlocks tank emptiness-drop root cause — `UNRESOLVED` (`TE-011`).
- Inventory-brightness runtime parity (`ITEM-016`) — `PARTIALLY_VERIFIED`.

## 6. References

- `docs/reference/MINECRAFT_1.8.9.md` §3–§4; `docs/reference/FORGE_1.8.9.md` §2.
- `docs/subsystems/MODELS_AND_TEXTURES.md`, `RENDERING.md`, `TILE_ENTITIES_AND_DATA.md`.
- `staging/extractions/02_models_blockstates_textures.md`, `09_items_inventory_equipment.md`.
