# DECISIONS — DartCraft

> Decisions transcribed from `DartCraft-1.8.9/docs/DEVIATIONS.md` (22 intentional, user-approved
> deviations), `M12_FEASIBILITY.md` §4, `M08_FEASIBILITY.md` §2, `M03_FEASIBILITY.md` §3, and
> `M04_FEASIBILITY.md` §3, as reported in `staging/_audit/dartcraft.md` §I. Format:
> **decision | reason | alternatives considered | evidence**.

## Decisions

1. **Boundary-first, core compat-free** (no hard compat imports in core; IC2/TE checks live in `compat/`) | Keeps the core buildable/bootable without optional mods; optional integrations isolated behind `Loader.isModLoaded` | Hard compat imports (causes `NoClassDefFoundError` when absent) | `DEVIATIONS.md` #4; `M12_FEASIBILITY.md` §4 item 4; `COMPAT-006`.

2. **Registry names replace numeric block/item IDs** (store registry-name strings) | Numeric IDs are gone on 1.8.9; registry names are the target model | Keep numeric IDs (impossible); a save-migration remap table (not built) | `M04_FEASIBILITY.md` §3; `M12_FEASIBILITY.md` §2.1; `REG-015`; `TE-014` (remap not implemented).

3. **Old Forge liquids → Forge Fluids; tanks → `FluidTank`** | 1.5.2 `LiquidStack`/`LiquidTank`/`ITankContainer`/`LiquidContainerRegistry` are removed | Retain `net.minecraftforge.liquids` (absent) | `M08_FEASIBILITY.md` §2; `ENERGY-009`.

4. **Power → internal float store with a BuildCraft adapter only when BC is present** | Decouples core from BC; keeps MJ interop optional | Depend on BC power directly (hard dep) | `M08_FEASIBILITY.md` §2; `M12_FEASIBILITY.md` §6; `ENERGY-009`.

5. **Networking: 15 message classes on one `SimpleNetworkWrapper`, fresh discriminators `0–14`, 1.5.2 numeric IDs carried as payload** | 1.5.2 numeric IDs are not unique per class (ID 0 twice, ID 40 twice); discriminators must be globally unique per channel/type | Reuse legacy numeric IDs as discriminators (documented impossible) | `M03_FEASIBILITY.md` §2/§3; `NET-008`.

6. **`registerTESRItemStack` rejected; TileBox via `ItemMeshDefinition`; chest-family via dummy-TE TEISR** | `registerTESRItemStack` passes null TE + no stack (dead for per-stack renders) | `registerTESRItemStack` (non-functional) | `SOURCE_MAP.md` §M02; `DEVIATIONS.md` #2/#11; `MODEL-020`.

7. **Machine render: engine = TESR; infuser/frame = static multi-element baked models** | Engine needs piston/trunk animation + active/inactive skin swap (per-frame data); infuser/frame are static | All-baked static first (superseded); all-TESR | `DEVIATIONS.md` #18; `M08_FEASIBILITY.md` UPDATE 2026-11-30 (⊳ `staging/07` CONFLICT-031).

8. **GUI side-tabs = real Thermal Expansion 1.8.9 CoFH tab framework copied under `bluedart.*`** | A hand-rolled approximation did not match the tab chrome; CoFH/TE are not dependencies so the framework is copied, not depended on | Always-on overlays (covered tanks/inventory); self-contained `GuiTab` (user-rejected) | `DEVIATIONS.md` #22; `KNOWN_ISSUES.md` C13; `GUI-004`.

9. **Bricks/slabs/stairs removed outright** | Simplification; avoids porting the 1.5.2 brick/slab/stair family | Port them faithfully | `DEVIATIONS.md` #17; `M05_FEASIBILITY.md` §1.

10. **Slab/stairs as 17 vanilla TE-less blocks (not a TE colour bridge); same-colour slabs merge into double slabs** | Avoids a colour-bridge TESR; matches vanilla double-slab behaviour | Single TE-driven slab with colour state | `DEVIATIONS.md` #14/#16.

11. **Ore glow as baked fullbright overlay (no TESR)** | Static glow does not need a TESR | TESR glow | `DEVIATIONS.md` #15.

