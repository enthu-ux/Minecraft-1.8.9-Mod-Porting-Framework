# 07 — TileEntities / World & Saved Data (TE-)

Subsystem extraction for the universal Minecraft 1.8.9 mod-porting framework.
All entries are derived from the read-only audit reports under
`staging\_audit\*.md` and the original port documents under
`C:\Users\wassi\Desktop\minecraft mods\`. Nothing here was independently
re-verified against source code; every claim is attributed to the document that
states it. Rule followed: a compile/build success is recorded as
**BUILD_VERIFIED** only; "in-game verified" is recorded only where a document
attributes it to a user test.

---

# TE-001 — Duplicate TileEntity id crash on registration
## Origin
- Original mod: Mekanism (`Mekanism-1.7.10` → `Mekanism-1.8.9` continuation branch)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism/PORTING/PORTING_LOG.md`; `mekanism/PORTING/PORTING_STATUS.md`
- Relevant section: `## FIX-3 — duplicate TileEntity id  (BUG-FIX; present upstream)`; "Known bugs / issues" row P0-4
## Problem
Dedicated-server crash: `java.lang.IllegalArgumentException: Duplicate id: ChemicalOxidizer`
at `mekanism.common.CommonProxy.registerSpecialTileEntities(CommonProxy.java:170)`. The
two classes `TileEntityChemicalOxidizer` (`"ChemicalOxidizer"`) and
`TileEntityChemicalInfuser` (`"ChemicalInfuser"`) were each registered twice. The client
never hit the crash.
## Root Cause
Both TEs were registered in **two** places: `Mekanism.addEntities()` (lines 1196–1197)
and `CommonProxy.registerSpecialTileEntities()` (lines 170–171). `Forge`'s
`GameRegistry.registerTileEntity` rejects a duplicate id. On the client it was hidden
because `ClientProxy` overrides `registerSpecialTileEntities()` **without calling
`super()`** and its list deliberately omits these two (they have no TESR), so only one
registration ran client-side.
## Incorrect Approaches
None documented.
## Correct Solution
Removed the two duplicate lines from `CommonProxy.registerSpecialTileEntities()`
(registration remains in `Mekanism.addEntities()`), with a `// FIX:` comment.
## Technical Explanation
`GameRegistry.registerTileEntity(Class, String)` throws `IllegalArgumentException` on a
duplicate id. The same class pair registered from two call sites is only safe if one of
the sites is never reached on the running side. A client-side `override`-without-`super`
masked the duplicate; the dedicated server executes both registration lists.
## Applicability
- Universal: Yes — a duplicate TE registry id is a hard crash on any side that registers both lists.
- Minecraft-version-specific: No.
- Forge-version-specific: `GameRegistry.registerTileEntity` duplicate-id check; documented on Forge 11.15.1.2318.
- Mod-specific: Yes — the duplicate existed upstream in Mekanism; not a port-introduced defect (the audit states it is "present upstream").
## Verification
Documented as fixed: "server reaches `Done (…)`; no duplicate-id error" (`PORTING_LOG.md` FIX-3 "Test"). Corroborating crash report `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_12.38.45-server.txt` shows the `IllegalArgumentException: Duplicate id: ChemicalOxidizer` line (per `staging\_audit\mekanism.md` §F). Status label in `PORTING_STATUS.md` "Known bugs / issues": **fixed**. The crash jar was `MekanismAll-1.8.9-9.0.1.homebaked.jar` (combined dev jar), which the docs say is **not** the deployed artifact.
## Evidence
`mekanism/PORTING/PORTING_LOG.md` → `## FIX-3`; `mekanism/PORTING/PORTING_STATUS.md` → "Known bugs / issues" (P0-4) and "Completed"; `staging\_audit\mekanism.md` §F, §G, §K.
## Limitations
The audit notes a documentation defect: `PORTING_STATUS.md` "Completed" says "4 P0 crash fixes" while the known-bugs table lists P0-1..P0-9 (nine rows). The audit read the crash reports as corroboration, not as a fresh runtime test.

---

# TE-002 — `shouldRefresh` identity-property rule (state-only block change)
## Origin
- Original mod: Mekanism; also applicable to Friendly Chests (private 1.12.2→1.8.9 backport)
- Original Minecraft version: 1.7.10 (Mekanism); 1.12.2 (Friendly Chests)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism/PORTING/PORTING_LOG.md`; `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md`; `Friendly-Chests-1.8.9/docs/PORTING_LOG.md`
- Relevant section: Mekanism `## FIX-8 — Factory Installer produced a dead machine  (LIFECYCLE / SERIALIZATION; BUG-FIX)`; Friendly Chests `docs/KNOWN_ISSUES.md` §"Uncertain behavior (to resolve during implementation)" item 5 and `docs/PORTING_LOG.md` §"Session 2"
## Problem
Factory Installer produced a "dead machine". After an upgrade changed only the block's
*state* (`machineType` 8→5), the client kept its old `TileEntityMetallurgicInfuser`, so
the server's factory `getNetworkedData` was parsed by the client's infuser →
`ArrayIndexOutOfBoundsException` on every sync; opening the GUI cast the stale TE to
`TileEntityFactory` ("can't access / doesn't work"). Dedicated server was fine.
## Root Cause
The port had overridden `TileEntityContainerBlock.shouldRefresh` to
`oldState.getBlock() != newState.getBlock()`. An upgrade changes a property of the same
block, so the comparison returns false and the client never drops/recreates its TE.
## Incorrect Approaches
- The over-broad `oldState.getBlock() != newState.getBlock()` test itself (the documented wrong approach for this case).
## Correct Solution
`shouldRefresh` also returns true when a **stored identity property** changes — comparing
every property **except `facing`/`active`/`recipe`** (which are supplied by
`Block#getActualState` and never stored). Additionally, the same `TileEntityMessage`
sync that `TileEntityFactory.upgrade()` already sends is issued so the freshly created
client factory gets data immediately instead of default GUI values.
## Technical Explanation
`TileEntity.shouldRefresh(world, pos, oldState, newState)` decides whether the client
discards its TE and asks for a new one when a block update arrives. Default 1.8.9
behaviour is block-change-only, which is correct for vanilla TEs but wrong for modded
TEs whose *identity* is a stored property. Excluding visual/behavioural properties
(`facing`, `active`, `recipe`) avoids wiping inventory/energy on volatile toggles.
## Applicability
- Universal: Yes — the "state change, not block change" case applies to any TE whose type/identity is a blockstate property.
- Minecraft-version-specific: `shouldRefresh` is the 1.8.9-era hook; documented on 1.8.9.
- Forge-version-specific: No — vanilla `TileEntity` API.
- Mod-specific: The property-exclusion list (`facing`/`active`/`recipe`) is Mekanism-specific; Friendly Chests documents the same problem class for its `BlockChest` subclasses ("non-vanilla TEs use state-inequality → TYPE-only change would wipe inventory without the hook").
## Verification
Mekanism FIX-8 "Test": "rebuild; user re-tests placing a machine + Factory Installer." `PORTING_STATUS.md` marks P0-8 "fixed (user-verified)". **RUNTIME (user-reported, per document)** for the fixed jar; the audit did not run it.
## Evidence
`mekanism/PORTING/PORTING_LOG.md` → `## FIX-8`; `mekanism/PORTING/PORTING_STATUS.md` (P0-8); `staging\_audit\mekanism.md` §G, §I, §K. Friendly Chests: `staging\_audit\baubles-friendlychests.md` §K (`shouldRefresh` for modded `BlockChest` subclasses, item 5) and `staging\_audit\_HARVEST_crosscut.md` (Friendly Chests §P1). Friendly Chests' own `PORTING_LOG.md` §"Session 2" states: "TE `shouldRefresh` default is already block-change-only for vanilla TEs."
## Limitations
The exact Mekanism property list was not re-derived here. Friendly Chests' `shouldRefresh` remained listed as an open/uncertain item in `docs/KNOWN_ISSUES.md` at the time of the audit (its `PORT_STATUS.md` "Known problems" says "None confirmed").

