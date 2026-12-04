# IMPLEMENTATION_NOTES — Mekanism

> Mod-specific implementation detail only. Universal 1.8.9/Forge facts are **referenced** by record ID or
> doc heading, not restated (→ `docs/core/*`, `docs/reference/*`, `docs/subsystems/*`). Every technique is
> labelled; workarounds are marked `(WORKAROUND)`. No invention; `NOT STATED` where absent.
> Evidence: `staging/_audit/mekanism.md`; records in `staging/extractions/*`.

## Important implementation details

### The P0 fix set (BUILD-1..3, FIX-1..9)

Source: `PORTING_LOG.md` (`staging/_audit/mekanism.md` §G; records per `staging/extractions/*`).

| Change | What changed | Related record |
|---|---|---|
| BUILD-1 | Added offline `file://` Maven repo `PORTING/localrepo` (MCMultiPart 1.0.9_47, JEI 2.28.18.186); build with `--offline`. | `BUILD-012` |
| BUILD-2 | Set `options.encoding = 'UTF-8'` for `JavaCompile`. | `BUILD-014` |
| BUILD-3 | New `cofhapi` source set (`src/cofh/java`) added to `api`+`main` compile classpaths and `main.runtimeClasspath`, packed into the jar. | `BUILD-013` / `ENERGY-001` |
| FIX-1 (P0-1) | Moved client-only state-mapper registration out of common `@ObjectHolder` classes into `ClientProxy`/`GeneratorsClientProxy.registerBlockRenders()`. | `REG-001`/`REG-002`; `MODEL-009` |
| FIX-2 (P0-2) | Moved `ModelResourceLocation` fields + `getWalkieTalkieModel(int)` into `ClientProxy`. | `REG-003`/`MODEL-009` |
| FIX-3 (P0-4) | Removed duplicate TE id lines from `CommonProxy.registerSpecialTileEntities()` (`ChemicalOxidizer`/`ChemicalInfuser`). | `REG-017`/`TE-001` |
| FIX-4 | Deleted obsolete ForgeMultipart auto-download `etc/core/dependancies.info`. | `COMPAT-001` |
| FIX-5 | Changed non-existent `scala.actors.threadpool.Arrays` → `java.util.Arrays` in `ClientProxy.java` and `common/multipart/ConnectionProperty.java`. | (mod-specific) |
| FIX-6 (P0-6) | Renamed `Teleporter.png`/`Teleporter-ctm.png` lowercase; built `PORTING/asset-lint.ps1`. | `MODEL-010`; `CONFLICT-067` |
| FIX-7 (P0-7) | Scheduled GUI update via `Minecraft.getMinecraft().addScheduledTask(...)` in `GuiTeleporter`. | `NET-007`/`GUI-003` |
| FIX-8 (P0-8) | `shouldRefresh` returns true on stored identity-property change + added `TileEntityMessage` sync (Factory Installer). | `TE-002` |
| FIX-9 (P0-9) | Removed all Dropbox/update/cape/donator/auto-updater classes and methods, including `/mk version|latest|news`. | (`CONFLICT-068`) |

- **P0-3** (`cofh.api.energy` missing at runtime) was resolved by BUILD-3 (`cofhapi` source set).
  (`ENERGY-001`)
- **P0-5** was the `scala.actors.threadpool.Arrays` import (FIX-5). (`staging/_audit/mekanism.md` §F)

### Registration / side-safety specifics

- **Duplicate TE existed upstream** in two places (`Mekanism.addEntities()` and
  `CommonProxy.registerSpecialTileEntities()`); it was hidden on the client because `ClientProxy` overrides
  without `super()`. Fixed by removing the duplicate lines. (`PORTING_LOG.md` FIX-3; `REG-017`/`TE-001`)
