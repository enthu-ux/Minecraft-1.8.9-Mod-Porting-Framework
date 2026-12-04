# ITEM — Items, inventory, offhand, equipment, tint and item-model resolution (1.8.9 Mod Porting)

Extraction of reusable knowledge for the universal Minecraft 1.8.9 mod-porting framework.
All source documents and code are READ-ONLY; this file only records them. Citations are
`<path>` + `<heading/§id>`. Where the documentation does not establish a cause, the field states
so verbatim. "ADDITIVE" and "WORKAROUND" labels are used where the docs present them.

Prefix: `ITEM-`.

---

# ITEM-001 — Offhand backport: additive storage, not a unified index (size stays 40)

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9 (vanilla)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `offhand-189fix.md` §C/§I/§K; `_HARVEST_knowledge.md` §K (line 1697)
- Relevant section: `offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2

## Problem
Porting the 1.9 offhand slot to 1.8.9 required a storage model. 1.9 unifies main+armor+offhand
into one inventory of 41; 1.8.9's `InventoryPlayer` is `mainInventory[36]+armorInventory[4]`
(size 40).

## Root Cause
1.8.9's `InventoryPlayer` has no offhand field (`ItemStack[1]` `field_184439_c` is 1.9) and no
unified index space. Increasing `getSizeInventory()` to 41 would require reworking the armor math
(see ITEM-002).

## Incorrect Approaches
None documented as attempted; the project explicitly chose additive storage from the start
("[x] M0 SCOPE LOCK (slot-first…)").

## Correct Solution
Store the offhand additively: `@Unique ItemStack[] offHandInventory = new ItemStack[1]` on
`InventoryPlayer` plus an `OffhandInventoryAccess` API; keep `getSizeInventory()` at 40. The
container uses a separate 1-slot `OffhandSlotInventory implements IInventory` wrapper.

## Technical Explanation
Mixins add a field and accessors without changing the vanilla inventory size or the armor-index
formula, so vanilla container/slot code is untouched. This is labelled an architecture decision
("Additive storage, not unified") driven by the 1.8.9 armor math.

## Applicability
- Universal: pattern for backporting a 1.9+ inventory feature to 1.8.9 without reindexing.
- Minecraft-version-specific: yes — 1.8.9 `InventoryPlayer` layout is the constraint.
- Forge-version-specific: uses MixinBooter-driven mixins (see ITEM-003 for mixin constraints).
- Mod-specific: Offhand Backport.

## Verification
VERIFIED — `offhand/FEATURES.md` §Done lists M2 "user-verified in production"; the project records
an M2 matrix (round-trip x2, death drop, dep-gate) proven and committed.

## Evidence
- `offhand-189fix.md` §C: "Offhand storage (additive) — `@Unique ItemStack[] offHandInventory = new ItemStack[1]` on `InventoryPlayer` + `OffhandInventoryAccess` API; `getSizeInventory` stays 40."
- `offhand-189fix.md` §I: "**Additive storage, not unified** — storage stays 40; new interface API; rationale 1.8.9 `getSizeInventory()-1-k` armor math."

## Limitations
The full M2 matrix ran on the project's own build; the audit could not re-run it. Status docs
(`PORTING_STATUS.md`) lag the log on commit state (see the audit's §P).

---

# ITEM-002 — 1.8.9 armor-slot math `getSizeInventory()-1-k` blocks a unified index

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9
- Target Minecraft version: 1.8.9
- Source document: `offhand-189fix.md` §I/§K
- Relevant section: `offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2

## Problem
A unified 1.9-style inventory index (main 0-35, armor 36-39, offhand 40) cannot simply be bolted
on, because 1.8.9 `ContainerPlayer` derives armor slots positionally.

## Root Cause
`ContainerPlayer` derives its armor slots from `getSizeInventory()-1-k`, so appending an offhand
slot at the end shifts the armor indices. This is the documented reason the port kept storage
additive instead of unified.

## Incorrect Approaches
None documented as attempted.

## Correct Solution
Keep `getSizeInventory()` at 40 and add the offhand outside the index space (ITEM-001), avoiding
a rework of the `getSizeInventory()-1-k` armor math. The unified index space is explicitly deferred
(`FEATURES.md` §Deferred).

## Technical Explanation
Container slot indices and the armor mapping are computed from the inventory size; adding a slot
without reworking the formula misplaces armor.

## Applicability
- Universal: yes — any 1.8.9 mod extending `InventoryPlayer`/`ContainerPlayer`.
- Minecraft-version-specific: 1.8.9 (`getSizeInventory()-1-k` formula).
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — stated as the architecture rationale in two docs; consistent with the working M2/M3/M4
user verification.

## Evidence
- `offhand-189fix.md` §K: "`ContainerPlayer` derives armor slots from `getSizeInventory()-1-k` (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2)."
- `offhand-189fix.md` §E: "unified index space (`getSizeInventory` 41)" is deferred.

## Limitations
None material.

---

# ITEM-003 — Offhand NBT persistence: slot id unsigned 150 / signed byte −106

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9
- Target Minecraft version: 1.8.9
- Source document: `offhand-189fix.md` §C/§K; `_HARVEST_knowledge.md` §K (line 1713)
- Relevant section: `offhand/PORTING_LOG.md` §M2; `offhand/ARCHITECTURE.md` §intro

## Problem
The offhand must persist across save/load using the same NBT slot id as 1.9 so behaviour and data
match.

## Root Cause
1.9 serialises the offhand to NBT slot id 150. The value is written with `(byte)(k+150)`, so the
unsigned 150 is stored as the signed byte −106. A port must use the same id to be faithful.

## Incorrect Approaches
None documented as attempted.

## Correct Solution
Write/read the offhand at NBT slot `-106` (unsigned 150) by injecting into
`func_70442_a` (`writeToNBT`) and `func_70443_b` (`readFromNBT`). The project also injects death
drop/clone/clear (ITEM-004). Mixins are SRG-direct, `remap=false`.

