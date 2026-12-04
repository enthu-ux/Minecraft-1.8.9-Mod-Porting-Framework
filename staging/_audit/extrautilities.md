# Documentation Audit — Extra Utilities 1.7.10 → 1.8.9 Port

README-ONLY AUDIT. No existing file was modified, moved, renamed, or deleted. This single report was created new.
Auditor scope: `minecraft mods/extrautilities-1.8.9/` docs plus reference dirs `minecraft mods/extra utilities 1.7.10 decompiled/` and `minecraft mods/extra utilities 1.12.2 decompiled/`.
Method: all root `.md` read (PORTING_LOG.md 1,510 lines read in three passes + headings via grep); docs cross-checked; no decompiled Java read beyond directory/extension enumeration. Claims below are quoted, not re-verified against code (per instruction). Contradictions are reported unresolved.

---

## A. Document Inventory Table

Paths relative to `minecraft mods`.

| Path | Purpose / type | Size | Notes |
|---|---|---|---|
| `extrautilities-1.8.9/ARCHITECTURE.md` | Architecture overview: what was preserved vs adapted; entry point to the other docs | 3,646 B (59 lines) | Heading `# Architecture`. Points to PORTING_LOG.md and RENDERING.md for detail. |
| `extrautilities-1.8.9/DEPENDENCIES.md` | Dependency + embedded-asset manifest | 2,010 B (31 lines) | Heading `# Dependencies`. Contains byte-for-byte repeated lines (see L). |
| `extrautilities-1.8.9/FEATURES.md` | Feature-parity table (1.7.10 source → 1.8.9 port → status) | 5,758 B (46 lines) | Heading `# Feature Parity`. Per-row status: `user-verified`, `committed, unverified`, `not ported by design`, `not started`. |
| `extrautilities-1.8.9/PORTING_LOG.md` | Primary detailed log: per-milestone original behavior, changes, tests, fix rounds | 97,189 B (1,510 lines) | Heading `# Extra Utilities 1.7.10 → 1.8.9 Porting Log`. Authoritative narrative. |
| `extrautilities-1.8.9/PORTING_STATUS.md` | Rolling status board: commits, per-milestone verification, next-feature menu | 5,282 B (33 lines) | Heading `# Porting Status`. |
| `extrautilities-1.8.9/RENDERING.md` | Per-module rendering decisions (models, layers, transforms) | 13,255 B (268 lines) | Heading `# Rendering — Magnum Torch` (title stale — covers all milestones). |
| `extra utilities 1.7.10 decompiled/mcmod.info` | Reference mod metadata (Forge) | 272 B | Reference only (not prose). Confirms name/version/mcversion/author. |
| `extra utilities 1.12.2 decompiled/mcmod.info` | Reference mod metadata (Forge) for XU2 | 306 B | Reference only. |
| `extra utilities 1.12.2 decompiled/pack.mcmeta` | Reference resource-pack metadata | small | Reference only. |

Reference directories — documentation content:
- `extra utilities 1.7.10 decompiled/`: NO `.md` and NO prose `.txt` docs found (only source + assets + `mcmod.info`). 527 `.java` files (noise per rules).
- `extra utilities 1.12.2 decompiled/`: NO `.md` docs. One `.txt` only — `assets/extrautils2/blockstates/model_locations.txt` (12,008 B) = the original mod's built-in-model override placeholder list (noise: texture/model placeholder `.txt`, per rules). 745 `.java` files (noise).

Noise (excluded and enumerated, not audited):
- `extrautilities-1.8.9/build/tmp/retromapReplacedMain/rangelog*.txt` — 45 build-generated `.txt` files, all 0 bytes (build artifacts, not docs).
- `extrautilities-1.8.9/` non-doc files: `build.gradle`, `gradlew`, `gradlew.bat`, `.gitignore`, `build/`, `src/` (108 `.java`), `.gradle/`, `.git/`.
- Decompiled `.java`/`.class`, `META-INF/*`, `*.mcmeta`, `assets/**` in both reference trees.
- Licenses: NONE found in any of the three trees (searched `license|readme|copying|notice|changelog` across `extrautilities-1.8.9`, `extra utilities 1.7.10 decompiled`, `extra utilities 1.12.2 decompiled`).

---

## B. Mod Facts

