# SOURCE_ARCHITECTURE — Mekanism

> Scope: the *original* mod architecture and the shape of the source tree being continued. Universal
> 1.8.9/Forge facts are referenced, not restated (→ `docs/core/TARGET_ENVIRONMENT.md`,
> `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/subsystems/*`).
> Missing facts are `NOT STATED`. Evidence: `staging/_audit/mekanism.md`; records in `staging/extractions/*`.

## Original mod architecture

- **Continuation, not a rewrite.** The port tree `mekanism/Mekanism-1.8.9/` is "the original author's
  abandoned, unreleased 1.8.9 branch. It builds and is mostly functional, but it is buggy and has missing
  features. Work is **continuation + repair**, not a rewrite." (`STATE.md` → "Mission";
  `staging/_audit/mekanism.md` §B)
- **Three modules:** `Mekanism` (+ `MekanismGenerators`, `MekanismTools`). All three load on the dedicated
  server (`PORTING_STATUS.md` → "Completed"; smoke load lines). (`ASSUMPTIONS.md` `MOD_NAME / MOD_ID`)
- **Overall strategy classification** (`FEATURE_LEDGER.md` intro): "The port already exists end-to-end, so
  most rows are `verify` … rather than `reimplement`. Class A (1.6–1.8.8 → 1.8.9) overall, with a
  partially-migrated multipart layer (ForgeMultipart → MCMultiPart)."
- **Scale:** 1406 Java files in the real source tree (`ASSUMPTIONS.md` `SOURCE_LOCATION`).
- **Coremod:** `LoadingHook` (subsystem A2) is present and PASS on the server smoke.
  (`FEATURE_LEDGER.md`/`TEST_MATRIX.md` rows A2; `staging/_audit/mekanism.md` §C)

### Subsystem map (from `FEATURE_LEDGER.md`, A1–A31)

Status labels are the docs' own; "unknown" is *not* implementation
(`staging/_audit/mekanism.md` §C; `docs/core/DOCUMENTATION_STANDARDS.md` §5).

| ID | subsystem | documented status |
|---|---|---|
| A1 | bootstrap / `@Mod`, proxies, preInit/init/postInit | working |
| A2 | coremod `LoadingHook` | working |
| A3 | config system | working |
| A4 | block/item registries | fixed |
| A5 | TEs + registration | fixed |
| A7 | RF (cofh) integration | fixed |
| A6 | energy network | unknown |
| A8 | BuildCraft/IC2/other integrations | unknown |
| A9 | gas system | unknown |
| A10 | infuse system | unknown |
| A11–A31 | transmitters, multipart, multiblocks, machines, chemical machines, recipes, ore dict, GUI/containers, networking, entities, chunkloading, security/frequency, worldgen, commands, keybinds, sounds, JEI, rendering, lang, generators, tools | unknown |

- The commands subsystem (A24) is the only "unknown" row partially exercised by the automated smoke
  (`AUTO (smoke)`), via `mk`/`mk help`/`mk debug`. (`TEST_MATRIX.md`; `BUILD_AND_DEPLOY.md` → "Smoke test")

## Important classes and systems

- **Proxies / registration:** `CommonProxy.registerSpecialTileEntities()` is the server registration path;
  `ClientProxy` (and `GeneratorsClientProxy`) are the client-only homes. The upstream duplicate TE ids were
  hidden on the client because `ClientProxy` overrides without `super()`. (`PORTING_LOG.md` FIX-1/FIX-3;
  `staging/_audit/mekanism.md` §K)
  - `GeneratorsClientProxy.registerBlockRenders()` is where client model/state-mapper registration was moved.
    (`PORTING_LOG.md` FIX-1; `MODEL-009`)
- **Multipart transmitters:** `common/multipart/ConnectionProperty.java`; the datapipes (`PartSidedPipe`) are
  a standing server-safety risk. (`PORTING_LOG.md` FIX-4/FIX-5; `FEATURE_LEDGER.md` "Top risks" (2);
  `NET-010`/`RISK-1`)
- **Client-only-leaking classes (RISK-1):** `PartSidedPipe`, `Gas`, `InfuseType` "contain client-only types
  (`TextureAtlasSprite`, `OBJProperty`) in signatures/fields." (`PORTING_LOG.md` → "Open / deferred";
  `staging/_audit/mekanism.md` §H)
- **Energy:** `TileEntityInductionPort`, `IEnergyWrapper`; `cofh.api.energy` (`IEnergyHandler`) is required at
  runtime. (`PORTING_LOG.md` BUILD-3; crash report `crash-2026-11-14_12.31.56-server.txt`; `ENERGY-001`)
- **GUI/network:** `GuiTeleporter.updateButtons` (the off-thread NPE source) — P0-7. (`PORTING_LOG.md`
  FIX-7; `NET-007`/`GUI-003`)
- **TileEntity refresh:** the Factory Installer's dead-machine bug was fixed by `shouldRefresh` returning true
  on a stored identity-property change plus a `TileEntityMessage` sync. (`PORTING_LOG.md` FIX-8; `TE-002`)