## Technical Explanation
`InventoryPlayer` NBT is a `NBTTagList` of items each with a `Slot` byte; 1.9 uses 150 for the
offhand. Because the tag is a byte, 150 is the same as −106. Injecting at write/read keeps the
vanilla arrays intact (ITEM-001).

## Applicability
- Universal: relevant to backporting 1.9+ player-inventory features.
- Minecraft-version-specific: 1.8.9 storage vs 1.9 layout; the id itself is a 1.9 convention.
- Forge-version-specific: mixin injection points (`func_70442_a`/`func_70443_b`, `field_70458_d`).
- Mod-specific: Offhand Backport.

## Verification
VERIFIED (persistence) — `offhand/PORTING_LOG.md` §M2 records round-trip proven through a real
playerdata `.dat` and a fresh world starting empty; `FEATURES.md` marks M2 user-verified.
Clone coverage is PARTIALLY_VERIFIED (see ITEM-004).

## Evidence
- `offhand-189fix.md` §C: "NBT persistence — slot id `-106` (unsigned 150); write/read injects on `func_70442_a`/`func_70443_b`."
- `offhand-189fix.md` §K: "1.9 offhand is `ItemStack[1]` `field_184439_c`; NBT `(byte)(k+150)` = unsigned 150 = byte −106."

## Limitations
The mixin file list/refmap details changed over the project; the final config is SRG-direct.

---

# ITEM-004 — Offhand death-drop / clone / clear injection

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9
- Target Minecraft version: 1.8.9
- Source document: `offhand-189fix.md` §C/§G/§O
- Relevant section: `offhand/PORTING_LOG.md` §M2

## Problem
The additively-stored offhand must be dropped on death, copied on dimension change/respawn, and
cleared on `clear`, or items would vanish or duplicate.

## Root Cause
Vanilla 1.8.9 `InventoryPlayer` methods only handle the main+armor arrays; an additive field is
invisible to them.

## Incorrect Approaches
None documented as attempted.

## Correct Solution
Inject into `dropAllItems` (`func_70436_m`), `copyInventory` (`func_70455_b`), and
`clear` (`func_174888_l`) to include the offhand. One-off "invisible death drops until relog"
appeared once and was closed as a transient with "no mechanism found".

## Technical Explanation
The vanilla methods iterate the known arrays; the mixins extend them to the new field.

## Applicability
- Universal: pattern for any additive inventory field.
- Minecraft-version-specific: 1.8.9 method names/SRG.
- Forge-version-specific: mixin targets.
- Mod-specific: Offhand Backport.

## Verification
PARTIALLY_VERIFIED — death-drop is user-VERIFIED; `copyInventory` (clone) was "accepted on
code-equivalence to 1.9 primary source … Direct runtime line pending" (documented as an assumption).
The death-drop invisibility incident has no established root cause.

## Evidence
- `offhand-189fix.md` §C: "Death drop / clone / clear — injects into `dropAllItems func_70436_m`, `copyInventory func_70455_b`, `clear func_174888_l`."
- `offhand-189fix.md` §O: "Clone (copyInventory) acceptance — accepted on code-equivalence … Direct runtime line pending."
- `offhand-189fix.md` §F: "One-off invisible death drops until relog … vanished, no mechanism found."

## Limitations
Clone-on-death/dimension is code-only verified. The audit cannot confirm the transient.

---

