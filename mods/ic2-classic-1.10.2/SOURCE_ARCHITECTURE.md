# SOURCE_ARCHITECTURE — IC2 Classic (1.10.2 line)

Source of record: `...\PORTING\ARCHITECTURE.md` (adaptations A–N), `STATE.md` §Key 1.8.9 deltas, `RENDERING.md`, `FEATURE_LEDGER.md`, `DEPENDENCIES.md`, `AUDIT.md`, and audit `staging\_audit\ic2-classic.md` §B.2/§C.2/§K.4.

## Original mod architecture
- **Mod:** "IndustrialCraft 2 Classic", version `2.6.800-1.8.9` (`PORTING_LOG.md` §P0). Upstream `@Mod(version="2.6.800", acceptedMinecraftVersions="[1.10.2]")`.
- **Scale:** **1389 `.java` files**, partitioned into 15 ledger rows (`FEATURE_LEDGER.md`; `DEOBFUSCATION.md` §Result: "1389 `.java` files").
- **Systems:** ported IC2 architecture — custom energy/network layer, sprite-sheet + custom model pipeline, machine framework, nuclear/reactor, crops, transport/upgrades, tools/armour/jetpacks, audio/GUI/config.

## Important classes and systems
- **Rendering pipeline** ported **essentially as-is**; explicitly **do not** convert to vanilla JSON models (`ARCHITECTURE.md` §A). Sprite-sheet subdivision via `SubIcon extends TextureAtlasSprite` + custom `IBakedModel` pipeline (`ARCHITECTURE.md` §A).
- **Cables:** `ModelCable implements ISmartBlockModel` with `getExtendedState` (`ARCHITECTURE.md` §L; extraction `RENDER-004`/`RENDER-011`).
- **Machines:** expose **16 metadata states**; facing/active resolved in `getActualState` (`ARCHITECTURE.md` §I).
- **Networking:** `@NetworkField` sync via the **ported IC2 `NetworkManager`** (not the 1.8.9 `SimpleNetworkWrapper`); a Forge GUI-open bridge; `ChunkUpdater` was **deferred** (`ARCHITECTURE.md` §N; `REG-016`).
- **TESR policy:** keep TESR for dynamic machines/generators by rule "never convert a TESR to baked rendering for performance alone" (`RENDERING.md` §intro; extraction `RENDER-001`).
- **TileEntities:** `TileEntityBlock` hierarchy; base TE registration required or NBT save fails (extraction `TE-020`; `AUDIT.md` #8).

## Dependencies (required/optional/embedded; licenses)
- **Hard/soft deps:** documented in `...\PORTING\DEPENDENCIES.md` (audit §A.2). Forge Energy is absent in 1.8.9; the port uses its own energy layer (`ENERGY-002`; `DEPENDENCIES.md`).
- **Integration deferred/not started:** JEI, Waila, TOP, Baubles (`FEATURES.md`).
- **Embedded:** IC2 API surface is part of the source tree; licence statement: NOT STATED in the audited docs beyond `DEPENDENCIES.md`.

## Mechanics and data flow
- **State flow:** machine metadata (16 states) → `getActualState` → model selection; blockstate bake keyed by blockstate location (`MODEL-007`).
- **Sync flow:** server-authoritative TE state → ported `NetworkManager`/`@NetworkField`; `getDescriptionPacket`/`onDataPacket` (`S35PacketUpdateTileEntity`) for TE description sync (`TE-004`/`NET-004`; `docs\subsystems\NETWORKING.md`).
- **GUI flow:** container window properties are **shorts** → large values split into two 16-bit halves (`API-012`/`NET-005`/`GUI-005`).
- **Side logic:** `!isSimulating()`/`getEffectiveSide()` to fix single-player machine facing/GUIs (`API_DELTA.md` §1.11; `API-015`/`TE-008`).

## Important source locations
- Docs: `porting ic2c to 1.8.9 project\PORTING\{STATE,PORTING_STATUS,PORTING_LOG,API_DELTA,AUDIT,FEATURE_LEDGER,ARCHITECTURE,PORT_PLAN,TEST_MATRIX,FEATURES,ASSUMPTIONS,RENDERING,DEPENDENCIES,FINAL_REPORT}.md`.
- Evidence: `...\PORTING\evidence\*` (see `STATUS.md`).
- Manual tests: `...\scripts\MANUAL_CLIENT_TEST.md`.
- Source: `...\ic2 classic 1.10.2 deompiled\` (1389 `.java`); `DEOBFUSCATION.md`.
- Framework references: `docs\subsystems\RENDERING.md`, `docs\subsystems\MODELS_AND_TEXTURES.md`, `docs\subsystems\NETWORKING.md`, `docs\subsystems\REGISTRIES_AND_LIFECYCLE.md`.
