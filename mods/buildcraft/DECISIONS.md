# DECISIONS — BuildCraft

Source of record: audit `staging\_audit\buildcraft.md` §I (architecture decisions) and §K.4, plus the port docs cited per decision. Format: **decision | reason | alternatives considered | evidence.** Where the docs do not record alternatives, the field is `NOT STATED`. Contradictions are not resolved (`staging\07_DOCUMENTATION_CONFLICTS.md` §1.7).

## Decisions

1. **Behaviour port, not a rewrite.** | Preserve the source architecture, mechanics, balance and NBT; make the smallest 1.8.9 adaptation. | Alternatives: `NOT STATED`. | `FINAL_REPORT.md` "1. Summary"; `STATE.md` "Objective"; audit §I; `docs\core\PORTING_PRINCIPLES.md` principle 1.

2. **Slice-gated process — one slice at a time.** | Each slice compiles offline, passes a start/end `runServer` smoke, produces a `reobfJar`, and stops for user client testing. | Alternatives: `NOT STATED`. | `PORT_PLAN.md` intro; `HANDOFF.md` "Hard constraints"; audit §I; `PORTING_PRINCIPLES.md` R-C1.

3. **Static pipe geometry as a baked `ISmartBlockModel` (`PipeModel`) + unlisted `PipeData` property (option A).** | 1.8.9 has no custom `ISimpleBlockRenderingHandler`/`getRenderType()`; static geometry must be a baked model; TESR only for dynamic contents. | Alternative option: TESR-based pipes (rejected for static geometry); a baked-cable migration was rejected in-game on IC2 (`RENDER-020`), but BuildCraft chose the baked smart model for pipes. | `SLICE9_TRANSPORT_INVESTIGATION.md` "Rendering"; `RENDER-001`/`RENDER-017`; audit §I.

4. **Single `SimpleNetworkWrapper` channel (discriminator 0) replacing per-module `@NetworkMod`.** | The 1.8.9 packet stack replaces the legacy one; one `BuildCraftMessage` type serves both sides; payload fanned out to every `IPacketHandler` in `try/catch Throwable`. | Alternatives: `NOT STATED`. | `ASSUMPTIONS.md` A18–A19; `API_DELTA.md` "Slice 4 Verified Mappings"; `NET-001`; extraction `05` lines 40–41; audit §I.

5. **Retain the BuildCraft MJ power framework (`IPowerReceptor`/`IPowerProvider`) rather than 1.8.9 RF / Forge Energy.** | Faithfulness to source energy mechanics; Forge Energy does not exist on 1.8.9. | Alternative: substitute Forge Energy / RF (`ENERGY-002` records that Forge Energy is absent). | `SLICE9D...` "Risks"; `API_DELTA.md` slice 7 note 8; audit §I; `ENERGY-002`.

6. **Hybrid renderer policy — 1.5.2 logic/MJ with 1.8.9/7.2 GUI + renderer for tank/refinery/liquid pipes.** | User-decided source split; enables the 7.2 `PipeRendererFluids`/`RenderTank`/`RenderRefinery` migrations. | Alternative: port the 1.5.2 renderer wholesale (used instead for frame/chute via `FrameModel` + `RenderHopper`). | `SLICE8C_REFINERY_WORKING.md` "Source split (user decision)"; `SLICE9C_LIQUID_PIPES_INVESTIGATION.md` "7.2 fluid renderer migration"; audit §I.

7. **Renderer migration authority = BuildCraft 7.2.x / 7.2.8 (MC 1.8.9).** | Provides 1.8.9-native rendering for migrated features. | Alternatives: `NOT STATED`. | `FINAL_REPORT.md` "5. Deviations" item 7; `SLICE8C_REFINERY_WORKING.md` "Source split"; audit §B.

