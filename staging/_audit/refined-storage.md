# Refined Storage Port Documentation Audit

Read-only audit. No existing file was modified. All paths below are relative to
`C:\Users\wassi\Desktop\minecraft mods\` unless stated otherwise.

Two **competing / parallel** porting efforts exist, each with its own documentation set:

- **TREE A** — root `refined storage\` — source **Refined Storage 0.7.19 on MC 1.9.4** → target **MC 1.8.9**.
- **TREE B** — root `refined storage porting project\` — source **Refined Storage 1.4.21 (mod) on MC 1.11.2** → target **MC 1.8.9**.

They are NOT duplicates of each other: different upstream source versions, different file/asset counts,
different status, and different claims. They must be reported separately wherever status is concerned.

---

## A. Document Inventory Table

Sizes are bytes / approximate line count. "Purpose" uses the requested classification vocabulary.

### TREE A — `refined storage\`

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
|---|---|---|---|
| `refined storage\refined storage 1.8.9\PORTING_STATUS.md` | status | 2,125 B / 18 ln | Milestone checklist M00–M10; asserts "Port complete". |
| `refined storage\refined storage 1.8.9\PORTING_LOG.md` | log | 22,958 B / 140 ln | Per-milestone port log, incompatibility register, fixes, SHA256s. Largest Tree A doc. |
| `refined storage\refined storage 1.8.9\ARCHITECTURE.md` | architecture | 1,557 B / 13 ln | Source-preserved architecture + 1.8.9 adaptation rule. |
| `refined storage\refined storage 1.8.9\FEATURES.md` | features | 933 B / 13 ln | Parity table vs 0.7.19; claims "COMPLETE, user-verified". |
| `refined storage\refined storage 1.8.9\DEPENDENCIES.md` | reference | 875 B / 6 ln | Required/optional deps for 1.8.9 port. |
| `refined storage\refined storage 1.8.9\RENDERING.md` | architecture | 2,611 B / 39 ln | Rendering strategy + flat-item display fix rule. |
| `refined storage\refined storage 1.8.9\LICENSE.md` | license/noise | 1,111 B / 20 ln | MIT. Non-documentation noise. |
| `refined storage\refined storage 1.9.4\CHANGELOG.md` | reference/noise | 12,542 B / 326 ln | Upstream 0.7.19 changelog (top entry 0.7.19). Upstream noise. |
| `refined storage\refined storage 1.9.4\README.md` | reference/noise | 443 B / 7 ln | Upstream readme. Noise. |
| `refined storage\refined storage 1.9.4\CREDITS.md` | license/noise | 170 B / 8 ln | Upstream credits. Noise. |
| `refined storage\refined storage 1.9.4\LICENSE.md` | license/noise | 1,111 B / 20 ln | MIT. Noise. (Byte-identical to the 1.8.9 LICENSE.md.) |
| `refined storage\RedstoneFlux-API-1.8-master\README.md` | reference/noise | 572 B / 10 ln | Third-party RF API readme. Noise. |
| `refined storage\RedstoneFlux-API-1.8-master\LICENSE - LGPLv3.txt` | license/noise | 7,651 B / 128 ln | LGPLv3. Noise. |

### TREE B — `refined storage porting project\`

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
|---|---|---|---|
| `refined storage porting project\PORTING\PORTING_STATUS.md` | status | 20,366 B / ~255 ln | Slice-by-slice status + "Known bugs / deferred" + "Not started". Title: "Slice 5 HANDOFF". |
| `refined storage porting project\PORTING\PORTING_LOG.md` | log | 20,284 B / ~257 ln | Slice 1/2/3+4/5 log, failure modes, handoff. |
| `refined storage porting project\PORTING\STATE.md` | handoff / status | 7,878 B / ~84 ln | Mission, current phase, session handoff, gate status, top-5 risks. |
| `refined storage porting project\PORTING\FEATURE_LEDGER.md` | features / plan | 13,904 B / ~101 ln | Phase-1 inventory: every class mapped to rows L0–L9 with risk/strategy. |
| `refined storage porting project\PORTING\API_DELTA.md` | architecture / evidence | 8,319 B / ~68 ln | Phase-2 class- and method-level API delta (206 imports). |
| `refined storage porting project\PORTING\ASSUMPTIONS.md` | assumptions | 3,312 B / ~29 ln | Mission params + 7 open blocking questions. |
| `refined storage porting project\PORTING\PORT_PLAN.md` | plan | 3,477 B / ~32 ln | Slice plan v1 with acceptance criteria. |
| `refined storage porting project\PORTING\TEST_MATRIX.md` | testing | 2,523 B / ~23 ln | Ledger row → verification + side. |
| `refined storage porting project\PORTING\RENDERING.md` | architecture | 1,513 B / ~20 ln | Slice-1 shell strategy, Slice-5 implementation. |
| `refined storage porting project\PORTING\FEATURES.md` | features | 1,469 B / ~18 ln | Status key CODE/BOOT/PLAY/DROP table. |
| `refined storage porting project\PORTING\ARCHITECTURE.md` | architecture | 1,992 B / ~24 ln | 9 adaptation points (registration, BlockState, energy, fluids, sync…). |
| `refined storage porting project\PORTING\DEPENDENCIES.md` | reference | 1,261 B / ~15 ln | Dep table incl. JEI restored, RF embedded. |
| `refined storage porting project\PORTING\evidence\source-imports.txt` | evidence | 10,834 B / 206 ln | Raw list of MC/Forge imports from source (206 lines). |
| `refined storage porting project\PORTING\evidence\missing-classes.txt` | evidence | 2,171 B / 49 ln | Imports with no 1.8.9 equivalent. |
| `refined storage porting project\PORTING\evidence\server-boot.txt` | evidence | 493 B / 7 ln | Server boot log excerpt (Forge 11.15.1.2318). |
| `refined storage porting project\PORTING\evidence\client-load.txt` | evidence | 604 B / 10 ln | Client-load timing excerpt. |
| `refined storage porting project\PORTING\evidence\build-proof.log` | evidence | 1,502 B / ~44 ln | Phase-0 empty-mod BUILD SUCCESSFUL (ForgeGradle 2.1.3). |
| `refined storage porting project\PORTING\evidence\slice1-jar.sha256` | evidence | 66 B | Referenced by STATE.md. Not prose. (Also screenshot PNGs `client-menu.png`, `client-menu-window.png`, and `slice2-jar.sha256`, `slice3-4ab-jar.sha256` in this dir.) |
| `refined storage porting project\refinedstorage-1.8.9\errlist.txt` | bug-list / evidence | 10,768 B / 81 ln | Raw javac error list (compile failures; e.g. `ItemStack.isEmpty()`, `FluidContainerRegistry`, `NONEXISTENT`). |
| `refined storage porting project\refinedstorage-1.8.9\README.txt` | license/noise | 3,028 B / 42 ln | Forge MDK "Source installation information for modders". Noise. |
| `refined storage porting project\refinedstorage-1.8.9\forge-1.8.9-11.15.1.2318-1.8.9-changelog.txt` | license/noise | 585,506 B / 10,165 ln | Upstream Forge changelog. Noise. |
| `refined storage porting project\refinedstorage-1.8.9\LICENSE-fml.txt`, `CREDITS-fml.txt`, `MinecraftForge-License.txt`, `MinecraftForge-Credits.txt`, `Paulscode IBXM Library License.txt`, `Paulscode SoundSystem CodecIBXM License.txt` | license/noise | various | Upstream Forge/MDK licenses and credits. Noise. |
| `refined storage porting project\refinedstorage-1.8.9\build1.log`–`build5.log`, `build-proof.log`, `compile1.log`–`compile28.log`, `setupDecomp.log` | log / evidence | ~20–48 KB each | Gradle build/compile logs (compile1–compile28 trend toward fewer errors). Build evidence, not prose docs. |
| `refined storage porting project\refinedstorage 1.11.2\CHANGELOG.md` | reference/noise | 51,265 B / ~988 ln | Upstream 1.11.2 changelog (top entry 1.4.20). Noise. |
| `refined storage porting project\refinedstorage 1.11.2\README.md` | reference/noise | 881 B / 7 ln | Upstream readme. Noise. |
| `refined storage porting project\refinedstorage 1.11.2\LICENSE.md` | license/noise | 1,111 B / 20 ln | MIT. Noise. |
| `refined storage porting project\refinedstorage 1.11.2\.github\ISSUE_TEMPLATE.md` | reference/noise | 374 B / 15 ln | Upstream GitHub issue template. Noise. |
| `refined storage porting project\RedstoneFlux-API-1.8-master\README.md`, `LICENSE - LGPLv3.txt` | reference/noise, license/noise | 572 B, 7,651 B | Third-party RF API readme + LGPLv3. Noise (byte-identical to Tree A copies). |

**Non-documentation noise excluded (per instruction):** all `LICENSE*`, `CREDITS*`, upstream Forge changelog
(`forge-1.8.9-11.15.1.2318-1.8.9-changelog.txt`), MDK `README.txt`, the `.github` issue template,
`RedstoneFlux-API-1.8-master/README.md` + LGPLv3 text, the `Paulscode*` license texts, and all `.java`/`.json`/`.lang`/`.png`/`.gradle` source.
**Texture placeholder `.txt`:** none found in either tree.
**Build/`build/`, `.gradle/`, `run/`, `out/`, `bin/`:** ignored as instructed (except top-level build/compile `.log` evidence, listed above).

---

## B. Mod Facts

| Field | TREE A (`refined storage\`) | TREE B (`refined storage porting project\`) |
|---|---|---|
| Mod name | Refined Storage | Refined Storage |
| Original MC version (source) | **MC 1.9.4** | **MC 1.11.2** |
| Target MC version | **MC 1.8.9** | **MC 1.8.9** |
| Upstream source version | **0.7.19** (mod) | **1.4.21** (mod) |
| Target toolchain | Forge 11.15.1.2318, stable_22, FG 2.1, Gradle 2.7, JDK 8 | Forge 11.15.1.2318, stable_22, FG 2.1, Gradle 2.7, JDK 8 |
| Source toolchain | Forge 12.17.0.1969, snapshot_20160518, FG 2.2 | Forge 13.20.0.2315, snapshot_20170609, FG 2.2-SNAPSHOT |

Evidence for source/target versions:
- TREE A — `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `# PORTING_LOG — Refined Storage 0.7.19 (1.9.4 → 1.8.9)`:
  "Source: `refined storage 1.9.4` (READ-ONLY, Forge 12.17.0.1969, snapshot_20160518, FG 2.2)." and
  "Target: `refined storage 1.8.9` (Forge 11.15.1.2318-1.8.9, stable_22, FG 2.1, Gradle 2.7, JDK 8)."
  `refined storage\refined storage 1.8.9\DEPENDENCIES.md`, heading `# DEPENDENCIES — 1.8.9 port`:
  "Required: Minecraft 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, ForgeGradle 2.1, Gradle 2.7."