# ITEM-005 — Offhand GUI slot: container index 45 and the missing shield sprite

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9
- Target Minecraft version: 1.8.9
- Source document: `offhand-189fix.md` §C/§I/§K
- Relevant section: `offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M4; `offhand/RENDERING.md` §M4

## Problem
The survival inventory GUI needs an offhand slot at the 1.9 position, but 1.8.9's
`ContainerPlayer` does not have the shield slot or its background sprite.

## Root Cause
1.9 `ContainerPlayer` appends `new Slot(playerInventory, 40, 77, 62)` at container index 45 with
`getSlotTexture()="minecraft:items/empty_armor_slot_shield"`. The 1.8.9 client jar LACKS the
`empty_armor_slot_shield` sprite, and `@Invoker` cannot reach superclass members.

## Incorrect Approaches
- `@Invoker`/`@Accessor` on a superclass member (only members declared in the target class resolve;
  fixed via a `MixinContainer` + `OffhandContainerAccess` interface forwarder).

## Correct Solution
Use a 1-slot `OffhandSlotInventory implements IInventory` wrapper with `Slot(wrapper, 0, 77, 62)` at
container index 45; borrow the 1.9 crafting layout. Provide the missing sprite by overriding
`assets/minecraft/textures/gui/container/inventory.png` (1.8.9 base + 1.9's block pasted at identical
coords); the project measured "2531/2531 px = precisely the differing region". Use the interface
forwarder for superclass access.

## Technical Explanation
`@Invoker`/`@Accessor` resolve only members declared by the mixin target; a superclass member needs
another mixin plus an interface the mixin implements. The GUI slot background is drawn by
`GuiContainer.drawSlot` from the sprite; since the shield sprite is absent, the port supplies it via
the inventory texture override.

## Applicability
- Universal: slot-wrapper + interface-forwarder patterns for 1.8.9 GUIs.
- Minecraft-version-specific: 1.8.9 lacks the shield sprite and the 1.9 slot.
- Forge-version-specific: mixin `@Invoker`/`@Accessor` semantics.
- Mod-specific: Offhand Backport.

## Verification
VERIFIED — "M4 GUI placement VERIFIED by user … 'exactly like 1.9'." The texture delta is
pixel-measured by the project.

## Evidence
- `offhand-189fix.md` §C: "1-slot `OffhandSlotInventory implements IInventory` wrapper + `Slot(wrapper,0,77,62)` (container idx 45)".
- `offhand-189fix.md` §K: "1.8.9 jar LACKS `empty_armor_slot_shield` sprite."
- `offhand-189fix.md` §G: "@Invoker superclass failure — solved via `MixinContainer` + `OffhandContainerAccess` interface forwarder."

## Limitations
Two conflicting texture-override descriptions appear in the docs (an 18×18 block at (76,61) vs the
full (75,7)-(170,78) block); the audit lists this as a contradiction, not resolved.

---

# ITEM-006 — Offhand held-item / third-person rendering (mirrored vanilla chain, heldItemLeft=1)

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9
- Target Minecraft version: 1.8.9
- Source document: `offhand-189fix.md` §E/§F/§G/§M/§O
- Relevant section: `offhand/PORTING_LOG.md` §M5; `offhand/RENDERING.md`

## Problem
The offhand did not render (first person rendered nothing; third person was misplaced/flat). A
startup `MixinApplyError` used the wrong field.

## Root Cause
- Wrong SRG field: the `itemToRender` accessor used `field_78450_g` (equippedItemSlot, int); correct
  is `field_78453_b`.
- The vanilla 1.8.9 hand chain is right-hand-only; the offhand needed a mirrored chain.
- Exact remaining first-person placement root cause is not established ("Offhand too high/flat vs
  1.9"; first-person "rewritten camera-attached (TAIL + FIXED, no vanilla hand chain, no arm
  mesh — logged deviations)").

## Incorrect Approaches
- Multiple probe builds for first person (`E2F92373`, `E4A10F52`, `7145A44F`, `B22B037C`,
  `54E1FED6`, `2F3A5BCE`, `B9A77DB7`, `C0B6BE28`, `BFF072BE`, `5ADBB87D`, `20521391`).
- A "vacuous diagnostic control" (main hand empty during the test).
- A mixin extending its own target (caused two startup crashes).

## Correct Solution
Third person: mirror the vanilla 1.8.9 right-hand render chain and pre-set `heldItemLeft=1`
("third-person FIXED (user-confirmed) via the mirrored vanilla 1.8.9 chain + pre-angles
heldItemLeft=1"). HUD slot via `Post(HOTBAR)`. The known `heldItemLeft` model field is set before
the vanilla chain runs.

## Technical Explanation
`ModelBiped`/`RendererLivingEntity` compose the held item from per-side fields; the offhand needs
the mirrored side and the same chain. First person uses a camera-attached render (documented
deviation).

## Applicability
- Universal: relevant to backporting a second held-item slot to 1.8.9.
- Minecraft-version-specific: 1.8.9 has a single-hand chain.
- Forge-version-specific: mixins (`MixinModelBiped`).
- Mod-specific: Offhand Backport.

## Verification
PARTIALLY_VERIFIED — third-person is user-confirmed FIXED; first-person "both hands render" but
residual tuning ("too high/flat vs 1.9") was still in progress at audit time (M5 in progress).

## Evidence
- `offhand-189fix.md` §G: "M5 third-person placement — 'third-person FIXED (user-confirmed) via the mirrored vanilla 1.8.9 chain + pre-angles heldItemLeft=1'."
- `offhand-189fix.md` §F: "Startup MixinApplyError — wrong field … `field_78450_g` … correct is `field_78453_b`. Fixed in `2F3A5BCE`."
- `offhand-189fix.md` §H: first-person "Offhand too high/flat vs 1.9. Final visual not confirmed."

## Limitations
M5 is in progress; remote-player rendering depends on the unstarted M6 sync.

---

# ITEM-007 — Offhand coverage gaps: pickup-merge (`storeItemStack`) and pickup animation deferred

## Origin
- Original mod: Offhand Backport (vanilla 1.9→1.8.9)
- Original Minecraft version: 1.9
- Target Minecraft version: 1.8.9
- Source document: `offhand-189fix.md` §E/§H/§K
- Relevant section: `offhand/PORTING_LOG.md` §M2 DIVERGENCE; `offhand/FEATURES.md` §Deferred

## Problem
Because storage is additive, vanilla methods that scan the inventory do not see the offhand:
`hasItemStack`/`clearMatchingItems`/`storeItemStack` (commands, stats, pickup-merge) ignore it, and
the offhand pickup animation (`decrementAnimations`) is skipped.

## Root Cause
Additive storage (ITEM-001) means only the explicitly injected methods know about the offhand.
`storeItemStack` is the method that merges a picked-up stack into existing inventory; not covering
it means pickups do not merge into the offhand.

## Incorrect Approaches
None documented.

## Correct Solution
Documented as deferred future work (M-later): extend `hasItemStack`/`clearMatchingItems`/
`storeItemStack` and `decrementAnimations` to the offhand. Labelled "cosmetic"/"commands/stats/
pickup-merge only".

## Technical Explanation
Each vanilla scan/merge method iterates the known arrays; an additive field requires its own
coverage. The pickup animation is cosmetic.

## Applicability
- Universal: consequence of additive inventory fields (ITEM-001).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: no.
- Mod-specific: Offhand Backport.

## Verification
UNVERIFIED — explicitly deferred ("M-later"); no test of the pickup-merge path.

## Evidence
- `offhand-189fix.md` §H: "Offhand coverage of `hasItemStack`/`clearMatchingItems`/`storeItemStack` — behavior gap 'commands/stats/pickup-merge only — M-later'."
- `offhand-189fix.md` §E: "offhand pickup animation in `decrementAnimations`" deferred.

## Limitations
Explicitly not implemented; stated here as a known gap.

---

# ITEM-008 — Baubles: 8th slot added; offhand/shield slot position reused

## Origin
- Original mod: Baubles (1.12.2 / Baubles 1.5.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `baubles-friendlychests.md` §C/§K/§P/§Q
- Relevant section: `baubles/Baubles 1.8.9/ARCHITECTURE.md` §"1.8.9 adaptations" item 2; `FEATURES.md` row 1; `PORTING_STATUS.md` §"Known issues"

## Problem
The upstream mod exposes 7 bauble slots; without an offhand backport the port had no place for the
former offhand slot, and the source README still says 7.

## Root Cause
1.8.9 has no offhand/shield slot (the offhand backport is separate); the position (96,62) used by
the shield slot was available.

## Incorrect Approaches
None documented.

## Correct Solution
Ship 8 slots as a user-directed temporary deviation: `BAUBLE_SLOTS=8`, `RING(1,2,7)`,
`TRINKET(0..7)`, and `SlotBauble(7)` at (96,62). The API is unchanged for addons
("only additive slot 7 on RING/TRINKET, user-directed").

## Technical Explanation
The extra slot reuses the coordinate vacated by the offhand/shield slot; the `RING`/`TRINKET`
ranges are extended by one. Slot-count paths key off `getSlots()`/slotShift/`BAUBLE_SLOTS`.

## Applicability
- Universal: no — this is a deliberate, mod-specific deviation.
- Minecraft-version-specific: 1.8.9 has no offhand slot.
- Forge-version-specific: no.
- Mod-specific: Baubles.

## Verification
VERIFIED — `FEATURES.md` row 1/end note records the user-directed deviation; `PORTING_STATUS.md`
lists it under known issues. (`FEATURES.md` intro's "All user-verified" overstates several rows —
see ITEM-009/O.)

## Evidence
- `baubles-friendlychests.md` §K: "Offhand/shield slot dropped (no offhand on 1.8.9); position (96,62) reused for the 8th ring slot."
- `baubles-friendlychests.md` §C: "8 bauble slots instead of 7 … `BAUBLE_SLOTS=8`, `RING(1,2,7)`, `TRINKET(0..7)`, `SlotBauble(7)` at (96, 62)."

## Limitations
Docs contradict the source README (7 vs 8) — listed as a contradiction, not resolved. Old 7-slot
NBT loadability was asserted "verified by inspection", not a runtime save/load test.

---

# ITEM-009 — Baubles capability attach: nested `AttachCapabilitiesEvent.Item` never fires

## Origin
- Original mod: Baubles (1.12.2 / Baubles 1.5.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `baubles-friendlychests.md` §G/§K/§O/§P
- Relevant section: `baubles/Baubles 1.8.9/PORTING_LOG.md` §"M2 fix 2"; `ARCHITECTURE.md` §adaptations item 3; `PORTING_LOG.md` §"Pre-verified for M2"

## Problem
A flat ring's right-click was a no-op: "the nested-Item subscription never fires". Baubles are
attached to items via a capability; the item capability attach event did not reach the handler.

## Root Cause
On 1.8.9, subscribing to the nested `AttachCapabilitiesEvent.Item` does not fire. The exact
Item-vs-Entity asymmetry mechanism is documented as **unresolved** (one doc calls it "provably
never fires", another says "the exact … asymmetry is unresolved"). `AttachCapabilitiesEvent` is not
generic, and `AttachCapabilitiesEvent.Item.getObject()` returns the `Item` (use `getItemStack()`).

## Incorrect Approaches
- Subscribing directly to the nested `AttachCapabilitiesEvent.Item`.

## Correct Solution
Subscribe to the parent `AttachCapabilitiesEvent` and filter with `instanceof Item` (the "proven
channel"); re-subscribed in `itemCapabilityAttach`. Baubles are stored in a Forge player capability
(`BaublesContainer`, an `ItemStackHandler` with change flags), persisted as `Items`/`Size` NBT,
cloned on death/dimension, synced per slot. Items opt in via the `IBauble` item capability
(auto-wrapped for `instanceof IBauble` at LOWEST priority).

## Technical Explanation
The generic event's `Item` sub-event is not delivered on 1.8.9; the parent event with an
`instanceof` filter is the working path. The event is non-generic, so `getObject()` is typed to
`Object`/returns the `Item` and `getItemStack()` gives the stack.

## Applicability
- Universal: important for any 1.8.9 Forge capability attach to items.
- Minecraft-version-specific: 1.8.9 Forge capability/event API.
- Forge-version-specific: `AttachCapabilitiesEvent` shape in Forge 2318.
- Mod-specific: the Baubles `IBauble` attach is mod-specific.

## Verification
PARTIALLY_VERIFIED — the fix is recorded and M2 user-approved, but the underlying mechanism is
documented as unresolved and clone/sync rows are "code-verified" only. No runtime proof of the
"provably never fires" claim exists.

## Evidence
- `baubles-friendlychests.md` §K: "Nested `AttachCapabilitiesEvent.Item` subscription never fires; subscribe to the parent and filter `instanceof Item`."
- `baubles-friendlychests.md` §K: "`AttachCapabilitiesEvent` is not generic; `AttachCapabilitiesEvent.Item.getObject()` returns the `Item`, use `getItemStack()`."
- `baubles-friendlychests.md` §P: "`ARCHITECTURE.md` … 'provably never fires' vs `PORTING_LOG.md` 'unresolved'."

## Limitations
Mechanism unresolved; the two docs contradict (reported, not resolved).

---

# ITEM-010 — Capability has no `cast()` on 1.8.9; use an unchecked `(T)` cast

## Origin
- Original mod: Baubles (1.12.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `baubles-friendlychests.md` §K
- Relevant section: `baubles/Baubles 1.8.9/PORTING_LOG.md` §"Pre-verified for M2"

## Problem
Porting capability access from 1.12.2, `capability.cast(instance)` is unavailable on 1.8.9.

## Root Cause
The 1.8.9 `Capability`/`ICapabilityProvider` API has no `cast()` helper; that is a later addition.

## Incorrect Approaches
- Using `capability.cast(...)` (1.12.2 idiom).

## Correct Solution
Use an unchecked `(T)` cast (the project's documented pre-verified adaptation).

## Technical Explanation
The 1.8.9 `getCapability(Capability<T>, EnumFacing)` returns the capability instance directly; the
caller casts. `CapabilityManager.register(Class, IStorage, Callable)` exists and a lambda works.

## Applicability
- Universal: yes for 1.8.9 capability code.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 2318 capability API.
- Mod-specific: no.

## Verification
VERIFIED — recorded as "Pre-verified for M2"; consistent with the working M2.

## Evidence
- `baubles-friendlychests.md` §K: "`Capability` has no `cast()`; use unchecked `(T)` cast (`PORTING_LOG.md` §'Pre-verified for M2')."

## Limitations
None material.

---

# ITEM-011 — 1.8.9 `RenderItem` overwrites baked vertex colours (tint/shade lost)

## Origin
- Original mod: Thermal Expansion (1.5.2→1.8.9); Extra Utilities (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.11.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `thermal-expansion.md` §G/§K; `extrautilities.md` §K/§M; `refined-storage.md` §K
- Relevant section: Thermal `SESSION_HANDOFF.md` §6 (Copy B) / `STATE.md` §Reference notes; EU `## Milestone 15` fix round 12; RS `PORTING_STATUS.md` `DISK IN-HAND FIX`/`RENDERING.md`