8. **Module-graph deviation: `BuildCraft|Builders` depends on `BuildCraft|Factory`.** | `TileFiller extends factory.TileMachine`, so the dependency is unavoidable. | Alternative: `NOT STATED`. | `FINAL_REPORT.md` deviation 9; `SLICE11_BUILDERS_INVESTIGATION.md` "1.8.9 adaptations" §7; audit §I.

9. **Deliberate drops: facades, dead Builders "consumer" content, pollution.** | The 1.5.2 dead content (Builder/Architect/Blueprint Library/Blueprint item) is unobtainable (commented-out creative tabs/recipes/`TileBuilder` building); facades/pollution are dead content. | Alternatives: `NOT STATED`. | `FINAL_REPORT.md` "6. Intentionally dropped"; `PORT_PLAN.md` Phase 5; `evidence/slice9gh_closure.txt`; audit §I/§K.4.

10. **Preserve BuildCraft's deliberate source bugs (9) — do not "fix" them.** | Fidelity (R-B2): fix only what the target environment forces; log every deviation. | Alternative: fix the source bugs (repeatedly warned against). | `ASSUMPTIONS.md` A23/A25; `API_DELTA.md` slice notes; `staging\04_MOD_SPECIFIC_KNOWLEDGE.md` §4; `PORTING_PRINCIPLES.md` R-B2; audit §F.1.

11. **Language delivery via BuildCraft's own `Localization` path + `ItemBlockBuildCraft`.** | Preserves the source localization mechanism; block items need `ItemBlockBuildCraft`/`getItemStackDisplayName` for display names. | Alternative: vanilla `.lang`-only delivery (used for added asset lang keys). | `API_DELTA.md` slice 1 row 35; `evidence/slice8b_client_fixes.txt` FIX 1; audit §I/§K.4.

12. **Use monotonic `World.getTotalWorldTime()` for intervals/timers.** | `getWorldTime()` is time-of-day and wraps/changes with `/time`; the source intended elapsed time. | Alternative: keep `getWorldTime()` (documented wrong approach, repeated in three places). | `evidence/slice8b_client_fixes.txt` FIX 3; `API_DELTA.md` slice 7 notes 18/30; `TE-007`/`API-013`; audit §G.

13. **Route the server-stripped `IBlockAccess.getCombinedLight` through `CoreProxy.getPackedLight`.** | The method is `@SideOnly(CLIENT)` and stripped from the dedicated server; a proxy keeps common code server-safe. | Alternative: call `getCombinedLight` directly (`NoSuchMethodError` on the server). | `REG-005`; `API_DELTA.md` slice 7 note 32; `evidence/slice8b_client_fixes.txt` FIX 4; `PORTING_PRINCIPLES.md` R-D2.

14. **Relocate oil-field biome defaults 160/161 → 126/127 and write the effective id back to config.** | 1.8.9 uses a biome registry, so source numeric ids 160/161 collide with registered biome ids. | Alternative: keep the numeric biome ids (documented incorrect approach). | `WORLDGEN-019`; `API_DELTA.md` "Behavioral Adaptations" items 3, 8; `FEATURE_LEDGER.md` §Slice 3; audit §K.4.

15. **Add post-release integration hooks: slice 13 `IPipeReceiveFilter` (LogisticsPipes) and slice 14 addon-pipe provider + `IFullBlockPipe`.** | Enable LP and addon-pipe interoperation. | Alternatives: `NOT STATED`; the LP deploy/client test was "held until LogisticsPipes Phase E". | `SLICE13_LP_HOOK_INVESTIGATION.md`; `SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md`; `STATE.md` 2026-11-15; audit §C/§I.

16. **Toolchain: port builds with JDK 8 (source README claims Java 11).** | The port baseline is JDK 8 / FG 2.1 / Gradle 2.7 per `STATE.md` "Environment". | Alternative: the 1.5.2 source README's "Java 11" instruction — a different build context, left unresolved. | `STATE.md` "Environment"; `BuildCraft-1.5.2\README.md`; `docs\core\TARGET_ENVIRONMENT.md` §6/§8; `staging\07` CONFLICT-051; audit §Q.