- TREE B — `refined storage porting project\PORTING\STATE.md`, heading `## Mission`:
  "MOD: Refined Storage, MOD_ID `refinedstorage`, source version 1.4.21 on MC 1.11.2 (Forge 13.20.0.2315, mappings snapshot_20170609)" and
  "Target: MC 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, ForgeGradle 2.1, Gradle 2.7".
  `refined storage porting project\PORTING\ASSUMPTIONS.md`, heading `## Mission parameters (filled from repo where possible)`:
  "SOURCE_VERSION (A) | 1.11.2 (mod 1.4.21, Forge 13.20.0.2315, mappings snapshot_20170609)".
  Note: the 1.11.2 upstream `CHANGELOG.md` top entry is `### 1.4.20`; no `1.4.21` heading exists (see §O).

### Current PORT STATUS — exact quotes

**TREE A — claims COMPLETE.**
- `refined storage\refined storage 1.8.9\PORTING_STATUS.md`, heading `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`:
  > "Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers."
  > "Excluded: MFR DeepStorageUnit only (user). Dead source class ContainerDummy omitted (verified unreferenced)."
  > "Blocked: none."
  > "Git: pushed to https://github.com/Wasad12/RefinedStorage-1.8.9 (master)."
- `refined storage\refined storage 1.8.9\FEATURES.md`, heading `# FEATURES — parity vs 0.7.19 (COMPLETE, user-verified)` (table rows all "ported, tested").
- However, multiple `PORTING_STATUS.md` milestone lines say only "build GREEN, deployed, **gameplay test pending**" (e.g. `[x] M03`, `M04`, `M06`, `M07`, `M09`, `M10`). Only `M01` ("user-tested PASS"), `M02` ("user smoke PASS"), `M05` ("user-tested"), `M08` ("user-verified") are marked user-verified. This is an internal tension (see §P).

**TREE B — claims IN PROGRESS.**
- `refined storage porting project\PORTING\STATE.md`, heading `## Current phase`:
  > "**Phase 4, Slice 5 IN PROGRESS (built + deployed mapped, awaiting user Prism test).**"
- `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `# PORTING_STATUS.md (updated 2026-10-09, Slice 5 HANDOFF — uncommitted tree, drive disks unverified)`:
  > "DRIVE DISKS STILL UNCONFIRMED (user: still invisible in daylight)."
  > "## Not started - Slice 5 (meshes/TESR/tinting), Slice 6 (events/keybind/polish/packaging); Phase 5 verification; Phase 6 packaging; FINAL_REPORT."
- `refined storage porting project\PORTING\FEATURES.md`, heading `# FEATURES.md — parity/status (Slice 1)`: only "CODE+BOOT+PLAY" for blocks/items/meta/containers; autocrafting, solderer, energy, fluids, events/security/redstone/wrench are only "CODE".

---

## C. Implemented Subsystems

Citations are doc path + heading.

### TREE A (0.7.19 → 1.8.9)
- `PORTING_STATUS.md` (heading `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`) lists M01–M10 done. Per `PORTING_LOG.md`:
  - Foundation: `block/BlockBase`, casing/quartz blocks+items, `item/ItemBase`, `TileBase`, registries, recipes, models (`## M01 — Foundation + simple blocks/items`).
  - Network foundation: `api/*` (17 files), `tile/config/*`, `cofh/api/*` RF vendored (`## M02 — Network foundation`).
  - Controller core: slaves, controller/grid/relay, backend, containers, 4 messages (`## M03 — Controller network core`).
  - Cable + crafter/transmitter blocks (`## M04 — Cable + crafter/transmitter blocks`).
  - Grid behavior + 7 messages + Grid/crafting-settings GUIs (`## M05 — Grid behavior + messages + Grid GUI`).
  - Remaining 11 machines + items + solderer registry + 13 GUIs + full GuiHandler (`## M06 — Remaining machines + GUIs + full GuiHandler`).
  - JEI support (`## M07 — JEI support`).
  - ProcessingPatternEncoder + parity audit (`## M08 — ProcessingPatternEncoder + final regression`).
  - Storage Drawers compat (`## M09 — Storage Drawers compat`).
  - 1.2.x monitor rework + crafting preview (`## M10 — 1.2.x monitor rework + crafting preview`).
- `ARCHITECTURE.md` heading `# ARCHITECTURE — Refined Storage 0.7.19 (source, preserved)`: entry `RefinedStorage` @Mod → proxies; `RefinedStorageBlocks` (20), `RefinedStorageItems` (10); 18 TEs; `SimpleNetworkWrapper` messages; `GuiHandler` + `RefinedStorageGui` IDs 0–16; JEI plugin.

