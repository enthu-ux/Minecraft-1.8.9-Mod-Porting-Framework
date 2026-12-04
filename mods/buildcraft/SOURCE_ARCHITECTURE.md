# SOURCE_ARCHITECTURE — BuildCraft

Source of record: audit `staging\_audit\buildcraft.md` §A–§K, primarily §B (facts), §C (slices), §I (architecture decisions), §K.4 (mod-specific knowledge); port docs `BuildCraft porting\BuildCraft-1.8.9\PORTING\{FINAL_REPORT,PORT_PLAN,STATE,API_DELTA,SLICE*}.md`; upstream source `BuildCraft porting\BuildCraft-1.5.2\` (BuildCraft 3.7.4, 464 Java files — `PORT_PLAN.md` Phase 0). Missing facts are `NOT STATED`.

## Original mod architecture
- **Mod:** BuildCraft 3.7.4, ported as a **behaviour port, not a rewrite** — preserve architecture, mechanics, balance and NBT; make the smallest 1.8.9 adaptation (`FINAL_REPORT.md` "1. Summary"; `STATE.md` "Objective"; audit §I).
- **Original environment:** MC 1.5.2 / Forge 7.8.1.738 (`FINAL_REPORT.md` "1. Summary"; audit §B).
- **Six `@Mod` modules:** `BuildCraft|Core`, `BuildCraft|Energy`, `BuildCraft|Transport`, `BuildCraft|Builders`, `BuildCraft|Silicon`, `BuildCraft|Factory` (`FINAL_REPORT.md` "2. Scope" table; audit §C).
- **Module-graph shape:** `BuildCraft|Builders` requires `BuildCraft|Factory` because `TileFiller extends factory.TileMachine` (`FINAL_REPORT.md` deviation 9; `SLICE11_BUILDERS_INVESTIGATION.md` "1.8.9 adaptations" §7; audit §I).
- **Source-tree policy:** read-only (`STATE.md` "Objective": "Source tree is read-only: `..\..\BuildCraft-1.5.2`"; audit §B).

## Important classes and systems
- **Core foundation & items (slice 1):** wrench, 5 gears, creative tab, recipes, localization (`PORT_PLAN.md`; audit §C). `ItemBuildCraft` is the class where the reobf inherited-call defect was found (`BUILD-010`; audit §F.2).
- **Core API & power (slice 2):** BuildCraft MJ power framework — `IPowerReceptor` / `IPowerProvider` — retained rather than 1.8.9 RF/Forge Energy (audit §I; `SLICE9D...` "Risks"; `API_DELTA.md` slice 7 note 8). `/buildcraft` command (audit §C).
- **Networking (slice 4):** `BuildCraftNetwork.register()` creates **one** `SimpleNetworkWrapper` channel and registers **one** `BuildCraftMessage` type with discriminator `0` for both `Side.CLIENT` and `Side.SERVER` (extraction `05_networking_sync.md` lines 40–41; `API_DELTA.md` "Slice 4 Verified Mappings"; `NET-001`). Handlers run off the game thread and are scheduled via `CoreProxy.schedulePacketTask` (`MinecraftServer.addScheduledTask`) (`API_DELTA.md` "Slice 4 behavioral notes" item 6; `NET-002`; audit §I). Payload fanned out to every `IPacketHandler` in `try/catch Throwable` (`ASSUMPTIONS.md` A18–A19).
- **Entities / rendering (slices 5–6):** lasers (`EntityLaser`, `EntityPowerLaser`, `RenderLaser`, `RenderEnergyLaser`); icon provider + texture stitch (`Icon`/`IconRegister` → `TextureAtlasSprite`/`TextureMap`, one stitched atlas) (`API_DELTA.md` slice 6; `MODEL-011`; audit §C).
- **Engines (slice 7):** redstone / stirling / combustion engines, fuel/coolant, TESR + GUIs (`PORT_PLAN.md`; audit §C). Stirling GUI title vs item "Steam Engine" naming quirk preserved (`FINAL_REPORT.md` deviation 11; audit §K.4).
- **Fluid handling (slices 8a–8c):** Tank / Pump / Refinery. Pump scan and fluid-source BFS preserve the 1.5.2 algorithm (`SLICE8B_PUMP_WORKING.md` "Pump BFS"; `GUI-009`). `PipeRendererFluids` / `RenderTank` / `RenderRefinery` migrated from BuildCraft 7.2 (audit §G/§I).
- **Transport (slices 9a–9h):** item pipes, remaining item pipes, liquid pipes, power pipes, wires + gates + gate GUI, plugs + cobblestone structure pipes, transport triggers/actions + assembly recipes + blueprints (`PORT_PLAN.md` Phase 4; audit §C). Static pipe geometry is a baked `ISmartBlockModel` (`PipeModel`) driven by an unlisted `PipeData` property; TESR only for dynamic contents (`SLICE9_TRANSPORT_INVESTIGATION.md` "Rendering"; `API_DELTA.md` notes; audit §G/§I). `PipeTransportPower.step()` is a time-source site (`API-013`).
- **Silicon (slice 10):** lasers + assembly table (`PORT_PLAN.md`; audit §C).
- **Builders (slice 11):** Filler, Markers, Template (`PORT_PLAN.md`; audit §C).
- **Factory (slice 12):** Quarry, Mining Well, Plain Pipe, Hopper, Auto Workbench, Frame + Phase 3 leftovers; frame/chute rendering is a re-ported 1.5.2 renderer — `FrameModel` (baked) + `RenderHopper`/`ModelFrustum` (TESR) (`SLICE12_frame_pipe_style_summary.txt`; `HANDOFF.md` "Sixth client pass / chute fix #5"; audit §G).
- **Post-release integration (slices 13/14):** slice 13 adds the LogisticsPipes receive-filter hook (`IPipeReceiveFilter`); slice 14 adds an addon pipe sprite provider + the full-block pipe hook (`IFullBlockPipe`) (`SLICE13_LP_HOOK_INVESTIGATION.md`; `SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md`; audit §C).
- **Preserved source classes with bugs (do not "fix"):** `RedstonePowerProvider`, `ClassMapping`, `EntityLaser`, `EntityPowerLaser`, `PipeTransportLiquids.PipeSection`, `PipeRenderState`, `RenderLaser`, `PipePowerWood`, `PipeItemsClay` (audit §F.1/§K.4).

## Dependencies (required/optional/embedded; licenses)
- **Required:** Minecraft 1.8.9 + Forge 11.15.1.2318 (`STATE.md` "Environment"; `docs\core\TARGET_ENVIRONMENT.md` §2).
- **Internal energy API:** BuildCraft keeps its own MJ power framework (`buildcraft.api.power.{IPowerReceptor,IPowerProvider,PowerProvider}` + `buildcraft.api.core.SafeTimeTracker` + `buildcraft.api.transport.IPipeConnection`), **not** 1.8.9 RF / Forge Energy (audit §I; `ENERGY-009`; `staging\extractions\06_energy_capabilities_compat.md` lines 538–574).
- **Optional:** LogisticsPipes integration (slice 13 `IPipeReceiveFilter`) — note the LP port itself is **plan-only, no implementation** (`staging\00` §1.2 #18; audit §E; `staging\extractions\07_tileentity_worlddata.md` TE-007 limitations). Addon-pipe extension points (`IFullBlockPipe`, slice 14) (audit §C).
- **Embedded / vendored third-party APIs:** **NOT STATED** in the audited BuildCraft docs.
- **License:** MMPL 1.0.1 is the authoritative licence per `ASSUMPTIONS.md` A1; the same register notes "Some file headers contradict it." (audit §H.1). Permission/attribution detail beyond this: **NOT STATED**.

## Mechanics and data flow
- **Power:** MJ `IPowerReceptor`/`IPowerProvider` retained; the source's `power.framework` config is read but `forcePneumaticPower=true` always selects `PneumaticPowerFramework` (`FINAL_REPORT.md` deviation 12; audit §K.4).
- **Networking flow:** single channel/discriminator-0 `BuildCraftMessage`; off-thread handlers scheduled onto the game thread via `CoreProxy.schedulePacketTask` (`NET-001`/`NET-002`; audit §I). TE updates return `new PacketTileUpdate(this).getPacket()` (an `FMLProxyPacket` from `getPacketFrom`), reused on `onDataPacket` (`ASSUMPTIONS.md` A21; extraction `05` lines 246–252).
- **Time/intervals:** timers use monotonic time — `SafeTimeTracker`, the pump scan and `PipeTransportPower.step()` migrated to `World.getTotalWorldTime()` (`TE-007`/`API-013`; `evidence/slice8b_client_fixes.txt` FIX 3; `SLICE9D...`).
- **Rendering flow:** server-authoritative state → baked models (`PipeModel`, `FrameModel`) and/or TESRs (`RenderHopper`, `RenderRefinery`, engine TESRs); GL via `GlStateManager` (1.8.9 caches GL state) (`RENDER-006`; `API_DELTA.md`; audit §K.1/§K.2).
- **Worldgen flow:** water springs (2.5% chunk chance, bedrock-to-surface bore); oil deposits as wells/lakes/spouts/spring; biome replacement layers `GenLayerAddOilDesert`, `GenLayerAddOilOcean`, `GenLayerBiomeReplacer`, `BiomeInitializer` ported to 1.8.9 `GenLayer` + biome registry; biome defaults relocated 160/161 → 126/127 with write-back to config; "source surfaceDeviation bug preserved" (`WORLDGEN-019`; `FEATURE_LEDGER.md` §Slice 3; audit §K.4/§F.1).
- **Oil/water behaviour:** displacement and side-face culling adapted via `BlockOilStill.canDisplace/canFlowInto/displaceIfPossible/shouldSideBeRendered` (`API_DELTA.md` "Behavioral Adaptations" item 6; audit §G).

## Important source locations
- **Port docs (live):** `BuildCraft porting\BuildCraft-1.8.9\PORTING\{STATE,HANDOFF,PORT_PLAN,API_DELTA,FEATURE_LEDGER,TEST_MATRIX,FINAL_REPORT,ASSUMPTIONS}.md` and per-slice briefs `SLICE7…`, `SLICE8…`/`8B`/`8C`, `SLICE9…`/`9C`/`9D`/`9E`, `SLICE10…`, `SLICE11…`, `SLICE13_LP_HOOK_INVESTIGATION.md`, `SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md` (audit §A.1).
- **Evidence:** `BuildCraft porting\BuildCraft-1.8.9\PORTING\evidence\` — 481 files (181 `.txt`, 297 `.log`, 52 backup dirs); key summaries `phase8_audit.txt`, `phase8_regression_summary.txt`, `run_server_summary.txt`, `client_crash_analysis.txt`, `asset_verification.txt`, slice closure/summary files (audit §A.2).
- **Upstream source:** `BuildCraft porting\BuildCraft-1.5.2\` (BuildCraft 3.7.4; 464 Java files) (audit §A.1/§B).
- **Reference API authority:** `BuildCraft porting\reference\forge-1.8.9\` — Forge 1.8.9 source tree only, no docs (`ASSUMPTIONS.md` A2; audit §A.3/§B).
- **Framework references:** `docs\core\TARGET_ENVIRONMENT.md`, `docs\core\SOURCE_AUTHORITY.md`, `docs\core\PORTING_PRINCIPLES.md`; `docs\subsystems\BLOCKS_AND_ITEMS.md`, `ENERGY_AND_CAPABILITIES.md`, `NETWORKING.md`, `RENDERING.md`, `MODELS_AND_TEXTURES.md`, `TILE_ENTITIES_AND_DATA.md`, `GUI_AND_CONTAINERS.md`, `WORLDGEN.md`, `COMPATIBILITY.md`, `CLIENT_SERVER_SEPARATION.md`.