## Problem
A baked quad's per-vertex colour (tint/shade baked into the model) is not rendered; the item shows
the wrong (untinted/default) colour.

## Root Cause
1.8.9's `RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor`
(`WorldRenderer.putColor4`). Supply shade instead via `getColorFromItemStack` tint indices, or mark
the quad as coloured so the renderer preserves it.

## Incorrect Approaches
- Relying on baked per-vertex colours alone (double-darkened / lost, EU M3i).
- Baking alpha per layer (baked JSON has no per-layer alpha — bake alpha into PNGs instead,
  EU M12 fix rounds 2–3).

## Correct Solution
- Use `builder.setQuadColored()` / an `IColoredBakedQuad` (the `ModelDynBucket` pattern) so
  `RenderItem` preserves the colours (EU M15 fix round 12).
- Or supply the shade through `Item.getColorFromItemStack` tint indices (Thermal/RS).
- Bake alpha directly into PNGs (no per-layer alpha in JSON).

## Technical Explanation
`RenderItem` re-colours quads through `LightUtil.renderQuadColor`; the only way to control the
result is the tint-index path or a coloured-quad type. `setQuadColored()` marks the quad so its
vertex colour is used.

## Applicability
- Universal: yes for 1.8.9 custom item models with baked colours.
- Minecraft-version-specific: 1.8.9 (no per-quad diffuse opt-out — EU M3i; see ITEM-016).
- Forge-version-specific: `LightUtil`/`WorldRenderer` behaviour.
- Mod-specific: no.