---

# TE-003 — `isGlobalRenderer()` does not exist; TESR frustum culling
## Origin
- Original mod: Actually Additions (`ActuallyAdditions-1.8.9`, base r26; reference 1.11.2 r110)
- Original Minecraft version: 1.11.2 (behavioural authority) / 1.7.10 (fork lineage)
- Target Minecraft version: 1.8.9
- Source document: `actually additions/PORTING/PORTING_LOG.md`; `actually additions/PORTING/API_DELTA.md`
- Relevant section: `## SLICE 2 …` (TESR registered) and `## SLICE 2b …` item 2 (TESR deleted); API_DELTA `## 4. Tile entities`
## Problem
The laser beam between relay endpoints disappeared whenever the first endpoint's tile
entity chunk left the view frustum (e.g. standing next to / looking around a relay).
## Root Cause
`isGlobalRenderer()` does **not exist in 1.8.9**, so a TESR is frustum-culled: it only
runs while its TE's chunk is inside the view frustum. The beam was drawn only from the
*first* endpoint, so it vanished when that endpoint left the screen. The source expected a
global (always-on) renderer.
## Incorrect Approaches
- **First attempt (failed, documented):** a per-endpoint TESR (`RenderLaserRelay` +
  `AssetUtil#renderLaser`, registered in `ClientProxy.init` via
  `ClientRegistry.bindTileEntitySpecialRenderer`; `forceTileEntityRender()` returned true).
  `PORTING_LOG.md` `## SLICE 2b` records the TESR was **deleted** and its registration removed.
## Correct Solution
Replaced the TESR with a `RenderWorldLastEvent` handler
(`mod/event/RenderLaserEvent`) that walks the client connection handler once per frame,
requires both endpoints to be loaded relays, skips pairs whose midpoint is beyond 64
blocks, and draws with the same `AssetUtil#renderLaser` parameters (0.35 alpha, 0.05
half-width, red, 120-tick spin).
## Technical Explanation
1.8.9 exposes no per-TESR "global" flag, so any persistent/world-spanning visual must be
driven from a per-frame event (`RenderWorldLastEvent`) rather than bound to a single TE.
## Applicability
- Universal: Partial — applies to any effect that must render independent of TE frustum membership.
- Minecraft-version-specific: Yes, stated for 1.8.9 (`isGlobalRenderer()` absent).
- Forge-version-specific: `RenderWorldLastEvent` is the referenced substitute.
- Mod-specific: The beam/64-block/parameters are Actually Additions-specific.
## Verification
`## SLICE 2b` "Verified": compile clean, build green, jar verified, asset lint 0 errors, deployed r31. The audit lists client-visual status as UNVERIFIED-CLIENT (STATE.md gate 0c) for this project. **BUILD_VERIFIED / deployed**; the doc's own entries say "Client visual check pending".
## Evidence
`actually additions/PORTING/PORTING_LOG.md` → `## SLICE 2` (lines ~131–139) and `## SLICE 2b` item 2 (lines ~160–168); `staging\_audit\actually-additions.md` §G, §K, §M.
## Limitations
The audit records the first TESR approach as a "repeated mistake" and states client rendering remained unverified per the project's own gate log.

---

# TE-004 — TE data sync to client via description packet (`getDescriptionPacket` → `S35PacketUpdateTileEntity`)
## Origin
- Original mod: Extra Utilities (`extrautilities-1.8.9`); also Refined Storage (porting project), Actually Additions
- Original Minecraft version: 1.7.10 (Extra Utilities); 1.11.2 (Refined Storage)
- Target Minecraft version: 1.8.9
- Source document: `extrautilities-1.8.9/PORTING_LOG.md`; `refined storage porting project/PORTING/PORTING_STATUS.md`; `actually additions/PORTING/ARCHITECTURE.md`
- Relevant section: Extra Utilities `## Milestone 3l` (enchanted spike pick-block, lines ~418–420); Refined Storage `## DRIVE RENDER FIX 2026-10-09`; Actually Additions `ARCHITECTURE.md` → "Adaptation decisions (forced by 1.8.9)" item 3
## Problem
Client-side data (e.g. the enchanted flag of a placed spike) was never received live;
middle-clicking an enchanted spike gave a regular spike. Refined Storage: synced
disk-state/energy "sat invisible until an unrelated chunk rebuild".
## Root Cause
Extra Utilities: neither source nor port had sync packets, so the client
`TileEntityEnchantedSpike.getEnchantmentTagList()` returned null. Refined Storage: 1.8.9's
S35 handler (`NetHandlerPlayClient.handleUpdateTileEntity`) applies tile data but **never
marks the block for re-render**.
## Incorrect Approaches
None documented for the description-packet path itself.
## Correct Solution
Extra Utilities: `getDescriptionPacket`/`onDataPacket` sync the full `writeToNBT`
(reobf `func_145844_m`/`func_145839_a`/`func_145841_b`); `onBlockPlacedBy` calls
`markDirty()` + `markBlockForUpdate(pos)` after storing the data. Refined Storage:
`TileBase.onDataPacket` requests `markBlockRangeForRenderUpdate` (client-only path),
covering drive disks and controller energy level.
## Technical Explanation
`TileEntity.getDescriptionPacket()` returning an `S35PacketUpdateTileEntity`, paired with
`onDataPacket`, is the 1.8.9 description-sync path; `markBlockForUpdate` queues it.
But applying the packet alone does not rebuild the render — an explicit
`markBlockRangeForRenderUpdate` from `onDataPacket` is needed for visible
client-only derived state. Chunk (block) updates also carry TE NBT, so a relog/`setBlock`
update can mask a live-sync defect.
## Applicability
- Universal: Yes — "apply data" ≠ "re-render" is a general 1.8.9 trap.
- Minecraft-version-specific: Yes (S35 handler behaviour; documented 1.8.9).
- Forge-version-specific: `markBlockForUpdate`/`markBlockRangeForRenderUpdate` on TE.
- Mod-specific: The full-NBT-versus-partial payload choice is per-mod.
## Verification
Extra Utilities: "User-verified fixed" for enchanted pick NBT (M3l). Refined Storage:
"Redeployed … Prism jar 0 hits twice"; the fix was committed (`74194a5`) with "user-verified in Prism" for the slice (drive disks had separately been "STILL UNCONFIRMED" during Slice 5). **RUNTIME (user-reported, per document)** for Extra Utilities; Refined Storage verified per its own doc claims.
## Evidence
`extrautilities-1.8.9/PORTING_LOG.md` lines ~418–420; `refined storage porting project/PORTING/PORTING_STATUS.md` → `## DRIVE RENDER FIX 2026-10-09`; `actually additions/PORTING/ARCHITECTURE.md` item 3; `staging\_audit\refined-storage.md` §K items 7–8; `staging\_audit\extrautilities.md` §G (M3l).
## Limitations
The Refined Storage tree is one of two competing RS ports (Tree B, 1.11.2 source); its
drive-disk render was repeatedly reported unconfirmed and the audit records open
"stale-jar" uncertainty.

