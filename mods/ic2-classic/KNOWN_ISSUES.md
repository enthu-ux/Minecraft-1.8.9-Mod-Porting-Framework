# KNOWN_ISSUES — IC2 Classic (1.7.10 line)

Source of record: `ic2 classic\KNOWN_ISSUES.md`, `PORTING_LOG.md`, `HANDOFF.md`, `M04_RECOVERY.md`, `M13_FEASIBILITY.md`, and audit `staging\_audit\ic2-classic.md` §F.1/§G.1/§H.1/§M. Not resolved here; contradictions reference `staging\07_DOCUMENTATION_CONFLICTS.md`.

## Existing bugs
- **Cursor invisible only in IC2 GUIs** — clicks work, no log trace (`KNOWN_ISSUES.md` §M04; also "UNATTRIBUTED"). OPEN.
- **M04 Batch 9b STILL OPEN after R9b:** cable-hand look; fibre close-up; and the untested M04 behaviors (EU numbers, overvoltage, detector/splitter/transformer, foam, luminator light, hoppers, drops, MP sync) (`KNOWN_ISSUES.md` §M04).
- **M10:** one native OpenAL audio-init crash observed (environmental, intermittent); "Root cause of the dispatch failure never found" (invisible crop TESR, polish 1/1b/1c) (`KNOWN_ISSUES.md` §M10).
- **M12 (2026-11-29/30):** fixed mining-laser `OreDictionary` NPE crash and 13 item icon sheet-index/tint issues — both "user retest pending" (`KNOWN_ISSUES.md` §M12).
- **M01 temporary items:** `M01-T1` `CreativeTabIC2` uses TEMP vanilla icon stand-ins (`KNOWN_ISSUES.md` §M01).

## Known root causes
- TESR black slabs / horizon spikes: `RenderCable.quad()` wrote BLOCK vertices as pos/tex/color/lightmap/normal, but BLOCK = POSITION/COLOR/TEX/LIGHTMAP with no NORMAL (`KNOWN_ISSUES.md` §M04; extraction `RENDER-008`).
- Opaque TESR cells stored 0 light → per-face neighbour brightness fix (`RENDERING_NOTES.md` #3; `RENDER-010`).
- `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally → quantum-armour tint bug; only negative result means "no tint" (`PORTING_LOG.md` 2026-11-30; `ITEM-012`).
- 1.8.9 JSON deserializer rejects a model carrying both parent and elements ("found both") (`KNOWN_ISSUES.md` §M04 batch 9b; `MODEL-001`).
- Reobf: `runServer` repacks `build/libs` unmapped → the verified pre-smoke jar is not the deployed jar (`HANDOFF.md`; `BUILD-003`/`BUILD-004`; mechanism itself **not established** — `staging\06_UNRESOLVED_QUESTIONS.md` UQ-BUILD-2).

## Failed fixes
- **Baked-cable prototype `e317d7d` ("broke things in-game")** — reverted by `c5bc977` (verdict C, keep TESR). Root cause **not established**; not a proof baked cables cannot work (`M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §I; `RENDER-020`; `UQ-RENDER-3`).
- **M05 stride-16 slicer bug and up-row bug** (entry-relative instead of sheet-stride indexing; `up` row 0 duplicated into all 14 files) — fixed (`KNOWN_ISSUES.md` §M05 polish 1/2; audit §M).
- **M08 crafting-output type check** `instanceof ArrayList` vs 1.8.9 `List` oredict — fixed (§M08 polish 4).
- **M12 wrong cells / transparency checker** in the sheet slicer — fixed (`PORTING_LOG.md` 2026-11-30; audit §M).
- **Blockstate files shipped as 39-byte stubs** (M07 polish 2b) — fixed.
- **Crafting/bake registry-name `"cable"` → `"cableBlock"`** — fixed (`RENDERING_MIGRATION.md` §Post-deploy regression fix; `MODEL-007`).

## Unresolved problems
- **M12 Phase A-vs-B** and **M10 accepted-vs-retest**, **last-deployed-jar hash `B3850939` vs `12190A73`**, **within-doc M12 "no smoke" vs "smoke Done"**, and the **zero-TESR vs machines=TESR** cross-project claim remain **unresolved** (`staging\07_DOCUMENTATION_CONFLICTS.md` CONFLICT-035/036/037/040 and CONFLICT-009).
- Investigation ledger open items #2 (TE↔block), #6 (Village file), #11 (atlas risk), #12 (ru_RU), #13 (gregtech branch) (`KNOWN_ISSUES.md` §Investigation-phase).
- M13 E-items E1–E10 (incl. E8 Barrel `enforceUndetailed`) await user sign-off (`M13_FEASIBILITY.md`).
- U-items U1–U14 (`M04_RECOVERY.md` §8; U-status "PARTIAL: U2 ... U3").
- MCP/MIXED reobf jar recurrence: M04 incident; batch-8 `C181…` (`KNOWN_ISSUES.md` §Build hygiene; `BUILD-002`/`BUILD-003`).

> Status vs verification: an item marked "fixed" here is `BUILD_VERIFIED`/`SERVER_VERIFIED` at best unless a user test is recorded. Labels per `docs\core\VALIDATION_AND_TESTING.md` §2. See `TESTING.md`.