| Fact | Value | Source (path → heading, quote) |
|---|---|---|
| Mod name | Extra Utilities | `extra utilities 1.7.10 decompiled/mcmod.info` → `"name": "Extra Utilities"`. Also `extrautilities-1.8.9/PORTING_LOG.md` → `# Extra Utilities 1.7.10 → 1.8.9 Porting Log`. |
| Mod id | `ExtraUtilities` | `mcmod.info` (1.7.10) → `"modid": "ExtraUtilities"`. Also `PORTING_LOG.md` → intro: "modid `ExtraUtilities`". |
| Original MC version | 1.7.10 | `mcmod.info` (1.7.10) → `"mcversion": "1.7.10"`. Also `PORTING_LOG.md` → intro line 3. |
| Target MC version | 1.8.9 | `PORTING_LOG.md` → intro line 4: "Target: Minecraft 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, ForgeGradle 2.1, Gradle 2.7." Also `DEPENDENCIES.md` → `# Dependencies`: "Required: Minecraft 1.8.9, Forge 11.15.1.2318, JDK 8". |
| Upstream source version | Extra Utilities 1.2.12 (by RWTema) | `PORTING_LOG.md` → intro line 3: "Source: `extra utilities 1.7.10 decompiled` (Extra Utilities 1.2.12, RWTema)." Confirmed by 1.7.10 `mcmod.info` (`"version": "1.2.12"`, `"authorList": ["RWTema"]`). |
| Secondary reference (XU2) | Extra Utilities 2, modid `extrautils2`, RWTema | `extra utilities 1.12.2 decompiled/mcmod.info` → `"modid": "extrautils2"`, `"authorList": ["RWTema"]`. Used for the spike rendering backport (`PORTING_LOG.md` → `## Milestone 3g`). |
| Project name built | `ExtraUtilities-1.8.9`, version `1.2.12-1.8.9` | `extrautilities-1.8.9/build.gradle` (build file, noise-class) lines 14–16. |

PORT STATUS — exact quotes with file + heading:

1. `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 3): "Committed: M1 torch + XU tab (5318420), M2 filing cabinet (0097f65), M3 spikes (d06560c), M4 trash cans (a7e270f), M5 angel block (37a8245), M6 chandelier (21a5f94), M7 bedrockium (e23709d), M8 timer (c73ae11), M9 mufflers + compr cobble (2a360cd), M10 peaceful + lily + trading + conveyor (quad), M11 survivalist generator 1x, M12 sigil/cursed/unstable bundle, M13 watering can (M12+M13 committed unverified per user order), M14 angel ring family, M15 drum."
2. `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 4): "All user-verified in game. Source quirks stay unfixed per user decision. Deployed jar `7B7B6C89…B9559805` (Prism copy hash matches)."
3. `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (lines 32–33): "Not started: rest of the 484-file source tree (~450 files)." / "Known bugs: none open."
4. `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 26): "M12 bundle (sigil + cursed earth + ritual + unstable ingots + 4 tools; LawSword removed per user order): committed unverified per user order, deployed jar `8D76009E…517C89E6`; user-verified (per 2026-11-27 all-milestones confirmation)."
5. `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 27): "M13 watering can family: committed unverified per user order (same commit); user-verified (per 2026-11-27 all-milestones confirmation)."
6. `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (line 46): "Everything else (~430 files) | source tree | — | not started".
7. `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (rows lines 39–44): status column = "committed, unverified" for Division Sigil, Activation Ritual, Cursed Earth, Unstable Ingot/Nugget/Mobius, Unstable tools ×4, Watering Can.
8. `extrautilities-1.8.9/ARCHITECTURE.md` → `# Architecture` (lines 14–15): "it grows with each milestone toward the 2034-line source layout."
9. `extrautilities-1.8.9/PORTING_LOG.md` → `### Session handover (M11-M15, all user-verified)` (line 1494): "State: 15 milestones committed (M12+M13 as part of e7bba42; M14 closed; M15 drum user-verified in game and committed)."

Contextual cross-check (not doc claims): `extrautilities-1.8.9` git history (read-only) shows 14 commits ending `41a1d34 port: M15 drum … user-verified in game (jar 7B7B6C89)` and `e7bba42 port: M12 sigil/cursed-earth/unstable bundle + M13 watering can, committed unverified per user order (jar 8D76009E)`; no later commit marks M12/M13 verified. Reported for context only.

---

## C. Implemented Subsystems

Per `extrautilities-1.8.9/ARCHITECTURE.md` → `# Architecture` and `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity`:

- Core scaffold: `com.rwtema.extrautils` package, `ExtraUtilsMod` (@Mod) → `ExtraUtils` incremental holder, `ExtraUtilsProxy`/`ExtraUtilsClient` sided proxies, `EventHandlerServer` on the Forge bus. (`ARCHITECTURE.md`, lines 3–7.)
- Blocks/TEs ported (M1–M15): Magnum Torch; Filing Cabinet (normal + advanced-item, GUI/container); Spikes ×4 + enchanted; Trash Cans ×3 (item/fluid/energy); Angel Block; Chandelier; Bedrockium block + ingot; Redstone Clock/Timer; Sound + Rain Mufflers; Compressed Cobblestone ×16; Peaceful Table; Ender Lily ×8 stages + End worldgen + dungeon loot; Trading Post (+2 packets); Conveyor Belts; Survivalist Generator 1x; Division Sigil; Activation Ritual; Cursed Earth; Unstable Ingot/Nugget/Mobius + 4 tools; Watering Can; Angel Ring + 5 wings; Drum ×2. (`FEATURES.md` rows 5–45.)
- Client rendering stack: baked JSON models for static geometry; glint-only TESRs where animation needed; `SpikeXU2Geometry`/`SpikeBlockModel`/`BakedSpikeModel`/`SpikeModelHandler`; `TileEntitySpikeRenderer`; `DrumGeometry`/`DrumBlockModel`/`DrumItemModel`/`DrumModelHandler`; `LiquidColorRegistry` + `CIELabColorSpace`; angel-ring flap layer. (`ARCHITECTURE.md` lines 29–48; `RENDERING.md` headings `## Spikes (M3)`, `## Drum (M15)`, `## Angel Ring wings (M14)`.)
- Network: minimal `SimpleNetworkWrapper` — `MessageTrade{List,Select}` (M10c, "first and only network use" then extended) and `MessageAngelWings` (M14). (`ARCHITECTURE.md` lines 22–26; `PORTING_LOG.md` → `### M10c`, `### Milestone 14`.)
- Embedded RF API: `cofh.api.energy` 1.8 interfaces + verbatim `IEnergyStorage`/`EnergyStorage`. (`DEPENDENCIES.md` lines 13–16; `ARCHITECTURE.md` lines 53–54.)
- Helpers/registries: `helper/XUHelper`, `helper/GLHelper`, `network/GuiHandler` (one branch per GUI feature), `RecipeDifficultySpecific`, `RecipeUnsigil`, `RecipeUnstableCrafting`. (`ARCHITECTURE.md` lines 35–37; `PORTING_LOG.md` → `### Milestone 12`, `### Milestone 13`.)

---

## D. Completed Milestones

Source: `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (lines 3, 5–31) and `extrautilities-1.8.9/PORTING_LOG.md` mission headings.

| Milestone | Scope | Commit (per docs) | Doc status |
|---|---|---|---|
| M1 | Scaffold + XU creative tab + Magnum Torch | 5318420 | user-verified |
| M2 | Filing Cabinet | 0097f65 | user-verified |
| M3 | Spikes family (+ fixes 3b–3l) | d06560c | user-verified |
| M4 | Trash Can item/fluid/energy | a7e270f | user-verified |
| M5 | Angel Block | 37a8245 | user-verified |
| M6 | Chandelier | 21a5f94 | user-verified |
| M7 | Bedrockium block + ingot | e23709d | user-verified |
| M8 | Redstone Clock (timer) | c73ae11 | user-verified |
| M9 | Sound Muffler + Compressed Cobblestone | 2a360cd | user-verified |
| M10 | Peaceful Table + Ender Lily + Trading Post + Conveyor (quad) | ef8cf2b (git) | user-verified |
| M11 | Survivalist Generator 1x | 97e342a (git) | user-verified |
| M12 | Sigil + Cursed Earth + Ritual + Unstable Ingots + Tools | e7bba42 (git) | committed, unverified (FEATURES) / user-verified (PORTING_STATUS) — see P |
| M13 | Watering Can family | e7bba42 (git, same commit) | committed, unverified (FEATURES) / user-verified (PORTING_STATUS) — see P |
| M14 | Angel Ring family | 2110e44 (git) | user-verified |
| M15 | Drum (iron + bedrockium) | 41a1d34 (git) | user-verified |

Note: `PORTING_STATUS.md` does not print commit hashes for M10–M15; it names them only ("M10 … (quad)", "M11 … 1x") — hence git context above.

---

## E. Remaining / Incomplete Milestones

- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 32): "Not started: rest of the 484-file source tree (~450 files)."
- `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (line 46): "Everything else (~430 files) | source tree | — | not started".
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 31): "Suggested next (M16 candidates): Enderthermic Pump (TE), BUD Block (detector), Green Screen / Curtain (deco), Ethereal Stone. User picks before work starts."
- `extrautilities-1.8.9/PORTING_LOG.md` → `### Session handover (M11-M15, all user-verified)` (line 1510): "Next: single feature (assistant suggests, user picks)."
- Explicitly deferred / omitted scope (per docs): ForgeMultipart chandelier/magnum-torch parts (`DEPENDENCIES.md` line 11–12, "not ported in this milestone"); spike sword item (`FEATURES.md` line 17, "not ported by design"); other 11 generator types + x8/x64 tiers (`PORTING_LOG.md` → `## Milestone 11`, line 939–940); XU2 stone/creative spike types and XU2 mechanics (`PORTING_LOG.md` → `## Milestone 3g`, line 388); numerous integration hooks (Baubles/EE3/TCon/Thaumcraft/ThermalFoundation) throughout.
- Unresolved verification items filed as PENDING: M12 fix retest (`PORTING_LOG.md` → `### Tests` under `## Milestone 12`, line 1242–1244), M13 smoke list (line 1288–1290). See P.
- M01 `### Remaining issues (M01)` (lines 106–110): enderman teleport denial + spawner/cursed-earth exemption "need live verification".

---

## F. Known Bugs

- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 33): "Known bugs: none open."
- Preserved-but-not-fixed quirks explicitly called out: `PORTING_LOG.md` → `## Milestone 2` → `### Preserved quirks (NOT fixed, per §5)` (line 168): `arrayContain` self-compare, `getMaxSlots` returns 1728 both branches, `ItemSorter` self-comparisons.
- `PORTING_LOG.md` → `## Milestone 12` (line 1055): "leaves drop at the ALTAR pos -- preserved bug".
- `PORTING_LOG.md` → `## Milestone 11` (line 952): "`getNerfVisor` quirk (both branches 1.0, preserved)".
- `PORTING_LOG.md` → `## Milestone 1` (line 60): "`itemSorter` missing-`return` quirk preserved verbatim (not fixed per §5)".
- Deferred open verification (not stated as bugs but unresolved): M12 line 1242 "In-game verification PENDING user retest of all five fixes"; M13 line 1288 "In-game verification PENDING"; M01 lines 108–110.
- NOT STATED: any currently-open, reproducible defect beyond the above; no bug tracker / issue section exists in any doc.

---

## G. Previously Solved Problems

Each is a documented fix round. File: `extrautilities-1.8.9/PORTING_LOG.md` unless noted.

- M01 missing-model magenta cube → asset domain mismatch `assets/extrautils/` ≠ modid `extrautilities`; moved to `assets/extrautilities/` (`### Fix 2026-10-02 — missing model (magenta cube)`).
- M3 magenta mounting faces → carrier cubes use `block/cube`, north=base sprite (`## Milestone 3c`).
- M3 tunnel shading saga → closed as simultaneous-contrast/environmental after pixel measurement (`## Milestone 3f -- Pixel verdict`), later rejected by user and superseded by the XU2 backport (`## Milestone 3g`).
- M3h held spikes upside-down → thirdperson roll 0 → 170.
- M3i dark inventory spikes → unshaded white item quads (no per-quad diffuse opt-out in 1.8.9).
- M3j pick-block missingno → register item models metas 0–11.
- M3k pick-block duplication → canonical damage 0 `getPickBlock`.
- M3l enchanted pick gives plain spike → `getDescriptionPacket`/`onDataPacket` TE sync.
- M10a side-PNG white seams → CUTOUT layer.
- M10b end-stone placement + bonemeal gate fixes.
- M10d dark horizon at conveyor lip → `isOpaqueCube/isFullCube` false.
- M11 GUI overlap + energy-bar hover tooltip fixes.
- M12 fix rounds 1–9 (display transforms, cursed-earth missingno, infinite ingot craft, no explode warning, Kikoku missingno/hollow/attribute keys, staged fuse animation, stale registration regression, continuous-model revert, LawSword removal).
- M14 fix round 10 (wings never render → re-home to a 1.8.9 render layer).
- M15 fix rounds 11–13 (item transform stacking, `setQuadColored()` tint preservation, held-item roll 170).

---

## H. Unresolved Technical Questions / Assumptions / Risks

- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 1` → `### Remaining issues (M01)` (lines 108–110): "Enderman teleport denial + spawner/cursed-earth exemption need live verification (source explicitly exempts spawners/cursed earth — our CheckSpawn DENY matches vanilla-spawn path only)." (Later claimed user-verified at line 111 — see P/O.)
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Open: tunnel shading report` (line 308) + `## Milestone 3f -- Pixel verdict` (line 378): closed as environmental but "reopen only on same-conditions counter-evidence"; a residual "code bug" branch was reserved.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3e` (line 366): "per-frame brightness (code-proven uniform, now the only unverified-at-runtime link)".
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 31): M16 scope undecided — "User picks before work starts."
- `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (line 46) / `PORTING_STATUS.md` (line 32): the remaining ~450 files are unstarted; breadth of remaining work is only estimated.
- `extrautilities-1.8.9/DEPENDENCIES.md` (lines 5–10): standalone RF behavior is asserted ("voids standing alone", "interoperates when RF mods are present") — not backed by a test statement.
- Deployment/verification risk: every milestone cites a jar SHA plus "Prism copy hash matches" as the deployment check; no dedicated-server test is documented anywhere (all verification is client/in-game).
- `extrautilities-1.8.9/DEPENDENCIES.md` asset manifest is internally duplicated (lines 21–22) — risk of drift between manifest and reality.

---

## I. Architecture Decisions

- Baked block/item JSON models, no TESR, for static axis-aligned geometry; cite `extrautilities-1.8.9/RENDERING.md` → `# Rendering — Magnum Torch` (line 3): "Decision: baked block/item JSON models, no TESR (§11…)". Repeated per module.
- TESR retained only for animation/overlays: enchanted spike glint (`RENDERING.md` → `## Spikes (M3)`), angel-ring wings (`## Angel Ring wings (M14)`).
- Isolated scope, no integration shims except user-ordered embedded RF API: `ARCHITECTURE.md` lines 53–57; `DEPENDENCIES.md` lines 8–12.
- Preserve source behavior/quirks verbatim, including bugs: `PORTING_STATUS.md` line 4 "Source quirks stay unfixed per user decision"; `PORTING_LOG.md` → `## Milestone 2` → `### Preserved quirks (NOT fixed, per §5)`.
- User-ordered deviations override defaults: XU2 spike rendering backport (`PORTING_LOG.md` → `## Milestone 3g`); spike/item "deviations" annotated `// DEVIATION` throughout.
- Re-host removed 1.7.10 systems rather than drop behavior: XU packet/chat → local chat (`PORTING_LOG.md` → M9a item 5, M15 item 7); ISBRH/IItemRenderer → baked geometry (M4, M15); runtime-stitched textures → pre-baked offline (M9b item 4).
- Incremental holder growth: `ExtraUtils` grows each milestone toward the 2034-line source layout (`ARCHITECTURE.md` lines 10–15).
- Process decision: one feature (or user-ordered bundle) per milestone; assistant suggests, user picks (`PORTING_STATUS.md` lines 10–12; `PORTING_LOG.md` handover line 1507–1510).
- EventBus instance registration; item model registration at end of preInit via ModelLoader (`PORTING_LOG.md` → M1 items 14–15).
- Rotation sourced from TE mirrored into a state key via `getActualState` where 1.8.9 baked variants need a key (`PORTING_LOG.md` → M11 item 4; RENDERING → `## Survivalist Generator (M11)`).