### TREE B (1.11.2 → 1.8.9)
- `PORTING_STATUS.md` heading `## Completed`:
  - "Phase 0 preflight", "Phase 1 ledger (all 497 classes + resources in rows L0–L9)", "Phase 2 class-level API delta (206 imports mapped)", "Phase 3 plan + test matrix (user-approved)".
  - "Slice 1: scaffold + foundation — builds GREEN, reobf verified, dev server boots, deployed to Prism (hash-verified). User-approved."
  - "Slice 2: blocks/items/assets" (user-verified + committed).
  - "## Completed (slices 3+4a+4b combined)" — tiles/sync, containers/GUIs/recipes/storage, "USER-VERIFIED in Prism ... and COMMITTED".
  - "JEI SUPPORT (NEW SCOPE)" ported all 9 integration files.
- `STATE.md` heading `## Current phase`: "Slices 3+4a+4b COMMITTED (3ae973e). Slice 5+energy+JEI COMMITTED (74194a5)."
- Per `PORTING_LOG.md`: energy decoupled (`EnergyStorageAdv`), RF bridge, fluids via classic `IFluidHandler`, `TileData` sync shim, containers/GUIs, 30 packets, JEI soft-dep, and Slice-5 render work (TRSR baked models, smart models, TESR fullbright).

---

## D. Completed Milestones

### TREE A
- `PORTING_STATUS.md`: all of M00–M10 marked `[x]`. M00 build GREEN/artifact verified; M01 user-tested PASS; M02 user smoke PASS; M03–M04, M06, M07, M09, M10 "build GREEN, deployed, gameplay test pending"; M05 user-tested; M08 user-verified.
- `PORTING_LOG.md` `## M08 — ProcessingPatternEncoder + final regression`: "Full 0.7.19 set now registered." Parity audit counts "20 blocks, 10 items, 18 TEs, 17 messages, 17 GUI IDs, 218 classes."

### TREE B
- `PORTING_STATUS.md` `## Completed`: Phase 0–3, Slice 1, Slice 2, slices 3+4a+4b, JEI support.
- `STATE.md` `## Current phase`: Slice 5 + energy + JEI committed as `74194a5`; prior combined slice committed as `c8f39a9`/`3ae973e`.
- `PORTING_STATUS.md` `## In progress`: Slice 5 sub-fixes deployed (RF skew, disk-NBT sync, drive re-render, RF sink) — each described as deployed/hash-verified but with user retest pending.

---

## E. Remaining / Incomplete Milestones

### TREE A
- `PORTING_STATUS.md`: "Blocked: none." No milestone is listed as remaining; only "gameplay test pending" annotations remain for M03/M04/M06/M07/M09/M10. MFR DeepStorageUnit "Excluded per user". So, per the docs, nothing remains — but several gameplay verifications are explicitly not done (see §O/§P).

### TREE B
- `PORTING_STATUS.md` heading `## Not started`:
  > "Slice 5 (meshes/TESR/tinting), Slice 6 (events/keybind/polish/packaging); Phase 5 verification; Phase 6 packaging; FINAL_REPORT."
- `STATE.md` heading `## Next action` / session handoff: "Next: resolve drive disks, then commit Slice 5, then Slice 6."
- `PORT_PLAN.md` heading `## Slice 6 — Events/keybind + worldgen check + polish/docs/packaging`: still to do, including `FINAL_REPORT`.
- `PORTING_STATUS.md` heading `## Known bugs / deferred`: 8 open items (see §F).

---

## F. Known Bugs / Known Issues (exact quote + path + heading)

### TREE B — `PORTING_STATUS.md`, heading `## Known bugs / deferred (all tracked, none silent)`
1. > "Render composition degraded to pass-through shells (disks/pattern/portable/TRSR, item color handlers, mesh definitions, model bake wrapping) — Slice 5."
2. > "Reader/writer IFluidHandler exposure DONE 2026-10-08 (TileReader/TileWriter implement IFluidHandler → channel tankReader/tankWriter) — pending in-game fluid IO test."
3. > "Upgrade-slot stack limits need 1.8.9 Slot-behavior verification — Slice 4b."
4. > "`keyHandled` field re-declared (1.11 GuiContainer origin) — verify grid search behavior, Slice 4b."
5. > "Durability-bar color is vanilla default (no getRGBDurabilityForDisplay) — Slice 5."
6. > "Pattern/security-card/wireless connected-state model variants — Slice 5."
7. > "Reader/writer energy channels removed with ForgeEnergy bridge — by design (L7.4)."
8. > "StorageDrawers drawer specialization dropped (generic IItemHandler path covers drawers) — by design."

### TREE B — other open bug statements
- `PORTING_STATUS.md`, heading `# PORTING_STATUS.md (updated 2026-10-09, Slice 5 HANDOFF — uncommitted tree, drive disks unverified)` and `## In progress`:
  > "DRIVE DISKS STILL UNCONFIRMED (user: still invisible in daylight)."
  > "TREE IS DIRTY (15 java + 2 json, uncommitted since c8f39a9) — do NOT commit with TEMP RS-DIAG logging present (BakedModelDiskDrive)."
- `PORTING_LOG.md`, heading `### Failure modes hit (for the record)` (Slice 5):
  > "1.8.9 IModel.bake returns IFlexibleBakedModel (not IBakedModel) — initial edit broke the override"
  > "Missing ModelBakery.registerItemVariants for mesh MRLs = missingno"
- `refinedstorage-1.8.9\errlist.txt` (heading: none; raw list): compile errors such as `ItemCore.java:19: error`, `ItemFluidStoragePart.java:21: error: cannot find symbol :: symbol: class List`, `ItemFluidStorageDisk.java:58: ... FluidContainerRegistry`. (Historical; a later build succeeded — see §J.)

### TREE A — known issues / non-bugs
- `PORTING_STATUS.md` heading `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`:
  > "Blocked: none. Known non-bugs: processor-gated recipes need solderer progression (by design); crafting_upgrade ModelBakery quirk (source-faithful); JEI search sync needs JEI installed (falls back cleanly)."
- No dedicated "Known bugs" section exists in TREE A (NOT STATED beyond the "known non-bugs" line).

---

## G. Previously Solved Problems (exact quote + path + heading)

### TREE A — `PORTING_LOG.md`
- Heading `## M01 fix — flat-item held transforms (DONE, user-reported, awaiting retest)`:
  > "Symptom (screenshots): silicon + quartz enriched iron held flat/oversized in third person."
  > "Fix: same `display` block added to `models/item/silicon.json`, `models/item/quartz_enriched_iron.json`; rule recorded in RENDERING.md for all future flat items."
- Heading `## M04 fix — missing CABLE registration (MY bug, user-reported crash, FIXED)`:
  > "Symptom: startup NPE `ModelLoader.setCustomModelResourceLocation (ModelLoader.java:1078)` ← `ClientProxy.preInit:60`"
  > "Fix: one line — `registerBlock(RefinedStorageBlocks.CABLE)`."
- Heading `## M05 fix — missing gui textures (MY bug, user-reported missingno, FIXED)`:
  > "Cause: multi-source `Copy-Item` to non-existent `textures/gui/` silently misplaced files"
  > "Fix: removed stray file, created dir, copied grid/crafting_grid/pattern_grid/crafting_settings PNGs individually + verified each."

### TREE B — `PORTING_STATUS.md` / `PORTING_LOG.md`
- `PORTING_STATUS.md` `## In progress`, heading `RF SKEW FIX 2026-10-09`:
  > "repeated FATAL NoSuchMethodError EnergyStorageAdv.setCapacity(I)V from TileController.readUpdate ... AA ships NEWER cofh RF API (1.8.9R1.2.0B1, wins classpath alphabetically) which REMOVED setCapacity(int)... Fix: EnergyStorageAdv decoupled from cofh entirely".
- `PORTING_STATUS.md` `## In progress`, heading `DISK-NBT SYNC FIX 2026-10-09`:
  > "1.8.9 chunk packets carry only writeToNBT ... has no update-tag mechanism ... Fix: TileDiskDrive/TileDiskManipulator now persist freshly-computed disk-state in write() and read it back in read()".