- **Rendering assets:** `Teleporter.png` / `Teleporter-ctm.png` CTM textures were renamed lowercase after a
  "missingno" render. (`PORTING_LOG.md` FIX-6; `MODEL-009`/`MODEL-010`)
- **Client-only model types:** `IStateMapper`, `ModelResourceLocation` (must not appear in common/force-loaded
  classes). (`API_DELTA.md`; `MODEL-009`; `REG-001/002/003`)
- **1.7.10 leftover:** `scala.actors.threadpool.Arrays` import (changed to `java.util.Arrays`).
  (`PORTING_LOG.md` FIX-5)

## Dependencies (required/optional/embedded; licenses)

- **Mekanism licence:** MIT, credited (README; `PORTING_STATUS.md` → "Completed").
- **MCMultiPart** — replaces ForgeMultipart on 1.8.9; the multipart layer is **partially migrated**
  (`FEATURE_LEDGER.md` intro; `PORTING_LOG.md` FIX-4; `COMPAT-001`). Version resolved offline as
  **MCMultiPart 1.0.9_47** in the local Maven mirror (`PORTING_LOG.md` BUILD-1; `BUILD-012`).
- **JEI** — resolved offline as **JEI 2.28.18.186** in the same local mirror (`PORTING_LOG.md` BUILD-1).
- **RedstoneFlux / `cofh.api.energy`** — "required at runtime"; embedded via a dedicated `cofhapi` source set
  (`src/cofh/java`), because the ForgeGradle `api` source set output "is not on the runtime classpath / not
  in the jar." License note: the bundled `RedstoneFlux-API-1.8-master/LICENSE - LGPLv3.txt` (listed as noise
  in `staging/_audit/mekanism.md` §A). (`PORTING_LOG.md` BUILD-3; `BUILD-013`; `ENERGY-001`)
- **ForgeMultipart** — obsolete auto-download removed (`etc/core/dependancies.info` deleted).
  (`PORTING_LOG.md` FIX-4)
- **Optional integrations** (BuildCraft/IC2/other) — present at source level; parity **unknown**
  (`FEATURE_LEDGER.md` A8). Details: `NOT STATED`.
- **Embedded API licensing in general** is flagged as a framework-level gap (`ENERGY-008`; `COMPAT-007`);
  Mekanism's own third-party licence set beyond the RedstoneFlux file is `NOT STATED`.

## Mechanics and data flow

- **Energy network:** RF-style energy is transported/held by TEs and wrappers (`IEnergyWrapper`,
  `TileEntityInductionPort`); the cofh API is a runtime dependency (BUILD-3). Full `energy network` (A6)
  parity is **unknown**. (`FEATURE_LEDGER.md` A6; `staging/_audit/mekanism.md` §C)
- **Gas / infuse systems (A9/A10):** status "unknown"; `Gas`/`InfuseType` carry client-only members
  (RISK-1). (`FEATURE_LEDGER.md`; `PORTING_LOG.md` → "Open / deferred")
- **Transmitters / multipart (A11+):** datapipes built on the partially-migrated MCMultiPart layer; audit
  **not started**. (`FEATURE_LEDGER.md` "Top risks" (2); `PORTING_STATUS.md` → "Not started")
- **TE → client sync:** description/`TileEntityMessage` sync; the Factory Installer fix added an immediate
  message so a freshly created client TE gets data (FIX-8). (`PORTING_LOG.md` FIX-8; `TE-002`)
- **Network → GUI:** world/GUI work must run on the main thread via
  `Minecraft.getMinecraft().addScheduledTask(...)` (FIX-7). (`NET-007`; `docs/subsystems/NETWORKING.md`)
- **Config / commands:** config system "working" (A3); `/mk` command family drives the smoke battery; the
  update/donator command path (`/mk version|latest|news`) was removed (FIX-9). (`FEATURE_LEDGER.md` A24 vs
  `PORTING_LOG.md` FIX-9 — contradiction `CONFLICT-068`.)

## Important source locations

- Real (continued) sources: `mekanism/Mekanism-1.8.9/` — 1406 Java files; `src/main/java`, `src/api/java`
  (IC2/OpenComputers/Galacticraft APIs present), `src/cofh/java` (added `cofhapi` source set).
- 1.7.10 reference sources: `mekanism/Mekanism-1.7.10/`.
- Port working docs: `mekanism/PORTING/` (`STATE`, `PORTING_STATUS`, `PORTING_LOG`, `FEATURE_LEDGER`,
  `TEST_MATRIX`, `API_DELTA`, `ASSUMPTIONS`, `BUILD_AND_DEPLOY`, `USER_TEST_CHECKLIST`,
  `asset-lint.ps1`, `smoke-test.ps1`, `rcon.py`).
- Runtime/evidence: `mekanism/Mekanism-1.8.9/run/` (logs, `crash-reports/`),
  `mekanism/PORTING/evidence/runServer-{stdout,stderr}.log`.
- Bundled dependency tree: `mekanism/RedstoneFlux-API-1.8-master/`.
  (`staging/_audit/mekanism.md` §A, §B)