- **`@ObjectHolder` force-load hazard** is the dominant Mekanism bug class: `ObjectHolderRegistry.findObjectHolders`
  calls `Class.forName(name, true, cl)` in preInit, so any client-only member in a common holder crashes the
  server. Fix pattern = relocate client-only code into proxies (FIX-1/FIX-2). (`API_DELTA.md` → "Server path
  that force-loads mod classes"; `REG-001/002/003`; `MODEL-009`; `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`)
- **`shouldRefresh` identity rule** (FIX-8): return true when a stored block-state/identity property changes,
  not only when the block changes; the excluded properties (`facing`/`active`/`recipe`) are Mekanism-specific.
  (`TE-002`; `docs/subsystems/TILE_ENTITIES_AND_DATA.md`)
- **Main-thread scheduling** (FIX-7): never mutate GUI/world state from a packet handler. (`NET-007`;
  `docs/subsystems/NETWORKING.md`)

### Multipart migration (partial)

- 1.8.9 Mekanism uses **MCMultiPart, not ForgeMultipart** (`PORTING_LOG.md` FIX-4), and the migration is
  "**partially-migrated**" (`FEATURE_LEDGER.md` intro). The transmitter/multipart audit is **not started**
  (`PORTING_STATUS.md`). Datapipes (`PartSidedPipe`) remain a server-safety risk (RISK-1). (`NET-010`)
- Framework reference: `docs/subsystems/COMPATIBILITY.md`; general MCMultiPart-vs-ForgeMultipart note
  `COMPAT-001`.

### `/mk` removal

- The update/donator command surface was **removed** (`/mk version|latest|news`, FIX-9). The command
  subsystem (A24) still runs in the smoke battery via `mk`/`mk help`/`mk debug` (`BUILD_AND_DEPLOY.md` →
  "Smoke test"). `FEATURE_LEDGER.md` A24 still documents `/mk version` — stale; contradiction
  `CONFLICT-068` (recorded, not resolved).

## Target API differences (1.8.9 vs source)

Source: `API_DELTA.md`; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §A.2/§A.4/§B.3; `staging/_audit/mekanism.md`
§K. (Also `docs/reference/FORGE_1.8.9.md`, `docs/reference/MINECRAFT_1.8.9.md`.)

- **Mapping table** ("1.7.10 → 1.8.9 mappings already applied by the source (spot-verified)"):
  `ForgeDirection→EnumFacing`, `ChunkCoordinates→BlockPos`, `ISidedInventory(int)→EnumFacing`,
  `SlotFurnace→SlotFurnaceOutput`, `IIcon/RenderBlocks/ISimpleBlockRenderingHandler` → JSON models +
  state mappers/TESRs, `Tessellator.instance → Tessellator.getInstance().getWorldRenderer()`,
  `cpw.mods.fml.* → net.minecraftforge.fml.*`. (`API_DELTA.md`)
- **FML `SideTransformer` rules (verified in source):** a class annotated `@SideOnly(CLIENT)` loaded on the
  server throws; a `@SideOnly(CLIENT)` field/method is removed on the server; removing a static field does
  **not** clean `<clinit>` → dangling `putstatic` → `NoSuchFieldError`. (`API_DELTA.md`; `REG-001/002/003`;
  `docs/reference/FORGE_1.8.9.md`)
- **Client-only types in server-loaded classes:** `IStateMapper` and `ModelResourceLocation` are
  `@SideOnly(CLIENT)`; `@ObjectHolder` classes are force-loaded in preInit → `NoClassDefFoundError`.
  (`MODEL-009`; `REG-002`)
- **Networking rule:** world/GUI work must run on the main thread; use
  `Minecraft.getMinecraft().addScheduledTask(...)`. (`NET-002`; `NET-007`; `docs/subsystems/NETWORKING.md`)
- **Model/resource rule:** resource lookup in jars/zips is case-sensitive → asset-name mismatch yields
  "missingno" (FIX-6). (`MODEL-010`; `docs/subsystems/MODELS_AND_TEXTURES.md`)
- **ForgeGradle 2.1 `api` source set** cannot see `src/main/java` and its output "is not on the runtime
  classpath / not in the jar" (BUILD-3; `BUILD-013`). (`ASSUMPTIONS.md` assumption 2)
- **Toolchain pin:** Forge 11.15.1.2318 (switched from 11.15.1.1902), MCP stable_22, JDK 8, FG 2.1, Gradle
  2.7. (`ASSUMPTIONS.md` assumption 1; `BUILD-001`; `docs/core/TARGET_ENVIRONMENT.md`)
- **Gradle version documented in-tree is stale:** `Mekanism-1.8.9/docs/Development.md` says Gradle 1.12 (a
  byte-identical copy of the 1.7.10 doc); actual port uses 2.7. (`CONFLICT-072`; `staging/_audit/mekanism.md` §Q)

## Reusable framework references (docs/core, docs/reference, docs/subsystems)

- `docs/core/PORTING_PRINCIPLES.md` — controls this mod:
  - `R-D1` (separate client-only code from common code) — Mekanism's P0-1/P0-2 and RISK-1.
  - `R-D2` (side-aware proxy for `@SideOnly(CLIENT)` methods) — relevant to `getCombinedLight`-class calls
    (`REG-005`, BuildCraft-authored, general rule).
  - `R-D3` (do not rely on side annotations alone; `<clinit>` hazard) — `REG-003`.
  - `R-G3`/`R-G4` (register handler instances; never register a registry id twice) — `REG-007`, `REG-017`/`TE-001`.
  - `R-E1`..`R-E5` (reobf explicit + two-direction `javap`; deploy-before-smoke; no bare `clean`; inherited
    calls via `super`; pin toolchain) — BUILD-1..3.
  - `R-F1`..`R-F3` (1.8.9 model rules; single atlas; asset lint) — FIX-6/`MODEL-010`/`MODEL-016`.
- `docs/core/SOURCE_AUTHORITY.md` — continuation source = original author's unreleased branch; upstream
  authority for behaviour (rank 1); target for API (rank 2).
- `docs/core/TARGET_ENVIRONMENT.md` — the pinned baseline and capability/absence map.
- `docs/core/VALIDATION_AND_TESTING.md` — build/verify/deploy procedure and verification labels.
- `docs/reference/FORGE_1.8.9.md` — `@ObjectHolder`/`SideTransformer` mechanics (`REG-001/002/003`).
- `docs/reference/MINECRAFT_1.8.9.md` — target API facts (e.g. `addScheduledTask`).
- `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md` — duplicate-registration hazard (`REG-017`).
- `docs/subsystems/TILE_ENTITIES_AND_DATA.md` — `shouldRefresh` (`TE-002`), TE sync.
- `docs/subsystems/NETWORKING.md` — off-thread handler scheduling (`NET-002`, `NET-007`).
- `docs/subsystems/ENERGY_AND_CAPABILITIES.md` — absent Forge Energy; RF substitution (`ENERGY-002`,
  `ENERGY-001`).
- `docs/subsystems/COMPATIBILITY.md` — MCMultiPart/ForgeMultipart, integration stubs (`COMPAT-001`).
- `docs/subsystems/CLIENT_SERVER_SEPARATION.md` — client-only leakage class of bugs (`REG-001`..`REG-006`).
- `docs/subsystems/MODELS_AND_TEXTURES.md` — case/domain mismatch → missingno (`MODEL-010`).
- `docs/subsystems/COMMON_MIGRATION_PROBLEMS.md` — recurring 1.7.10→1.8.9 leftovers.

## Port-specific workarounds (labelled as workarounds)

- **`cofhapi` source set (WORKAROUND for FG 2.1 source-set isolation).** The cofh RF API is both
  compile-visible and shipped/runtime by adding a dedicated `cofhapi` source set (`src/cofh/java`) to
  `api`+`main` compile classpaths and `main.runtimeClasspath`, and packing it into the jar (BUILD-3).
  Reason: the `api` output is compile-only and not shipped, while `cofh.api.energy.IEnergyHandler` "is
  required at runtime." Verified: server loads past all `TileEntity*`/`IEnergyWrapper` loads with no
  `NoClassDefFoundError`. (`BUILD-013`; `ENERGY-001`; `staging/05_REJECTED_APPROACHES.md` §6)
- **Offline `file://` mirror + `--offline` (environment workaround).** `PORTING/localrepo` is the first
  repository; the newer-Gradle cache metadata is unusable by the Gradle 2.7 wrapper offline. (`BUILD-012`)
- **`addScheduledTask` main-thread scheduling (general technique, applied here).** Not a mod-specific hack,
  but the FIX-7 remedy for the `GuiTeleporter` off-thread NPE. (`NET-007`)
- **Lazy client-type resolution (RISK-1, UNPROVEN).** `PartSidedPipe`/`Gas`/`InfuseType` keep client-only
  types in signatures/fields and rely on lazy resolution; documented as "have **not** crashed the server so
  far; to be verified" — **not** a proven fix. (`PORTING_LOG.md` → "Open / deferred"; `NET-010`)