---

# TE-005 — 1.8.9 chunk packets carry only `writeToNBT`; no update-tag mechanism
## Origin
- Original mod: Refined Storage (`refined storage porting project`, 1.11.2 source)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project/PORTING/PORTING_STATUS.md`
- Relevant section: `## DISK-NBT SYNC FIX 2026-10-09`
## Problem
The drive showed no disks even in daylight. Root cause: client tiles stayed stale-NONE.
## Root Cause
1.11 `TileBase.getUpdateTag` embeds update data and vanilla sends update tags on **chunk
  load**, so clients always learn disk-state. On 1.8.9, **chunk packets carry only
  `writeToNBT`** (no disk-state there) and 1.8.9 **has no update-tag mechanism**, so the
  client tile stayed stale until a block update.
## Incorrect Approaches
None documented (the misdiagnoses around it — E/W orientation swap — were separate and reverted).
## Correct Solution
`TileDiskDrive`/`TileDiskManipulator` now persist freshly-computed disk-state in `write()`
and read it back in `read()`, **hasKey-guarded** so pre-fix saves keep `NONE` instead of
misreading absent keys as `NORMAL`.
## Technical Explanation
Because 1.8.9 has no `getUpdateTag`/`handleUpdateTag`, any client-visible TE state that
must survive a chunk load has to be written into the NBT that chunk data carries
(`writeToNBT`/`readFromNBT`). Guarding with `hasKey` prevents a missing key from decoding
as a valid default (here, `NORMAL`).
## Applicability
- Universal: Yes — "client-visible state must be in the NBT carried by chunk data."
- Minecraft-version-specific: Yes, 1.8.9 (no update-tag mechanism; `getUpdateTag`/`handleUpdateTag` absent). The ActuallyAdditions audit likewise lists `getUpdateTag`/`handleUpdateTag` as absent 1.8.9 APIs.
- Forge-version-specific: No.
- Mod-specific: The `hasKey` guard and `NONE`/`NORMAL` semantics are Refined Storage-specific.
## Verification
"Redeployed SHA256 79F2F6EA… (1,571,303 bytes, hash-verified, Prism jar 0 hits twice …)."
Doc note for existing worlds: "chunks saved pre-fix lack the keys (guarded → NONE), so
remove + reinsert one disk once to force fresh state." **BUILD_VERIFIED / deployed**; gameplay confirmation tracked separately (drive disks "still unconfirmed" per the same file's title).
## Evidence
`refined storage porting project/PORTING/PORTING_STATUS.md` → `## DISK-NBT SYNC FIX 2026-10-09`; `staging\_audit\refined-storage.md` §G, §K item 7.
## Limitations
The pre-fix-world remedy is a manual user step, not automatic migration.

---

# TE-006 — `hasWorldObj()` replaces `hasWorld()`; `getLockableContainer` replaces `getContainer`
## Origin
- Original mod: Friendly Chests (private 1.12.2 → 1.8.9 backport)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md`; `Friendly-Chests-1.8.9/docs/PORTING_LOG.md`
- Relevant section: `ARCHITECTURE.md` §3 (1.8.9 deltas); `PORTING_LOG.md` §"Session 2"/"Session 3"
## Problem
Compile-time API gap: `TileEntity.hasWorld()` and `Block.getContainer(...)` do not exist
in 1.8.9.
## Root Cause
Vanilla API rename/re-shape between the 1.12.2 source and 1.8.9 (documented as 1.8.9 API
deltas, not a bug).
## Incorrect Approaches
None documented.
## Correct Solution
Use `TileEntity.hasWorldObj()` in place of `hasWorld()`; use
`getLockableContainer(World, BlockPos)` in place of `getContainer(...)` (the 1.8.9 form
also has no `allowBlocking` parameter).
## Technical Explanation
1.8.9 predates the `hasWorld()` name; the field-based `worldObj` is present but is
`protected` (see TE-019) and the query method is `hasWorldObj()`. `getLockableContainer`
is the 1.8.9 signature for obtaining a chest/inventory container, without the later
`allowBlocking` argument.
## Applicability
- Universal: Yes as API-rename facts for a 1.8.9 target.
- Minecraft-version-specific: Yes — 1.8.9 names; later versions use `hasWorld()`.
- Forge-version-specific: No.
- Mod-specific: No.
## Verification
Documented as compile-fix items ("43 compile errors, all in predicted 1.8.9-gap spots").
Friendly Chests `PORT_STATUS.md` claims user-verified in-game; audit notes its own status
is internally contradictory ("awaiting user runtime test" vs "ALL CHECKS PASSED").
## Evidence
`staging\_audit\baubles-friendlychests.md` §K (`hasWorldObj()`, `getLockableContainer`) and §P (Friendly Chests items 9–10); `staging\_audit\_HARVEST_crosscut.md` (Friendly Chests §P1, Q).
## Limitations
Friendly Chests' documentation is flagged as stale/contradictory on status; the API deltas themselves are cross-referenced ("14. Friendly Chests 1.8.9 deltas").

---

# TE-007 — `World.getWorldTime()` vs `World.getTotalWorldTime()`
## Origin
- Original mod: BuildCraft (1.5.2 → 1.8.9); also LogisticsPipes (plan), and stated generally
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `BuildCraft porting\…\evidence/slice8b_client_fixes.txt`; `lp/LP_1.8.9_PORT_DELTA.md`; `lp/LP_1.8.9_VERIFICATION_MATRIX.md`
- Relevant section: BuildCraft `SLICE8B …` FIX 3; LP delta `§8` (line 259) and matrix `A #26`
## Problem
Intervals/timers behaved incorrectly because time-of-day was used where a monotonic
counter was needed. Named instances: `TilePump` using `getWorldTime()` instead of
`getTotalWorldTime()` (BuildCraft `evidence/slice8b_client_fixes.txt` FIX 3); the same
class of bug hit `SafeTimeTracker` and `PipeTransportPower.step()`.
## Root Cause
`World.getWorldTime()` is **time-of-day** (wraps/resets at day boundaries, changes with
`/time`), whereas `World.getTotalWorldTime()` is **monotonic**. Using the former for
elapsed-time intervals breaks at wrap points and under time manipulation.
## Incorrect Approaches
- Using `getWorldTime()` for interval math (the documented wrong approach, repeated in three places).
## Correct Solution
Use `getTotalWorldTime()` for intervals/timers. BuildCraft migrated `SafeTimeTracker`, the
pump scan, and `PipeTransportPower.step()` to it.
## Technical Explanation
Any timer that stores "last tick" and computes `now - last` must use the monotonic total
time; a day/night reset or dimension time change otherwise produces negative or huge
deltas.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: Stated as a 1.8.9 fact; the two methods exist across many versions.
- Forge-version-specific: No.
- Mod-specific: No.
## Verification
BuildCraft audit lists it among "fixed port defects"; LP tree had **no implementation** (plan/verification only). **The LP claim is doc/plan-level, not BUILD_VERIFIED.**
## Evidence
`staging\_audit\buildcraft.md` §F (item 2), §K.1, §M (repeated mistakes) and §K.3; `staging\_audit\lp-tinkers-ae1.md` §K (`getWorldTime()` is time-of-day; use `getTotalWorldTime()`); `staging\_audit\_HARVEST_crosscut.md` (BuildCraft summary).
## Limitations
The LP project was a pre-implementation plan; do not treat its statements as tested. BuildCraft's exact unit tests are not quoted in the audit.

