# RENDERING
### Subsystem: baked models, TESR / FastTESR, ISmartBlockModel, and held-item rendering

- **Owns:** the rendering implementation recipe. **Facts** from `MINECRAFT_1.8.9.md` §3/§4; Forge registration facts in `FORGE_1.8.9.md` §9.
- **Evidence:** `staging/extractions/03_rendering_tesr.md` (`RENDER-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.
- **Rule:** reproduce rendering **intent** (source authority); choose baked vs TESR for correctness, not performance (`RENDER-001`, `RENDER-020`).

## 1. Decision tree

```
Axis-aligned static geometry            → baked JSON model (renderType 3)
Dynamic / TE-driven / neighbour-aware   → TESR, or ISmartBlockModel + getExtendedState
Renders through the chunk pipeline       → ISmartBlockModel (extended state, unlisted properties)
Needs per-frame global drawing           → RenderWorldLastEvent (no isGlobalRenderer)
Many simple quads / performance TESR?    → FastTESR (WorldRenderer signature)
Entity model                             → RendererLivingEntity / IRenderFactory
```

## 2. Recipes

### 2.1 Baked vs TESR
- Static → baked. Dynamic → TESR or smart model. 1.8.9 removed `ISimpleBlockRenderingHandler`/`IItemRenderer`/per-feature `renderId*` (`RENDER-001`).

### 2.2 TESR
- Use `GlStateManager` for all state (`pushMatrix`/`popMatrix`/`translate`/`rotate`/`scale`); the TESR pass has entity lighting ON while BLOCK quads expect it OFF — `disableLighting` + alpha cutout around each batch, restored after (`RENDER-006`).
- Light per-face from the neighbour for opaque cells (center cell stores 0 light) (`RENDER-010`).
- `FastTESR` exists with `(…, WorldRenderer)` signature (`RENDER-007`).

### 2.3 `ISmartBlockModel` / `getExtendedState`
- `IBakedModel` has no state argument; carry TE-derived sprite/geometry data as **unlisted properties** in `getExtendedState`, then choose/create quads (`RENDER-004`).
- Bake is keyed by the blockstate MRL; register item variants (`RENDER-005`, `MODEL-007/021`).
- The preferred migration mechanism for TESR→chunk-pipeline (cables, machine trim, tank frames) — see `RENDER-004`, `RENDER-021`.
- `isGlobalRenderer()` does **not** exist on 1.8.9; world-spanning effects use `RenderWorldLastEvent` (`RENDER-016`).

### 2.4 `LayerHeldItem` / held items
- Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)`; asymmetric full blocks need roll 170 (see `BLOCKS_AND_ITEMS.md` §2.3, `ITEM-014`, `RENDER-014`).
- `LayerHeldItem` applies a `0.375` scale to `renderType == 2` items; do not double-apply (`ITEM-015`).

### 2.5 Vertex formats
- BLOCK: `POSITION, COLOR, TEX, LIGHTMAP` (no NORMAL). ITEM: `POSITION, COLOR, TEX, NORMAL, PADDING_1B`. Emit every required element (`RENDER-008`).
- `FaceBakery` diffuse: DOWN 0.5, UP 1.0, N/S 0.8, W/E 0.6; no per-quad diffuse opt-out (`RENDER-009`).
- `RenderItem` overwrites baked vertex colour; use `setQuadColored()`/tinted quad (`ITEM-011`).

### 2.6 Multi-pass and overlays
- Port **every** render pass of a source ISBRH (`getRenderBlockPass`); AE1 cable is two-pass (`RENDER-011`).
- Avoid coplanar z-fighting: panel + overlay or a measured epsilon/half-texel inset (`RENDER-012`).
- Render layers: `SOLID`/`CUTOUT`/`TRANSLUCENT`; bake alpha into PNGs (`RENDER-015`).

### 2.7 Texture stitching from rendering code
- Register lazily-baked model textures explicitly at `TextureStitchEvent.Pre`; never register the same file twice (`RENDER-019`, `MODEL-011/014`).

## 3. Failure cases / rejected approaches

| Failure | Cause | Record |
|---|---|---|
| Block invisible | renderType `-1` | `RENDER-002` |
| Black slabs / horizon spikes | wrong BLOCK vertex layout / `.normal()` in BLOCK quads | `RENDER-008` |
| Double-darkened GUI item | baked shade + `RenderItem` overwrite | `RENDER-009`, `ITEM-016` |
| Held item upside-down | missing roll 170 / wrong chain | `RENDER-014` |
| Laser/beam disappears | TESR frustum-culled (no `isGlobalRenderer`) | `RENDER-016` |
| Baked cable migration rejected in-game | prototype broke thin-neighbour geometry; root cause `UNRESOLVED` | `RENDER-020` |
| F3+A flicker | TESR frame-late vs chunk rebuild | `RENDER-021` |
| Missing sprite in atlas | lazily-baked texture not stitched | `RENDER-019` |

## 4. Verification

- `RENDER-001/002/003/007/008` → `[V]` engine facts.
- Held transforms, layer fixes → `USER`.
- `RENDER-020` (baked cable) first attempt → **REJECTED**; later attempt accepted via `ISmartBlockModel` (jar + user test).
- `RENDER-016` client visual was `UNVERIFIED` at audit time (`PARTIALLY_VERIFIED`).

## 5. Missing verification

- `GlStateManager` *caching* cause — `UNRESOLVED`.
- `RENDER-020` first-failure mechanism — `UNRESOLVED`.
- IC2 brightness parity in the migration doc — not proven.

## 6. References

- `docs/reference/MINECRAFT_1.8.9.md` §3–§4; `docs/reference/FORGE_1.8.9.md` §9.
- `docs/subsystems/MODELS_AND_TEXTURES.md`, `BLOCKS_AND_ITEMS.md`, `TILE_ENTITIES_AND_DATA.md`.
- `staging/extractions/03_rendering_tesr.md`.
- `docs/REJECTED_APPROACHES.md` for the cable/coremod rejections.