## Verification
VERIFIED — EU records the fix ("`setQuadColored()` tint preservation", fix round 12);
Thermal/RS record the tint-index workaround. The audit notes repeated "baked vertex colours
overwritten/ignored by render path" occurrences.

## Evidence
- `extrautilities.md` §K: "`RenderItem.renderQuads` overwrites baked vertex colours via `LightUtil.renderQuadColor`; use `builder.setQuadColored()`/`IColoredBakedQuad`."
- `thermal-expansion.md` §K: "1.8.9 `RenderItem` overwrites vertex colours for tinted quads … → supply shade via `getColorFromItemStack` tint indices."
- `thermal-expansion.md` §G: "Cell item tint via `getColorFromItemStack` (RenderItem overwrites vertex colours)."

## Limitations
The docs do not compare `setQuadColored()` vs tint-index for all cases; both are documented.

---

# ITEM-012 — `ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally

## Origin
- Original mod: IC2 Classic (1.7.10→1.8.9)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `ic2-classic.md` §G.1/§K.1
- Relevant section: `ic2 classic\PORTING_LOG.md` 2026-11-30; §M12

## Problem
Quantum armour tint was wrong: the armour colour was applied even when the item was not dyed.

## Root Cause
`ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only a **negative** return
means "no tint". Code that assumed `getColor()` was only consulted for dyed armour produced wrong
tint.

## Incorrect Approaches
None documented beyond the assumption.

## Correct Solution
Return a negative value from `getColor()` (or equivalent) to signal "no tint"; otherwise the
armour colour is applied. The fix is in the IC2 quantum-armour path (2026-11-30).

## Technical Explanation
The 1.8.9 armour tint path always queries `getColor()`; the sentinel is a negative result, not a
null/absent colour.

## Applicability
- Universal: relevant to any 1.8.9 `ItemArmor` subclass with colour.
- Minecraft-version-specific: 1.8.9 (no `ItemColors` registry — see ITEM-018).
- Forge-version-specific: no.
- Mod-specific: IC2 quantum armour.

## Verification
PARTIALLY_VERIFIED — recorded as fixed but "user retest pending" in the IC2 known-issues.

## Evidence
- `ic2-classic.md` §K.1: "`ItemArmor.getColorFromItemStack` calls `getColor()` unconditionally; only negative result means 'no tint'."
- `ic2-classic.md` §G.1: "M12 quantum armour tint (`getColorFromItemStack` calls `getColor()` unconditionally)."

## Limitations
Retest pending.

---

# ITEM-013 — Item NBT handling: private `stackTagCompound`, null-empty slots, offhand pickup-merge gap

## Origin
- Original mod: Thermal Expansion (1.5.2→1.8.9); Baubles (1.12.2→1.8.9); Offhand Backport (1.9→1.8.9); OpenBlocks (1.12.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.9, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `thermal-expansion.md` §K; `baubles-friendlychests.md` §K; `offhand-189fix.md` §H; `openblocks.md` §G/§K
- Relevant section: Thermal `ARCHITECTURE.md` §13.1 (Copy B) / `API_DELTA.md` (Copy A); Baubles `PORTING_LOG.md` §M1b item 2; Offhand §M2 DIVERGENCE; OpenBlocks `## 2026-09-12 — Feature: Tank (fix loop 6 …)`

