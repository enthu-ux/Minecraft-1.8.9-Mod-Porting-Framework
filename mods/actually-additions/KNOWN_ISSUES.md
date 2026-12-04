# KNOWN_ISSUES — Actually Additions

## Existing bugs
Documented baseline defects (`PORTING_STATUS.md` → `## Known defects at baseline (r26 fork, intentionally untouched)`; `FINAL_REPORT.md` → `## Known issues`; audit §F):
- `itemCrystalLightBLue`, `itemPotionRIng` registry-name typos — documented as "fixed by M1".
- **93 orphan textures** — "harmless"; no plan documented (audit §F; `MODEL-016`; `evidence/asset-lint-baseline.txt`).
- Update checker performs a network request on world join (upstream behaviour; config-switchable).

Upstream release notes (not current port defects): `# 1.11.2-r102` "Fixed dedicated servers crashing"; `# 1.11.2-r106` "Fixed cascading world gen caused by lush caves and plants" (`ActuallyAdditions-1.11.2\update\changelog.md`).

## Known root causes
- **Localisation key built from capitalised `MOD_ID`** — the 1.8.9 fork's `ModUtil.MOD_ID` is `"ActuallyAdditions"`; keys must use `MOD_ID_LOWER`. Evidence: `API-004`; `PORTING_LOG.md` §SLICE 1b.
- **Laser beam disappeared** when the first endpoint's TE chunk left the view frustum — `isGlobalRenderer()` does not exist, so a TESR is frustum-culled. Evidence: `TE-003`; `RENDER-016`.
- **Crate see-through slivers** — fixed via `isFullCube()` / `isOpaqueCube()` → false. Evidence: `PORTING_LOG.md` §SLICE 2b.
- **Crate break particles "missingno"** — fixed by adding `"particle"` to the model. Evidence: `PORTING_LOG.md` §SLICE 2b; audit §M.
- **Unlocalized auto-split tooltip** — the raw key was shown; cause was the capitalised `MOD_ID` (above). Evidence: `PORTING_LOG.md` §SLICE 1b.

## Failed fixes
- **Per-endpoint TESR for the laser beam** (`RenderLaserRelay` + `AssetUtil#renderLaser`, registered via `ClientRegistry.bindTileEntitySpecialRenderer`) — removed and replaced by the `RenderWorldLastEvent` handler. Evidence: `RENDER-016`; `TE-003`; `PORTING_LOG.md` §SLICE 2 vs §SLICE 2b (audit §M records it as a "repeated mistake").
- **Wrong deploy folder `modsmods`** — "the `modsmods` copy was my error"; deleted in 1b. Evidence: `BUILD-019`; `PORTING_LOG.md` §SLICE 1.
- **Model/texture replaced then partially rolled back** — `blockLaserRelayWithWindow.json` / `blockGiantChest.png` replaced/deleted in SLICE 2, then a `"particle"` texture added to the same crate model in SLICE 2b. Evidence: `PORTING_LOG.md` §SLICE 2 / §SLICE 2b; audit §M.
- (Toolchain-level, framework-shared:) original `build.gradle` targeted Forge `1.8.9-11.15.1.1764` with `jcenter()` / `http://…` and `runDir="idea"` — replaced by 2318 / stable_22 / https / `runDir="run"`. "Behavioural impact: none." Evidence: `BUILD-001`; `PORTING_LOG.md` §M0.

## Unresolved problems
- **Naming / save-compat** — whether the camelCase→snake_case rename and its remap was executed; `FEATURE_LEDGER.md` row B1 vs `ASSUMPTIONS.md` "REVOKED — user curates". Evidence: `UQ-REG-5` / `TE-014`; CONFLICT-005/007. **Not resolved.**
- **Energy clamp-on-load (`ENERGY-006`)** — a design commitment in `ARCHITECTURE.md`; no runtime evidence cited.
- **Laser client visuals (`UQ-RENDER-7` / `TE-003`)** — "client visual check pending" / "not yet verified in-game".
- **Rendering open questions** — `TileEntityRendererDispatcher` static vs instance registration; `EnumWorldBlockLayer.CUTOUT` for the laser relay/empowerer shells (`RENDERING.md` → `## Open questions…`).
- **93 orphan textures** — documented, unplanned (audit §F).
- **Evidence gap** — `FINAL_REPORT.md` cites `evidence/smoke-server-last.log`, which does not exist (CONFLICT-004); the only recorded smoke targets r27 while the artifact is r31 (audit §J; `UQ-BUILD-12` class).
- **M7 worldgen not started** — worm / lush caves / villages; the upstream cascading-gen fix is a note only (`WORLDGEN-018`; `UQ-WORLDGEN-7`).

References: `docs/core/PORTING_PRINCIPLES.md` §5 (failure handling), `docs/subsystems/RENDERING.md` §3, `docs/subsystems/ENERGY_AND_CAPABILITIES.md`.
