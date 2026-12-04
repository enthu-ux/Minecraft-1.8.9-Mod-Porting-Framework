# SOURCE_ARCHITECTURE — DartCraft

> Original-mod architecture, transcribed from `staging/_audit/dartcraft.md` and the DartCraft port
> docs it cites. Universal patterns are referenced, not duplicated (⊳ `docs/core/*`,
> `docs/reference/*`, `docs/subsystems/*`).

## Original mod architecture

DartCraft `Beta 0.1.20` is a large Minecraft **1.5.2** content mod (Fantasy/tech) with:

- A mod entry point `bluedart/DartCraft.java` (version declared at `:23-36`) (`reference/PROVENANCE.md`).
- **Machines / tiles** — force engine, force infuser, chest-box ("TileBox"), frame, plus storage and FX.
  Tile classes and their GUIs are grouped in the M08–M10 slices (`SOURCE_MAP.md` §M08/§M09/§M10).
- **Blocks & worldgen** — ore, force trees, world generation, and regen (`SOURCE_MAP.md` §M05).
- **Tools, rods & transmutations** (`SOURCE_MAP.md` §M06).
- **Armor, flight & movement** (`SOURCE_MAP.md` §M07).
- **Upgrade core / shared utilities** — `api/*` and `utils/*` packages (`SOURCE_MAP.md` §M04).
- **Networking** — 15 message classes (`SOURCE_MAP.md` §M03; `M03_FEASIBILITY.md` §3).
- **A wrench** with a fixed decode table of dismantleable blocks (`PORTING_LOG.md` §"wrench polish").
- **Legacy compat integrations** — one class per `integration/*` for 1.5.2-era mods (`M12_FEASIBILITY.md`).

`reference/PROVENANCE.md` is the declared **1.5.2 ground truth (read-only)**; the decompiled 1.5.2
source lives under `DartCraft-1.8.9/reference/decompiled-1.5.2-mods-Dartcraft/`. `SOURCE_MAP.md` is
the maintained 1.5.2-class → 1.8.9-status table (one row per class per milestone).

Authority for architecture/behaviour is per `docs/core/SOURCE_AUTHORITY.md`.

## Important classes and systems

| System | Class / entry | Evidence |
|---|---|---|
| Bootstrap / proxies / creative tab / `DartAPI` boundary | M01 slice | `SOURCE_MAP.md` §M01 |
| Wrench dismantle; TileBox | M01/M02 slice | `SOURCE_MAP.md` §M01/§M02 |
| Item models, TileBox renderer, sounds baseline | M02 slice | `SOURCE_MAP.md` §M02 |
| Networking (15 message classes, discriminators 0–14) | M03 slice | `M03_FEASIBILITY.md` §3; `NET-008` |
| Upgrade core / shared utils (`api/*`, `utils/*`) | M04 slice | `SOURCE_MAP.md` §M04 |
| Blocks & worldgen (ore, force trees, worldgen, regen) | M05 slice | `SOURCE_MAP.md` §M05 |
| Tools, rods & transmutations | M06 slice | `SOURCE_MAP.md` §M06 |
| Armor, flight & movement | M07 slice | `SOURCE_MAP.md` §M07 |
| Tiles / machines / GUIs (engine TESR, infuser/frame baked, GUI side-tabs) | M08 slice | `SOURCE_MAP.md` §M08; `DEVIATIONS.md` #18/#22 |
| Storage, entities & FX | M09 slice | `SOURCE_MAP.md` §M09 |
| Handlers, commands & triggers | M10 slice | `SOURCE_MAP.md` §M10 |
| BuildCraft compat + MJ power | `BuildCraftCompat`, `utils/MyPowerProvider`, `BCCompatTiles` | `SOURCE_MAP.md` §M12; `PORTING_LOG.md` §"2026-12-03 - M12 Phase B: BuildCraft MJ power" |
| Full Config | `core/Config.java` | `SOURCE_MAP.md` §M12 ("WIP … first slice DONE …; rest of the keys TODO (B1)") — **NOT STATED as complete** |
| Transport pipes | M11 | `SOURCE_MAP.md` §M11 — no code |
| Remaining `integration/*` compat modules (12) | M12 | `SOURCE_MAP.md` §M12 ("TODO as ports arrive") |
| JEI plugin | M12 Phase B3 | `SOURCE_MAP.md` §M12 ("TODO (Phase B3)") |

## Dependencies (required/optional/embedded; licenses)

