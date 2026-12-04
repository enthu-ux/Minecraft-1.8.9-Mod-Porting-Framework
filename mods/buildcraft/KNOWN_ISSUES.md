# KNOWN_ISSUES — BuildCraft

Source of record: audit `staging\_audit\buildcraft.md` §F (bugs), §G (solved problems), §O (unverified), §M (repeated mistakes); rejected approaches in `staging\05_REJECTED_APPROACHES.md`; port docs `BuildCraft porting\BuildCraft-1.8.9\PORTING\{API_DELTA,ASSUMPTIONS,SLICE*,FEATURE_LEDGER}.md`. Contradictions are left unresolved (see `staging\07_DOCUMENTATION_CONFLICTS.md` §1.7). `NOT STATED` where absent.

## Existing bugs
1. **Preserved source bugs (deliberate — do NOT "fix"; fidelity to BuildCraft 3.7.4):**
   - `RedstonePowerProvider.writeToNBT` calls `super.readFromNBT` (`API_DELTA.md` "Slice 2 behavioral notes" note 2).
   - `ClassMapping` second loop iterates `unsignedByteFields` instead of `unsignedByteArrayFields` (`API_DELTA.md` "Slice 4 behavioral notes" note 4).
   - `EntityLaser.readEntityFromNBT` swaps `headY`/`headZ` and `tailY`/`tailZ` (`ASSUMPTIONS.md` A25; `API_DELTA.md` "Slice 5 behavioral notes" note 1).
   - `EntityPowerLaser` empty initial data-watcher value (`API_DELTA.md` "Slice 7 behavioral notes" note 9).
   - `PipeTransportLiquids.PipeSection.writeToNBT` reads `in[...]` back instead of writing it (`API_DELTA.md` "Slice 9c behavioral notes" note 5, row 788).
   - `PipeRenderState.clean()` does not clean `plugMatrix` (`API_DELTA.md` "Slice 9f behavioral notes" note 2).
   - `RenderLaser.doRender` calls `entity.setAngles(45, 180)` after drawing (`API_DELTA.md` "Slice 6 behavioral notes" note 4).
   - `PipePowerWood.getIconIndex` solid-sprite quirk (`SLICE9D_POWER_PIPES_INVESTIGATION.md` "Behavior notes" note 10).
   - `PipeItemsClay.getIconIndex` returns the `PipeLiquidsClay` sprite (`FEATURE_LEDGER.md` "Slice 9b", row 364).
   - (Worldgen) the source's `surfaceDeviation` bug is preserved in the oil/spring populator (`WORLDGEN-019`; `FEATURE_LEDGER.md` §Slice 3). Audit §F.1/§K.4; `staging\04_MOD_SPECIFIC_KNOWLEDGE.md` §4.
2. **Known residual issues:**
   - FML binary-patch ERROR lines in the dev log are "harmless and unrelated to the mod" (`FINAL_REPORT.md` "8. Known issues"; `BUILD-017`).
   - Client visuals rely on user reports; no automated client check exists (`FINAL_REPORT.md` "8. Known issues"; audit §E/§O).
   - Slice 9d power-overload state "was not exercised server-side" (`SLICE9D...` "Implementation result"; audit §F.3).
   - Slice 14 drop filter for `LogisticsBlockGenericPipe` not restored (`SLICE14_ADDON_PIPE_RENDER_INVESTIGATION.md` "Known remaining delta"; audit §E).
   - Legacy fluid NBT read is a best-effort approximation (`SLICE7...` risk 4/outcome; audit §O).