## Problem
Item NBT was lost or inaccessible when porting stack manipulation: `ItemStack.stackTagCompound` is
private, empty slots are `null` (no `ItemStack.EMPTY`/`isEmpty()`), and the offhand's additive
storage is not covered by vanilla pickup-merge.

## Root Cause
1.8.9 `ItemStack` has no `EMPTY` and no `isEmpty()`; an empty slot holds `null`, and the NBT field is
  private (use accessors). The offhand's `storeItemStack` pickup-merge coverage is deferred
  (ITEM-007), so items picked up are not merged into the offhand. `ItemStackHandler.serializeNBT`/
  `deserializeNBT` use `"Items"`/`"Size"` keys, which must be respected for capability-persisted NBT.

## Incorrect Approaches
- Checking `stack.isEmpty()` / comparing to `ItemStack.EMPTY` (1.9+ idiom).
- Accessing `stackTagCompound` directly.
- Expecting pickups to merge into the offhand (coverage gap).

## Correct Solution
Use accessors for the tag; treat `null` as empty; null-guard every 1.8.9 slot read ("null for empty").
Use the `"Items"`/`"Size"` keys for `ItemStackHandler` NBT. When an item with NBT must survive a
block break, stash the live TE NBT and prefer it in `getDrops` (OpenBlocks tank fix loop 6).

## Technical Explanation
Empty-vs-null and private NBT are the two most common 1.8.9 item-stack pitfalls; capability-backed
inventories persist through `ItemStackHandler`'s own key scheme. The offhand gap is a direct
consequence of additive storage.

## Applicability
- Universal: yes for 1.8.9 item/inventory code.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: `ItemStackHandler` NBT keys.
- Mod-specific: the tank NBT-stash drop is OpenBlocks-specific.

## Verification
VERIFIED for the API facts (private field; null-empty). UNVERIFIED for the offhand pickup-merge (the
gap is explicitly deferred). The tank NBT-stash drop is described as fixed but the root cause of the
*empty* drop was "unknown statically".

## Evidence
- `thermal-expansion.md` §K: "`ItemStack.stackTagCompound` is private → use accessors."
- `baubles-friendlychests.md` §K: "`ItemStack` has no `isEmpty()` and no `EMPTY`; empty slots hold `null` … `ItemStackHandler.serializeNBT/deserializeNBT` use `"Items"`/`"Size"` keys."
- `offhand-189fix.md` §H: pickup-merge (`storeItemStack`) coverage deferred.
- `openblocks.md` §G: "Tank survival drops empty | `harvestBlock` stash of live TE NBT + `getDrops` prefers stash".

## Limitations
"Item NBT retention on pickup" specifically is the deferred offhand `storeItemStack` path, not a
generic drop bug; no test result exists.

---

# ITEM-014 — Held-item roll 170 for asymmetric full blocks (third-person `scale(-1,-1,1)`)

## Origin
- Original mod: Extra Utilities (1.12.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `extrautilities.md` §G/§K/§M
- Relevant section: `extrautilities-1.8.9/PORTING_LOG.md` `## Milestone 15` fix round 13 (lines 1474–1480); `RENDERING.md` → `## Drum (M15)`

## Problem
Held asymmetric full-block items render upside-down/mirrored in third person (held spikes
upside-down, M3h; drum orientation).

## Root Cause
Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)`; an asymmetric
full block needs a roll of 170 to appear upright (a roll of 0 leaves it inverted/mirrored). The
earlier fix used roll 0, which was wrong.

## Incorrect Approaches
- `display.thirdperson.rotation` roll 0 (spikes upside-down, M3h).

## Correct Solution
Set the third-person roll to 170 for asymmetric full blocks. For a vertically symmetric model
(e.g. the drum), the 170 roll was correctly dropped and 0 is used ("the verified reference port uses
0"). The `display` transform is still required (MODEL-018).

## Technical Explanation
The `scale(-1,-1,1)` inverts two axes; a roll compensates for the resulting orientation. The needed
roll depends on model asymmetry.

## Applicability
- Universal: applies to 1.8.9 third-person held custom blocks.
- Minecraft-version-specific: 1.8.9 render chain.
- Forge-version-specific: the existing entry carries "the vanilla block roll 170".
- Mod-specific: the spike/drum models.

## Verification
VERIFIED — EU records the roll fix (M3h 0→170) and the later symmetric-model correction (fix round
13 drops the 170 roll for the drum).

## Evidence
- `extrautilities.md` §K: "Third-person held items render inside `RendererLivingEntity` with `scale(-1,-1,1)`, requiring roll 170 for asymmetric full blocks."
- `extrautilities.md` §G: "M3h held spikes upside-down → thirdperson roll 0 → 170."
- `_HARVEST_crosscut.md` line 468: "Also dropped the third-person 170 roll (the drum is vertically symmetric; the verified reference port uses 0)."

## Limitations
The rule is empirical ("asymmetric → 170"); the docs do not give a general formula.

---

# ITEM-015 — `LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` items (chest path)

## Origin
- Original mod: Applied Energistics 1 (1.5.2→1.8.9); IC2 Classic (1.7.10→1.8.9); Thermal Expansion (1.5.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `ae1-189.md` §K; `ic2-classic.md` §K.3; `thermal-expansion.md` §K
- Relevant section: AE1 `RENDERING.md` "Model rules"; IC2 `...\PORTING\RENDERING.md` §landmines; Thermal `RENDERING.md` §Engines + `PORTING_LOG.md` `S3-F4-1`

## Problem
Held items render oversized/mirrored/wrong because the block uses render type `2` (the legacy chest
path), which composes a chest transform in `LayerHeldItem`.

## Root Cause
1.8.9 `LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` ItemBlocks (do not
double-apply). Render type `2` is the legacy chest path; `LayerHeldItem` composes a chest transform.
The correct render type for a machine block is `3` (MODEL-007).

## Incorrect Approaches
- Machine/engine blocks using render type `2` → "mirrored/flipped oversized held item" (Thermal
  `S3-F4-1`).
- Double-applying the 0.375 hand scale in custom render code.

## Correct Solution
Use render type `3` (+ `canRenderInLayer()==false`) or `-1` (which drops digging particles); if the
0.375 scale is applied by `LayerHeldItem`, do not apply it again. The `display` block (MODEL-018)
handles the held perspective.

## Technical Explanation
`LayerHeldItem` special-cases render type 2 for the chest/entity render and scales by 0.375 under
the item matrix; a block-list model using type 2 is treated as a chest.

## Applicability
- Universal: yes for 1.8.9 custom blocks rendered as items.
- Minecraft-version-specific: 1.8.9 render-type semantics.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — AE1 warnings + IC2 landmines + Thermal's recorded `S3-F4-1` fix.

## Evidence
- `ae1-189.md` §K: "`LayerHeldItem` applies an extra 0.375 scale to `renderType == 2` ItemBlocks; do not double-apply."
- `ic2-classic.md` §K.3: "`LayerHeldItem` applies extra 0.375 scale to `renderType==2` items — do not double-apply."
- `thermal-expansion.md` §K: "Render type `2` is the legacy **chest** path; `LayerHeldItem` composes a chest transform."

## Limitations
`-1` drops digging particles (a documented trade-off); the exact `canRenderInLayer` override is not
shown.

---

# ITEM-016 — Inventory item brightness: dark inventory spikes; no per-quad diffuse opt-out

## Origin
- Original mod: Extra Utilities (1.12.2→1.8.9)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `extrautilities.md` §G/§K/§M
- Relevant section: `PORTING_LOG.md` `## Milestone 3i`; `## Milestone 3e` (line 366); `## Milestone 15` item 2