---

# TE-008 — `getEffectiveSide()` single-player fix (physical vs logical side)
## Origin
- Original mod: Applied Energistics 1 (AE1) 1.8.9 port
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9 (the `AE-1.8.9` tree; a separate AE1 1.6.4→1.7.10 port also exists)
- Source document: `ae1/AE-1.8.9/PORTING/STATE.md` (referenced via audit); `staging\_audit\ae1-189.md`
- Relevant section: `STATE.md` → "Root-cause fix 3b-4"
## Problem
Single-player grid never formed: the controller stayed at 0, while the dedicated server
always worked — "which is why every smoke passed."
## Root Cause
`FMLCommonHandler.getSide()` returns the **physical** side. On an integrated server the
physical side is CLIENT, so server-only logic gated on the physical side did not run. The
correct test in single-player is the **thread-based** `getEffectiveSide()`.
## Incorrect Approaches
- Gating on `FMLCommonHandler.getSide()` (physical side) — the documented wrong approach.
## Correct Solution
Use `getEffectiveSide()` (thread-based) where single-player correctness matters.
## Technical Explanation
In single-player the client and the integrated server run in one JVM; physical-side
checks report CLIENT even on the logical server thread. `getEffectiveSide()` inspects the
current thread to return the logical SERVER/CLIENT.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: No.
- Forge-version-specific: Yes — `FMLCommonHandler.getSide()` vs `getEffectiveSide()` semantics.
- Mod-specific: The controller/grid symptom is AE-specific.
## Verification
Documented as "Root-cause fix 3b-4"; audit lists it under "Previously Solved Problems".
The audit's own caveat: server-only tests passing while single-player was broken is the
less-original stated as "Out-of-date source; server-only tests passing while single-player broken → `getEffectiveSide()`". **RUNTIME (per document)**; not re-run by the audit.
## Evidence
`staging\_audit\ae1-189.md` §G, §K (General Forge → "Physical vs logical side"), §M ("Server smoke passes while single-player is broken").
## Limitations
The AE-1.8.9 STATE.md was read by the audit; the original heading is quoted from the audit, not re-opened here.

---

# TE-009 — Chunk-loading recursion and the `chunkExists` guard
## Origin
- Original mod: Applied Energistics 1 (AE1, 1.6.4→1.7.10 port) and IC2 Classic (`porting ic2c to 1.8.9 project`, 1.10.2→1.8.9)
- Original Minecraft version: 1.6.4 (AE1); 1.10.2 (IC2C)
- Target Minecraft version: 1.7.10 (AE1); 1.8.9 (IC2C)
- Source document: `ae1/port-1.7.10/PORTING/PORTING_LOG.md`; `ic2 classic/PORTING_STATUS.md` (reactor-chamber hotfix)
- Relevant section: AE1 `PORTING_LOG.md` "Client fix 3-3" (lines 133–147); IC2C `PORTING_STATUS.md` §Done ("Reactor-chamber chunk-load recursion `StackOverflowError`")
## Problem
`StackOverflowError` in the server tick loop. AE1: `TileCableBase.validate()` probing
unloaded chunks recursed into chunk loading. IC2C: reactor-chamber chunk-load recursion.
## Root Cause
Neighbour probing during `validate()` caused chunks to be loaded, which triggered further
neighbour probing/loading, recursing without bound.
## Incorrect Approaches
None documented for the guard itself.
## Correct Solution
Guard neighbour chunk loads with `ChunkProvider.chunkExists` (plus a lazy rebuild) before
probing. AE1's fix: "guard with `ChunkProvider.chunkExists` + lazy rebuild."
## Technical Explanation
1.8.x has no `IChunkProvider.getLoadedChunk` in this context; the documented substitute
(crosscut, Friendly Chests) is `ChunkProviderServer chunkExists + provideChunk`. Testing
`chunkExists` first and rebuilding lazily avoids forcing loads from within `validate()`.
## Applicability
- Universal: Yes as a recursion-guard pattern.
- Minecraft-version-specific: Yes — `chunkExists`/`provideChunk` names given for the 1.8.9/1.7.10 era; `IChunkProvider.getLoadedChunk` is absent.
- Forge-version-specific: No.
- Mod-specific: Cable/neighbour-probing specifics are mod-specific.
## Verification
AE1: client fix 3-3 recorded in `PORTING_LOG.md`; evidence `clientfix3-3_build.txt` and a
post-fix smoke PASS (`smoke-20261204-170402.txt`, sha `d56e03a7…`). IC2C: listed under
`PORTING_STATUS.md` §Done (hotfix). **BUILD_VERIFIED / server-smoke** for AE1; IC2C labelled done with client re-test pending.
## Evidence
`staging\_audit\lp-tinkers-ae1.md` (AE1 §G "Client fix 3-3", §K "Guard neighbour chunk loads with `ChunkProvider.chunkExists`", §N, §M "chunk-load recursion"); `staging\_audit\ic2-classic.md` §G.2 (reactor-chamber chunk-load recursion); `staging\_audit\_HARVEST_knowledge.md` lines 130, 1517, 1546.
## Limitations
The AE1 fix docs quote `ChunkProvider.chunkExists`; whether the project was 1.7.10 (yes) matters — the guard name may differ on 1.8.9; the crosscut note gives the 1.8.9 `ChunkProviderServer chunkExists + provideChunk` form for Friendly Chests.

---

