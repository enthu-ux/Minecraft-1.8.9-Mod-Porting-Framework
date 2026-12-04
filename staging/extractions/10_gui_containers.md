# 10 — GUI & Containers (GUI-)

Extraction of reusable technical knowledge for the universal Minecraft 1.8.9 mod-porting
framework. Prefix `GUI-`. Sources are the per-mod audit reports under
`staging/_audit/*.md` (sections F/G/K/M/N/O/P), the consolidated
`staging/_audit/_HARVEST_knowledge.md`, and the original port documents under
`C:\Users\wassi\Desktop\minecraft mods\`. Everything below is transcribed from those
documents; nothing was re-verified against running code. Compile-level success is reported
as `BUILD_VERIFIED`. Cross-mod transfer is **not** assumed.

---

# GUI-001 — `GuiContainer.drawScreen` dims the background itself (do not call `drawDefaultBackground()` as well)

## Origin
- Original mod: Baubles 1.5.2
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `baubles\Baubles 1.8.9\PORTING_LOG.md`; audit `staging\_audit\baubles-friendlychests.md`
- Relevant section: `PORTING_LOG.md` → `### M3b fix: baubles GUI background darker than vanilla` (lines 425–437); audit §K line 131 / §G line 87 / Executive Summary line 148

## Problem
The ported Baubles GUI dimmed the world/HUD behind it almost to black, versus the normal
single dim behind a vanilla inventory.

## Root Cause
The ported `drawScreen` called `drawDefaultBackground()` **and** `super.drawScreen()`. The
same two calls exist in the 1.12.2 source, but in 1.8.9 `GuiContainer.drawScreen` already
dims the background itself (the first statement of the vanilla method), so the dim was
applied **twice**. (Classification in the log: "SEMANTIC super-behavior diff".)

## Incorrect Approaches
Carrying both `drawDefaultBackground()` and `super.drawScreen()` over from the 1.12.2 source
verbatim. (The audit frames this as the recurrence class "GUI double-dim".)

## Correct Solution
Drop the explicit `drawDefaultBackground()` call; let `super.drawScreen()` dim exactly once
(vanilla parity, "identical pixels to a vanilla container screen").

## Technical Explanation
`GuiContainer.drawScreen` in 1.8.9 begins by drawing the default background/dim; a second
`drawDefaultBackground()` in a subclass double-applies it. This is a super-class behaviour
difference between 1.8.9 and 1.12, not a geometry or texture problem. (The log notes the
darker surface was initially suspected to be a "view-dependent lighting artifact" and was
checked per protocol.)

## Applicability
- Universal: Yes — any 1.8.9 `GuiContainer` subclass ported from a version whose
  `GuiContainer` did not self-dim.
- Minecraft-version-specific: The self-dim is a 1.8.9 `GuiContainer` behaviour.
- Forge-version-specific: Not stated.
- Mod-specific: No.

## Verification
BUILD_VERIFIED (rebuilt GREEN, zero warnings) with **screenshot evidence**; jar SHA256
recorded and Prism copy hash-matched. The log states "NOT committed (commit M3b after this
retest)", i.e. the fix was deployed for retest. RUNTIME (final user pass) is not asserted
here.

## Evidence
- `baubles\Baubles 1.8.9\PORTING_LOG.md` → `### M3b fix: baubles GUI background darker than
  vanilla` (lines 425–437).
- `staging\_audit\baubles-friendlychests.md` §G line 87, §K line 131, Executive Summary line 148;
  `_HARVEST_knowledge.md` lines 235, 251.

## Limitations
Only a screenshot-based fix at the time of the log; the final user retest is not recorded in
the audited document set.

---

# GUI-002 — GUI textures & slot art: transparent-RGB flood-fill and replacing slot frames