## Known root causes
- **Reobf inherited-call `NoSuchMethodError`:** code inside a mod class extends an MC class and calls an inherited MC method directly → `invokevirtual` owner is the mod class → reobf leaves the MCP name → production `NoSuchMethodError ItemBuildCraft.setCreativeTab` (`BUILD-010`; `API_DELTA.md` "Reobfuscation Constraint"; audit §F.2/§G).
- **Model JSON invalid combinations:** a model may not declare both `parent` and `elements` (`BlockModel requires either elements or parent, found both`); `"elements": []` is also invalid; a missing `display` yields the identity transform (`MODEL-001`; `API_DELTA.md` slice 7 note 10; `STATE.md` "Handoff Snapshot").
- **Blockstate `"model"` double `block/`:** `ForgeBlockStateV1.Variant.Deserializer#getBlockLocation` prepends `block/`, so an explicit `block/` segment yields `models/block/block/foo.json` (Factory blockstate bug) (`MODEL-005`; `evidence/slice12_*`).
- **64×32 texture sheets rejected by the block atlas** ("broken aspect ratio and not an animation"); rescaled to 64×64 by nearest-neighbour row duplication so existing UVs stay valid (`SLICE7...` "13.1 Client-Defect Fix 1"; `HANDOFF.md` "Fifth client pass"; `MODEL-012`/`RENDER-022`).
- **Time-source bug:** `getWorldTime()` is time-of-day (wraps at day boundaries, changes with `/time`); timers need monotonic `getTotalWorldTime()` (`TE-007`/`API-013`; `evidence/slice8b_client_fixes.txt` FIX 3; `SLICE9D...`).
- **Client-only method stripped server-side:** `IBlockAccess.getCombinedLight` is `@SideOnly(CLIENT)` → `NoSuchMethodError`; routed via `CoreProxy.getPackedLight` (`REG-005`; `API_DELTA.md` slice 7 note 32).
- **Shared `FluidRenderer` +Z/+X faces wound inward** (back-face culled) (`SLICE8C_REFINERY_WORKING.md` "Client fix 1 - fluid sides"; audit §F.2).
- **State mapper not forwarding a property:** engine `facing`, then quarry/mining-well `facing` (`MODEL-008`; `API_DELTA.md` slice 7 note 1; `evidence/slice12_frame_pipe_style_summary.txt` §1).
- **Raw localization keys shown** for block items / gate / chipset / plug (`evidence/slice8b_client_fixes.txt` FIX 1; `slice9e_gate_wire_smoke_summary.txt`; `slice10_closure.txt`; audit §F.2/§M).
- **Other fixed port defects (representative):** piston state not synced (package-private fields) and inherited-method `NoSuchMethodError` (slice 7 "13.1 Client-Defect Fix 1"); `TilePump` using `getWorldTime()` (`slice8b_client_fixes.txt` FIX 3); pipe flicker / ghost arm / drop drift (`API_DELTA.md` "Slice 9a behavioral notes"); pipe running/hit particle crash (null `EntityDiggingFX` source position) (`SLICE9D...` "Client result"); Silicon model JSON UTF-8 BOM + laser lighting leak (`slice10_closure.txt`); Builders marker comma-decimal JSON + missing `uv` + 7.2 migration (`slice11_closure.txt`); Factory frame/chute model chain (`STATE.md` "Handoff Snapshot"; `evidence/slice12_*`) (audit §F.2).

## Failed fixes
- **Pipe item drift (slice 9a) took seven fix attempts before resolution** (`API_DELTA.md` "End of slice 9a report" / `SLICE9A` note 1; `STATE.md` "Gate Status"; audit §O).
- **Rejected model-JSON approaches:** copying a 1.5.2/1.7.10/1.9-era model that combined a parent texture set with local `elements`, and using `"elements": []` as a placeholder — both rejected by the 1.8.9 deserializer (recurred across slices 7, 9f, 10, 11, 12) (`MODEL-001`; `staging\05_REJECTED_APPROACHES.md` MODEL-001; audit §M).
- **Rejected/incorrect adaptation approaches (cross-referenced, not re-resolved):** relying on the default mapper for module-prefixed registry names and omitting a property (`MODEL-008`); calling inherited MC methods on `this` (`BUILD-010`); using `getWorldTime()` for interval math (`TE-007`/`API-013`); calling `World.getCombinedLight` directly (`REG-005`); keeping the 1.5.2 annotation set (`REG-009`); `new ResourceLocation(modid,name)` registration / mixed-case names (`REG-015`); running world/GUI mutations directly inside the network handler (`NET-002`); probing neighbour chunks during `validate()` without an existence guard (`GUI-009`); keeping numeric biome ids (`WORLDGEN-019`); calling newer event getters (`API-010`) (`staging\05_REJECTED_APPROACHES.md`).

## Unresolved problems
- **Release/status:** "port complete/RELEASED" vs "slice 13 open" in the same file; the release artifact is superseded by slices 13/14 (`staging\07` CONFLICT-044/045; audit §P/§Q). Not resolved.
- **Slice 13 status:** DEPLOYED (`SLICE13...`, `STATE.md`) vs OPEN/DEFERRED (`TEST_MATRIX.md` `S13-D1`/`S13-C1`, `FEATURE_LEDGER.md`) (`staging\07` CONFLICT-046).
- **Transport 9g/9h:** BLOCKED on Silicon/Builders (`FEATURE_LEDGER.md`, `SLICE9_TRANSPORT_INVESTIGATION.md`) vs COMPLETE at faithful-port scope (`STATE.md`, `evidence/slice9gh_closure.txt`) (`staging\07` CONFLICT-047).
- **API-delta completeness:** "Full 464-class API delta | NOT STARTED" vs "Every item is now ported … client-verified" (`staging\07` CONFLICT-050; audit §P.7).
- **Slice 7 readiness:** "user re-test pending" vs "client-verified after fixes 1–4" (`staging\07` CONFLICT-052).
- **Legacy fluid NBT approximation** and **pre-port 1.5.2 world-load path untested** (`SLICE7...` risk 4/outcome; `evidence/phase8_audit.txt` §4; audit §O).
- **`GlStateManager` equivalence to raw `GL11`** is only an assumption (`ASSUMPTIONS.md` A30; audit §H.1).
- **Slice 14 has no `TEST_MATRIX.md` rows** (`NOT STATED`) (audit §E/§Q).