# TE-010 — NBT save/load format changes and `ItemStack` id as a registry-name String
## Origin
- Original mod: Applied Energistics 1 (1.5.2→1.8.9); Refined Storage (porting project)
- Original Minecraft version: 1.5.2; 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `staging\_audit\ae1-189.md`; `refined storage porting project/PORTING/PORTING_STATUS.md`
- Relevant section: AE1-189 `API_DELTA.md` §11; Refined Storage `## DISK-NBT SYNC FIX 2026-10-09`
## Problem
Save-format incompatibility: 1.8.9 `ItemStack.writeToNBT` writes the inner item `id` as a
**registry-name String** (cross-version SAVE_COMPAT = no). Refined Storage: freshly
computed client state was not persisted, so clients started stale.
## Root Cause
1.8.9 replaced numeric item ids with registry names in NBT; Refined Storage lacked a
place to persist derived state because 1.8.9 has no update-tag.
## Incorrect Approaches
None documented.
## Correct Solution
AE1: accept SAVE_COMPAT = no (audit statement: the 1.8.9 item-id-in-NBT change makes
cross-version saves incompatible); state this explicitly. Refined Storage: persist derived
state in `write()` and restore in `read()`, `hasKey`-guarded.
## Technical Explanation
Numeric-id → registry-name is a serialization change that is not transparently readable
by older/newer code; the audit records it as a documented compatibility break
("cross-version SAVE_COMPAT = no"). Separate from that, the lack of `getUpdateTag` on
1.8.9 means client-visible derived state must live in the chunk-serialized NBT.
## Applicability
- Universal: Partial.
- Minecraft-version-specific: Yes — the `ItemStack` NBT `id`-as-String change is a 1.8.9-era fact (1.9+ uses more elaborate schemes).
- Forge-version-specific: No.
- Mod-specific: The derived-state persistence keys are Refined Storage-specific.
## Verification
AE1-189: API_DELTA §11 statement; audit lists SAVE_COMPAT = no in its API facts. Refined Storage: hash-verified deploy. **Doc/API-level** for AE1; **BUILD_VERIFIED/deployed** for RS.
## Evidence
`staging\_audit\ae1-189.md` §K ("`ItemStack.writeToNBT` writes the inner item `id` as a registry-name String (cross-version SAVE_COMPAT = no)"), §O; `refined storage porting project/PORTING/PORTING_STATUS.md` → `## DISK-NBT SYNC FIX 2026-10-09`.
## Limitations
The AE1-189 audit's API_DELTA was itself an inference-labelled document in places; treat the NBT-string fact as documented, not independently re-tested here. (The author's `SAVE COMPAT` entries are explicit but this extraction did not open the AE1-189 API_DELTA file directly.)

---

# TE-011 — Tile persistence of contents on pickup (container retriable contents)
## Origin
- Original mod: Extra Utilities (`extrautilities-1.8.9`); also OpenBlocks (Tank; private port)
- Original Minecraft version: 1.7.10 (Extra Utilities); 1.12.2 (OpenBlocks)
- Target Minecraft version: 1.8.9
- Source document: `extrautilities-1.8.9/PORTING_LOG.md`; `openblocks/OpenBlocks-1.8.9/docs/PORTING_LOG.md`
- Relevant section: Extra Utilities `## Milestone 15 -- Drum` (lines ~1359–1443) and `## Milestone 2 — Filing Cabinet` (lines ~114–169); OpenBlocks `## 2026-09-12 — Feature: Tank (fix loop 6 — survival drops + sound removal)` (lines ~769–779)
## Problem
A filled container block lost its contents when broken, or a picked-up drum lost its
fluid. OpenBlocks Tank: "breaking a tank in survival drops an empty tank (fluid lost)."
Note the drum "pickup retaining contents" is a **sneak-wrench/stick** retrieval action,
distinct from breaking.
## Root Cause
OpenBlocks: forensics "PROVED the 1.8.9 break path (harvestBlock → dropBlockAsItem →
dropBlockAsItemWithChance → getDrops, all VERIFIED via javap -c, including the TE-alive
ordering) DOES call our NBT-aware getDrops, so the empty drop means the world TE lookup
inside getDrops observed nothing, **cause unknown statically**."
## Incorrect Approaches
None documented beyond the failing default.
## Correct Solution
- Extra Utilities drum: "a stick (or sneak-wrench) … drops the drum (contents preserved)
  and removes it"; contents stored in NBT `tank` (+ `capacity`); the item stores fluid in
  the stack via a Forge `ItemFluidContainer` slave; `getDrops`/`removedByPlayer`/
  `harvestBlock`/`onBlockPlacedBy`/`getPickBlock` use 1.8.9 forms.
- Extra Utilities filing cabinet: "drops carry `item_no`/`item_i`/`Size` NBT, restored on
  place; creative players still get NBT drops."
- OpenBlocks Tank (**workaround, labelled**): "Robust fix regardless of cause:
  `harvestBlock` override stashes the live TE's tank NBT (handed to us directly, no
  lookup) and `getDrops` prefers the stash, falling back to the live lookup; stash always
  cleared in `finally`."
## Technical Explanation
On 1.8.9 the drop path runs `harvestBlock`→`getDrops`; reading the TE from the world
inside `getDrops` is not always reliable at the moment of the call, so passing the live
NBT directly out of `harvestBlock` (a stash field cleared in `finally`) is a
deterministic alternative. Contents stashed in the dropped item's NBT are restored on
place by the block's `onBlockPlacedBy`/`createNewTileEntity` path.
## Applicability
- Universal: Yes as a class of problem ("contents must survive block break/pickup").
- Minecraft-version-specific: The 1.8.9 `getDrops`/`harvestBlock`/`spawnAsEntity` forms are 1.8.9-specific (`dropBlockAsItem` overload taking a stack is absent).
- Forge-version-specific: `ItemFluidContainer` slave is Forge.
- Mod-specific: NBT key names (`tank`, `capacity`, `item_no`, `item_i`, `Size`) and the sneak-wrench/stick pickup gesture are mod-specific.
## Verification
Extra Utilities M15: "In-game verification (user-verified 2026-11-27, all pass): both
drums render + craft, fill/empty with buckets, pipes/IFluidHandler in/out, comparator
levels, chat readout, stick/sneak-wrench pickup retaining contents, item
tooltip/name/colour by fluid, breaking drops contents, save/load, full regression."
OpenBlocks Tank: COMPLETED, "user-confirmed"; fix loops 1–6 listed. **RUNTIME (user-reported, per document)**.
## Evidence
`extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` (lines ~1359–1443), `## Milestone 2` (lines ~114–169); `openblocks/OpenBlocks-1.8.9/docs/PORTING_LOG.md` → `## 2026-09-12 — Feature: Tank (fix loop 6 …)` (lines ~769–779); `staging\_audit\openblocks.md` §G, §H.
## Limitations
OpenBlocks' root cause for the empty drop is explicitly **unknown statically**; its fix
is documented as a robust workaround, not a proven root-cause repair. The tank fix's
"user-verified" status was, at audit time, qualified ("deployed, awaiting retest" for a
related texture-bleed). OpenBlocks tank contents are 16 buckets / xpJuice per its docs.

---

# TE-012 — TE registration names/ids and registry-name preservation
## Origin
- Original mod: Mekanism, Applied Energistics 1, Extra Utilities, Friendly Chests
- Original Minecraft version: 1.7.10 / 1.5.2 / 1.6.4 / 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `mekanism/PORTING/PORTING_LOG.md`; `ae1/port-1.7.10/PORTING/ARCHITECTURE.md`; `extrautilities-1.8.9/PORTING_LOG.md`
- Relevant section: Mekanism `## FIX-3` ("Preserves registry names"); AE1 `ARCHITECTURE.md` §Package/source identity; Extra Utilities `## Milestone 2` item 8
## Problem
TE registry ids/names must be stable across porting and must match block↔TE pairing; a
missing or mis-named registration causes NBT save failure or crashes (see TE-020).
## Root Cause
Not a single defect; documented as a design/identity requirement: keep registry names,
TE id strings, NBT keys, config keys, unlocalized names identical to the source; register
every base TE.
## Incorrect Approaches
- Registering the same TE twice (Mekanism P0-4, see TE-001).
- Forgetting a base TE registration (IC2, see TE-020).
## Correct Solution
- Mekanism: removed the duplicate but "Preserves registry names."
- AE1: "Keep `appeng.*` packages, class names, **TE registry strings**, NBT keys, config
  keys, unlocalized names, and the `AE` channel; renames only when forced, each logged."
  Registration via `GameRegistry.registerBlock(...)`; `GameRegistry.registerTileEntity`.