- `PORTING_STATUS.md` `## In progress`, heading `DRIVE RENDER FIX 2026-10-09`:
  > "1.8.9's S35 handler applies tile data but NEVER re-renders ... Fix: TileBase.onDataPacket now requests markBlockRangeForRenderUpdate".
- `PORTING_STATUS.md` `## In progress`, heading `ROOT CAUSE + FIX 2026-10-09`:
  > "ctor trans proved the bug — south (0,1,1) not (1,0,1) ... The Y rotation was passed as X ... Fixed both quatFromYXZ call sites in BakedModelTRSR".
- `PORTING_STATUS.md` `## In progress`, heading `RF SINK FIX 2026-10-09`:
  > "hierarchy inversion between embedded RF 1.7.10R1.0.2 ... and AA's 1.8.9R1.2.0B1 which wins the classpath ... Fix: TileController + TilePortableGrid now declare IEnergyHandler, IEnergyReceiver AND IEnergyProvider".
- `PORTING_STATUS.md` `## In progress`, heading `E/W SWAP REVERTED 2026-10-09`:
  > "user: swap build 'not fixed at all' ... the sign-flip hypothesis is rejected and reverted."
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `DISK MANIPULATOR FREEZE FIX 2026-10-08`:
  > "root cause = SlotFilterType passed null to SlotItemHandler super + overrode only getItemHandler(), which is VIRTUAL on 1.11 but a dead override on 1.8.9 ... NPE on first slot touch ... Fix: pass live inventory to super + override getStack/putStack/isItemValid/decrStackSize/getItemStackLimit".
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `EXTERNAL STORAGE NPE FIX 2026-10-08`:
  > "server-tick crash, NPE StorageItemItemHandler.getStacks:52 ... Fix: skip null/empty slots".
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `GRID SHIFT-PULL FIX 2026-10-08`:
  > "1.8.9 Forge only REGISTERS that capability, never attaches it to players ... Fixed in ItemGridHandler + ItemGridHandlerPortable by wrapping explicitly: new PlayerMainInvWrapper(player.inventory)".
- `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`, heading `DISK IN-HAND FIX 2026-10-08`:
  > "all 54 item models are builtin/generated with NO display section, so 1.8.9 applies identity hand transforms ... Added the exact vanilla display block to all 54 item models".
- `PORTING_LOG.md`, heading `## Slice 5 continued - smart-path root cause + session handoff (2026-10-09)`, heading `CUSTOM LOADER NEVER FIRED (proven end-to-end)`:
  > "1.8.9 ForgeBlockStateV1.getBlockLocation prepends 'block/' ... Old accepts() never matched -> silent vanilla fallback ... Fix: blockstates point at 'disk_drive_smart' / 'disk_manipulator_smart'".
  > "StackOverflowError at dev-client bake right after the first accepts() fix ... Fixed by the _smart split".

---

## H. Unresolved Technical Questions / Assumptions / Risks

### TREE B
- `ASSUMPTIONS.md`, heading `## Open blocking questions for user` (7 items, incl.):
  > "1. SCOPE: full parity vs explicit feature list?"
  > "3. SAVE COMPAT: must 1.11.2 worlds load? (assumed no)"
  > "6. Permission basis: 'I am the author' / 'I have written permission' / relying on MIT license?"
  > "7. Integrations for 1.8.9: JEI / Tesla / MCMultiPart / OpenComputers — keep as soft-deps where 1.8.9 builds exist, else stub?"
