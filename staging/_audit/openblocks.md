# OpenBlocks Port — Read-Only Documentation Audit

Audit scope: the OpenBlocks 1.8.9 port docs, the 1.12.X reference README, and the
OpenModsLib 1.12.X etc docs. Documentation only — no source semantics were verified
against code, and no doc claim is treated as verified by this audit.
Paths below are relative to `minecraft mods\`.

---

## A. Document Inventory Table

Prose documentation enumerated (`.md` plus prose `.txt`):

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
|---|---|---|---|
| `openblocks\OpenBlocks-1.8.9\docs\ARCHITECTURE.md` | Architecture decisions; records 1.8.9-specific adaptations and reasons for deviations from 1.12.2 | 56,480 B (752 lines) | Title `# Architecture Decisions`. Sections: `## Standing constraints`, `## Open`, `## Decided` (13 feature subsections). |
| `openblocks\OpenBlocks-1.8.9\docs\FEATURES.md` | Feature inventory (derived from 1.12.2 class names) | 6,898 B (120 lines) | Sections `## IN PROGRESS`, `## COMPLETED`, `## NOT STARTED`, `## BLOCKED`. |
| `openblocks\OpenBlocks-1.8.9\docs\KNOWN_ISSUES.md` | Issue tracker table | 2,950 B (12 lines) | Title `# Known Issues`; single 8-row table. |
| `openblocks\OpenBlocks-1.8.9\docs\PORTING_LOG.md` | Chronological porting history (newest at END) | 123,484 B (1,978 lines) | Title `# Porting Log`; 103 `##` dated entries. |
| `openblocks\OpenBlocks-1.8.9\docs\PORT_STATUS.md` | Continuity / status file, meant to be read first | 5,298 B (63 lines) | Title `# OpenBlocks 1.12.2 → 1.8.9 — Port Status`; bulleted header block, no sub-headings. |
| `openblocks\OpenBlocks-1.12.X\README.md` | Upstream OpenBlocks README (feature blurb + build instructions) | 6,370 B (121 lines) | Source-tree reference doc; not port-specific. |
| `openblocks\OpenModsLib-1.12.X\README.md` | Upstream OpenModsLib README | 483 B (9 lines) | Stub README. |
| `openblocks\OpenModsLib-1.12.X\etc\notes.txt` | OpenBlocks development guide (lib concepts: blocks/TE, rotation, events, networking, GUI components) | 2,183 B (32 lines) | Prose guide; no title heading (plain text). |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\all.txt` | Full orientation→transform mapping table (24 entries) | 2,273 B | Data/prose hybrid; `x=`/`y=`/`z=` comments. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\four_directions.txt` | 4-direction orientation variants | 177 B | Data; `// front:` comments. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\six_directions.txt` | 6-direction orientation variants | 299 B | Data. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\three_directions.txt` | 3-direction orientation variants | 140 B | Data. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\three_four_directions.txt` | 3+4-direction orientation variants (12 entries) | 763 B | Data. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\twelve_directions.txt` | 12-direction orientation variants | 611 B | Data. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\two_directions.txt` | 2-direction orientation variants | 85 B | Data. |
| `openblocks\OpenModsLib-1.12.X\etc\orientations\none.txt` | Single "no orientation" variant | 39 B | Data. |

Noise (excluded from the prose audit):

- Licenses: `openblocks\OpenBlocks-1.12.X\LICENSE` (1,120 B), `openblocks\OpenModsLib-1.12.X\LICENSE` (1,076 B).
- Java: `openblocks\OpenBlocks-1.12.X\src\main\java\openblocks\client\ChangelogBuilder.java` (1,545 B).
- Build artifacts / empty text: `openblocks\OpenBlocks-1.8.9\build\tmp\retromapReplacedMain\rangelog*.txt` (11 files, all 0 B).
- NOT STATED: no "texture placeholder `.txt`" files were found in any of the three trees. The only non-empty `.txt` outside `src/` are `etc\notes.txt` and the `etc\orientations\*.txt` data files (inventoried above).
- No `.md` or `LICENSE` exists at the `OpenBlocks-1.8.9\` root; docs live only under `OpenBlocks-1.8.9\docs\`.

---

## B. Mod Facts

| Fact | Value | Source (path → heading / location) |
|---|---|---|
| Mod name | OpenBlocks | `openblocks\OpenBlocks-1.12.X\README.md` → line 1 "OpenBlocks"; `openblocks\OpenBlocks-1.8.9\docs\PORT_STATUS.md` → title "OpenBlocks 1.12.2 → 1.8.9" |
| Companion lib | OpenModsLib | `openblocks\OpenModsLib-1.12.X\README.md` → line 1; `PORT_STATUS.md` → header block |
| Original MC version (source) | Minecraft 1.12.2 | `PORT_STATUS.md` → header block: "**Source version:** OpenBlocks 1.7.4 for Minecraft 1.12.2 (`OpenBlocks-1.12.X/`, Forge 14.23.0.2537, MCP snapshot_20171003)" |
| Target MC version | Minecraft 1.8.9 | `PORT_STATUS.md` → header block: "**Target version:** Minecraft 1.8.9 (ForgeGradle 2.1, Forge 11.15.1.1722, MCP **stable_22**, Java 8)" |
| Upstream source version (mod) | OpenBlocks 1.7.4 for 1.12.2 | `PORT_STATUS.md` → header block (quote above); `PORTING_LOG.md` → "## 2026-09-11 — First session initialization (§15)": "`OpenBlocks-1.12.X/` — OpenBlocks 1.7.4 source for MC 1.12.2 (372 .java files)." |
| Upstream source version (lib) | OpenModsLib 0.11.4 for 1.12.2 | `PORT_STATUS.md` → header block: "**Source lib:** OpenModsLib 0.11.4 for 1.12.2 (`OpenModsLib-1.12.X/`, 540 .java files)" |
| Source tree file counts | 372 `.java` (OpenBlocks), 540 `.java` (OpenModsLib) | `PORT_STATUS.md` → "Important discoveries": "OpenBlocks 1.12.2 tree: 372 .java files. OpenModsLib 1.12.2 tree: 540 .java files. (VERIFIED by file count)" |
| Current branch | master | `PORT_STATUS.md` → header block: "**Current branch:** master" |

### PORT STATUS (exact quotes, with file + heading/location)

- `openblocks\OpenBlocks-1.8.9\docs\PORT_STATUS.md` → title `# OpenBlocks 1.12.2 → 1.8.9 — Port Status` (header block):
  - "**Current feature:** none — Slimalyzer COMPLETED + JEI tab shift VERIFIED (user-confirmed "also working" 2026-09-19). All deployed work tested."
  - "**Feature status:** no active feature. May revisit completed features if issues surface later."
  - "**Last completed feature:** Slimalyzer (user-confirmed COMPLETED 2026-09-19) + JEI tab shift (user-verified WORKING 2026-09-19). Prior: Sponge, Elevator, Last Stand, Fan, Vacuum Hopper, Auto Anvil, Auto Enchantment Table, XP Drain + XP Shower, Tank, Hang Glider (all user-confirmed)."
  - "**Current problem:** none — no open problems, no TEMPORARY code (trace removed, audit clean). KNOWN_ISSUES #7 closed as user-verified FIXED 2026-09-18."
  - "**Last successful build:** `OpenBlocks-1.8.9-1.0.0.jar` (581,416 bytes, reobfuscated, stable_22) — BUILD SUCCESSFUL 2026-09-19 (Sponge shapeless-crash fix)"
  - "**Last deployment:** same JAR copied to `1.8.9/minecraft/mods` (new PrismLauncher instance path) — 2026-09-29; rebuilt + redeployed 2026-10-29 after GUI background darkening fix (581,390 bytes)"
  - "**Last user test result (2026-09-13):** Elevator COMPLETED ("work exactly like 1.12.2" — no fix loops needed). Prior: Last Stand COMPLETED + Fan COMPLETED + Vacuum Hopper COMPLETED + Auto Anvil COMPLETED + Auto Enchantment Table COMPLETED + XP Drain/Shower COMPLETED + Tank COMPLETED + glider fixes verified. Anvil texture color-bleed deployed, awaiting retest."
  - "**Last known-good Git commit:** `9e357ce` (Sponge crash fix; deployed 581,416-byte JAR matches this source)."
  - "**Next exact action (in order):** 1. Await user's next feature instruction — no active feature, no open problems, no TEMPORARY code, tree clean. 2. Push to GitHub only on explicit user request. NOTE (standing 2026-09-18): `git subtree push` fails on auth from this environment (HTTPS + `manager` helper, no TTY for the credential dialog) — user runs it themselves or re-authenticates and asks for a retry."