- Extra Utilities: "New TE registered `ExtraUtilities_filingCabinet`; GUI handler via
  `NetworkRegistry`."
## Technical Explanation
On 1.8.9 `GameRegistry.registerTileEntity` binds a class to a string id; that id is written
into chunk NBT and must be unique and stable. The AE1 example (sub-block-per-metadata
model) registers TE/createTileEntity by metadata order so each metadata value maps to a
distinct TE.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: No.
- Forge-version-specific: `GameRegistry.registerTileEntity` (1.8.9) is the mechanism; the AE1 1.7.10 port used the same call.
- Mod-specific: The exact naming scheme (`ExtraUtilities_filingCabinet`, `appeng.*`, camelCase vs snake_case) is mod-specific.
## Verification
Mekanism FIX-3: server reaches `Done`; names preserved. AE1: identity policy recorded in
`ARCHITECTURE.md`; partial server-verified slice. Extra Utilities: build GREEN + registry
entry in the jar. **BUILD_VERIFIED / server-smoke**; some mods additionally user-verified.
## Evidence
`staging\_audit\mekanism.md` §G (FIX-3), §K; `staging\_audit\lp-tinkers-ae1.md` (AE1 §I "Keep appeng.* … TE registry strings"); `staging\_audit\extrautilities.md` §K; `extrautilities-1.8.9/PORTING_LOG.md` line ~165.
## Limitations
Naming conventions differ across mods (AE1 asset namespace `appeng` though mod id is
`AppliedEnergistics`); do not assume a rename is safe without a `FMLMissingMappings`
entry (see TE-014).

---

# TE-013 — `getStateFromMeta`/`getMetaFromState` and metadata preservation
## Origin
- Original mod: Actually Additions (1.11.2→1.8.9); Thermal Expansion (1.7.10→1.8.9); Friendly Chests
- Original Minecraft version: 1.11.2; 1.7.10; 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `actually additions/PORTING/ARCHITECTURE.md`; `archive\thermal series\PORTING_LOG.md`; `Friendly-Chests-1.8.9/docs/PORTING_LOG.md`
- Relevant section: Actually Additions `ARCHITECTURE.md` → "Adaptation decisions (forced by 1.8.9)" item 1; Thermal Expansion Copy B `PORTING_LOG.md` §"2026-09-08 — Session 3" (B-INV); Friendly Chests §"Session 6"
## Problem
Metadata has to be preserved across the 4-bit→IBlockState transition without collapsing
distinct block states. Thermal Expansion: "`getMetaFromState` returning constant 0
collapsed 8 states onto one global id (chunk corruption)." Friendly Chests: client
rendered singles / server pairs.
## Root Cause
Thermal Expansion B-INV: a non-bijective `getMetaFromState`. Friendly Chests: `isChestAt`
read `tile.getBlockMetadata()`, which on the client is **render-stripped** (TYPE bits
removed).
## Incorrect Approaches
- Returning a constant from `getMetaFromState` (collapses states → chunk corruption).
- Reading `getBlockMetadata()` on the client when exact metadata is required (render-stripped).
## Correct Solution
- Thermal Expansion: fixed with a **bijective 0–7 mapping**.
- Actually Additions: keep `PropertyInteger meta` scheme; encode 1.11.2 multi-property
  states into meta; `BlockBase` uses `PropertyInteger meta`, `getStateFromMeta`/
  `getMetaFromState`.
- Friendly Chests: read the raw `tile.blockMetadata` via an access transformer on
  `TileEntity.field_145847_g`.
## Technical Explanation
1.8.9 derives block-state ids as `blockId << 4 | metadata` (only 16 states per block) per
  the IC2 audit; each block needs a bijective metadata↔state map. The client strips
  rendering-only bits from `getBlockMetadata()`, so logic that needs the raw metadata must
  use the raw field (AT) — the same field also matters for TE identity decisions.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: Yes — 16-states-per-block limit and the render-stripped client metadata are 1.8.9 facts.
- Forge-version-specific: Access transformer on `TileEntity.field_145847_g`.
- Mod-specific: The meta bit layouts (facing|type, bijective 0–7) are mod-specific.
## Verification
Thermal Expansion Copy B: documented as fixed (B-INV, session 3). Friendly Chests: fixed
+ user PASS ("Client renders singles / server pairs"). Actually Additions: architectural
policy, compile-level. **RUNTIME (user-reported, per document)** for Friendly Chests / TE Copy B; policy-level for AA.
## Evidence
`staging\_audit\thermal-expansion.md` §G ("B-INV"), §K; `staging\_audit\actually-additions.md` §I, §K; `staging\_audit\baubles-friendlychests.md` §K (`TileEntity.field_145847_g`, client metadata), §G (Session 6).
## Limitations
The raw-metadata AT is a Friendly Chests-specific fix; other ports encode the needed
information in the block state or a TE field instead.

---

# TE-014 — World-save compatibility (`FMLMissingMappings`) when registry names change
## Origin
- Original mod: Actually Additions (r26 fork → curated backport)
- Original Minecraft version: 1.11.2 (reference) / 1.7.10 (fork lineage)
- Target Minecraft version: 1.8.9
- Source document: `actually additions/PORTING/ASSUMPTIONS.md`; `actually additions/PORTING/FEATURE_LEDGER.md`; `actually additions/PORTING/API_DELTA.md`
- Relevant section: `ASSUMPTIONS.md` → "Mission parameters" (SAVE COMPAT) and "Naming decision (REVOKED — user curates)"; `FEATURE_LEDGER.md` row B1; `API_DELTA.md` `## 8. Registries / lifecycle`
## Problem
Whether existing worlds (and TE data) load after a registry/asset rename
(camelCase→snake_case), and how to keep them loadable.
## Root Cause
Not established as a runtime defect; this is a **policy question**. The docs disagree:
one set plans a mass rename with `FMLMissingMappings` remaps; another (self-marked
REVOKED) cancels the rename and therefore needs no remap table.
## Incorrect Approaches
None documented as a runtime failure.
## Correct Solution
- `API_DELTA.md` `## 8`: 1.8.9 has `FMLMissingMappingsEvent` + `MissingMapping.remap`
  (so old ids can be remapped to new names at world load).
- The **REVOKED** decision in `ASSUMPTIONS.md`: "Existing r26 content keeps its current
  names … No mass rename, no save-format change, no `FMLMissingMappings` table needed."
  The mission-parameters row still says SAVE COMPAT "r26 1.8.9 worlds: yes, via
  `FMLMissingMappingsEvent` remaps."