12. **Infuser collision footprint = full cell (`0,0,0 → 1,0.7,1`)** | Fixes the "small push" when standing next to the infuser; QoL deviation | 1.5.2 parity footprint | `DEVIATIONS.md` #20; `KNOWN_ISSUES.md` #9 (footprint quoted inconsistently in the doc).

13. **Machine item models named after block registry names** | Keeps item-model resolution aligned with registry names after the C15 missingno fix | Arbitrary model names | `DEVIATIONS.md` #21; `KNOWN_ISSUES.md` C15.

14. **Wrench dismantle drops meta 0** | Avoids missingno drops from facing meta 2–5 (C8) | Drop facing meta (produced missingno) | `DEVIATIONS.md` #12; `KNOWN_ISSUES.md` C8.

15. **Pickup delay 10 ticks (not 1.5.2's 40)** | Tuned to vanilla 1.8.9 feel; user-confirmed final | 1.5.2's 40-tick delay | `DEVIATIONS.md` #7; `KNOWN_ISSUES.md` C3.

16. **`PacketHandler.java:100` fallthrough fixed** | Obvious bug (`// FIX` marker + `DEVIATIONS.md` entry) | Preserve the 1.5.2 defect | `DEVIATIONS.md` #5; `HANDOFF.md` §3 item 2.

17. **Ghost-tile purge in TileBox round-trip** (purge auto-created empty TE + `updateContainingBlockInfo()`) | Required because `Chunk.setBlockState` auto-creates a shadowing empty TE | Leave the auto-created TE (lost contents) | `DEVIATIONS.md` #6; `PORTING_LOG.md` §"ghost-tile hunt"; `TE-017`; `KNOWN_ISSUES.md` C1.

18. **`compat/` present-but-mostly-disabled via `CompatModules.init()` in `postInit`** | Ships guarded stubs without hard dependencies; real work only behind `isModLoaded` + config | Compile-time integrations (unavailable); omit the package entirely | `M12_FEASIBILITY.md` §4 item 3; `COMPAT-006`.

19. **M11 transport-pipe pipEM engine: DEFER, no code** (verdict only) | Risk HIGHEST — 1.5.2 code extends BC `Pipe`/`TileGenericPipe` directly; 1.8.9 BC7 API differs; no BC API to compile against at decision time | Port pipes immediately behind a BC adapter | `M11_FEASIBILITY.md` §2/§3; `KNOWN_ISSUES.md` #5. **Later marked "verdict SUPERSEDED"** in the same file once BC 3.7.4 was ported; `SOURCE_MAP.md` §M11 now reads "UNBLOCKED 2026-12-03 … no code yet" (⊳ `staging/07` CONFLICT-028/029) — both statements retained, not resolved.

20. **M12 BuildCraft compat + MJ power behind a `provided` dep; every BC tile reference isolated into `BCCompatTiles`** | Enables BC MJ power without a hard dependency; fixes no-BC `NoClassDefFoundError: TileForceEngineBC` | Reference BC tile classes from core-registered classes (crashes no-BC boot) | `M12_FEASIBILITY.md` §6; `PORTING_LOG.md` §"2026-12-03 - M12 Phase B: BuildCraft MJ power"; `COMPAT-006`.

21. **JEI shipped as a soft/client-optional dependency** (JEI absent must not break boot; custom recipe categories deferred) | Matches the documented "soft/client-optional" plan; JEI 1.8.9 is plugin-based | Hard JEI dependency; custom recipe categories in M12 | `M12_FEASIBILITY.md` §4/§7; `COMPAT-004`.

22. **Tools/armor via `EnumHelper.addToolMaterial`/`addArmorMaterial` + `Item.setHarvestLevel`/`ItemTool`; ticking via `ClientTickEvent`/`ServerTickEvent`/`RenderWorldLastEvent`** | `MinecraftForge.setToolClass` and `ITickHandler`/`ITickType` are gone on 1.8.9 | Keep 1.5.2 tool-class/tick APIs (absent) | `M06_FEASIBILITY.md` §2; `M07_FEASIBILITY.md` §2; `REG-009`.

**Note on scope:** `DEVIATIONS.md` carries **22** intentional user-approved deviations; the list
above covers the entries the audit transcribed. Any deviation not listed here is `NOT STATED` in
the audit evidence.