---

## J. Testing Procedures and Results

Procedure (as stated, repeated each milestone): `extrautilities-1.8.9/PORTING_LOG.md` → each `### Tests`:
1. `gradlew build` GREEN.
2. Reobf `javap` verification that vanilla overrides are `func_*` (e.g., M1 lines 71–76; M4 lines 492–498; M15 lines 1427–1432), own/Forge-added methods keep dev names.
3. Jar contents inspected for zero test/probe classes.
4. Jar SHA256 recorded + "Prism copy hash matches".
5. In-game user verification checklist (render/behavior/save-load/regression).

Representative results (doc claims):
- M1 (lines 70–80): build GREEN; reobf verified; "In-game verification … PENDING user smoke test" at the time, later "M01 user-verified in game 2026-10-02" (line 111).
- M3 closed (lines 422–426): full checklist listed; "Shading saga closed as environmental (M3c-M3f)".
- M4 (lines 501–504), M5 (552–555), M6 (616–619), M7 (668–671), M8 (718–720), M9 (801–805), M10 (921–924), M11 (1025–1028) — all "User-verified in game" with enumerated checks.
- M12 (line 1242): "In-game verification PENDING user retest of all five fixes + the remaining smoke list".
- M13 (line 1288): "In-game verification PENDING: all 4 states render + name, fill at water, growth ticks, fire/lava/farmland, emptying, both recipes, save/load, full regression."
- M14 (line 1345–1348): "User-verified in game: ring in inventory grants flight, wings render + flap…".
- M15 (line 1439–1443): "In-game verification (user-verified 2026-11-27, all pass): both drums render + craft…".

Testing gaps stated/implied: no automated tests; no dedicated-server test; verification evidence is client log + user observation.

---

## K. Reusable Technical Knowledge

All citations are `extrautilities-1.8.9/PORTING_LOG.md` unless noted; heading given.

General MC 1.8.9:
- `IIcon`/`registerBlockIcons`/`getIcon` replaced by JSON models; only JSON-referenced textures get stitched (`## Milestone 3c`, lines 299–302).
- Render layer must be set (`getBlockLayer()=CUTOUT`) or transparent sprite texels render opaque (`## Milestone 1` item 12; `## Milestone 4` item 3).
- `getBlockState`/`IBlockState`, `BlockPos`, `EnumFacing` replace `world.getBlock`/`ForgeDirection` (`## Milestone 1` item 4).
- New `IInventory` methods required (`getName/hasCustomName/getDisplayName/getField/setField/getFieldCount/clear/removeStackFromSlot`) (`## Milestone 2` item 4).
- `TileEntity.validate()` needs `super.validate()` (`## Milestone 1` item 8; `## Milestone 11` item 1).
- `BlockCompressed` (MapColor ctor) is gone; use plain `Block` (`## Milestone 7` item 1).
- `BlockCompressedPowered` is the only remaining compressed variant (`## Milestone 7` item 1).
- `isBlockNormalCube` still exists (`## Milestone 8` item 2).
- `canPlaceEntityOnSide` → `canBlockBePlaced`; `tryPlaceItemIntoWorld` → `ItemStack.onItemUse`; `destroyBlock` replaces `func_147480_a` (`## Milestone 5` items 2–3).
- `Blocks.fence` split into per-wood variants (`Blocks.oak_fence`) (`## Milestone 6` item 2).
- `EnumParticleTypes` replaces particle strings; `PlaySoundEvent17` → `PlaySoundEvent` (`## Milestone 1` item 6; `## M9a` item 2).
- `spawnRandomCreature` gone → weighted biome-list pick (`## Milestone 10` M10a; `## Milestone 12` item 3).
- `BlockBush.canPlaceBlockAt` demands `canSustainPlant` (`## Milestone 10` M10b fix saga).
- `IPlantable` loses `getPlantMetadata` (`## Milestone 10` M10b).
- `doesContainerItemLeaveCraftingGrid` gone → `getRemainingItems` (`## Milestone 12` item 8).
- `EnumDifficulty` lives in `net.minecraft.world`, not `.util` (`## Milestone 13` → `### Tests`).
- `getExplosionResistance` 6-arg gone → state-sensitive `(World,BlockPos,Entity,Explosion)`; `explosion.exploder` is private (`## Milestone 9` M9b item 3).
- `EntityItem.age` is private with no setter; `setDead()` is operative (`## Milestone 12` item 5).
- `ItemColors`/`BlockColors` tint stage does not exist (`## Milestone 12` fix round 4 / `## Milestone 15` item 2).
- There is NO per-quad diffuse opt-out in 1.8.9 `BakedQuad` (the 1.10.2 flag `XU2` relies on is absent) (`## Milestone 3i`).
- `ItemModelMesher` per-meta cache is checked BEFORE the mesh — registering meta 0 pins the sprite (`## Milestone 12` fix round 4).
- 1.8.9 blends item quads with stock src-alpha in hand and GUI; bake alpha directly (`## Milestone 12` fix round 3).
- `ForgeHooksClient.handleCameraTransforms` applies the perspective map INSTEAD of JSON `display` for `IPerspectiveAwareModel` (`## Milestone 3h`).
- Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)`, requiring roll 170 for asymmetric full blocks (`## Milestone 15` fix round 13, lines 1474–1480; `RENDERING.md` → `## Drum (M15)`).
- `RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor`; use `builder.setQuadColored()`/`IColoredBakedQuad` (ModelDynBucket pattern) (`## Milestone 15` fix round 12).
- Stitched sprites must be square/power-of-two; `rwtemaBlade.png` (18×87) fails the square-sprite stitch (`## Milestone 12` fix round 5/6).
- Baked JSON has no per-layer alpha; bake alpha into PNGs instead (`## Milestone 12` fix rounds 2–3).