- **Required:** Forge 11.15.1.2318 / MC 1.8.9 / MCP `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (`HANDOFF.md` §2; `BUILD-001`).
- **Optional / compile-time (isolated):** BuildCraft 3.7.4 (user-ported to 1.8.9), consumed as a `provided` dependency; DartCraft "now compiles against it" (`M12_FEASIBILITY.md` §1 UPDATE; `COMPAT-006`). No hard compat imports in core (`DEVIATIONS.md` #4). Compat presence-minus-mostly-disabled via `CompatModules.init()` in `postInit` (`M12_FEASIBILITY.md` §4 item 3).
- **Embedded / vendored:** the **Thermal Expansion 1.8.9 CoFH tab framework** is copied under `bluedart.*` (GUI side-tabs), with no CoFH class bundled (`DEVIATIONS.md` #22; `KNOWN_ISSUES.md` C13; `GUI-004`).
- **Licenses:** `NOT STATED` for DartCraft itself in the audited docs. `reference/minecraft 1.5.2 mappings/LICENSE.txt` and `fernflower/license_en.txt` exist under `reference/` (audit §A "Excluded as noise"). Embedded TE/CoFH tab framework attribution/licence `NOT STATED`.

## Mechanics and data flow

- **Energy / power:** 1.5.2 used BuildCraft `buildcraft.api.power` (MJ). The port uses an **internal float/power store with a BuildCraft adapter only when BC is present** (`M08_FEASIBILITY.md` §2; `M12_FEASIBILITY.md` §6; `ENERGY-009`). BuildCraft MJ landed 2026-12-03 (jar `60B635D7`).
- **Fluids:** 1.5.2 `LiquidStack/LiquidTank/ITankContainer` → Forge Fluids; tanks → `FluidTank` (`M08_FEASIBILITY.md` §2; `ENERGY-009`).
- **Tome / upgrades:** tome points weights `0→1, 1→5, 2→15, 3|4→25, 5|6→50, 7→0`; thresholds `96/270/600/1020/1440/2400` → tiers 1–7 (`M04_FEASIBILITY.md` §2).
- **Engine numbers:** store `25000`; cycle energy `250`/process; `energyPerProcess = fuel.mod × throttle.mod`; 25-tick piston cycle; gem→1000 mB (`M08_FEASIBILITY.md` §1.1).
- **Infuser numbers:** 11 slots; tank `10000`; energy `25000` @ 5 MJ/t; costs `eff×500 MJ + eff×200 mB`; duration `currentMJ/5` (`/2` at tier ≥7); tome cap `2400`; pack ≤40 (`M08_FEASIBILITY.md` §1.1).
- **Ore / armor / tree numbers:** ore hardness `3.0` / resistance `10.0`, drops `2–4` gems + `2–4` XP; tree height `h4–8`; armor material `25/{3,6,4,3}/0` (`M05_FEASIBILITY.md` §3; `M07_FEASIBILITY.md` §1.1).
- **Wrench decode:** dismantleables = glass / pane / bookshelf / enchantTable / enderChest / ice / dragonEgg / web (`PROVENANCE.md`; `PORTING_LOG.md` §"wrench polish").
- **Networking:** 15 message classes each carry their 1.5.2 numeric `id` as a payload field; fresh discriminators `0–14` registered in preInit (`M03_FEASIBILITY.md` §2/§3; `NET-008`).
- **GUI side-tabs:** engine/infuser GUIs use the copied TE CoFH tab framework; tab overlay colours energy `0xD43B11`, info `0x1292EC`, error `0xFF0000` (`GUI-004`).

## Important source locations

- Port working tree: `DartCraft-1.8.9\`
- Port docs: `DartCraft-1.8.9/docs/` (`PORTING_STATUS.md`, `HANDOFF.md`, `MILESTONES.md`, `PORTING_LOG.md`, `SOURCE_MAP.md`, `TESTING.md`, `KNOWN_ISSUES.md`, `DEVIATIONS.md`, `M01–M12_FEASIBILITY.md`)
- Provenance / reference: `DartCraft-1.8.9/reference/PROVENANCE.md`, `DartCraft-1.8.9/reference/DartCraft_Changelog.txt` (upstream mod changelog, Beta 0.1.20 → 0.1.00), `DartCraft-1.8.9/reference/decompiled-1.5.2-mods-Dartcraft/`
- Per-class 1.5.2 → 1.8.9 status table: `DartCraft-1.8.9/docs/SOURCE_MAP.md`