## Technical Explanation
`FMLMissingMappingsEvent` fires when a world references a block/item name that no longer
exists; `MissingMapping.remap(newName)` re-points it. If nothing is renamed, no mapping
table is required. TE names are registry strings inside chunk NBT (see TE-012), so a
rename also needs a mapping if TE-bearing worlds must load.
## Applicability
- Universal: Yes as a decision point.
- Minecraft-version-specific: `FMLMissingMappingsEvent` + `MissingMapping.remap` are present in 1.8.9 (per AE1-189 API_DELTA §8).
- Forge-version-specific: Yes.
- Mod-specific: The camelCase↔snake_case examples are Actually Additions-specific.
## Verification
No runtime test recorded. The audit lists the two positions as a **contradiction** (item 5,
7) and does not resolve it. **Documentation/plan-level only.**
## Evidence
`staging\_audit\actually-additions.md` §H, §P items 5/7, §K (General Forge → `FMLMissingMappingsEvent`); `staging\_audit\_HARVEST_crosscut.md` (actually-additions §P1, P7); `staging\_audit\ae1-189.md` §K (API_DELTA §8).
## Limitations
The docs self-cancel (REVOKED naming decision). Do not treat either the "remap needed" or
"no remap needed" statement as verified; the audit reports both verbatim.

---

# TE-015 — Comparator output derived from TE contents
## Origin
- Original mod: Extra Utilities (Drum; Survivalist Generator)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `extrautilities-1.8.9/PORTING_LOG.md`
- Relevant section: `## Milestone 15 -- Drum` (lines ~1370–1371, ~1441); `## Milestone 11` (generator, line ~995)
## Problem
The block's comparator signal must reflect the TE's stored fill/energy.
## Root Cause
Not a defect; a fidelity requirement. The source defines the formula explicitly.
## Incorrect Approaches
None documented.
## Correct Solution
Port the source formula, and override the 1.8.9 comparator method with the correct
signature. Drum: comparator from fill = `amount*14/capacity`, floor, **+ 1**. Survivalist
Generator: "comparator from [energy]" stored in the TE.
## Technical Explanation
1.8.9 comparator output is computed by the block from its TE state (e.g.
  `getComparatorInputOverride`); the audit notes a "2-arg comparator" in the 1.8.9
  evidence. The `+1` offset matches the source's intended level range (1..15).
## Applicability
- Universal: Yes.
- Minecraft-version-specific: The comparator override signature is version-specific (the audit notes "2-arg comparator" on 1.8.9).
- Forge-version-specific: No.
- Mod-specific: `amount*14/capacity+1` is the Extra Utilities drum formula; capacities 256,000 mB (iron) / 65,536,000 mB (bedrockium).
## Verification
Drum: user-verified 2026-11-27 including "comparator levels". **RUNTIME (user-reported, per document)**.
## Evidence
`extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 15` and `## Milestone 11` (line ~995); `staging\_audit\extrautilities.md` §K (XU drum capacities; comparator formula).
## Limitations
Formula is mod-specific; do not generalize the `+1` offset to other mods.

---

# TE-016 — Capability attach to a TE / player
## Origin
- Original mod: Refined Storage (`refined storage porting project`); Baubles
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project/PORTING/PORTING_STATUS.md`; `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: Refined Storage `## GRID SHIFT-PULL FIX 2026-10-08`; Baubles `## M2 fix 2`
## Problem
Capabilities that auto-attach on later versions are only **registered** on 1.8.9 and may
not be attached to the expected object. Refined Storage: shift-click OUT of the grid
silently did nothing because `player.getCapability(ITEM_HANDLER_CAPABILITY)` was always
null. Baubles: a nested `AttachCapabilitiesEvent.Item` subscription never fired.
## Root Cause
Refined Storage: "1.8.9 Forge only REGISTERS that capability, never attaches it to
players (verified in Forge sources), so it is always null." Baubles: the nested-Item
subscription never fired.
## Incorrect Approaches
- Assuming `player.getCapability(ITEM_HANDLER_CAPABILITY)` returns a handler on 1.8.9.
- Subscribing to the nested `AttachCapabilitiesEvent.Item` (Baubles: "the nested-Item subscription never fires").
## Correct Solution
- Refined Storage: wrap explicitly — `new PlayerMainInvWrapper(player.inventory)`.
- Baubles: subscribe to the **parent** `AttachCapabilitiesEvent` and filter `instanceof Item` (via `itemCapabilityAttach`).
## Technical Explanation
On 1.8.9 a capability's registration does not imply an attach event fires for every
target; code must attach or wrap manually where Vanilla/Forge does not. `ItemHandlerHelper.insertItem`
null-guards into a silent no-op, which hides the missing handler.
## Applicability
- Universal: Partial — capability attach semantics differ by version.
- Minecraft-version-specific: Yes — 1.8.9 capability-attach behaviour.
- Forge-version-specific: Yes.
- Mod-specific: `PlayerMainInvWrapper` / `AttachCapabilitiesEvent` filter are examples.
## Verification
Refined Storage: "Redeployed … Prism jar 0 hits twice. Awaiting user retest (grid shift-click both directions)." Later committed `74194a5` with "user-verified in Prism". Baubles: "M2 fix 2"; its `PORTING_STATUS.md` says port done but `PORTING_LOG.md` headings still say "AWAITING USER TEST" (audit contradiction). **BUILD_VERIFIED** with user-test claims per docs.
## Evidence
`staging\_audit\refined-storage.md` §G, §K items 16–18; `staging\_audit\baubles-friendlychests.md` §G (M2 fix 2), §K, §P item 2.
## Limitations
Baubles' own docs disagree on whether the nested-Item subscription "provably never fires"
(`ARCHITECTURE.md`) or the mechanism is "unresolved" (`PORTING_LOG.md`) — record both,
resolve neither.

---