General Forge:
- Register event handlers by INSTANCE on `MinecraftForge.EVENT_BUS` (class registration silently fails) (`## Milestone 1` item 14).
- Item models registered at end of preInit via `ModelLoader` (`## Milestone 1` item 15); install dynamic models at `ModelBakeEvent` (`## Milestone 3b`, `## Milestone 15` item 2).
- `ForgeHooks.onPickBlock` matches hotbar by strict `isItemEqual` (item + damage) + tags (`## Milestone 3k`).
- Minimal `SimpleNetworkWrapper` suffices for small packets (`## Milestone 10` M10c; `## Milestone 14` item 2).
- Embedded RF/Capability API allowed when a mod-independent behavior needs energy (`DEPENDENCIES.md` lines 13–16; `## Milestone 11` item 2).
- `RenderPlayerEvent.Specials.Post` is never posted in 1.8.9 forgeSrc; use a render layer (`## Milestone 14` fix round 10).
- `BlockContainer.getRenderType` returns -1 by default → override to 3 or the block is invisible (`## Milestone 10` M10c).
- Reobf `javap` rule: vanilla overrides are `func_*`; Forge-added methods keep dev names (pattern across every `### Tests`).

Version-specific (1.8.9 vs 1.7.10 / 1.10.2 / 1.12.2):
- `builtin/generated` is the equivalent of the 1.7.10 flat billboard item (`RENDERING.md` → `## Chandelier (M6)`).
- `TextureComprBlock` runtime stitch → offline pre-baked PNGs with verbatim math (`## Milestone 9` M9b item 4; `RENDERING.md` → `## Compressed Cobblestone (M9b)`).
- `LiquidColorRegistry` IIcon key → fluid `getStill()` ResourceLocation, same CIELab average (`## Milestone 15` item 3).
- 1.7.10 `IItemMultiTransparency` overlay pass → JSON `layer1` (no per-layer alpha) (`## Milestone 12` fix round 2; `RENDERING.md` → `## Unstable line (M12)`).
- 1.10.2 `BakedQuad` diffuse flag has no 1.8.9 equivalent (`## Milestone 3i`).
- Extra Utilities source asset folder `assets/extrautils/` must be renamed to match lowercased modid `extrautilities` (`## Milestone 1` → `### Fix 2026-10-02`).

Mod-specific:
- XU2 spike construction: thin base slab + 4 single-sided triangular fins, discrete slab shades (0.5/1.0/0.8/0.8/0.6/0.6), continuous fin shade `a2*0.6+b2*0.75+0.25b+c2*0.8` (`## Milestone 3g`).
- XU drum capacities 256,000 mB (iron) / 65,536,000 mB (bedrockium); comparator = `amount*14/capacity` floor + 1 (`## Milestone 15`).
- XU source recipe line refs (e.g., magnum torch `ExtraUtils.java:1749-1755`, drum `1757-1762`) (`## Milestone 1`, `## Milestone 15`).
- XU `ExtraUtils|Rain` / `XU|Flying` PlayerPersisted keys (`## M9a`; `## Milestone 14`).

---

## L. Duplicate Information