- `openblocks\OpenBlocks-1.8.9\docs\KNOWN_ISSUES.md` → title `# Known Issues`:
  - Issue #8 row (Last row): "Modded GUIs (Vacuum Hopper, Auto Anvil, Auto Enchantment Table) background way darker than vanilla Chest/Crafting … Removed the redundant explicit `drawDefaultBackground()` call; parent chain calls it once like vanilla | FIXED 2026-10-29 — rebuild deployed". (Status column: "FIXED 2026-10-29 — rebuild deployed"; not user-verified.)
- `openblocks\OpenBlocks-1.8.9\docs\FEATURES.md` → `## COMPLETED` (line 10+) lists 12 completed items; `## IN PROGRESS` (line 6) = "_none — awaiting next feature instruction._"; `## BLOCKED` (line 118) = "_none._".
- `openblocks\OpenBlocks-1.8.9\docs\PORTING_LOG.md` → `## 2026-09-19 — Feature: Slimalyzer COMPLETED + JEI tab shift VERIFIED (user-confirmed)`: "Completed tally: 12 (Hang Glider, Tank, XP Drain + XP Shower, Auto Enchantment Table, Auto Anvil, Vacuum Hopper, Fan, Last Stand, Elevator, Sponge + Stick, Slimalyzer, JEI tab shift — all user-confirmed, all revisit-able). Awaiting next feature instruction."

---

## C. Implemented Subsystems

Per `FEATURES.md` → `## COMPLETED` and matching `ARCHITECTURE.md` → `## Decided` subsections (all listed as user-confirmed):

| Subsystem | Classes/systems cited | Source |
|---|---|---|
| Hang Glider | `ItemHangGlider` + `EntityHangGlider` + renderer + vario/thermal + recipes + perspective-aware item model + unstackable glider | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Hang Glider (2026-09-11, Phase B plan — minimal adaptation, 1.12.2 behavior preserved)` |
| Tank | `BlockTank` + `TileEntityTank` + `ItemTankBlock` + connected-frame smart model + TESR fluid + item fluid box + xpJuice fluid + recipe + silent fills + harvest-stash NBT drops | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Tank (2026-09-12, …)` |
| XP Drain + XP Shower | `BlockXPDrain`/`TileEntityXPDrain` + `BlockXPShower`/`TileEntityXPShower` + `EntityXPOrbNoFly` + spray FX | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### XP Drain + XP Shower (2026-09-12, …)` |
| Auto Enchantment Table | block/TE/container/GUI + book TESR + `VanillaEnchantLogic` + side-tab automation + recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Auto Enchantment Table (2026-09-12, …)` |
| Auto Anvil | block/TE/container/GUI + `VanillaAnvilLogic` + `GuiComponentSprite` + recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Auto Anvil (2026-09-12, …)` |
| Vacuum Hopper | block/TE/container/GUI + nozzle smart model + shapeless recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Vacuum Hopper (2026-09-12, …)` |
| Fan | `BlockFan` + `TileEntityFan` + `TileEntityFanRenderer` + `ModelFan` + `SyncableFloat`/`SyncableByte` + recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Fan (2026-09-13, …)` |
| Last Stand enchantment | `EnchantmentLastStand` + `LastStandEnchantmentsHandler` + tab book listing + config keys | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Last Stand enchantment (2026-09-13, …)` |
| Elevator (basic only) | `BlockElevator` + `ElevatorActionHandler` + `ElevatorBlockRules` + elevator API + movement packet + recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Elevator, basic only (2026-09-13, …)` |
| Sponge + Sponge On A Stick | `BlockSponge` + `ItemSpongeOnAStick` + shared sponge config + 16 wool-meta recipes + stick recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Sponge + Sponge On A Stick (2026-09-19, …)` |
| Slimalyzer | `ItemSlimalyzer` + active/inactive NBT-switched models + slime-chunk ping + recipe | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### Slimalyzer (2026-09-19, …)` |
| JEI tab overlap | side tabs report exclusion areas so JEI makes room (TE/Forestry 1.8.9 precedent) | `FEATURES.md` → `## COMPLETED`; `ARCHITECTURE.md` → `### JEI tab overlap (2026-09-19 …)` |

Supporting ported infrastructure (not a "feature" but claimed implemented):

- A local re-port of the `openmods.*` GUI/sync/inventory/RPC stack under the same package names, introduced with Auto Enchantment Table: `ContainerBase`, `GuiConfigurableSlots` + components, `SyncMap` + all `Syncable*`, `GenericInventory`/`TileEntityInventory`/`ItemMover`, `SidedInventoryAdapter`/`SidedItemHandlerAdapter`, `SyncedTileEntity`/`OpenTileEntity`, `CommonGuiHandler`, RPC interfaces — cited in `ARCHITECTURE.md` → `### Auto Enchantment Table (2026-09-12, …)`.

---

## D. Completed Milestones

From `PORT_STATUS.md` header block, `FEATURES.md` → `## COMPLETED`, and `PORTING_LOG.md` close-out entries:

| Milestone | Date / evidence | Source |
|---|---|---|
| Docs set created (PORT_STATUS, PORTING_LOG, FEATURES, ARCHITECTURE, KNOWN_ISSUES) + feature inventory | 2026-09-11 | `PORTING_LOG.md` → `## 2026-09-11 — First session initialization (§15)` |
| 1.8.9 Gradle scaffold builds/reobfs/deploys (KNOWN_ISSUES #2 closed) | 2026-09-12 | `KNOWN_ISSUES.md` → row #2 ("Scaffolded with Hang Glider: builds, reobfs, deploys, pushed to GitHub"); `PORTING_LOG.md` → `## 2026-09-12 — SESSION HANDOFF` |
| Lib wiring decision: no lib port, per-feature local equivalents (KNOWN_ISSUES #1 closed) | 2026-09-12 | `KNOWN_ISSUES.md` → row #1 ("Decided with Hang Glider: NO lib port — per-feature local equivalents only"); `ARCHITECTURE.md` → `### Hang Glider` |
| Hang Glider COMPLETED (user-confirmed) | 2026-09-12 | `PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider COMPLETED (user-confirmed)`; `FEATURES.md` → `## COMPLETED` |
| Tank COMPLETED (user-confirmed) | 2026-09-12 | `PORTING_LOG.md` → `## 2026-09-12 — Feature: Tank COMPLETED (user-confirmed) + glider fix verified` |
| XP Drain + XP Shower COMPLETED | 2026-09-12 | `PORTING_LOG.md` → `## 2026-09-12 — Feature: XP Drain + XP Shower COMPLETED (user-confirmed)` |
| Auto Enchantment Table COMPLETED | 2026-09-12 | `PORTING_LOG.md` → `## 2026-09-12 — Feature: Auto Enchantment Table COMPLETED (user-confirmed)` |
| Auto Anvil COMPLETED | 2026-09-12 | `PORTING_LOG.md` → `## 2026-09-12 — Feature: Auto Anvil COMPLETED (user-confirmed)` |
| Vacuum Hopper COMPLETED | 2026-09-12 | `PORTING_LOG.md` → `## 2026-09-12 — Feature: Vacuum Hopper COMPLETED (user-confirmed)` |
| Fan COMPLETED | 2026-09-13 | `PORTING_LOG.md` → `## 2026-09-13 — Feature: Fan COMPLETED (user-confirmed)` |
| Last Stand COMPLETED | 2026-09-13 | `PORTING_LOG.md` → `## 2026-09-13 — Feature: Last Stand COMPLETED (user-confirmed)` |
| Elevator (basic) COMPLETED | 2026-09-13 | `PORTING_LOG.md` → `## 2026-09-13 — Feature: Elevator COMPLETED (user-confirmed)` |
| GitHub subtree pushes (`d204756`, `c8fd7d5`, `154070a`, `9e4e580`) | 2026-09-12 … 2026-09-13 | `PORTING_LOG.md` handoff entries |
| Slimalyzer COMPLETED + JEI tab shift VERIFIED | 2026-09-19 | `PORTING_LOG.md` → `## 2026-09-19 — Feature: Slimalyzer COMPLETED + JEI tab shift VERIFIED (user-confirmed)` |
| Sponge + Sponge On A Stick COMPLETED | 2026-09-19 | `PORTING_LOG.md` → `## 2026-09-19 — Feature: Sponge + Sponge On A Stick COMPLETED (user-confirmed)` |
| Creative tab icon changed to hang glider | 2026-09-19 | `PORTING_LOG.md` → `## 2026-09-19 — Creative tab icon (user request)` |
| GUI background darkening fix built + deployed | 2026-10-29 | `KNOWN_ISSUES.md` → row #8; `PORT_STATUS.md` header block ("rebuilt + redeployed 2026-10-29 after GUI background darkening fix (581,390 bytes)") |

---

## E. Remaining / Incomplete Milestones

- `FEATURES.md` → `## NOT STARTED` → `### Blocks (+ tile entities where present)` lists 29 not-started blocks: Bear Trap, Big Button, Block Breaker, Block Manipulator base, Block Placer, Builder Guide, Cannon, Canvas / Canvas Glass, Donation Station, Drawing Table, Elevator Rotating, Flag, Golden Egg, Grave, Guide, Heal, Imaginary, Item Dropper, Ladder / Rope Ladder, Paint Can / Paint Mixer, Path, Projector, Scaffolding, Sky, Sprinkler, Target, Trophy, Village Highlighter, XP Bottler.
- `FEATURES.md` → `## NOT STARTED` → `### Items` lists ~30 items (Cartographer, Crane Backpack, Crane Control, Cursor, Dev Null, Empty Map, Epic Eraser, Flag Block item, Golden Eye, Guide item, Height Map, Imaginary item, Imagination Glasses, Info Book, Luggage, Generic variants, Paint Brush, Paint Can item, Pedometer, Sky Block item, Sleeping Bag, Sonic Glasses, Squeegee, Stencil, Tasty Clay, Trophy Block item, Wrench, XP Bucket, Miracle Magnet, Pointer).
- `FEATURES.md` → `## NOT STARTED` → `### Systems (cross-cutting, port only as required by features per §19)`: "Entities (`common/entity`), containers (`common/container`), sync (`common/sync`), recipes, advancements/loot, client renderers (`client/renderer`), GUIs (`client/gui`), models (`client/model`), FX, key bindings, sounds, enchantments, crane/radio/village systems".
- `FEATURES.md` → `## IN PROGRESS` = "_none — awaiting next feature instruction._"
- `FEATURES.md` → `## BLOCKED` = "_none._"
- `ARCHITECTURE.md` → `## Open` still lists two items (see H and P): lib-consumption undecided and scaffold nonexistent.
- `KNOWN_ISSUES.md` → row #8 status "FIXED 2026-10-29 — rebuild deployed" (not user-verified).
- `FEATURES.md` → `## COMPLETED` (Auto Anvil entry): "Post-completion texture color-bleed (white fringe fix) user-requested 2026-09-12, deployed, awaiting retest."

---

## F. Known Bugs

`openblocks\OpenBlocks-1.8.9\docs\KNOWN_ISSUES.md` → title `# Known Issues` (single table; statuses quoted):

| # | Description | Status |
|---|---|---|
| 1 | "`OpenBlocks-1.12.X/OpenModsLib/` submodule is empty; lib source lives in sibling `OpenModsLib-1.12.X/`" | "Closed 2026-09-12" |
| 2 | "No 1.8.9 Gradle scaffold exists" | "Closed 2026-09-12" |
| 3 | "Uncertain 1.8.9 MCP names" | "Closed" |
| 4 | "TPP body rotation via `RenderLivingEvent` (was INFERRED)" | "Closed — user confirmed FIXED 2026-09-11" |
| 5 | "Glide distance shorter than 1.12.2 in rain/snow" | "Closed — user confirmed 2026-09-12" |
| 6 | "Item models didn't bake: our JSONs inherited 1.12.2's `"parent": "item/generated"`, a file that doesn't exist in 1.8.9 vanilla …" | "Closed — user confirmed TPP identical to 1.12.2 on 2026-09-12" |
| 7 | "Inventory paper doll swings left/right every frame while glider deployed (tilt itself correct)" | "Closed — user verified FIXED 2026-09-18 ("it worked")" |
| 8 | "Modded GUIs (Vacuum Hopper, Auto Anvil, Auto Enchantment Table) background way darker than vanilla Chest/Crafting" | "FIXED 2026-10-29 — rebuild deployed" |

Additional bugs are recorded only inside `PORTING_LOG.md` fix-loop entries (no standalone bug row), e.g. tank invisible block, item-fluid hotbar crash, hopper untextured nozzles, sponge init crash. Those are enumerated in G.

---

## G. Previously Solved Problems

All from `PORTING_LOG.md` (each heading cited; root causes are as the doc states, not independently verified here):

| Problem | Recorded fix | Source |
|---|---|---|
| Item models missing; TPP body broken | 1.8.9 model registry timing + variant form + empty-JSON restrictions; body rotation conjugated into `RenderLivingEvent.Pre` | `## 2026-09-11 — Feature: Hang Glider (fix loop 1 …)` |
| Item models still missing; registry contents correct | Reflection dump; then root cause found: `"parent": "item/generated"` absent in 1.8.9; fix to `"parent": "builtin/generated"` | `## 2026-09-11 — Feature: Hang Glider (fix loop 3 …)`, `## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND + fixed, probes removed)` |
| Held-item scale wrong (FPP/TPP) | Add `display` block; iterative TPP convergence; final thirdperson = vanilla redstone verbatim | `## 2026-09-12 — Feature: Hang Glider (inventory fixed, held-item scale wrong)` … `## 2026-09-12 — Feature: Hang Glider (TPP CONFIRMED identical, redstone wins)` |
| Deployed glider hidden in GUI (deviation) | `GliderItemModel` smart + perspective-aware wrapper at `ModelBakeEvent` | `## 2026-09-12 — Feature: Hang Glider (GUI deviation fix: perspective-aware model)` |
| Survival hand-hiding mismatch | Player-scoped `getGliderFor(thePlayer)` instead of stack identity scan | `## 2026-09-12 — Feature: Hang Glider (post-completion fix — survival hand-hiding)` |
| Inventory doll jitter | Partial-1.0 for doll renders + match SRG `func_147046_a` as well as MCP name | `## 2026-09-18 — Feature: Hang Glider (post-completion fix — inventory doll jitter…)`, `## 2026-09-18 — Feature: Hang Glider (doll ROOT CAUSE FOUND via DOLLTRACE + fixed)` |
| Tank placed invisible | `BlockContainer.getRenderType()` = -1; override to 3 (MODEL) | `## 2026-09-12 — Feature: Tank (fix loop 1 — invisible block, ROOT CAUSE FOUND)` |
| Tank frames don't connect / empty icon / wrong sound | `TankFrameModel` smart model; `TankItemModel`; silent fills | `## 2026-09-12 — Feature: Tank (fix loop 2 …)` |
| Item-fluid hotbar crash | Missing 5th `PADDING_1B` ITEM vertex element; pad via `getElementCount()` | `## 2026-09-12 — Feature: Tank (fix loop 3 — item-fluid hotbar crash, ROOT CAUSE FOUND)` |
| Wrong edge pieces | Split wrong file; rebuilt edge geometry from axis files | `## 2026-09-12 — Feature: Tank (fix loop 4 — wrong edge pieces, ROOT CAUSE FOUND)` |
| Item icon half-empty | Reversed NORTH winding | `## 2026-09-12 — Feature: Tank (fix loop 5 — item icon half-empty, ROOT CAUSE FOUND)` |
| Tank survival drops empty | `harvestBlock` stash of live TE NBT + `getDrops` prefers stash | `## 2026-09-12 — Feature: Tank (fix loop 6 — survival drops + sound removal)` |
| Shower missing-texture cube | Blockstate must enumerate facing × powered (8) | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 1 …)` |
| Held block TPP invisible/wrong | Delete custom `HeldBlockPerspective`; use verbatim vanilla block-item `display` | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 3 — held invisible + shower hitbox)` |
| Shower pass-through + hitbox miss | `addCollisionBoxesToList` `.offset(pos)`; `setBlockBoundsBasedOnState` | `## 2026-09-12 — Feature: XP Drain + XP Shower (fix loop 4 — shower solid + selectable)` |
| Auto Enchant GUI resets + tank not drained | `ClientProxy.getServerWorld` resolving via FML | `## 2026-09-12 — Feature: Auto Enchantment Table (fix loop 1 — RPC world lookup)` |
| Hopper untextured nozzles | Stitch lazily-baked sprites at `TextureStitchEvent.Pre` | `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 1 …)` |
| Hopper tab preview regression / nozzles missing in-tab | Dispatcher order: lookup plain state, extend, unwrap smart, render | `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 2 …)`, `(fix loop 3 …)` |
| White nozzle edges / anvil fringes | Nearest-opaque colour bleed, alpha preserved | `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 4 — white nozzle edges, ROOT CAUSE FOUND)`, `## 2026-09-12 — Feature: Auto Anvil (post-completion fix — white edge fringes)` |
| Fan render path | Switched to 1.8.X Techne/TESR approach (user-authorized exception) | `## 2026-09-13 — Feature: Fan (fix loop 1 — render path replaced with 1.8.X approach)` |
| Fan break particles | Add blockstate + particle-only model | `## 2026-09-13 — Feature: Fan (fix loop 2 — break particles, ROOT CAUSE FOUND)` |
| Fan dropped item micro-sized | Remove TEISR registration; standard item path | `## 2026-09-13 — Feature: Fan (fix loop 3 — micro-sized dropped item, ROOT CAUSE FOUND)` |
| Fan texture repaint | Java ImageIO repaint | `## 2026-09-13 — Feature: Fan (fix loop 4 — 1.12.2-style repaint of the Techne texture)` |
| Fan held-TPP orientation/size | 1.12.2-verbatim TPP then rotation tweak then scale 0.375→1.5 | `## 2026-09-13 — Feature: Fan (fix loop 5/6/7 …)` |
| Last Stand only shows max-level book | Override `displayAllReleventItems` (vanilla typo) + `EnchantmentUtils.addAllBooks` | `## 2026-09-13 — Feature: Last Stand (fix loop 1 — book listing, ROOT CAUSE FOUND)` |
| Sponge init crash | `addShapelessRecipe` accepts ItemStack/Item/Block only, not ore-dict strings | `## 2026-09-19 — Feature: Sponge (fix loop 1 — init crash, ROOT CAUSE FOUND)` |

---

## H. Unresolved Technical Questions / Assumptions / Risks

- `ARCHITECTURE.md` → `## Open`:
  - "(2026-09-11) How the 1.8.9 project consumes OpenModsLib is UNDECIDED (see KNOWN_ISSUES.md)." (later contradicted by Decided sections — see P).
  - "(2026-09-11) 1.8.9 project scaffold (ForgeGradle version, mappings, package layout) does not exist yet — created with the first feature port." (later contradicted — see P).
- `PORTING_LOG.md` → `## 2026-09-13 — Feature: Fan (fix loop 1 — render path replaced with 1.8.X approach)`: "Root cause of the detached blades was NEVER isolated (statically the shared GL matrix cannot displace the blades a full block — every composition checked out, so the bug sits in an unverified runtime assumption, not the math)."
- `PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (post-completion fix — survival hand-hiding)`: "(exact mechanism unproven; not chased further)".
- `PORTING_LOG.md` → `## 2026-09-12 — Feature: Tank (fix loop 6 — survival drops + sound removal)`: "the empty drop means the world TE lookup inside getDrops observed nothing, cause unknown statically."
- `ARCHITECTURE.md` → `### Auto Anvil (2026-09-12, …)`: "`getRarity()` does NOT exist (Rarity enum is 1.9+) — cost uses `getWeight()` … (INFERRED for modded weights, same numbers Mojang used)".
- `ARCHITECTURE.md` → `### XP Drain + XP Shower` and `### Fan`: stair-pattern rotations and rotation handedness flagged "INFERRED" for user eyes.
- `PORT_STATUS.md` header block: GitHub auth limitation — "`git subtree push` fails on auth from this environment (HTTPS + `manager` helper, no TTY for the credential dialog)".
- `ARCHITECTURE.md` → `### JEI tab overlap`: "no JEI in the Gradle cache and no network … `build.gradle` takes an OPTIONAL local jar at `lib-local/jei_1.8.9.jar` … absent → `openblocks/compat/jei/**` is excluded".
- `KNOWN_ISSUES.md` → row #8: status "FIXED 2026-10-29 — rebuild deployed" (not user-confirmed).
- `FEATURES.md` → Auto Anvil entry: "Anvil texture color-bleed … deployed, awaiting retest."

---

## I. Architecture Decisions

From `ARCHITECTURE.md` → `## Standing constraints` and `## Decided`, plus `KNOWN_ISSUES.md`:

- Standing constraint (PERMANENT, 2026-09-11): "The historical OpenBlocks/OpenModsLib 1.8 branches must NOT be consulted or used. They are considered broken/failed. This project is a faithful port FROM the 1.12.2 source." (`ARCHITECTURE.md` → `## Standing constraints`)
- "The 1.12.2 source stays the primary authority (§2); everything here is adaptation, not redesign (§3)." (`ARCHITECTURE.md` intro)
- No full OpenModsLib port; per-feature local equivalents only (`ARCHITECTURE.md` → `### Hang Glider`; `KNOWN_ISSUES.md` → row #1).
- New Gradle project `OpenBlocks-1.8.9/` (ForgeGradle 2.1, MC 1.8.9, Java 8) (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (Phases C–E …)`).
- Mappings = `stable_22` (user instruction 2026-09-11) (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (verification pass + stable_22 — user-requested)`).
- Copy pure-Java lib pieces VERBATIM when possible: `DisplayListWrapper`, `Vario`/`IVarioController`, `openmods.utils.Diagonal` (`ARCHITECTURE.md` → `### Hang Glider`, `### Tank`).
- 1.8.9 model/JSON rules: plain variant strings via `ModelBakery.addVariantName` or `registerItemVariants`; `"parent": "builtin/generated"` (not `item/generated`); hidden model `"parent": "builtin/entity"`; blockstates cannot serve item models; `block/block` parent absent (`ARCHITECTURE.md` → `### Hang Glider`, `### Auto Anvil`).
- Use native 1.8.9 mechanisms in preference to custom hacks: `ISmartBlockModel`/`ISmartItemModel`/`IPerspectiveAwareModel`; `S35PacketUpdateTileEntity` sync; old `IFluidHandler` + `FluidContainerRegistry` (no fluid caps); item-handler caps exist (`ARCHITECTURE.md` → Tank/Auto Enchant/Hopper).
- Deliberate deviations (user-requested): unstackable glider (`setMaxStackSize(1)`); Elevator basic-only white single-color, no XP; single-color drops metadata system (`ARCHITECTURE.md` → `### Hang Glider`, `### Elevator`).
- Sound playback pre-1.9 uses string ids via `playSoundEffect` + `sounds.json` (no `SoundEvent` registry) (`ARCHITECTURE.md` → Anvil/Elevator/Slimalyzer).
- Enchantment model: numeric-ID ctor, no `Rarity`/slots; UNCOMMON→weight 5; Last Stand ID 180 (`ARCHITECTURE.md` → `### Last Stand enchantment`).
- Formula engine swap: `info.openmods.calc` unavailable → JDK8 Nashorn with inline fallback (`ARCHITECTURE.md` → `### Last Stand enchantment`).
- Fan exception: rendering taken verbatim from OpenBlocks 1.8.X (user-authorized, fan-only exception to the no-1.8-branches rule) (`ARCHITECTURE.md` → `### Fan`).
- JEI compat is a 1.8.9-targeted addition, not a 1.12.2 port; compile dep optional/local (`ARCHITECTURE.md` → `### JEI tab overlap`).

---

## J. Testing Procedures and Results

Procedures described:

- Read order / continuity protocol: `PORT_STATUS.md` first, then `FEATURES.md`, then recent `PORTING_LOG.md`, then recent Git commits (`PORT_STATUS.md` header block; repeated in `PORTING_LOG.md` handoffs).
- Completion rule (§7): a feature moves to COMPLETED only on explicit user confirmation (`FEATURES.md` → intro: "A feature moves to COMPLETED only on explicit user confirmation (§7).").
- Deploy/test loop: build `:reobfJar` → copy JAR to `1.8.9(6)/minecraft/mods` → user test → fix loops (`PORTING_LOG.md` throughout).
- Waterfall/debug protocol example: DOLLTRACE — full quit-to-launcher restart, deploy glider, open inventory, keep mouse still 5s, quit, read `[DOLLTRACE]` lines (`PORTING_LOG.md` → `## 2026-09-18 — Feature: Hang Glider (doll fix FAILED retest, DOLLTRACE armed)`).
- Debug audits: "Debug audit PASSED this session: zero hits for TEMPORARY/GLIDERDBG/MODELPROBE/System.out/printStackTrace/TODO across `OpenBlocks-1.8.9/src`" (`PORTING_LOG.md` → `## 2026-09-12 — SESSION HANDOFF`; repeated).
- Texture pixel verification: pixel dumps; Java ImageIO ground truth, GDI+/System.Drawing banned (`PORTING_LOG.md` → Fan fix loop 4; handoff standing traps).
- Build verification: JAR contents checked entry-by-entry (`PORTING_LOG.md` many entries).

Results asserted:

- All 12 completed items user-confirmed; "All deployed work tested." (`PORT_STATUS.md` header block; `PORTING_LOG.md` → `## 2026-09-19 — … Slimalyzer COMPLETED + JEI tab shift VERIFIED`).
- Last user test result dated 2026-09-13 (Elevator) in `PORT_STATUS.md` header block, while Slimalyzer/JEI completions are dated 2026-09-19.
- `KNOWN_ISSUES.md` statuses include "user confirmed FIXED" for #4/#5/#6/#7; #8 non-user-verified.

---

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9

- Item models register in preInit because the first bake runs in `Minecraft.startGame` before mod `init()` (`ARCHITECTURE.md` → `### Hang Glider`, fix-loop 1 item 1).
- `models/item/generated.json` does not exist in 1.8.9 vanilla; 1.8.9 items use `"parent": "builtin/generated"`; 515 item JSONs in the client jar, no generated/handheld files (`PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND + fixed, probes removed)`).
- `block/block` parent does not exist in 1.8.9 (`ARCHITECTURE.md` → `### Auto Anvil`).
- Blockstates resolve `model` under `models/block/` — useless for item variants (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 3 — bake forensics…)`).
- `BlockContainer.getRenderType()` returns -1 (INVISIBLE) (`ARCHITECTURE.md` → `### Tank`; `PORTING_LOG.md` → Tank fix loop 1).
- 1.8.9 ITEM vertex format has a 5th `PADDING_1B` element (`ARCHITECTURE.md` → `### Tank`; `PORTING_LOG.md` → Tank fix loop 3).
- `addCollisionBoxesToList` adds `getCollisionBoundingBox` directly with no offset; `collisionRayTrace` uses min/max fields via `setBlockBoundsBasedOnState` (`PORTING_LOG.md` → XP fix loop 4).
- `addShapelessRecipe` accepts ItemStack/Item/Block only — no ore-dict strings (`PORTING_LOG.md` → Sponge fix loop 1; `ARCHITECTURE.md` → `### Sponge`).
- `EnumHand`, off-hand, `IItemPropertyGetter`, `IStateItem`, `MovementInputUpdateEvent`, `CommandBase.convertArgToBlockState`, fluid capabilities, `Rarity`, `getArmorInventoryList`, `isInCreativeTab`, `ITextureAtlasSprite.setTexture`, `ISmartItemModel.getFormat` are all absent in 1.8.9 (`ARCHITECTURE.md` multiple feature sections).
- No `SoundEvent` registry pre-1.9 — use string ids + `sounds.json` (`ARCHITECTURE.md` → Anvil/Elevator/Slimalyzer).
- Vanilla flat items (redstone/paper) share one display block: thirdperson rot [-90,0,0]/trans [0,1,-3]/scale 0.55 (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → redstone entry).
- Vanilla 1.8.9 ships no blockstate/block model for chests (render type 2 skips the static pass) (`PORTING_LOG.md` → Fan fix loop 2).
- Production stack frames carry SRG names, not MCP names (e.g., `drawEntityOnScreen` = `func_147046_a`) (`PORTING_LOG.md` → doll ROOT CAUSE; `ARCHITECTURE.md` → `### Hang Glider`).
- `Minecraft.timer` is private; `MinecraftForgeClient.getRenderPartialTicks()` absent; partial ticks captured via `RenderTickEvent` (`ARCHITECTURE.md` → `### Hang Glider`).
- Vanilla 1.8.9 misspells `displayAllReleventItems` (fixed in 1.9+) and `LivingHurtEvent.ammount` (field typo) (`ARCHITECTURE.md` → `### Last Stand enchantment`).
- Creative tabs list exactly one (max-level) book per enchantment (`ARCHITECTURE.md` → `### Last Stand enchantment`; `PORTING_LOG.md` → Last Stand fix loop 1).

### General Forge

- Forge's `ModelBakery.java.patch` strips `#.*` before mapping to `domain:item/path`, so plain and MRL variant strings hit the same file (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (bake mechanism VERIFIED …)`).
- 1.12.2 wraps every display transform in `blockCenterToCorner` (half-block frame shift) absent in 1.8.9, so 1.12.2 display numbers cannot transfer literally (`ARCHITECTURE.md` → `### Hang Glider`; `PORTING_LOG.md` → generated-TPP rejected).
- Lazily-baked model textures (via `ModelLoaderRegistry`) bypass the blockstate bake and are never stitched → stitch at `TextureStitchEvent.Pre` (`ARCHITECTURE.md` → `### Vacuum Hopper`; `PORTING_LOG.md` → Hopper fix loop 1).
- `RenderLivingEvent.Pre` fires at the START of 1.8.9 `doRender` (pre-push, world origin) (`ARCHITECTURE.md` → `### Hang Glider`).
- On an integrated server, `@SidedProxy` picks the client proxy (server branch must resolve world via FML like the server proxy) (`PORTING_LOG.md` → Auto Enchant fix loop 1).
- `registerTESRItemStack` renders under the item path's GL matrix (drops get 0.5 entity scale + default GROUND transform) → micro-sized items (`ARCHITECTURE.md` → `### Fan`; `PORTING_LOG.md` → Fan fix loop 3).

### Version-specific (1.8.9 vs 1.12.2 / 1.9+)

- `DS`/1.9+ APIs unavailable (enumerated above); ID-based enchantment maps (`Map<Integer,Integer>`) replace object maps (`ARCHITECTURE.md` → `### Auto Anvil`).
- `FastTESR` exists with `(…, WorldRenderer)` signature (`ARCHITECTURE.md` → `### Tank`).
- 1.8.9 `Facing`/vanilla-style rotation patterns adopted for anvil/shower/elevator (`ARCHITECTURE.md` → corresponding sections).
- 1.8.9 runtime used for ground truth = Forge 11.15.1.2318; build target = 1722 (`ARCHITECTURE.md` → `### Hang Glider` note; `PORTING_LOG.md` → fix loop 4 additive). "we BUILD against 1722".

### Mod-specific (OpenBlocks/OpenModsLib)

- OpenBlocks consumes OpenModsLib; the 1.8.9 project chose per-feature local equivalents instead of a lib port (`ARCHITECTURE.md`; `KNOWN_ISSUES.md` #1).
- Lib concept notes: blocks use `OpenBlock`/`OpenTileEntity`; rotation via `setRotation`/`setFlag1`/`setFlag2` with `sync()`; networking via `NetworkedTileEntity` + `addSyncedObject()` + `sync()`; GUI via `BaseGuiContainer` + `panel` components (`openblocks\OpenModsLib-1.12.X\etc\notes.txt`).
- Orientation transform tables (front/top→rotation mappings) live in `openblocks\OpenModsLib-1.12.X\etc\orientations\*.txt`.
- 1.12.2 `EntityHangGlider` physics constants: "VSPEED_NORMAL -0.052 / VSPEED_FAST -0.176 sneak / VSPEED_MIN -0.32 / VSPEED_MAX 0.4, horizontal 0.03/0.1" (`PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (Phase A …)`).
- Tank capacity 16 buckets; xpJuice props "luminosity 10, density 800, viscosity 1500" (`ARCHITECTURE.md` → `### Tank`).
- Auto Enchant = 30 levels capacity; Auto Anvil = 45 levels (`ARCHITECTURE.md` → Auto Enchant/Auto Anvil).
- Elevator config keys: "travel 20, pass-through 4, XP ratio 0" (`ARCHITECTURE.md` → `### Elevator`).
- Sponge config: "`spongeMaxDamage` 256, `spongeRange` 3, `spongeStickRange` 3" (`ARCHITECTURE.md` → `### Sponge`).

---

## L. Duplicate Information

- Repeated "standing traps" block appears in nearly every `PORTING_LOG.md` session handoff: `## 2026-09-12 — SESSION HANDOFF` (lines ~597–603), `## 2026-09-12 — SESSION HANDOFF` (lines ~875–880), `## 2026-09-12 — SESSION HANDOFF` (lines ~1080–1086), `## 2026-09-13 — SESSION HANDOFF` (lines ~1707–1718). Content (assume-unchanged, Gradle home/Java 8, PowerShell caveats, `jar xf`) is largely identical.
- "no open problems, no TEMPORARY code, tree clean" repeated verbatim across `PORT_STATUS.md` and every `PORTING_LOG.md` handoff/completion entry.
- Feature completion lists repeated in `PORT_STATUS.md` header block, `FEATURES.md` `## COMPLETED`, and `PORTING_LOG.md` handoffs (tally 9, then 12).
- The item-model root cause is stated in `KNOWN_ISSUES.md` #6, `ARCHITECTURE.md` `### Hang Glider`, and `PORTING_LOG.md` (`## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND …)`).
- Display-transform finding stated three+ times: `ARCHITECTURE.md` `### Hang Glider`, `PORTING_LOG.md` (`## 2026-09-12 — Feature: Hang Glider (generated-TPP rejected…)`), and again in XP fix loop 2 ("third independent confirmation of the glider finding").
- Build byte sizes and Git commit hashes repeated in both `PORT_STATUS.md` and `PORTING_LOG.md`.
- The two "Important discoveries" about submodule emptiness and Java 8 toolchains appear in `PORT_STATUS.md` and are restated in `ARCHITECTURE.md` `## Open` and `KNOWN_ISSUES.md` #1/#2.

---

## M. Repeated Mistakes

- Using 1.12.2/1.9+ parent files on 1.8.9: `item/generated` (glider/AA hoe) and `item/handheld` (AA) — `PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (ROOT CAUSE FOUND…)`; also `block/block` parent (anvil) — `ARCHITECTURE.md` → `### Auto Anvil`.
- Re-adding item blockstates after proving they are useless for item variants: "Deleted again" — `ARCHITECTURE.md` → `### Hang Glider` fix loops 2–3; `PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 3 — bake forensics…)`.
- Retrying variant-name form swapping after it was disproven: "Do NOT retry form-swapping without new evidence." — `ARCHITECTURE.md` → `### Hang Glider`.
- Assuming a fix will transfer (same numbers ≠ same pixels) for display transforms: `PORTING_LOG.md` → `## 2026-09-12 — Feature: Hang Glider (generated-TPP rejected…)`.
- Treating doc/proposed as verified is explicitly warned against: "Do NOT trust memory of this session's theories — several were disproven" — `PORTING_LOG.md` → `## 2026-09-11 — SESSION HANDOFF`.
- Using GDI+/System.Drawing for PNG edit (palette corruption): Fan fix loop 4 / handoff traps — `PORTING_LOG.md`.
- Making a fix that regresses another case (hopper tab preview after fix loop 1): `PORTING_LOG.md` → `## 2026-09-12 — Feature: Vacuum Hopper (fix loop 2 …)`.
- Self-caused compile errors: duplicated method brace in ClientProxy (sponge), package typo (glider) — `PORTING_LOG.md` → `## 2026-09-19 — Feature: Sponge + Sponge On A Stick (Phase C …)`, `## 2026-09-11 — Feature: Hang Glider (Phases C–E …)`.

---

## N. Repeated Solutions

- Reuse the "shower pattern" (item model = block parent + verbatim vanilla block-item display) — `ARCHITECTURE.md` → Auto Anvil, Hopper, Fan, Elevator, Sponge.
- Reuse the "glider pattern" (plain variant names + mesh definition returning MRL) — `ARCHITECTURE.md` → Slimalyzer.
- Reuse the "redstone-family flat-item display" for flat items — `ARCHITECTURE.md` → Glider, Slimalyzer, Sponge; `PORTING_LOG.md` XP fix loop 1.
- Explicit `TextureStitchEvent.Pre` for lazily-baked models — "STANDING LESSON" `ARCHITECTURE.md` → `### Vacuum Hopper`, `### Fan`.
- Smart model wrappers installed at `ModelBakeEvent` over a static base — `GliderItemModel`, `TankFrameModel`, `VacuumHopperModel`, `FanBlockModel` (superseded) (`ARCHITECTURE.md` multiple).
- Trust only log/bytecode/`javap`/probe evidence; mark theories INFERRED until VERIFIED — `PORTING_LOG.md` handoffs; `ARCHITECTURE.md` multiple.
- Per-feature local equivalents instead of a lib port — `ARCHITECTURE.md` every feature section.
- Java ImageIO for texture edits (never GDI+) — `PORTING_LOG.md` Fan fix loop 4 + handoff traps.
- Collision/bounds pattern: `setBlockBoundsBasedOnState` + offset collision — `ARCHITECTURE.md` → Auto Enchant table.

---

## O. Unverified Assumptions

The docs self-label many items INFERRED. Assumptions not shown to have been verified:

- Glider body rotation via `RenderLivingEvent.Pre` was "INFERRED" equivalent to the 1.12.2 ASM hook (`ARCHITECTURE.md` → `### Hang Glider`; `KNOWN_ISSUES.md` #4 originally "(was INFERRED)").
- Shower rotation follows "the vanilla stairs pattern (INFERRED, user eyes verify the arm touches the tank)" (`ARCHITECTURE.md` → `### XP Drain + XP Shower`).
- Fan rotation handedness: "Forge/GL share rotation handedness — user screenshots verify" and "same handedness assumption" (`ARCHITECTURE.md` → `### Fan`).
- Anvil rarity→weight threshold mapping: "INFERRED for modded weights, same numbers Mojang used" (`ARCHITECTURE.md` → `### Auto Anvil`).
- `EnumHand` removal consequences ("the 'glider in other hand, ignore' case cannot occur") (`ARCHITECTURE.md` → `### Hang Glider`).
- Texture colour-bleed mechanism for version difference: "INFERRED mechanism for the version difference" (`PORTING_LOG.md` → Hopper fix loop 4).
- Elevator placement rule and other names marked "INFERRED (compiler verifies)" throughout `ARCHITECTURE.md`.
- Fan stripe orientation "v+ edge assumed front — screenshots decide, flip if mirrored" (`PORTING_LOG.md` → Fan fix loop 4).
- Survival-vs-creative stack difference: "exact mechanism unproven" (`PORTING_LOG.md` → survival hand-hiding).

---

## P. Contradictory Statements

Contradictions are listed, not resolved.

1. `ARCHITECTURE.md` → `## Open` vs `ARCHITECTURE.md` → `## Decided` / `KNOWN_ISSUES.md` #1:
   - Open: "(2026-09-11) How the 1.8.9 project consumes OpenModsLib is UNDECIDED (see KNOWN_ISSUES.md). … Options: (a) port OpenModsLib to 1.8.9 as separate Gradle project, (b) compatibility shim, (c) small local equivalents per feature."
   - Decided: "NO OpenModsLib port (§9: per-feature local equivalents)."
   - KNOWN_ISSUES #1: "Closed 2026-09-12".
2. `ARCHITECTURE.md` → `## Open` vs `KNOWN_ISSUES.md` #2:
   - Open: "(2026-09-11) 1.8.9 project scaffold (ForgeGradle version, mappings, package layout) does not exist yet — created with the first feature port."
   - KNOWN_ISSUES #2: "Scaffolded with Hang Glider: builds, reobfs, deploys, pushed to GitHub | Closed 2026-09-12".
3. `PORT_STATUS.md` header block internal contradiction:
   - "**Last successful build:** `OpenBlocks-1.8.9-1.0.0.jar` (581,416 bytes …) — BUILD SUCCESSFUL 2026-09-19 (Sponge shapeless-crash fix)"
   - "**Last deployment:** same JAR copied … — 2026-09-29; rebuilt + redeployed 2026-10-29 after GUI background darkening fix (581,390 bytes)"
4. `PORT_STATUS.md` "Current problem: none — no open problems" vs:
   - `KNOWN_ISSUES.md` #8: "FIXED 2026-10-29 — rebuild deployed" (not user-verified); `FEATURES.md` Auto Anvil entry: "deployed, awaiting retest."
5. `PORT_STATUS.md` "Last push 2026-09-13 (`9e4e580` …)" vs "Last known-good Git commit: `9e357ce`" (two different hashes presented as the current/last states).
6. `PORT_STATUS.md` duplicated/degenerate "Next exact action" list (three items numbered 1,2,2,2,3 in sequence; lines 38–50) — internally inconsistent ordering.
7. `PORTING_LOG.md` fix-loop 1 vs fix-loop 4 root causes (glider):
   - `## 2026-09-11 — Feature: Hang Glider (fix loop 1 …)` item b: "1.8.9 resolves item model FILES from the registered variant-name strings, and `ModelResourceLocation.toString()` form (`name#inventory`) breaks file lookup."
   - `## 2026-09-11 — Feature: Hang Glider (bake mechanism VERIFIED …)` item 2: "The old 'MRL `#inventory` strings break file lookup (no `#` stripping)' theory is WRONG."
   - `ARCHITECTURE.md` → `### Hang Glider` item 4: "CORRECTION (2026-09-11, supersedes the old `#`-poisoning claim in fix loop 1)."
8. `ARCHITECTURE.md` → `### Fan` vs `ARCHITECTURE.md` → `## Standing constraints`:
   - Standing constraint: "The historical OpenBlocks/OpenModsLib 1.8 branches must NOT be consulted or used."
   - Fan: "rendering is taken from OpenBlocks 1.8.X (`OpenMods/OpenBlocks@1.8.X`) — a user-authorized, fan-only exception to the no-1.8-branches rule."
9. `PORTING_LOG.md` deployment-path inconsistency: early entries say `1.8.9(6)/minecraft/mods`; later `PORT_STATUS.md` says "new PrismLauncher instance path" — two instance paths referenced without a reconciling statement.
10. `ARCHITECTURE.md` / `PORTING_LOG.md` build-vs-runtime Forge version: "we BUILD against 1722" (`ARCHITECTURE.md` → `### Hang Glider`) while runtime ground truth used is 2318 (`PORTING_LOG.md` → `## 2026-09-11 — Feature: Hang Glider (fix loop 4 …)`).
11. `FEATURES.md` → `## COMPLETED` says Hang Glider "Post-completion survival hand-hiding fix … user-confirmed FIXED 2026-09-12" while `PORTING_LOG.md` survival-hand-hiding entry is dated `## 2026-09-12` but describes the mechanism as unproven; `PORTING_LOG.md` → Tank COMPLETED entry confirms it "fixed now" the same day. (Two same-day records; not reconciled to a single event.)

---

## Q. Outdated / Deprecated Docs

- `ARCHITECTURE.md` → `## Open` still describes the lib wiring and scaffold as undecided/nonexistent although later `## Decided` sections and `KNOWN_ISSUES.md` #1/#2 mark them resolved (see P1/P2).
- `ARCHITECTURE.md` → `### Hang Glider` contains multiple explicitly superseded fix-loop narratives: fix loops 1–3 item-model theories ("all above superseded" by the root cause), the old "MRL `#`-poisoning" claim ("Do NOT retry form-swapping"), and the old "hidden in ALL contexts incl. GUI" deviation ("GONE").
- `ARCHITECTURE.md` → `### Fan` retains the first render-path description (baked-model + GL-yaw) that was later replaced by the 1.8.X approach ("Render-path REPLACEMENT (fix loop 1…)"), and references deleted files (`FanBlockModel`, `FanRenderState`, `fan.json`/`fan_frame.json`/`fan_blades.json`).
- `ARCHITECTURE.md` → `### Tank` mentions "the old KNOWN DEVIATION v1 is GONE" — an explicitly retired deviation.
- `PORTING_LOG.md` → `## 2026-09-12 — Feature: Tank (Phase B — plan)` lists "KNOWN DEVIATIONS v1" superseded by later fix loops.
- `PORTING_LOG.md` early entries still say "docs/" while later notes state docs moved into the project ("Docs moved into the project 2026-09-12 … older entries above still say `docs/`").
- `openblocks\OpenBlocks-1.12.X\README.md` → `## Compiling` instructs `git submodule init`/`git submodule update` and `git clone https://github.com/OpenMods/OpenBlocks.git`; this conflicts with the port finding that the submodule directory is EMPTY and the lib is taken from the sibling tree (`KNOWN_ISSUES.md` #1; `ARCHITECTURE.md` → `### Hang Glider`). The README's build instructions are not updated for the port's actual workflow.
- `PORT_STATUS.md` "Next exact action" duplicates/stale numbered entries (P6).
- `PORTING_LOG.md` → `## 2026-09-11 — SESSION HANDOFF` and `## 2026-09-12 — SESSION HANDOFF` reference an OPEN glide-distance issue and unread bake logs that are later closed — historical, but stale as status.

---

*End of audit. This file is the only artifact written; all source documents were read-only.*