# TE-017 — Ghost tile: auto-created empty TE shadowing the restored one
## Origin
- Original mod: DartCraft (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `DartCraft-1.8.9/docs/PORTING_LOG.md`; `DartCraft-1.8.9/docs/KNOWN_ISSUES.md`
- Relevant section: `PORTING_LOG.md` §"2026-09-20 — ghost-tile hunt"; `DEVIATIONS.md` #6
## Problem
TileBox contents lost on round-trip; an auto-created empty tile shadowed the restored one.
## Root Cause
`Chunk.setBlockState:733-741` auto-creates an empty tile entity, which then shadows the
one being restored.
## Incorrect Approaches
None documented for the final fix.
## Correct Solution
"Purge auto-created empty tile (`removeTileEntity` after `setBlockState`, before install)
+ `updateContainingBlockInfo()`." Closed as C1 — "VERIFIED fixed (ghost-purge +
`updateContainingBlockInfo`)", after an initial "auto-created empty tile" root-cause
correction.
## Technical Explanation
When a block is set, 1.8.9's chunk code can create a default `TileEntity` for a
`BlockContainer`; a subsequent explicit install must first remove that placeholder, and
`updateContainingBlockInfo()` must run so the TE's cached block info matches.
## Applicability
- Universal: Yes as a trap for `BlockContainer` TEs restored programmatically.
- Minecraft-version-specific: Yes — `Chunk.setBlockState` auto-creation is 1.8.9 code path.
- Forge-version-specific: No.
- Mod-specific: DartCraft's chest-box handling.
## Verification
KNOWN_ISSUES C1: "VERIFIED fixed … user PASS Survival-only." **RUNTIME (user-reported, per document)**.
## Evidence
`staging\_audit\dartcraft.md` §G ("ghost-tile hunt"), §K (Mod-specific: "`Chunk.setBlockState:733-741` auto-creates an empty tile").
## Limitations
The audit read documentation only; the exact `Chunk.setBlockState` line numbers are the doc's.

---

# TE-018 — `TileEntity.validate()` must call `super.validate()`
## Origin
- Original mod: Extra Utilities; openblocks implied
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `extrautilities-1.8.9/PORTING_LOG.md`
- Relevant section: `## Milestone 1` item 8; `## Milestone 11` item 1
## Problem
`TileEntity.validate()` overridden without calling `super` left `tileEntityInvalid`
uncleared.
## Root Cause
1.8.9 needs the `super.validate()` call to clear `tileEntityInvalid`; the source skipped it.
## Incorrect Approaches
- Overriding `validate()` without `super.validate()` (the source behaviour, explicitly labelled a DEVIATION in the port).
## Correct Solution
`TileEntity.validate()` now calls `super.validate()`. Labelled `// DEVIATION (LIFECYCLE):
source skipped it; 1.8.9 needs it to clear `tileEntityInvalid`."` The same pattern recurs
at `## Milestone 11` item 1 ("M1 precedent").
## Technical Explanation
`TileEntity.validate()` in 1.8.9 clears the invalid flag; an override that does not chain
to `super` can leave the TE flagged invalid and cause it to be dropped/unregistered
incorrectly.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: Yes — the `tileEntityInvalid` clearing behaviour.
- Forge-version-specific: No.
- Mod-specific: No.
## Verification
Documented as a labelled deviation; builds GREEN. **BUILD_VERIFIED**; no dedicated
runtime test cited for this item.
## Evidence
`extrautilities-1.8.9/PORTING_LOG.md` lines ~52–54 and line ~972; `staging\_audit\extrautilities.md` §K ("`TileEntity.validate()` needs `super.validate()`").
## Limitations
The port labels it a deliberate deviation from source; it is not claimed to be a source
bug.

---

# TE-019 — `TileEntity.worldObj` is `protected` on 1.8.9; use `getWorld()`
## Origin
- Original mod: LogisticsPipes (plan; verified against 1.8.9) and generally
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `lp/LP_1.8.9_PORT_DELTA.md`; `lp/LP_1.8.9_VERIFICATION_MATRIX.md`
- Relevant section: LP delta `§1 S9` (lines 109–113); matrix `§B C4`
## Problem
External code accessing `TileEntity.worldObj` directly fails to compile on 1.8.9.
## Root Cause
1.8.9 makes the `worldObj` field `protected`; external access must use `getWorld()`.
## Incorrect Approaches
- Direct field access from outside the TE/subclass.
## Correct Solution
Call `getWorld()`.
## Technical Explanation
Visibility narrowing between versions; the field still exists for subclasses.
## Applicability
- Universal: Yes as an API fact.
- Minecraft-version-specific: Yes (1.8.9).
- Forge-version-specific: No.
- Mod-specific: No.
## Verification
The audit quotes the LP verification matrix as a verified claim ("verified in matrix §B
C4"). **Documentation-level**; LP has no implementation.
## Evidence
`staging\_audit\lp-tinkers-ae1.md` §K ("`TileEntity.worldObj` is `protected` in 1.8.9; external access must use `getWorld()`").
## Limitations
"Verified" here means verified against 1.8.9 sources/bytecode in the LP docs, not a
compiled LP port (the LP project had no code at audit time).

---

# TE-020 — Missing base TE registration causes NBT save failure
## Origin
- Original mod: IC2 Classic (`porting ic2c to 1.8.9 project`, 1.10.2 source)
- Original Minecraft version: 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `porting ic2c to 1.8.9 project/PORTING/AUDIT.md`; `porting ic2c to 1.8.9 project/PORTING/PORTING_STATUS.md`
- Relevant section: `AUDIT.md` §"Fixed by this audit" #8; `PORTING_STATUS.md` §Done
## Problem
A base `TileEntityBlock` was never registered, causing NBT save failure.
## Root Cause
The concrete machine TEs were registered but the shared **base** TE class was not, so the
base TE's data could not be saved/loaded. (The audit words it: "the base `TileEntityBlock`
… was never registered".)
## Incorrect Approaches
None documented.
## Correct Solution
Register the base TE class (in addition to the concrete subclasses) so its NBT round-trips.
## Technical Explanation
On 1.8.9 the TE id→class mapping is written into chunk NBT; if a base TE is instantiated
but never registered, its data is not persisted correctly. Registering every TE class
(base and subclass) avoids the failure.
## Applicability
- Universal: Yes as a checklist item.
- Minecraft-version-specific: No.
- Forge-version-specific: `GameRegistry.registerTileEntity`.
- Mod-specific: IC2 Classic's `TileEntityBlock` hierarchy.
## Verification
Listed under `AUDIT.md` §"Fixed by this audit" #8 and `PORTING_STATUS.md` §Done. **BUILD_VERIFIED / audit-level**; client re-tests were pending for the surrounding slice.
## Evidence
`staging\_audit\ic2-classic.md` §G.2 (#8) and §M ("Forgetting a base TE registration"); `staging\_audit\_HARVEST_knowledge.md` line 1129.
## Limitations
The audit report does not quote the loader-time exception text; treat the causal wording
as the document's.

---

## Open Questions
1. **Mekanism `shouldRefresh` exclusion list** (TE-002): the doc states `facing`/`active`/`recipe` are excluded because they come from `getActualState`; the full property set and any other mod's equivalent list were not enumerated in the audited docs.
2. **`isGlobalRenderer` alternative** (TE-003): is `RenderWorldLastEvent` universally the right substitute, or are there cases (very large render counts) where an event-based redraw is too costly? Not documented.
3. **S35 re-render** (TE-004/TE-005): which 1.8.9 TE classes need `markBlockRangeForRenderUpdate` from `onDataPacket` — all client-visible TEs, or only those with derived/model state? Only Refined Storage documents a concrete set.
4. **NBT `id` string change** (TE-010): the AE1-189 audit states cross-version SAVE_COMPAT = no; the exact 1.8.9 NBT shape and whether any world-migration path exists is not documented.
5. **FMLMissingMappings** (TE-014): whether the Actually Additions rename happened at all is contradictory in the docs; no remap table content is quoted anywhere in the audited set.
6. **Base-TE registration** (TE-020): the audit does not quote the failure exception or whether the fix was tested, only that it was "fixed by this audit".
7. **Client render-stripped metadata** (TE-013): the AT field (`TileEntity.field_145847_g`) is Friendly Chests-specific; whether other ports hit the same client-metadata trap is not documented outside that one project.
8. **`chunkExists` guard version differences** (TE-009): the AE1 fix is a 1.7.10 port resource; whether the same guard compiles unchanged on 1.8.9 (`ChunkProviderServer.chunkExists + provideChunk`) is asserted in the crosscut note but not shown as a completed 1.8.9 build.