- `extrautilities-1.8.9/DEPENDENCIES.md` → `# Dependencies` lines 21–22 repeat verbatim: "1 chandelier PNG; 1 bedrockium block + 1 ingot PNG; 1 timer PNG;" — the same line appears twice.
- Milestone status appears in three places with overlapping content: `PORTING_STATUS.md` `# Porting Status`, `FEATURES.md` `# Feature Parity`, and `PORTING_LOG.md` per-milestone `### Tests`/`## Milestone N closed` sections.
- Artifact facts are repeated in `ARCHITECTURE.md` `# Architecture` and `RENDERING.md` per module (e.g., domain `extrautilities`, layer choices).
- Asset inventory is restated in `DEPENDENCIES.md` (`# Dependencies`) and implied again by `RENDERING.md` per-module texture lists.
- The XU2 spike rendering description appears in both `ARCHITECTURE.md` (lines 29–37) and `RENDERING.md` → `## Spikes (M3)`.

---

## M. Repeated Mistakes

Recurring failure patterns evident across fix rounds (all `extrautilities-1.8.9/PORTING_LOG.md`):
- Incorrect item perspective transforms: M3h (roll 0 vs 170), M12 fix round 1 (missing `display`), M15 fix rounds 11 & 13 (roll/transform). Same root theme three times.
- Baked vertex colours overwritten/ignored by render path: M3i (double-darken), M15 fix round 12 (`setQuadColored`).
- Asset format/stitching constraints: M12 fix round 5/6 (NPOT/non-square sprite).
- Transparent texture trim rendered opaque under SOLID: M4 (fix) and M10a (fix) — same mistake documented twice.
- Registration left inconsistent: M12 fix round 7 (stale `registerItemVariants` left beside new live registration → regression).
- Model registered for meta 0 only when metadata varies: M3j (per-meta item models) and M12 fix round 4 (per-meta cache pinning).

---

## N. Repeated Solutions

- Baked JSON models instead of TESR for static geometry (M1–M11; `RENDERING.md` decisions).
- Bounds-cropped UVs replicating ISBRH `getInterpolatedU(renderMin*16)` — "M4 precedent" reused M10/M11 (`## Milestone 10` M10a, `## Milestone 11` item 3).
- `super.validate()` — "M1 precedent" reused M11 (`## Milestone 11` item 1).
- `ItemBlockMetadata` reuse — M4, M9b, M15 (`## Milestone 9` M9b item 1; `## Milestone 15` item 1).
- Chat printed locally instead of `PacketTempChat` — "M9 precedent" reused M15 (`## Milestone 15` item 7).
- `getDescriptionPacket`/`onDataPacket` TE sync — M3l precedent reused M15 (`## Milestone 15` item 5).
- `ModelBakeEvent` install handler — spike precedent reused Drum (`## Milestone 15` item 2).
- Vanilla hand transforms adopted verbatim (`dandelion.json`) — M6 reused M10b (`RENDERING.md` → `## Ender Lily (M10b)`).
- Pre-baking runtime-generated textures offline — M9b reused M12 (`## Milestone 12` fix round 4).
- Embedded RF API exception — M4 extended to M11 (`ARCHITECTURE.md` lines 53–54).

---

## O. Unverified Assumptions

- "Enderman teleport denial + spawner/cursed-earth exemption need live verification" — `PORTING_LOG.md` → `### Remaining issues (M01)` (lines 108–110); declared verified later at line 111 (see P).
- "`hasTileEntity` always true … Identical in game" — stated as a safe equivalence, later reverted as lower fidelity (`PORTING_LOG.md` → `## Milestone 3` item 3, line 219–222; reverted in `## Milestone 3b` line 285–286).
- "sendUsePacket dropped (server runs the same path; documented)" — `PORTING_LOG.md` → `## Milestone 10` M10b.
- "energy trash can interoperates when RF mods are present, voids standing alone" — `DEPENDENCIES.md` lines 5–7 (no test citation).
- "No Baubles/EE3/TCon/Thaumcraft shims" assumed acceptable isolation — `DEPENDENCIES.md` lines 30–31; `ARCHITECTURE.md` lines 53–57.
- Every "user-verified in game" claim is documentation-asserted; the audit cannot confirm it (rule: never assume completeness from doc claims).
- `## Milestone 3b` explicitly frames equivalence as proven from sources "before shipping (evidence, not assumption)" — i.e., other claims not so framed remain assumption-class (`PORTING_LOG.md` lines 262–263).
- NOT STATED: any formal assumption register; assumptions are scattered inline.

---

## P. Contradictory Statements

Both quotes preserved; NOT resolved.

**P1 — M12/M13 verification status (three-way conflict).**
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 4): "All user-verified in game."
- `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (rows lines 39–44, status column): "committed, unverified".
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 26): "committed unverified per user order, deployed jar `8D76009E…517C89E6`; user-verified (per 2026-11-27 all-milestones confirmation)." (self-contradictory single sentence)
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 12` → `### Tests` (line 1242): "In-game verification PENDING user retest of all five fixes"; `## Milestone 13` → `### Tests` (line 1288): "In-game verification PENDING".
- Context: git commit `e7bba42` message reads "committed unverified per user order"; no later commit marks it verified.