## Problem
Items appeared dark in the inventory/GUI (spikes dark; "double-darken" from baked vertex colours).

## Root Cause
1.8.9 has NO per-quad diffuse opt-out in `BakedQuad` (the 1.10.2 flag XU2 relies on is absent), and
`RenderItem` applies stock lighting to hand/GUI quads. Combined with `RenderItem` overwriting vertex
colours (ITEM-011), baked shade double-darkens the item.

## Incorrect Approaches
- Withholding diffuse via the 1.10.2 per-quad flag (does not exist on 1.8.9).
- Relying on baked per-vertex brightness (overwritten).

## Correct Solution
Use "unshaded white item quads" — i.e. bake the quad white/no-shade and control brightness through
the tint index (`getColorFromItemStack`) or a coloured quad (ITEM-011). EU also records "1.8.9 blends
item quads with stock src-alpha in hand and GUI; bake alpha directly" (M12 fix round 3).

## Technical Explanation
With no diffuse opt-out, the only brightness control is the tint/colour path; per-frame brightness
was noted as "code-proven uniform" but remained the "only unverified-at-runtime link" at EU M3e.

## Applicability
- Universal: yes for 1.8.9 item model brightness.
- Minecraft-version-specific: 1.8.9 (vs 1.10.2 `BakedQuad` diffuse flag).
- Forge-version-specific: no.
- Mod-specific: the spike model.

## Verification
PARTIALLY_VERIFIED — recorded as fixed in the port log; brightness/tint correction took multiple
passes and an unverified runtime link is explicitly noted.

## Evidence
- `extrautilities.md` §G: "M3i dark inventory spikes → unshaded white item quads (no per-quad diffuse opt-out in 1.8.9)."
- `extrautilities.md` §K: "There is NO per-quad diffuse opt-out in 1.8.9 `BakedQuad` (the 1.10.2 flag `XU2` relies on is absent)."
- `extrautilities.md` §M: "Baked vertex colours overwritten/ignored by render path: M3i (double-darken), M15 fix round 12."

## Limitations
The unverified runtime brightness link is acknowledged; not conclusively tested.

---

# ITEM-017 — Item model resolution from variant names / per-meta cache and damageable-item metadata collapse

## Origin
- Original mod: Extra Utilities (1.12.2→1.8.9); Thermal Expansion (1.5.2→1.8.9); OpenBlocks (1.12.2→1.8.9); Refined Storage (1.11.2→1.8.9)
- Original Minecraft version: 1.5.2, 1.11.2, 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `extrautilities.md` §G/§K/§M; `thermal-expansion.md` §G/§K; `openblocks.md` §K/§O; `refined-storage.md` §K
- Relevant section: EU `## Milestone 3j`/`## Milestone 12` fix round 4; Thermal `SESSION_HANDOFF.md` §6; OpenBlocks `ARCHITECTURE.md` → `### Hang Glider`; RS `PORTING_STATUS.md` `MESH LESSON 2026-10-09`

## Problem
Item models resolve per metadata / per variant; getting this wrong yields missing or wrong icons:
pick-block showed missingno; a damageable item collapsed all metadata to 0; registering meta 0 pinned
the sprite.

## Root Cause
- `ItemModelMesher`'s per-meta cache is checked BEFORE the mesh, so registering only meta 0 pins that
  sprite for all metas (EU M12 fix round 4).
- A damageable item collapses metadata via `ItemModelMesher.getMetadata` → returns 0 (Thermal).
- Item model *files* are resolved from the registered variant-name strings (`ModelBakery`); the
  `ModelResourceLocation.toString()` (`name#inventory`) form does not break file lookup because
  Forge strips `#.*` (OpenBlocks; see MODEL-024).