## Origin
- Original mod: Baubles 1.5.2 (slot-7 divider); offhand (1.9); Tinkers' Construct (armor ghost icons)
- Original Minecraft version: 1.12.2 (Baubles); 1.9 (offhand); 1.7.10 (Tinkers')
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `baubles\Baubles 1.8.9\PORTING_LOG.md`; `offhand\PORTING_LOG.md`; `tinkers construct\BACKPORT_STATUS.md`; audit `staging\_audit\lp-tinkers-ae1.md`
- Relevant section: Baubles `## M3b` GUI texture lines / `### M3b fix 2` slot-7 divider; offhand `## M4` texture-override lines; Tinkers' `§Testing Round 4` / `§Investigation` slot-background lines

## Problem
GUI and slot sprites showed artifacts: stray RGB under transparency (halos), a wrong
background under empty slots, and missing slot frames. Each port needed the right slot art
and a clean alpha-flooded texture.

## Root Cause
Three distinct documented causes:
1. **Stray RGB under transparent pixels.** `expanded_inventory.png` had residual colour under
   transparent texels, which the 1.8.9 render path exposed; source `ring.png` did not (its
   transparent regions were already black-on-black, so the mandated flood-fill was a byte-level
   no-op). (Baubles `## M3b` GUI texture lines.)
2. **Slot-7 donor divider.** Pasting the 18×18 ring cell into slot 7 carried the donor's
   inter-slot divider (`dark 373737`) into a panel-adjacent edge where the source is panel
   gray `c6c6c6`. (Baubles `### M3b fix 2`.)
3. **Dropped `getBackgroundIconIndex` override.** Tinkers' `SlotArmorCopy` dropped the
   1.7.10 `getBackgroundIconIndex` override under a "no 1.8 equivalent" note; 1.8.9 instead
   draws an empty-slot background via `getSlotTexture()`. (Tinkers' `§Testing Round 4`.)

## Incorrect Approaches
- Copying a texture without an alpha/transparent-RGB pass, then seeing halos.
- A blanket note "no 1.8 equivalent" for a slot-background method that has a 1.8.9
  replacement (`getSlotTexture`).
- The offhand `RENDERING.md` `§Strategy per feature` says GUI slot art is a "vanilla-texture
  override … not code-drawn frames", while `PORTING_LOG.md` `§M5` describes the HUD slot as
  "code-drawn frame" — the audit records this as a contradiction, not resolved.

## Correct Solution
- Flood-fill transparent RGB per pixel (opaque pixels and alpha untouched) for GUI art that
  has residual colour; keep the source bytes where the fill is a no-op (verified per-pixel).
- Repaint a donor divider that lands on a panel-adjacent edge to the exact source match
  (Baubles slot 7: row y79 x96..111 → `c6c6c6`).
- For empty armor slots, override `getSlotTexture()` to return
  `ItemArmor.EMPTY_SLOT_NAMES[armorType]`, mirroring vanilla `ContainerPlayer$1`;
  `GuiContainer.drawSlot` draws it when the slot is empty.

## Technical Explanation
`GuiContainer.drawSlot` draws the `Slot` background only when the slot is empty; 1.8.9's
slot background is a `getSlotTexture()` ResourceLocation (vanilla `ContainerPlayer$1`
returns `ItemArmor.EMPTY_SLOT_NAMES[...]`). Transparent-RGB flood-fill is a texture-fixture
fix, not engine change. Baubles also documents that the 1.8.9 jar **lacks** the
`empty_armor_slot_shield` sprite (only the four armor ones exist) — relevant to offhand's
slot frame override.

## Applicability
- Universal: The flood-fill and `getSlotTexture` mechanisms are general 1.8.9 practices.
- Minecraft-version-specific: `getSlotTexture()` and the empty-slot draw path are 1.8.9.
- Forge-version-specific: `ContainerPlayer$1` is a vanilla inner class used as the parity model.
- Mod-specific: The exact pixel coordinates (Baubles slot 7, offhand (76,61)-(93,78)) are mod-specific.

## Verification
- Baubles: pixel dumps / ImageIO scripts, "opaque count identical (29598)", zoom-verified,
  jar SHA256 + Prism hash match; NOT committed at the time of the fix.
- Tinkers': "`getSlotTexture` override deployed, UNVERIFIED — first thing to confirm"
  (`§Known Problems`); Round-4 fix "UNVERIFIED — user to confirm".
- offhand: texture override described as byte/pixel-verified (2531 ex-diff region documented).

## Evidence
- `baubles\Baubles 1.8.9\PORTING_LOG.md` lines 288–302, 407–412; `RENDERING.md` §Textures.
- `tinkers construct\BACKPORT_STATUS.md` → `§Testing Round 4` (lines 307–317), `§Investigation`
  lines 143–147, `§Known Problems` line 204; `staging\_audit\lp-tinkers-ae1.md` lines 204, 215, 249.
- `offhand\PORTING_LOG.md` → `## M4` lines 189–195, 220–221; `staging\_audit\offhand-189fix.md`
  lines 254–256 (contradiction).

## Limitations
Tinkers' ghost-icon fix is explicitly UNVERIFIED. The offhand slot-art description is
internally contradictory ("not code-drawn frames" vs "code-drawn frame"). The flood-fill is
fixture-specific.

---

# GUI-003 — GUI button update from the netty thread → client NPE (Mekanism `GuiTeleporter.updateButtons`)

## Origin
- Original mod: Mekanism (abandoned 1.8.9 branch; source 1.7.10)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism\PORTING\PORTING_LOG.md`; `mekanism\PORTING\PORTING_STATUS.md`
- Relevant section: `PORTING_LOG.md` → `## FIX-7 — portable teleporter disconnect (client NPE in packet handler)`; `PORTING_STATUS.md` → `## Known bugs / issues` (P0-7)

## Problem
The Mekanism portable teleporter could disconnect the player in single-player: a
`NullPointerException` at `GuiTeleporter.updateButtons()` `publicButton.enabled = false`.

## Root Cause
`PacketPortableTeleporter` handles `DATA_RESPONSE` on the **netty thread**. If the reply is
processed while the client is inside `displayGuiScreen()` (`currentScreen` set but `initGui()`
has not created the buttons yet), the button field is null at `updateButtons()` and the NPE
drops the connection.

## Incorrect Approaches
The source mutated the live `GuiTeleporter` directly from the network handler and read
`Minecraft.currentScreen` there — off the main thread and before `initGui()` completes.

## Correct Solution
Schedule the GUI update onto the client thread via
`Minecraft.getMinecraft().addScheduledTask(...)` (reobfuscated `Minecraft.func_152344_a`) in
`ClientProxy.handleTeleporterUpdate`. This removes the race and follows the 1.8.9 rule that
no world/GUI work happens off the main thread.

## Technical Explanation
`Minecraft implements IThreadListener`; `addScheduledTask` posts the runnable to the client
tick loop, by which point `initGui()` has populated the button list. This is the GUI-facing
half of the same threading rule as the general network-scheduler record (see the networking
file's NET-002/NET-007).

## Applicability
- Universal: Yes — any GUI mutation driven from a packet handler.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: `Minecraft.addScheduledTask`.
- Mod-specific: The specific `GuiTeleporter` bug is Mekanism's.

## Verification
`PORTING_STATUS.md` P0-7 is "fixed (user-verified)"; `javap` shows the scheduled task in the
reobf jar; user re-tested in-game. No stored evidence file in the audited doc set.

## Evidence
- `mekanism\PORTING\PORTING_LOG.md` lines 134–147.
- `mekanism\PORTING\PORTING_STATUS.md` `## Known bugs / issues` P0-7; `staging\_audit\mekanism.md`
  line 134/167/223; `_HARVEST_knowledge.md` lines 1575, 1608.

## Limitations
User-verified per the docs, no evidence file. This record deliberately duplicates the origin
of the networking file's NET-007 because the parent grouped the GUI-button NPE under this
subsystem as well.

---

# GUI-004 — GUI side-tabs must be the real framework, not a hand-rolled approximation

## Origin
- Original mod: DartCraft Beta 0.1.20
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `DartCraft-1.8.9\docs\PORTING_LOG.md`; `DEVIATIONS.md`; `KNOWN_ISSUES.md`; `SOURCE_MAP.md`
- Relevant section: `PORTING_LOG.md` lines 323–344 ("GUI overlay text" #3, tab restore, rewrite); `DEVIATIONS.md` #22; `KNOWN_ISSUES.md` C13; `SOURCE_MAP.md` line 122

## Problem
DartCraft's engine/infuser GUIs lost the 1.5.2 collapsible TE side-tabs ("Output/Information/
Error"). The port first folded them into always-on `drawString` overlays (which covered the
tanks/inventory), then restored them with a self-contained `gui/GuiTab.java`, which the user
rejected, then rewrote them using the real Thermal Expansion 1.8.9 CoFH tab framework copied
under `bluedart.*`.

## Root Cause
The tab chrome is non-trivial (right-edge stacked tabs, open/close animation, sibling-close,
per-side last-tab reopen, tab skins + icons). A hand-rolled approximation did not match; and
CoFH/TE are not dependencies, so the framework had to be copied, not depended on.

## Incorrect Approaches
- Folding tab content into always-on overlays (overlapped tanks/inventory).
- A self-contained `GuiTab` approximation (user-rejected: "i want a rewrite, just take the
  tab code from thermal expansion, COPY IT").

## Correct Solution
Copy the TE 1.8.9 CoFH tab framework into `bluedart.*` (no CoFH class bundled, so no clash):
`gui/GuiRoot`, `gui/SessionVars`, `gui/element/ElementRoot`, `gui/element/TabRoot` (TE
source verbatim; only skin paths changed), `render/IconRegistry`, `render/RenderUtils`,
`util/CoreUtils`, `client/GuiIconRegistrar`; delete `GuiTab.java`; use the real cofh
`Tab_Right/Left.png` skins; register icons via `TextureStitchEvent.Pre`. `GuiEngine`/
`GuiForceInfuser` extend `GuiRoot`; tabs are `TabRoot` subclasses added in `initGui()`, drawn
from the background layer with absolute coords (`GuiRoot.drawTabs`). Preserve 1.5.2 content
and `overlayColor` values (energy `0xD43B11`, info `0x1292EC`, error `0xFF0000`).

## Technical Explanation
Repackaging the TE framework under a different package gives identical behaviour without a
dependency or class-name clash. Client-only: the tab `GuiInventory` mixin uses the config
`"client"` section (verified first-class via `@SerializedName` in the decompiled
`MixinConfig`). The 8px/frame open/close animation and `SessionVars` last-tab reopen are
part of the real framework.

## Applicability
- Universal: The "copy the real framework rather than approximate it" lesson is general.
- Minecraft-version-specific: The TE 1.8.9 framework is 1.8.9; a different version needs its
  own framework source.
- Forge-version-specific: `TextureStitchEvent.Pre` icon registration.
- Mod-specific: The TE framework copy, tab content, and colors are DartCraft-specific.

## Verification
BUILD_VERIFIED ("Clean build GREEN (`F935907D…`), jar verified, deployed hash-matched, smoke
PASS (preInit clean, EULA stop)"). The user verdict on `F935907D` is PENDING
(`HANDOFF.md` "Verdicts on `0AAC9E5D` AND `F935907D` are PENDING"; `TESTING.md` M08 tab
checklist unchecked). Do not treat as runtime-verified.

## Evidence
- `DartCraft-1.8.9\docs\PORTING_LOG.md` lines 323–344; `DEVIATIONS.md` #22; `KNOWN_ISSUES.md`
  C13; `SOURCE_MAP.md` lines 122–123; `PORTING_STATUS.md` lines 7, 21, 51; `HANDOFF.md` line 5.
- `staging\_audit\dartcraft.md` lines 73, 220, 321.

## Limitations
The user rejected two earlier attempts; the final rewrite is only smoke/deploy-verified at
the time of the audit. The exact TE version copied is the local
`thermal expansion classic\ThermalExpansion-1.8.9` tree.

---

# GUI-005 — Progress-bar `short` truncation (GUI-side view of the container channel)

## Origin
- Original mod: Thermal Expansion 2.4.6.0 + CoFH Core 1.5.2.5
- Original Minecraft version: 1.5.2 (classic); 1.7.10 (archive)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `archive\thermal series\ARCHITECTURE.md`; `archive\thermal series\SESSION_HANDOFF.md`; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\PORTING_LOG.md`
- Relevant section: archive `ARCHITECTURE.md` → `### 13.3 Networking`; `SESSION_HANDOFF.md` → `## 6`; classic `PORTING_LOG.md` → `S6-D3` and `## Slice 6 client fix pass 3`

## Problem
GUI energy and tank bars displayed wrong/empty values because the vanilla container
progress-bar channel truncates to 16-bit, and (in the classic port) the fluid bar was empty
during the first unit of a job.

## Root Cause
- Server→client GUI values ride `ICrafting.sendProgressBarUpdate`/`updateProgressBar`; the
  wire (S31/S30) carries **shorts**, so values ≥ 65536 are corrupted.
- Classic: the GUI fluid progress bar drew `myTile.getTankLiquid()`, but the tank filled only
  at `processFinish` and `applyClientTank` nulled the fluid at amount 0 — so the bar stayed
  empty for the first unit.

## Incorrect Approaches
- Sending a full capacity/energy value on one bar (the 1.5.2 source behaviour).
- Nulling the client fluid at amount 0 (classic).

## Correct Solution
- Split each 32-bit value into lo/hi 16-bit halves on separate bar indices, **capacity
  first**, and reassemble on the client (see the networking file's NET-005 for the index map).
- Classic Crucible/Transposer: `getTankLiquid()` falls back to `renderLiquid` (the
  in-progress fluid) and `applyClientTank` keeps the fluid at amount 0 instead of nulling it.

## Technical Explanation
The bar channel preserves the mod's ad-hoc `int` indices but truncates the payload to short;
masking (lo = `v & 0xFFFF`, hi = `(v >> 16) & 0xFFFF`) reconstructs the value. The classic
port keys the fluid by a small render index (`TELiquids.getFluidRenderIndex`) because 1.8.9
has no compact int fluid id.

## Applicability
- Universal: The 16-bit truncation is a vanilla wire fact.
- Minecraft-version-specific: 1.8.9 (and earlier) progress-bar channel.
- Forge-version-specific: None beyond vanilla.
- Mod-specific: The bar index map and fluid-index scheme are Thermal Expansion specifics.

## Verification
- Archive: "Harness-verified at 120000 RF" (`ARCHITECTURE.md` `### 13.3`).
- Classic: `S6-F3-2` fixed; regression server smoke PASS (`asserts_matched=7`, `exceptions=0`);
  slice 6 GUI client-verified 2026-11-30. BUILD_VERIFIED + user-verified for the classic GUI.

## Evidence
- `archive\thermal series\ARCHITECTURE.md` `### 13.3` (lines 48–60); `SESSION_HANDOFF.md`
  `## 6` (lines 158–160); `PORTING_STATUS.md` lines 79, 134.
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\PORTING_LOG.md` `S6-D3` (line 981),
  `## Slice 6 client fix pass 3` (lines 1101–1129).
- `_HARVEST_knowledge.md` line 2328; `_HARVEST_crosscut.md` lines 970/972.

## Limitations
This is the GUI-side view of the same mechanism as NET-005; the two Thermal Expansion trees
use different index maps. Do not assume the map transfers between mods.

---

# GUI-006 — Shift-pull: players have no `ITEM_HANDLER_CAPABILITY` on 1.8.9 (wrap the player inventory)

## Origin
- Original mod: Refined Storage (1.11.2 → 1.8.9, "TREE B")
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `refined storage porting project\PORTING\PORTING_STATUS.md`
- Relevant section: `## Completed (slices 3+4a+4b combined)` → `GRID SHIFT-PULL FIX 2026-10-08`

## Problem
The RS grid's shift-pull (pull items into the player inventory from the grid) did nothing on
1.8.9.

## Root Cause
The code fetched the player inventory through
`player.getCapability(ITEM_HANDLER_CAPABILITY)`. On 1.8.9 Forge only **registers** the
`ITEM_HANDLER_CAPABILITY`; it never attaches it to players, so the lookup is always null.
`ItemHandlerHelper.insertItem` then null-guards into a silent no-op.

## Incorrect Approaches
Using `player.getCapability(ITEM_HANDLER_CAPABILITY)` (the 1.11.2 pattern). The push path
already worked because it never used capabilities.

## Correct Solution
Wrap the player inventory explicitly: `new PlayerMainInvWrapper(player.inventory)` in
`ItemGridHandler` and `ItemGridHandlerPortable`.

## Technical Explanation
On 1.8.9 the player inventory is a plain `InventoryPlayer`; `PlayerMainInvWrapper` adapts it
to the Forge `IItemHandler` surface. Because `ItemHandlerHelper.insertItem` silently no-ops
on null, the failure was invisible (no exception).

## Applicability
- Universal: Yes — use `PlayerMainInvWrapper(player.inventory)` on 1.8.9 instead of player
  capabilities.
- Minecraft-version-specific: 1.8.9 (capability registered but not attached to players).
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: The two handler classes are RS-specific.

## Verification
Hash-verified redeploy (`SHA256 361E7325…B710`, "Prism jar 0 hits twice"); "Awaiting user
retest (grid shift-click both directions)". BUILD_VERIFIED + deploy-verified; user result not
recorded.

## Evidence
- `refined storage porting project\PORTING\PORTING_STATUS.md` → `GRID SHIFT-PULL FIX 2026-10-08`.
- `_HARVEST_knowledge.md` lines 2082, 2034; `staging\_audit\refined-storage.md` §G lines 239–240.

## Limitations
User retest outstanding in the audited docs. The `silent no-op` behaviour of
`ItemHandlerHelper.insertItem` is cited from Forge source inspection.

---

# GUI-007 — Slot coordinate mapping: port the *canvas/layout*, not just the slot coordinates

## Origin
- Original mod: offhand (offhand backport from vanilla 1.9)
- Original Minecraft version: 1.9 (vanilla)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `offhand\PORTING_LOG.md`; `offhand\ARCHITECTURE.md`; audit `staging\_audit\offhand-189fix.md`
- Relevant section: `PORTING_LOG.md` → `## M4 — Inventory GUI slot` (lines 175–236); audit §K lines 163–171

## Problem
The offhand slot was added at the 1.9 coordinates but rendered "glued under the grid — not
like 1.9" because the surrounding canvas differs.

## Root Cause
"Same coords, different canvas." 1.9 moved its crafting cluster (result `144,36 → 154,28`;
grid `88,26 → 98,18`; label `86,16 → 97,8`) to free the offhand pocket at `(77,62)`; on the
1.8.9 canvas the slot shared an edge with the grid. `GuiInventory` has no offhand code — the
slot renders from the container plus a baked texture frame.

## Incorrect Approaches
Placing the slot at the 1.9 coordinates without moving/porting the rest of the crafting
layout and without updating the GUI texture frame.

## Correct Solution
Port the 1.9 layout:
- Container slots 0–4 moved to 1.9 coords via a slot-list accessor
  (`Container.inventorySlots = field_75151_b` exposed through `OffhandContainerAccess`); slot
  `x`/`y` are public fields. Indices/order/behaviour untouched.
- "Crafting" label at `(97,8)` via `MixinGuiInventory` (client config section);
  single verified SRG `GuiInventory.func_146979_b`.
- Texture: paste 1.9's full crafting block (`x75..170 y7..78` = the 2531-px 1.8.9↔1.9 diff)
  onto the 1.8.9 base; the offhand slot is at `(77,62)`, container index 45, backing
  `new Slot(playerInventory, 40, 77, 62)`.

## Technical Explanation
The 1.9 offhand slot is at container index 45, NBT slot 150 (unsigned; `(byte)-106`).
`transferStackInSlot` needs no change: index 45 falls into the generic else (merge `9..45`)
in **both** versions (1.8.9 `ContainerPlayer:174` verified identical), so shift-click never
targets the offhand. `@Invoker` only resolves members declared in the target class, so the
superclass `addSlotToContainer`/`func_75146_a` needed a `MixinContainer` +
`OffhandContainerAccess` forwarder.

## Applicability
- Universal: Yes — "same numbers ≠ same pixels" for slot layouts (the same lesson recurs for
  display transforms elsewhere in the audits).
- Minecraft-version-specific: The 1.9→1.8.9 layout diff is version-specific.
- Forge-version-specific: Mixin/`@Invoker` rules are toolchain-specific.
- Mod-specific: The offhand NBT id (`-106`/150) and container index 45 are vanilla 1.9 facts.

## Verification
"M4 GUI placement VERIFIED by user (2026-09-27): 'exactly like 1.9'." BUILD_VERIFIED (build
GREEN) + user-verified. Jar SHA256 `5CB7E485…BB1438`, Prism copy hash-matched, no Gradle
between verify/copy.

## Evidence
- `offhand\PORTING_LOG.md` lines 175–236; `offhand\ARCHITECTURE.md` §1.8.9 adaptations.
- `staging\_audit\offhand-189fix.md` line 76 (§C), lines 115/163–171 (§G/§K); `_HARVEST_knowledge.md`
  line 1689, 1715.

## Limitations
The texture override is a private-mod, client-side resources-only deviation (1.9 art pasted
onto 1.8.9). Deferred: creative-inventory offhand, shield art, unified index space.

---

# GUI-008 — Container slot indices & shift-click transfer routing (generic `transferStackInSlot` else / direct-field `SlotItemHandler`)

## Origin
- Original mod: offhand (1.9→1.8.9); Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.9 (offhand); 1.11.2 (RS)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `offhand\PORTING_LOG.md`; `refined storage porting project\PORTING\PORTING_STATUS.md`; audit `staging\_audit\offhand-189fix.md`
- Relevant section: offhand `## M4` (transferStackInSlot) and `## M1` (slot layout); RS `## Completed` → `DISK MANIPULATOR FREEZE FIX 2026-10-08`

## Problem
Two container-transfer defects: (a) shift-click routing for the new offhand index; (b) an NPE
on first slot touch in the RS disk manipulator (`SlotFilterType`).

## Root Cause
- offhand: no change needed at the source level, but the port must confirm the container
  index arithmetic. 1.8.9 `ContainerPlayer` derives armor slots from
  `getSizeInventory()-1-k`; the generic `else` block merges `9..45`, so an offhand slot at
  index 45 is never a shift-click target.
- RS: `SlotFilterType` passed `null` to the `SlotItemHandler` super and overrode only
  `getItemHandler()`. On 1.11 `getItemHandler()` is virtual; on 1.8.9 the slot reads its
  item-handler field directly, so the override is dead and the first slot touch NPEs
  (`StorageItemItemHandler.getStacks:52`).

## Incorrect Approaches
- Porting the 1.11 `getItemHandler()` virtual-override pattern to 1.8.9.
- Assuming shift-click will target a newly appended slot index without checking the generic
  else range.

## Correct Solution
- offhand: keep the vanilla generic transfer; do not add offhand shift-click targeting.
- RS: pass the live inventory to the super and override **all six** slot ops
  (`getStack`, `putStack`, `isItemValid`, `decrStackSize`, `getItemStackLimit`); elsewhere
  null-guard 1.8.9 "null for empty" stacks (external storage, filter slots, comparer).

## Technical Explanation
1.8.9 `SlotItemHandler` reads its item-handler field directly (unlike 1.11's virtual
`getItemHandler()`), so all slot operations must be overridden on the subclass. 1.8.9
`Container.detectAndSendChanges` is generic (slots 0..N compared + `sendSlotContents`), and
`addSlotToContainer = func_75146_a` (SRG). The 1.9 offhand slot index 45 preserves the
vanilla transfer else-range.

## Applicability
- Universal: Yes — the `SlotItemHandler` direct-field rule and the generic-transfer check are
  general 1.8.9 facts.
- Minecraft-version-specific: 1.8.9 (`SlotItemHandler` implementation).
- Forge-version-specific: Forge `SlotItemHandler`.
- Mod-specific: The RS filter slot and offhand index 45 are mod/vanilla specifics.

## Verification
- offhand: transferStackInSlot behaviour asserted from the verified identical
  `ContainerPlayer:174`; M4 user-verified for placement.
- RS: `DISK MANIPULATOR FREEZE FIX` and `EXTERNAL STORAGE NPE FIX` are deploy/hash-verified
  (`USER-VERIFIED` per `PORTING_STATUS.md` `## Completed (slices 3+4a+4b combined)`).

## Evidence
- `offhand\PORTING_LOG.md` lines 22–23, 167–182; `staging\_audit\offhand-189fix.md` lines 163–171.
- `refined storage porting project\PORTING\PORTING_STATUS.md` → `DISK MANIPULATOR FREEZE FIX
  2026-10-08`, `EXTERNAL STORAGE NPE FIX 2026-10-08`; `_HARVEST_knowledge.md` lines 2030, 2032, 2086,
  2149; `staging\_audit\refined-storage.md` §G lines 235–238.

## Limitations
The RS fixes are recorded as user-verified in `PORTING_STATUS.md` but the audit's §O flags
several RS statuses as doc-claimed. The offhand transfer inference is from source inspection.

---

# GUI-009 — BFS / graph discovery: preserve the algorithm and guard unloaded/neighbouring chunks

## Origin
- Original mod: BuildCraft (pump), Applied Energistics 1 (ME grid), IC2 (energy net)
- Original Minecraft version: 1.5.2 (BC); 1.6.4 / 1.5.2 (AE1); 1.7.10 (IC2 classic)
- Target Minecraft version: 1.8.9 (BC, AE1 1.8.9); 1.7.10 (AE1 port, IC2 classic)
- Source document: `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE8B_PUMP_WORKING.md`; `archive\Applied Energistics 1\AE-1.8.9\PORTING\PORTING_LOG.md`; `archive\ic2 classic\M04_FEASIBILITY.md`; `ae1\port-1.7.10\PORTING\PORTING_LOG.md`
- Relevant section: BuildCraft `SLICE8B_PUMP_WORKING.md` → `Pump BFS` (line 81); AE1 `PORTING_LOG.md` line 153 / `FEATURES.md` line 13 (`GridEnumeration` BFS); IC2 `M04_FEASIBILITY.md` `EnergyNetLocal` (BFS discovery); AE1 1.7.10 `PORTING_LOG.md` "Client fix 3-3"

## Problem
Breadth-first/graph traversals used by machines and networks (fluid source scans, ME-grid
membership, energy-net path discovery) can recurse through or probe chunks that are not
loaded, and their exact visit order is often behaviour that must be preserved.

## Root Cause
- AE1 1.7.10 `TileCableBase.validate()` probed neighbour chunks and caused a
  `StackOverflowError` in the server tick loop when a neighbour chunk was unloaded.
- The BFS/visit order itself is behavioural (BuildCraft pump: "visit +X, -X, +Z, -Z, then
  +Y"; IC2 energy net: "BFS discovery with loss limit + min-loss relaxation"; AE1 grid:
  `GridEnumeration` BFS).

## Incorrect Approaches
Probing neighbour chunks during `validate()` without an existence guard (AE1 1.7.10).

## Correct Solution
- Guard chunk-existence before probing: `ChunkProvider.chunkExists` + lazy rebuild
  (AE1 1.7.10 "Client fix 3-3").
- Preserve the exact BFS order and comparison semantics: BuildCraft pump compares raw `Block`
  identity and BFS order `+X, -X, +Z, -Z`, then `+Y`; source-only BFS with
  `PumpDimensionList`.

## Technical Explanation
This is graph traversal, not GUI code; it is recorded here because the parent grouped "BFS"
with container transfer. The AE1 grid BFS (`me/*`, `common/grid`) is the ME-grid membership
traversal; the IC2 energy net BFS is the energy path discovery; the BuildCraft pump BFS is
the fluid-source scan. All three must preserve algorithm/order and avoid unloaded-chunk
recursion.

## Applicability
- Universal: Guarding unloaded chunks before neighbour/BFS probes is general.
- Minecraft-version-specific: Not version-specific in essence; the AE1 case is a 1.7.10 port.
- Forge-version-specific: `ChunkProviderServer.chunkExists`/`provideChunk` (1.7.10 nomenclature).
- Mod-specific: The exact BFS order/comparator is per-mod (do not transfer).

## Verification
- BuildCraft pump: "VERIFIED … source-only BFS with Block identity" (`FEATURE_LEDGER.md`
  line 240); server- and client-verified per the ledger.
- AE1 1.7.10: chunk-load stack-overflow fix documented; client crash fixes 3-1/3-2/3-3.
- IC2/AE1 1.8.9: mapping/plan entries (documentation-level).

## Evidence
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\SLICE8B_PUMP_WORKING.md` `Pump BFS` (line 81);
  `FEATURE_LEDGER.md` line 240; `STATE.md` lines 474, 1596.
- `archive\Applied Energistics 1\AE-1.8.9\PORTING\PORTING_LOG.md` line 153; `FEATURES.md` line 13.
- `archive\ic2 classic\M04_FEASIBILITY.md` (EnergyNetLocal BFS); `ic2 classic\PORTING_LOG.md` line 216.
- `staging\_audit\lp-tinkers-ae1.md` line 405 (AE1 client fix 3-3); `_HARVEST_knowledge.md` line 130.

## Limitations
This record spans three independent mods; per the rules the solutions are **not** assumed to
transfer between them. It is retained because the parent grouped BFS with container transfer;
its GUI relevance is indirect.

---

## Open Questions
- Is the offhand HUD-slot "code-drawn frame" (GUI-002 contradiction) the same technique as the
  vanilla `getSlotTexture` path, or a separate draw? The docs disagree.
- For GUI-004, what was the final user verdict on `F935907D`? It is PENDING in the docs.
- For GUI-005/GUI-006, does any user test confirmation exist beyond the deploy/hash record?
- For GUI-008, does the 1.8.9 `SlotItemHandler` direct-field rule apply to all Forge slot
  subclasses, or only to slots that override item-handler access?
- For GUI-009, should the framework expose a shared "guard unloaded chunk before neighbour
  probe" helper, and is the BFS visit-order preservation required for all three mods or only
  BuildCraft's pump?
- Is there a documented 1.8.9 GUI-layout-diff tool (like the offhand pixel diff) that the
  framework should standardize on? The docs describe ad-hoc ImageIO scripts only.