**P2 — Remaining file count.**
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (line 32): "rest of the 484-file source tree (~450 files)".
- `extrautilities-1.8.9/FEATURES.md` → `# Feature Parity` (line 46): "Everything else (~430 files)".
- Context (measured, not doc): `extra utilities 1.7.10 decompiled` contains 527 `.java` files.

**P3 — M3 shading verdict.**
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3f -- Pixel verdict: no defect, experiment reverted` (line 378): "Shading issue CLOSED as environmental".
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3g -- XU2 rendering backport` (line 382): "User rejected the 'no defect' verdict and ordered: backport the spike RENDERING from Extra Utilities 2".

**P4 — Drum third-person roll (within M15).**
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` fix round 12 (line 1464): "Also dropped the third-person 170 roll (the drum is vertically symmetric; the verified reference port uses 0)."
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` fix round 13 (line 1486): "Fix: roll 0 -> 170 in `DrumItemModel.PERSPECTIVE` (vanilla/spike parity)."
- `extrautilities-1.8.9/RENDERING.md` → `## Drum (M15)` (lines 258–261): "That entry carries the vanilla block roll 170 (not 0)".

**P5 — Spike render path within M3.**
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3` item 2 (line 213): "ISBRH + IItemRenderer → TESR-only world (`getRenderType -1`)".
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3b` (line 285): "`getRenderType` → 3".

**P6 — XU network stack "stays unported" vs used.**
- `extrautilities-1.8.9/ARCHITECTURE.md` (lines 22–26): "the XU packet stack stays unported (chat prints locally instead) -- except a minimal `SimpleNetworkWrapper` … the first and only network use."
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 14` item 2 (lines 1315–1316): "XU packet stack -> MessageAngelWings on the port's SimpleNetworkWrapper (trading precedent, second use)". ("first and only" vs "second use".)

**P7 — FEATURES "not ported by design" vs "not started".**
- `extrautilities-1.8.9/FEATURES.md` (line 17): spike sword "excluded, logged | not ported by design".
- `extrautilities-1.8.9/FEATURES.md` (line 46): "Everything else (~430 files) … not started". (Classification boundary between deliberately-excluded and merely-unstarted is asserted inconsistently.)

---

## Q. Outdated / Deprecated Docs

- `extrautilities-1.8.9/RENDERING.md` title `# Rendering — Magnum Torch` is stale; the file covers all milestones through M15.
- `extrautilities-1.8.9/RENDERING.md` → `## Unstable line (M12)` (lines 221–226) still lists LawSword/Kikoku among rendered items, though it notes removal at line 226; `PORTING_LOG.md` → `## Milestone 12` fix round 9 (lines 1236–1241) records LawSword removed entirely.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3` (line 257): "SUPERSEDED before testing: user ordered migration off the TESR to baked chunk models"; `## Milestone 3b`/`## Milestone 3d` explicitly superseded by `## Milestone 3g` (line 380 "supersedes M3b/M3d"). These sections remain in the doc.
- `extrautilities-1.8.9/PORTING_STATUS.md` → `# Porting Status` (lines 15–21): "Suggested next (M7 candidates)… (M8)… (M9)" are historical menus, superseded by M10–M15.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 1` → `### Tests` (line 80): "PENDING user smoke test", superseded by line 111 "M01 user-verified in game 2026-10-02".
- `extrautilities-1.8.9/FEATURES.md` rows 39–44 status "committed, unverified" may be outdated relative to `PORTING_STATUS.md` line 4 (contradiction P1 — not resolved).
- `extrautilities-1.8.9/ARCHITECTURE.md` (lines 14–15) "toward the 2034-line source layout" is a target, not current (line 10 "incremental holder … so far").
- `extrautilities-1.8.9/DEPENDENCIES.md` (lines 21–22) duplicated asset lines and line 30 "No Baubles/EE3/TCon/Thaumcraft shims" predate later additions (RF API embed M4/M11) — manifest partly stale.
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3` item 3 (line 219) "`hasTileEntity` always true" and item 9 (line 240) "TESR binding unconditional" are reverted by `## Milestone 3b` (line 285) — superseded in place.

---

### Executive audit notes (non-heading summary)

- Docs form a consistent chain (ARCHITECTURE/DEPENDENCIES/FEATURES/RENDERING summarize; PORTING_LOG is authority; PORTING_STATUS is the board).
- Only six prose docs exist in the port tree; reference trees hold no prose docs (one placeholder `.txt`).
- Biggest integrity issue: M12/M13 verification status is contradictory across FEATURES.md vs PORTING_STATUS.md vs PORTING_LOG.md (P1).
- Counts disagree (430 vs ~450 vs 484) (P2).
- M3 shading, drum roll, and spike render-path histories contain internally contradictory intermediate statements (P3–P5).
- Every status is documentation-asserted; no automated test, no dedicated-server test, and no current open-issue register exist.