- Mesh-returning MRLs must be registered with `registerItemVariants` (RS; MODEL-021).

## Incorrect Approaches
- Registering a single item model for meta 0 when metadata varies (EU M3j; "pick-block missingno →
  register item models metas 0–11").
- Assuming the `#inventory` string breaks file lookup (disproven).
- Assuming a mesh definition alone registers the variant.

## Correct Solution
Register item models for every metadata/variant (EU: metas 0–11); use
`ModelBakery.registerItemVariants`/`addVariantName` for mesh MRLs; register at end of preInit
(MODEL-020). For a damageable item, keep the durability bar via `showDurabilityBar` if desired
(Thermal).

## Technical Explanation
The per-meta cache is populated on first lookup; a missing meta registration falls through to a
pinned/missing model. Damageable items report meta 0 because damage uses the durability field.
Variants map name→file via `ModelBakery`.

## Applicability
- Universal: yes for 1.8.9 item-model resolution.
- Minecraft-version-specific: 1.8.9 `ItemModelMesher`/`ModelBakery`.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
VERIFIED — EU records the per-meta registration fix (metas 0–11) and the per-meta cache pinning
(M12 fix round 4); Thermal records the damageable-item collapse.

## Evidence
- `extrautilities.md` §K: "`ItemModelMesher` per-meta cache is checked BEFORE the mesh — registering meta 0 pins the sprite."
- `extrautilities.md` §G: "M3j pick-block missingno → register item models metas 0–11."
- `thermal-expansion.md` §K: "a damageable item collapses metadata via `ItemModelMesher.getMetadata`; durability bar can be kept via `showDurabilityBar`."
- `openblocks.md` §K: "1.8.9 resolves item model FILES from the registered variant-name strings … Forge strips `#.*`."

## Limitations
The exact `ItemModelMesher` code path is summarised, not quoted.

---

# ITEM-018 — No `ItemColors`/`BlockColors` registries on 1.8.9; use `getColorFromItemStack`/`colorMultiplier`

## Origin
- Original mod: JEI (1.10.2→1.8.9); IC2 Classic; Refined Storage (1.11.2→1.8.9); Thermal Expansion
- Original Minecraft version: 1.5.2, 1.10.2, 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `jei.md` §F/§K; `ic2-classic.md` §K.1; `refined-storage.md` §K; `thermal-expansion.md` §K
- Relevant section: JEI `API_DELTA.md` A15/A22 + `PORTING_LOG.md` `## Behavioral deviations` item 6; IC2 `...\PORTING\STATE.md`; RS `API_DELTA.md` `## C4. NO EQUIVALENT resolutions`

## Problem
1.9+ `ItemColors`/`BlockColors` registry-based tinting is unavailable; porting it directly fails.

## Root Cause
The 1.8.9 API has no `Minecraft.getBlockColors`/`getItemColors` registries. Block tint is
`Block.colorMultiplier(World, BlockPos, int)`; item tint is `Item.getColorFromItemStack(ItemStack, int)`.

## Incorrect Approaches
- Registering tint handlers via `ItemColors`/`BlockColors` (1.9+).
- Expecting world-independent colour to still receive world context — JEI deviates: "Colors via
  `getColorFromItemStack`/`colorMultiplier` (world-independent only)".

## Correct Solution
Override `Item.getColorFromItemStack(stack, tintIndex)` (return negative for no tint — ITEM-012) and
`Block.colorMultiplier`. Refined Storage records `ItemColors → getColorFromItemStack` as a
"NO EQUIVALENT resolution".

## Technical Explanation
The 1.8.9 tint path calls these methods directly; there is no colour registry and the `tintIndex`
passed is from the baked quad. `getColorFromItemStack` has no world argument, so block/world-
dependent item colour cannot be reproduced.

## Applicability
- Universal: yes for 1.8.9 tinting.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: no.
- Mod-specific: JEI's world-independent limitation is mod-specific (accepted deviation).

## Verification
VERIFIED — the API absence and substitutions are recorded across four ports; JEI lists the
world-independence as a declared behavioural deviation.

## Evidence
- `jei.md` §K: "`Minecraft.getBlockColors/getItemColors` absent → `Item.getColorFromItemStack(stack,0)` + `Block.colorMultiplier(world,pos,pass)`."
- `ic2-classic.md` §K.1: "1.9+ `BlockColors`/`ItemColors` registries absent; block tint via `Block.colorMultiplier`, item tint via `Item.getColorFromItemStack`."
- `refined-storage.md` §K: "`ItemColors→getColorFromItemStack`".
- `jei.md` §F: "Colors world-independent only."

## Limitations
The interaction of tint with `RenderItem`'s vertex-colour overwrite is covered in ITEM-011.

---

## Open Questions
- The exact mechanism by which the nested `AttachCapabilitiesEvent.Item` fails on 1.8.9 is
  documented as unresolved; the "provably never fires" claim has no proof artifact.
- First-person offhand placement remains "too high/flat vs 1.9"; the final root cause is not
  established, and the M5 rendering milestone was still in progress at audit time.
- `copyInventory` clone-on-death/dimension was accepted on code-equivalence only; no runtime line.
- "Item NBT retention on pickup" is the deferred offhand `storeItemStack` coverage; no test exists.
- The offhand GUI texture-override pixel description is contradictory (an 18×18 block vs the full
  1.9 crafting block); unresolved.
- Does the 170 third-person roll generalise beyond EU's spike/drum models? The docs give no formula;
  "asymmetric → 170, symmetric → 0" is empirical.
- The inventory-brightness fix (unshaded white quads) left a "only unverified-at-runtime link"
  (EU M3e) — runtime brightness parity is unconfirmed.

---