- `STATE.md`, heading `## Top 5 risks (preliminary)`:
  1. "**Capabilities** — ... Whether Forge 11.15.1.2318 has the capability API is UNVERIFIED". (The document's own later API_DELTA.md resolved this — see §P.)
  2. "**1.11-isms everywhere**". 3. "**Tesla integration**". 4. "**MCMultiPart + OpenComputers**". 5. "**Registration/lifecycle**".
- `FEATURE_LEDGER.md`, heading `## Top 5 risks (updated)`: energy re-architecture; capability split; GUI/container density; baked-model pipeline; metadata/state budget.
- `PORTING_STATUS.md` `## In progress`, heading `DRIVE DISKS STILL UNCONFIRMED`:
  > "(a) user never confirmed testing the deployed jar — no RS-DIAG lines ever received, so treat 'still broken' reports as possibly stale-jar ...; (b) if confirmed-current AND still invisible, check RS-DIAG ctor line ... and handleBlockState lines".
- `PORTING_STATUS.md` heading `# PORTING_STATUS...` and `STATE.md` `## Session handoff`: open questions on drive rendering, client disk-state, jar freshness, and "daylight-vs-night question open".
- `PORTING_LOG.md`, heading `### Failure modes hit` (Slice 5): unresolved note "If the drive faces the wrong way in-game, revisit here first."

### TREE A
- `PORTING_STATUS.md` heading `# PORTING_STATUS...`: "Blocked: none." No open technical questions are listed. (NOT STATED.)
- `PORTING_LOG.md` heading `## Incompatibility register (global, from source inspection)`: items 2, 3, 5, 7 are marked "pending"/"verify per-feature" (e.g. "`BlockPistonBase.getFacingFromEntity`, `InventoryHelper.spawnItemStack`, `SPacketUpdateTileEntity` packet names — verify per-feature against 1.8.9 sources"). Their final resolution is not recorded.

---

## I. Architecture Decisions

### TREE A — `ARCHITECTURE.md`, heading `# ARCHITECTURE — Refined Storage 0.7.19 (source, preserved)`
- Entry: `RefinedStorage` (@Mod) → `CommonProxy`/`ClientProxy`/`ServerProxy`.
- "1.8.9 adaptation rule: preserve all of the above; smallest mechanical change only (see PORTING_LOG)."
- `PORTING_LOG.md`, heading `## Incompatibility register`: classifications MECHANICAL / STRUCTURAL / RENDERING / FEATURE-LOSS; RF "kept (core, not dropped)"; JEI/Drawers/MFR initially dropped then reversed per user (M07/M09).

### TREE B — `ARCHITECTURE.md`, heading `# ARCHITECTURE.md — adaptations (Slice 1)`
- 1. Registration: "`setRegistryName` gone → `BlockBase/ItemBase/ItemBlockBase.getName()` passed explicitly to `GameRegistry.registerBlock(block, null, name)` … Mod-id prefixing by GameRegistry keeps names stable."
- 2. BlockState: "`BlockStateContainer.Builder` gone → `getStateProperties()` list accumulation"; disk drive/manipulator use `ExtendedBlockState` with mod-local `PropertyObject`.
- 3. Energy: "no `CapabilityEnergy` → `energy.EnergyStorageAdv` … + RF 1.8 `IEnergyHandler` (tiles) / `IEnergyContainerItem` (items); Tesla/ForgeEnergy bridges deleted."
- 4. Fluids: "no fluid capabilities → classic side-aware `IFluidHandler`".
- 5. Sync: "vanilla `DataSerializer(s)` gone → mod-local `tile.data` interfaces + impls (same wire encoding)."
- 6. Containers: "`PlayerContainerEvent` gone → open hooked in `GuiHandler.getServerGuiElement`, close in `ContainerBase.onContainerClosed`; tick listener on FML+Forge buses (FIX: TickEvent is FML-bus-only)."
- 7–9. Items/text/rendering collapses; rendering "pass-through shells; restore in Slice 5".
- `STATE.md`, heading `## Decisions 2026-10-05 (plan gate)`: "Energy: OPTION A (mod-local storage + RF API 1.8 bridge)."
- `API_DELTA.md`, heading `## C4. NO EQUIVALENT resolutions (design commitments)`: table of substitutes (EnumHand→main-hand only; ItemOverrideList→ItemMeshDefinition/ISmartItemModel; ItemColors→getColorFromItemStack; capability energy/fluid→RF + IFluidHandler sides; PlayerContainerEvent.Open→IGuiHandler hook; DataSerializers→mod-local; KeyConflictContext.GUI→plain binding; Comparer→mod-local tri-state).

---

## J. Testing Procedures and Results

### Procedures
- TREE B — `TEST_MATRIX.md`, heading `# TEST_MATRIX.md — v1 (every ledger row → verification + side)`: per-ledger-row verification (build GREEN, server boot log, Prism deploy + F3 mod list, place/break/interact, meta round-trip, charge/discharge, tick/save/load, capability IO, NBT spot-checks, packets reconnect cycles, render N-view sign-off, asset linter, Phase 5 gates). Legend: `"user" = you test in the Prism instance I deploy to`.
  - `L8.1 asset linter`: "Script: registered blocks/items/variants → blockstate+model+texture+lang exist".
  - `Phase 5 gates`: "clean build; survival+creative; dedicated server (no client classes); MP 1–2 clients; persistence; log audit; release-jar in real Forge 1.8.9; regression re-run".
- TREE A — testing is described inline in `PORTING_LOG.md` (each milestone: `gradlew build --offline`, reobf javap check, jar SHA256, "Prism copy hash matches", user test status).

### Results (evidence)
- TREE B — `evidence\server-boot.txt`: "[14:25:45] [main/INFO] [FML/]: Forge Mod Loader version 11.15.1.2318 for Minecraft 1.8.9 loading".
  `evidence\client-load.txt`: "Bar Finished: Loading took 20.835s" (plus texture/reload bars).
  `evidence\build-proof.log`: "BUILD SUCCESSFUL / Total time: 16.382 secs" on ForgeGradle 2.1.3.
  `STATE.md` `## Last passed gate`: "Phase 0: PASSED 2026-10-05 ... Dedicated server boots (`Done (18.613s)`, evidence/server-boot.txt). Client loads fully (22.2s load, atlas+sound, evidence/client-load.txt) and **user visually verified it running**".
  `STATE.md` `## Slice 1 evidence`: "`gradlew build` GREEN ... jar 595 classes"; `## Slice 2 evidence`: "Prism deploy ... SHA256 match True"; user-verified "all blocks placeable, all items in creative tab, no missingno".
  Numerous user-verified results in `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)` (filter GUIs open, external storage, grid shift-click both ways, disks in hand).
- TREE A — `PORTING_LOG.md` per-milestone: build GREEN + SHA256 + "Prism copy hash matches". `PORTING_STATUS.md`: "user-tested PASS" for M01, "user smoke PASS" M02, "user-tested" M05, "user-verified" M08.
- TREE B — `errlist.txt` shows an earlier failing compile; the later `build-proof.log` and status docs report GREEN. The transition is documented as resolved (see §G, §M).

**Caveat (per audit rules):** Several TREE A milestones and most TREE B gameplay behaviors are documented as "pending" / "CODE" only; the docs' completeness claims are not proof of working gameplay.

---

## K. Reusable Technical Knowledge

Every entry cites source path + heading.

### General MC 1.8.9
1. **Flat item hand transforms need an explicit `display` block.** 1.8.9 `builtin/generated` does NOT carry the implicit hand transforms that 1.9's `item/generated` carries. Vanilla 1.8.9 `assets/minecraft/models/item/iron_ingot.json` uses parent `builtin/generated` + explicit display: thirdperson rotation `[-90,0,0]` translation `[0,1,-3]` scale `0.55`; firstperson rotation `[0,-135,25]` translation `[0,4,2]` scale `1.7`.
   - `refined storage\refined storage 1.8.9\RENDERING.md`, heading `## Flat items (M01 fix, user-reported)`.
   - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M01 fix — flat-item held transforms` (cites vanilla `iron_ingot.json`).
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DISK IN-HAND FIX 2026-10-08` (same transform block; cites `paper/diamond`).
2. **1.8.9 `BlockModel` forbids `parent` + `elements` together** → `JsonParseException: BlockModel requires either elements or parent, found both`.
   - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### What was done` (Slice 2).
3. **Forge 1.8.9 bakes forge-blockstate variants under alphabetically-sorted keys; `ModelResourceLocation` matching is string-exact**, so mesh/wrap strings must be alphabetical.
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `MESH LESSON 2026-10-09`; also `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 5).
4. **`IModel.bake` on 1.8.9 returns `IFlexibleBakedModel`, not `IBakedModel`.**
   - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### Failure modes hit (for the record)` (Slice 5).
5. **`ModelBakery.registerItemVariants` is REQUIRED for every mesh-returnable MRL, else missingno.**
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `MESH LESSON 2026-10-09`.
6. **A custom `StateMap` suppresses the blockstate `inventory` variant, leaving items missingno.**
   - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### What was done` (Slice 2).
7. **Chunk packets on 1.8.9 carry only `writeToNBT`; there is no update-tag mechanism.** Clients stay stale until a block update.
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DISK-NBT SYNC FIX 2026-10-09`.
8. **The S35 handler (`NetHandlerPlayClient.handleUpdateTileEntity`) applies tile data but never marks for re-render.**
   - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DRIVE RENDER FIX 2026-10-09`.
9. **1.8.9 has no `net.minecraftforge.energy` package** (no `CapabilityEnergy`/`EnergyStorage`/`IEnergyStorage`).
   - `refined storage porting project\PORTING\ASSUMPTIONS.md`, heading `## Non-blocking notes`; `API_DELTA.md` heading `## C1. Class-level mappings`; `FEATURE_LEDGER.md` heading `L7.4`.
10. **1.8.9 has classic `IFluidHandler`/`IFluidTank` but no `forge.fluids.capability.*`.**
    - `refined storage porting project\PORTING\ASSUMPTIONS.md`, heading `## Non-blocking notes`; `API_DELTA.md` `## C1`.
11. **Vanilla data structures absent on 1.8.9 (must be substituted):** `NonNullList`, `ItemStack.EMPTY`, `EnumHand`/off-hand, `ActionResult`/`EnumActionResult`, `ITextComponent`/`TextFormatting`, `SoundEvents`, `ItemColors`, `ItemOverrideList`, `KeyConflictContext.GUI`, `PlayerContainerEvent`, `BlockStateContainer`, `SPacketUpdateTileEntity`.
    - `refined storage porting project\PORTING\API_DELTA.md`, heading `## C1. Class-level mappings` and `## C4`.
12. **BLOCK quads = POSITION/COLOR/TEXTURE/LIGHTMAP (no NORMAL); ITEM quads = POSITION/COLOR/TEXTURE/NORMAL/PADDING_1B (no LIGHTMAP).**
    - `refined storage\refined storage 1.8.9\RENDERING.md`, heading `# RENDERING — 1.8.9 strategy`; `refined storage porting project\PORTING\RENDERING.md`, heading `## Decisions`.
13. **1.8.9 `BuiltInModelLoader`/`GameData` block→item map is populated only by block registration** (missing `registerBlock` → NPE at `ModelLoader.setCustomModelResourceLocation`).
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M04 fix — missing CABLE registration`.

### General Forge
14. **`GameRegistry.register` + `setRegistryName` differ 1.8.9 vs 1.9+.** 1.8.9 uses `registerBlock(block, null)` + `registerItem(name, RS.ID)`; mod-id prefixing keeps names stable.
    - `refined storage porting project\PORTING\ARCHITECTURE.md`, heading `# ARCHITECTURE.md — adaptations (Slice 1)` (point 1); `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## Incompatibility register` item 2 / `## M01`.
15. **`TickEvent` is FML-bus-only, not Forge-bus.** Dual-bus listener needed.
    - `refined storage porting project\PORTING\ARCHITECTURE.md` (point 6).
16. **`CapabilityItemHandler` on 1.8.9 only registers the capability; players never receive it** → `player.getCapability(ITEM_HANDLER_CAPABILITY)` is always null. Use `new PlayerMainInvWrapper(player.inventory)`.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `GRID SHIFT-PULL FIX 2026-10-08`.
17. **`ItemHandlerHelper.insertItem` null-guards into a silent no-op** on 1.8.9.
    - Same heading as #16.
18. **`SlotItemHandler` reads its item-handler field directly on 1.8.9**; overriding `getItemHandler()` has no effect (unlike 1.11), so all six slot ops must be overridden.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `DISK MANIPULATOR FREEZE FIX 2026-10-08`.
19. **`BlockPistonBase.getFacingFromEntity`, `InventoryHelper.spawnItemStack`, `SPacketUpdateTileEntity` names** are 1.9-only and need per-feature remapping (`Block.spawnAsEntity`, S35, etc.).
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## Incompatibility register` item 7; `## M01` (`spawnItemStack → Block.spawnAsEntity`).
20. **ForgeGradle 2.1 `reobfJar` inside `gradlew build` can silently no-op; and `runServer`/`runClient` rewrite `build/libs` UNMAPPED.** Only an explicit `gradlew reobfJar` after every run reliably remaps; verify by MCP-name ABSENCE + mapped-call PRESENCE, scanned twice.
    - `refined storage porting project\PORTING\STATE.md`, heading `## Session handoff` (`IRON PRE-DEPLOY GATE`); `PORTING_LOG.md` headings `### Failure modes hit (for the record)` / REOBF INCIDENT #1–#4.
21. **FG 2.1 does not reliably re-sync `src` → `build/sources`**; delete `build/sources` + `build/classes` before `compileJava` (`build/tmp` preserved).
    - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### Failure modes hit (for the record)` (Slice 1).
22. **javap "func_ present" is insufficient** to prove a mapped jar — overrides show `func_` even when unmapped; the correct gate is MCP-name absence (`setCreativeTab`/`setHardness`/…).
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `## Completed (slices 3+4a+4b combined)` (REOBF INCIDENT #2).
23. **`ITickable.update()` vs `updateEntity`**: source already uses `ITickable` (compatible); `writeToNBT` is void on 1.8.9.
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## Incompatibility register` item 4 / `## M01`.

### Version-specific (RF / dependency interop)
24. **ActuallyAdditions 1.8.9 ships newer cofh RF (1.8.9R1.2.0B1) that wins the classpath alphabetically and REMOVED `setCapacity(int)`** → `NoSuchMethodError` if you embed older RF (1.7.10R1.0.2). Decouple the local energy storage from cofh.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `RF SKEW FIX 2026-10-09`.
25. **RF class hierarchy inverted between versions**: in embedded 1.7.10R1.0.2, `IEnergyHandler extends IEnergyProvider + IEnergyReceiver`; in AA's 1.8.9R1.2.0B1, `IEnergyHandler extends Connection` only, and Receiver/Provider extend Handler. Declaring only `IEnergyHandler` makes `instanceof IEnergyReceiver` false. Declare all three.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `RF SINK FIX 2026-10-09`.
26. **RedstoneFlux API 1.8 (`cofh.api.energy`, 12 files) is embedded as the energy bridge**; whitespace-only diff vs `RedstoneFlux-API-1.8-master` (Tree A) / embedded api package (Tree B). License LGPLv3, attribution kept.
    - `refined storage\refined storage 1.8.9\DEPENDENCIES.md`; `refined storage porting project\PORTING\DEPENDENCIES.md`, heading `# DEPENDENCIES.md (Slice 1)`.
27. **JEI 2.28 (1.8.9) API shape vs 3.x/4.x** (TREE A, M07): `IRecipeHandler.getRecipeCategoryUid(recipe)` overload is 3.x-only; `addRecipeCategoryCraftingItem` has no 2.28 equivalent; 3 empty deprecated lifecycle overrides required.
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M07 — JEI support`.
28. **JEI 2.x deltas** (TREE B): categories+handlers on `IModRegistry` (no `IRecipeCategoryRegistration`); `RecipeHandlerSolderer` maps via `IRecipeHandler`; transfer handlers carry own uid; `getAllIngredients().get(0)`; modid `JEI` (1.8.9 uppercase); `after:JEI` load order.
    - `refined storage porting project\PORTING\PORTING_STATUS.md`, heading `JEI SUPPORT (NEW SCOPE) 2026-10-09`.

### Mod-specific (Refined Storage)
29. **TREE A 0.7.19 port inventory**: "20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers" (`PORTING_STATUS.md`).
30. **TREE B 1.11.2 source inventory**: "497 .java / 840 files"; "33 block classes + 30 item classes"; "27 containers + 25 GUIs + 30 packets"; "blocks ×29, models/block ×22, models/item ×54, textures ×223, lang ×8".
    - `STATE.md` `## Mission`; `FEATURE_LEDGER.md` headings `L1`, `L2`, `L5`, `L8`; `PORT_PLAN.md` `## Slice 2`.
31. **Original-source quirks preserved** (TREE A): "processor-gated recipes need solderer progression (by design); crafting_upgrade ModelBakery quirk (source-faithful)".
    - `PORTING_STATUS.md`.
32. **Reader/writer fluid exposure substitutes capability fan-out with facing-gated classic `IFluidHandler`** delegating to `tankReader`/`tankWriter`.
    - `refined storage porting project\PORTING\PORTING_LOG.md`, heading `### What was done` (slices 3+4a+4b).
33. **The 0.7.19 port has no fluids** ("port has no fluids"), so the 1.2.x monitor rework was item-only.
    - `refined storage\refined storage 1.8.9\PORTING_LOG.md`, heading `## M10`.

---

## L. Duplicate Information (same content across files/paths)

1. **Six identically-named docs exist in BOTH trees** (distinct content, same filenames): `ARCHITECTURE.md`, `DEPENDENCIES.md`, `FEATURES.md`, `PORTING_LOG.md`, `PORTING_STATUS.md`, `RENDERING.md`.
   - `refined storage\refined storage 1.8.9\*` vs `refined storage porting project\PORTING\*`.
2. **Utility/skeleton doc content re-reported across TREE B files.** The Slice-5 narrative appears in `PORTING\PORTING_STATUS.md` (`## In progress`), `PORTING\PORTING_LOG.md` (`## Slice 5…`), and `PORTING\STATE.md` (`## Current phase`, `## Session handoff`) — e.g. the RF-skew, disk-NBT, re-render, E/W-orientation, and root-cause fixes are each described in at least two of these.
3. **Build/compile evidence duplicated**: `PORTING\evidence\build-proof.log` and `refinedstorage-1.8.9\build-proof.log` are byte-identical (1,502 B).
4. **Third-party RF docs duplicated across trees**: `refined storage\RedstoneFlux-API-1.8-master\README.md` = `refined storage porting project\RedstoneFlux-API-1.8-master\README.md` (572 B); same for `LICENSE - LGPLv3.txt` (7,651 B).
5. **Upstream README pattern duplicated**: `refined storage 1.9.4\README.md` and `refinedstorage 1.11.2\README.md` share the "What are you interested in?" structure.
6. **The flat-item display-block fix is documented in both trees using the same numbers**: `refined storage\refined storage 1.8.9\RENDERING.md` `## Flat items (M01 fix, user-reported)` and `refined storage porting project\PORTING\PORTING_STATUS.md` `DISK IN-HAND FIX 2026-10-08`.
7. **LICENSE.md files**: Tree A `refined storage 1.8.9\LICENSE.md`, `refined storage 1.9.4\LICENSE.md`, and Tree B `refinedstorage 1.11.2\LICENSE.md` are all 1,111 B MIT.

---

## M. Repeated Mistakes

1. **Unmapped/obfuscation deploy incidents — at least 4 documented times, all TREE B.** First-deployed jars were not reobfuscated, causing `NoSuchMethodError ItemBase.setCreativeTab`:
   - `PORTING_STATUS.md` `## Completed` (Slice 2 "REOBF INCIDENT") and `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 2).
   - REOBF INCIDENT #2: `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)` ("ItemBase.setCreativeTab → client preInit NoSuchMethodError, crash-2026-10-08_15.23.36").
   - REOBF INCIDENT #3: same heading ("TWO user crashes 15:48:59 + 15:50:47 … FG 2.1 `reobfJar` inside `gradlew build` silently no-ops").
   - REOBF INCIDENT #4: `PORTING_STATUS.md` `## In progress` ("`runClient` (like `runServer`) rewrites build/libs UNMAPPED").
2. **False-clean verification repeated.** `PORTING_STATUS.md` `## In progress` / `PORTING_LOG.md`: "a single byte-scan returned 0 on a file that provably contained hits seconds later (transient read), and javap-failure/empty output also scores 0 hits".
3. **Stale build tree / no `clean`.** `PORTING_LOG.md` `### Failure modes hit`: "Always delete `build/sources`+`build/classes` before `compileJava`" and "FG 2.1 does not reliably re-sync src→build/sources".
4. **Multi-file `Copy-Item` to a non-existent directory silently misplaces files.** TREE A `PORTING_LOG.md` `## M05 fix — missing gui textures`: "multi-source `Copy-Item` to non-existent `textures/gui/` silently misplaced files (first PNG landed AS a file named `gui`)". TREE B `PORTING_LOG.md` also lists PowerShell quoting issues ("`$dst=\"...\"` quoting broke Copy-Item").
5. **PowerShell string/substring pitfalls (TREE B).** `PORTING_LOG.md` `### Failure modes hit (for the record)` (Slice 1): "`-eq` is case-insensitive: use `-cne`"; "`String.Replace` substring collisions (Items.QUARTZ inside RSItems.QUARTZ_ENRICHED_IRON)"; "Broad `world.`→`worldObj.` sweep broke `net.minecraft.world.World` imports (28 files)"; "`Select-String -LiteralPath` rejects wildcards".
6. **Hypothesize-then-revert (E/W orientation).** `PORTING_STATUS.md` `## In progress` `E/W SWAP REVERTED 2026-10-09`: the EAST↔WEST swap "changed nothing visible, so the sign-flip hypothesis is rejected and reverted."
7. **Repeatedly shipping TEMP diagnostic logging then removing it.** `PORTING_STATUS.md` `## In progress` and `STATE.md` mention "TEMP RS-DIAG logging removed again before shipping" multiple times (deploys 91A7EC4E with logging, CAD68423 diag, then "TEMP RS-DIAG logging removed").

---

## N. Repeated Solutions

1. **Reobf iron gate** (TREE B) applied repeatedly: "clean + build, EXPLICIT reobfJar, boot test, EXPLICIT reobfJar AGAIN … byte-scan twice … deploy with NO gradle task in between, scan Prism twice."
   - `STATE.md` `## Session handoff`; `PORTING_LOG.md` `### Failure modes hit`.
2. **Delete `build/libs` / `build/sources`+`build/classes` before rebuild** — repeated in `PORTING_LOG.md` `### Failure modes hit` (Slice 1 and Slice 2) and `PORTING_STATUS.md`.
3. **Verify binary copies by listing destination + jar contents** — TREE A `PORTING_LOG.md` `## M05 fix`; TREE B `### Failure modes hit` (Slice 2).
4. **Vanilla-parity `display` block copied verbatim to every flat item model** — applied repeatedly ("all 54 item models", "all future flat items get the same block verbatim"): TREE A `RENDERING.md` `## Flat items`; TREE B `PORTING_STATUS.md` `DISK IN-HAND FIX`.
5. **Decouple from cofh classes / rely only on stable interfaces** — used for both the RF skew fix and the RF sink fix: `PORTING_STATUS.md` `RF SKEW FIX` and `RF SINK FIX`.
6. **`markBlockRangeForRenderUpdate` from `onDataPacket`** as the generic client re-render trigger: `PORTING_STATUS.md` `DRIVE RENDER FIX` ("covers drive disks AND controller energy level").
7. **Null-guard 1.8.9 "null for empty" ItemStack slots** — applied to external storage, filter slots, comparer: `PORTING_STATUS.md` `EXTERNAL STORAGE NPE FIX`, `DISK MANIPULATOR FREEZE FIX`.
8. **Preserve source quirks/quirk documentation** — both trees repeatedly record "preserved quirks" rather than "fixing" them: TREE A `PORTING_LOG.md` `## M03`/`## M06`; TREE B `API_DELTA.md` `## C4`.

---

## O. Unverified Assumptions / Unproven Claims

1. **TREE A full-completeness claim is unproven for gameplay.** `PORTING_STATUS.md` `# PORTING_STATUS…` says "Port complete"; but M03/M04/M06/M07/M09/M10 say "gameplay test pending". Only M01, M02, M05, M08 are marked user-verified.
2. **TREE B `FEATURES.md` marks autocrafting, solderer, energy, fluids, events/security/redstone/wrench as only "CODE" (compiles), not PLAY.** `FEATURES.md` `# FEATURES.md — parity/status (Slice 1)`.
3. **TREE B drive-disk render is unconfirmed.** `PORTING_STATUS.md` `# PORTING_STATUS…`: "DRIVE DISKS STILL UNCONFIRMED (user: still invisible in daylight)."
4. **Stale-jar uncertainty is explicitly an unverified assumption.** `PORTING_STATUS.md` `## In progress`: "user never confirmed testing the deployed jar — no RS-DIAG lines ever received, so treat 'still broken' reports as possibly stale-jar".
5. **`SOURCE_VERSION` 1.4.21 is asserted but not corroborated by the changelog.** `STATE.md` `## Mission` and `ASSUMPTIONS.md` `## Mission parameters` say "1.4.21", but `refinedstorage 1.11.2\CHANGELOG.md` top entry is `### 1.4.20` with no 1.4.21 entry.
6. **1.8.9 capability API availability was initially "UNVERIFIED".** `STATE.md` `## Top 5 risks` item 1: "Whether Forge 11.15.1.2318 has the capability API is UNVERIFIED". (Later `API_DELTA.md` claims it exists — but the initial risk was never explicitly closed with a quoted test.)
7. **Permission basis was open.** `ASSUMPTIONS.md` `## Open blocking questions` item 6; `STATE.md` `## Gate status (Phase 0)` 0a "PASSED (provisional) … Awaiting user confirm on permission basis (author vs permission)."
8. **No runtime baseline of the original 1.11.2 mod was run.** `STATE.md` `## Gate status (Phase 0)` 0d: "Runtime baseline of original 1.11.2 mod NOT run yet — proposed waive to source-derived parity".
9. **Display availability unverified.** `ASSUMPTIONS.md` `## Mission parameters`: "display: 1 screen (client launch presumed possible, unverified)"; `STATE.md` 0c "TO CHECK".
10. **TREE A `## Incompatibility register` items 2,3,5,7** are marked "pending"/"verify per-feature" with no recorded resolution.
11. **TREE B Slice-5 static verification claims are not gameplay proof.** `PORTING_STATUS.md`: "verified statically (bake clean, TRSR math executed offline = sane placements, sync + smart paths confirmed in Forge sources)" — explicitly offline/static, not in-game.
12. **JEI/Tesla/MCMP/OC availability assumptions.** `ASSUMPTIONS.md` `## Open blocking questions` item 7 ("keep as soft-deps where 1.8.9 builds exist, else stub? (default: soft-depend…)") was defaulted, not confirmed.

---

## P. Contradictory Statements (both quotes; NOT resolved)

1. **TREE A message/packet count: 17 vs 19.**
   - `refined storage\refined storage 1.8.9\FEATURES.md`, `# FEATURES — parity vs 0.7.19 (COMPLETE, user-verified)`: "| 17 packets + GuiHandler 17 IDs | network/GUI | ported, tested |".
   - `refined storage\refined storage 1.8.9\PORTING_STATUS.md`, `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`: "Port complete: 20 blocks / 10 items / 18 TEs / **19 messages** / 17 GUIs / JEI / Drawers."
   - Also `refined storage\refined storage 1.8.9\ARCHITECTURE.md`: "17 packets"; `PORTING_LOG.md` `## M06`: "6 messages (all 17 now registered)".

2. **TREE A StorageDrawers/MFR integration status.**
   - `refined storage\refined storage 1.8.9\ARCHITECTURE.md`, `# ARCHITECTURE — Refined Storage 0.7.19 (source, preserved)`: "DROPPED per user: StorageDrawers `DrawerStorage`, MFR `DeepStorageUnitStorage`."
   - `refined storage\refined storage 1.8.9\PORTING_STATUS.md`, `# PORTING_STATUS…` / M09 line: "M09 Storage Drawers compat (vendored API, DrawerStorage, restored branches) — build GREEN, deployed, gameplay test pending".

3. **TREE A "Port complete" vs per-milestone "gameplay test pending".**
   - "Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers." (`PORTING_STATUS.md`).
   - `[x] M03 … gameplay test pending`, `M04 … gameplay test pending`, `M06 … gameplay test pending`, `M07 … gameplay test pending`, `M09 … gameplay test pending`, `M10 … gameplay test pending` (same file).

4. **TREE B Slice 5 committed vs uncommitted.**
   - `PORTING_STATUS.md` title: "Slice 5 HANDOFF — **uncommitted tree**, drive disks unverified"; `## In progress`: "TREE IS DIRTY (15 java + 2 json, uncommitted since c8f39a9)".
   - Same file, `## In progress` line 134: "COMMITTED 2026-10-09 as 74194a5 `port(slice-5+energy+jei)…`".

5. **TREE B "Not started: Slice 5" vs Slice 5 in progress/deployed.**
   - `PORTING_STATUS.md` `## Not started`: "Slice 5 (meshes/TESR/tinting), Slice 6 …".
   - `STATE.md` `## Current phase`: "Phase 4, Slice 5 IN PROGRESS (built + deployed mapped…)".

6. **TREE B current deployed jar identity.**
   - `PORTING_STATUS.md` title/`## In progress`: "Deployed SHA256 …91A7EC4E… (1,572,134 bytes)" as the session-handoff build.
   - Same `## In progress` later lines: "Redeployed SHA256 9D8E64E2…", then "79CB3EE2…", "CBAE450A…", "CAE426E2…", "BF8B7E23…", "055D4833…", "CCDBF4FD… (1,583,678 bytes)". Multiple later builds supersede the header's stated current tree.

7. **TREE B JEI status: dropped vs restored.**
   - `STATE.md` `## User decisions (2026-10-05)`: "Integrations (JEI/Tesla/MCMultiPart/OC): DROP all."; `FEATURE_LEDGER.md` `L7.1`: "JEI … drop".
   - `DEPENDENCIES.md`, `# DEPENDENCIES.md (Slice 1)`: "JEI 4.5.0 | … | RESTORED 2026-10-09 as soft-dep"; `PORTING_STATUS.md` `JEI SUPPORT (NEW SCOPE) 2026-10-09`.

8. **TREE B TREE A conceptual conflict (same target, different source).** Both trees target MC 1.8.9 "Refined Storage":
   - TREE A: source "Refined Storage 0.7.19 (1.9.4 → 1.8.9)", pushed to `github.com/Wasad12/RefinedStorage-1.8.9 (master)` (`PORTING_STATUS.md`).
   - TREE B: source "1.4.21 on MC 1.11.2", `branch main tracks github Wasad12/RefinedStorageUnofficial` (`STATE.md` `## Current phase`).
   The docs never reconcile which repository/branch is authoritative.

9. **TREE B capabilities risk closed vs left open.** `STATE.md` `## Top 5 risks` item 1 says capability API "UNVERIFIED", while `API_DELTA.md` `## C1`/`## Gate` asserts "No P0/P1 API unmapped at class level" and "`common.capabilities.*` EXISTS" (`ASSUMPTIONS.md` `## Non-blocking notes`).

10. **TREE B plan approval status.** `PORT_PLAN.md` `# PORT_PLAN.md — v1 (Phase 3; approval pending)` vs `STATE.md` `## Decisions 2026-10-05 (plan gate)`: "Plan v1 APPROVED, Slice 1 started."

11. **TREE B Slice-2/3+4 test status.** `STATE.md` `## Slices 3+4a+4b evidence (2026-10-08, deployed, user test pending)` vs `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)` "USER-VERIFIED in Prism … and COMMITTED."

12. **TREE B energy decision "TBD"/"pending" vs decided.** `PORT_PLAN.md` "energy = mod-local + RF-1.8 bridge (OPTION A, **pending user confirm**)" and `API_DELTA.md` `## Gate` "L7.4 energy decision (user call at plan gate)" vs `STATE.md` `## Decisions 2026-10-05`: "Energy: OPTION A … Plan v1 APPROVED."

---

## Q. Outdated / Deprecated Docs

1. **`refined storage\refined storage 1.8.9\ARCHITECTURE.md`** — stale: still says StorageDrawers/MFR "DROPPED per user" and "17 packets", contradicting the later M07/M09 reversals and the 19-message count in `PORTING_STATUS.md`/`PORTING_LOG.md`.
2. **`refined storage porting project\PORTING\PORTING_STATUS.md` `## Not started`** — stale: lists "Slice 5" as not started while the same file's `## In progress` and the title describe Slice 5 work.
3. **`refined storage porting project\PORTING\STATE.md`** — stamped "Session handoff (2026-10-09 … new session starts here)" but its `## Current phase` (Slice 5 in progress) conflicts with the same file's later evidence sections and with `PORTING_STATUS.md` commit notes.
4. **`refined storage porting project\PORTING\PORT_PLAN.md`** — "approval pending" and "OPTION A, pending user confirm" are superseded by `STATE.md` `## Decisions 2026-10-05` (approved; OPTION A chosen).
5. **`refined storage porting project\PORTING\ASSUMPTIONS.md` `## Open blocking questions for user`** — all 7 questions are answered by later decisions in `STATE.md` `## User decisions (2026-10-05)`; the questions were never struck.
6. **`refined storage porting project\PORTING\FEATURE_LEDGER.md`** — status line "all rows CODE-complete except L6 render (pass-through shells; behavior in Slice 5)" is outdated after Slice-5 work; its `L7.1 JEI drop` and `L7.6 StorageDrawers drop` rows are superseded by the JEI restoration (`DEPENDENCIES.md`).
7. **`refined storage porting project\PORTING\RENDERING.md` `## Current state (Slice 1)`** — describes pass-through shells, superseded by Slice-5 implementation.
8. **`refined storage porting project\PORTING\FEATURES.md` (Slice 1)** — statuses predate slices 3/4a/4b/5.
9. **`refined storage porting project\PORTING\API_DELTA.md` `## Gate`** — unchecked items ("Method-signature verification per slice", "Event-bus confirmation per event (slice 7)", "L7.4 energy decision") are stale w.r.t. later slices/decisions.
10. **`refined storage porting project\refinedstorage-1.8.9\errlist.txt`** — historical compile-error dump; superseded by `evidence\build-proof.log` (BUILD SUCCESSFUL) and status docs.
11. **`refined storage\refined storage 1.8.9\PORTING_LOG.md` first `## M01 — Foundation…` block (lines 8–16) superseded by the second `## M01` block (lines 27–35)** — the file contains two `M01` sections; the earlier one is a scaffold-only record.
12. **Upstream changelogs (`refined storage 1.9.4\CHANGELOG.md`, `refinedstorage 1.11.2\CHANGELOG.md`)** — reference material only, not port docs.
