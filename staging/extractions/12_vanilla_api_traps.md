# 12 — Vanilla / Forge 1.8.9 API Traps (cross-cutting) Extractions

Scope: cross-cutting Minecraft 1.8.9 / Forge 11.15.1.2318 API differences that caused real bugs in the
ported mods. Each record cites the exact source path and heading. `BUILD_VERIFIED` means only that a
build/compile succeeded; runtime claims are stated only where the source logged a runtime test.

Cross-reference note: `World.getWorldTime()` vs `getTotalWorldTime()` (API-013) is flagged as likely
owned by the TileEntity subsystem file and is included here only because it is a general vanilla-API
trap; it should not be double-counted.

---

# API-001 — 1.8.9 Forge mod id is capital-`Forge`; dependency lookup is case-sensitive
## Origin
- Original mod: Baubles
- Original Minecraft version: 1.12.2 (Baubles 1.5.2)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `### M2 fix 1: "requires mods [forge]" despite Forge 2318 installed`
## Problem
First M2 deployment refused to load: "The mod baubles requires mods [forge]" /
"requires [forge@[11.15.1.2318,)]" although Forge 11.15.1.2318 was installed.
## Root Cause
The dependency string used lowercase `"forge"` (copied from the 1.12.2 source, where the id is
lowercase). On 1.8.9 the Forge mod id is capital-`Forge` (`ForgeModContainer` sets
`meta.modId = "Forge"`), and the requirements lookup is **case-sensitive** (verified in `Loader`).
## Incorrect Approaches
`dependencies = "required-after:forge@[11.15.1.2318,);"` (lowercase).
## Correct Solution
`dependencies = "required-after:Forge@[11.15.1.2318,);"`.
## Technical Explanation
Dependency resolution compares the id literally; the case must match the provider's registered id.
## Applicability
- Universal: Yes (any 1.8.9 mod declaring a Forge dependency).
- Minecraft-version-specific: 1.8.9 (the case differs from 1.12+).
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: No.
## Verification
Runtime: after the fix "Rebuilt GREEN … Prism copy hash identical"; the prior state was a live
load failure. `BUILD_VERIFIED` with an observed runtime load failure before the fix.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M2 fix 1 …`.
- `staging/_audit/baubles-friendlychests.md` → line 258, line 432.
- Corroboration of the version-gate shape: `JEI/JEI-1.8.9/src/main/java/mezz/jei/JustEnoughItems.java` (`dependencies = "required-after:Forge@[11.15.1.2318,);"`), cited in `staging/_audit/jei.md` line 217.
## Limitations
None documented.

---

# API-002 — No `ItemStack.isEmpty()` and no `ItemStack.EMPTY`; empty slots are `null`
## Origin
- Original mods: Baubles; Actually Additions; IC2 Classic; Refined Storage
- Original Minecraft version: 1.12.2 / 1.11.2 / 1.10.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source documents: `baubles/Baubles 1.8.9/PORTING_LOG.md`; `actually additions/PORTING/API_DELTA.md`; `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`; `refined storage porting project/PORTING/ARCHITECTURE.md`
- Relevant section: `baubles…/PORTING_LOG.md` → `### M1b. Core API` item 1; `actually additions/PORTING/API_DELTA.md` → `## 2. ItemStack / containers`; `porting ic2c…/API_DELTA.md` → `### 1.3 ItemStack`; `refined storage porting project/PORTING/ARCHITECTURE.md` → null semantics
## Problem
`x.isEmpty()`, `ItemStack.EMPTY`, `getCount()`/`setCount()`/`grow()`/`shrink()` do not compile; empty
inventory slots/returns are `null`, causing NPEs if unguarded.
## Root Cause
These methods/constant were added after 1.8.9. `ItemStack` carries a public `int stackSize` field
instead. Empty is represented by `null`.
## Incorrect Approaches
- Calling `stack.isEmpty()` / returning `ItemStack.EMPTY` / using `NonNullList<ItemStack>` — absent.
- Treating a zero-size stack as a real stack: Baubles notes "1.8.9 has no empty-stack no-op; a 0-size
  `EntityItem` would be invalid" (so `stackSize > 0` must be guarded).
- Refined Storage's allowlist script that replaced `.isEmpty()` misfired on qualified calls
  (`x.RSUtils.isEmpty(getStackInSlot(i))`) — a scripted blanket rename is documented as a repeated
  mistake, not a safe substitution.
## Correct Solution
Null-check the fetched stack; use `stack == null || stack.stackSize <= 0` for the emptiness test
(Actually Additions' fork exposes `StackUtil.isStackEmpty`); store/return `null` for empty
(`removeStackFromSlot`/`clear`); keep `ItemStackHandler`'s null/remainder contract (1.8.9 accepts
`null` in and returns `null` out).
## Technical Explanation
`ItemStack` in 1.8.9 predates the empty-stack object; `stackSize` is a public field and a size-0 stack
is not a valid carrier.
## Applicability
- Universal: Yes (every 1.9+→1.8.9 port touching inventory code).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla `ItemStack`).
- Mod-specific: The `StackUtil.isStackEmpty` helper is Actually Additions'; `RSUtils.isEmpty` is Refined Storage's.
## Verification
`ItemStack` absence marked **V** (verified in decompiled `ItemStack.java`) in Baubles; AA/IC2 mark it
verified (**V**). Baubles/AA/IC2 builds green (`BUILD_VERIFIED`). Runtime: none specific to this record.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M1b. Core API` items 1–2; `### Container + slots`.
- `actually additions/PORTING/API_DELTA.md` → `## 2. ItemStack / containers`.
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.3 ItemStack`.
- `refined storage porting project/PORTING/ARCHITECTURE.md` → line 24 (`RSUtils.isEmpty/transformNullToEmpty/transformEmptyToNull` carry null semantics); `PORTING_LOG.md` line 34 (script misfire).
- `staging/_audit/baubles-friendlychests.md` → line 123, line 432.
## Limitations
The Refined Storage `isEmpty` script misfire is documented but no per-site fix list is quoted.

---

# API-003 — No `ModelRegistryEvent`; item models are bound at the end of preInit
## Origin
- Original mod: Baubles (also Friendly Chests)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `## M3a - Item visuals` → "Model registration" bullet; `baubles/Baubles 1.8.9/RENDERING.md` → `## Item model`
## Problem
There is no `ModelRegistryEvent` on which to bind item models; binding was attempted/considered at the
wrong time.
## Root Cause
`ModelRegistryEvent` does not exist in 1.8.9 (verified absent). The proven local pattern is to call
`ModelLoader.setCustomModelResourceLocation` at the **end of preInit**.
## Incorrect Approaches
- Waiting for `ModelRegistryEvent`.
- Binding in `init` (Thermal Expansion `SESSION_HANDOFF.md` §6 states
  `ModelLoader.setCustomModelResourceLocation` in `init` is "TOO LATE (must be preInit end)").
## Correct Solution
`ModelLoader.setCustomModelResourceLocation` at the end of preInit. `ModelResourceLocation`'s package
in 1.8.9 is `net.minecraft.client.resources.model` (MECHANICAL move).
## Technical Explanation
Forge 1.8.9 has no model-registration event; the model loader consumes the registrations between
preInit and init.
## Applicability
- Universal: Yes for models.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: No.
## Verification
"verified absent; STRUCTURAL"; local proof pattern from DartCraft/drum ports. `BUILD_VERIFIED`.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M3a` ("1.8.9 has NO ModelRegistryEvent … proven local pattern … at end of preInit").
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 3` ("no ModelRegistryEvent in 1.8.9").
- `archive/thermal series/SESSION_HANDOFF.md` → `## 6. Important discoveries`.
- `staging/_audit/baubles-friendlychests.md` → line 128, line 432.
## Limitations
None documented.

---

# API-004 — Mod `.lang` files are keyed by the exact (case-sensitive) uppercase locale filename
## Origin
- Original mod: Baubles (also Actually Additions)
- Original Minecraft version: 1.12.2 (also 1.11.2)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `## M3a fix: unlocalized name persisted despite lang in jar`
## Problem
Item names showed the raw key (`item.Ring.0.name`) although all 23 `.lang` files shipped in the jar
and FML logged "Found translations in Baubles-1.5.2.jar".
## Root Cause
Mod lang data is keyed by the **exact filename** (`assets/(.*)/lang/...([\w_-]+).lang`, case-sensitive),
and lookup uses the current locale code, which is UPPERCASE (`en_US`). Source files were lowercase
(`en_us.lang`, the 1.12+ convention), so they were injected under `en_us` and never matched.
## Incorrect Approaches
Shipping lowercase `en_us.lang` (copied from the 1.12+ convention).
## Correct Solution
Rename to uppercase region codes (e.g. `en_US.lang`, `de_DE.lang`, `zh_CN.lang`); contents unchanged.
## Technical Explanation
The filename supplies the locale key; the locale code used at lookup is uppercase, so the filename
must match exactly.
## Applicability
- Universal: Yes for any 1.9+→1.8.9 port shipping lowercase lang files.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge/FML 11.15.1.2318 `LanguageRegistry`.
- Mod-specific: No.
## Verification
Documented fix; jar verified to contain the uppercase set; "Prism copy hash identical". The raw-key
symptom was the observed runtime failure; fix verification is jar-level (`BUILD_VERIFIED`) plus the
implicit user visual check context.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M3a fix …` ("all 23 files renamed to uppercase region (en_US, de_DE, zh_CN, ...)").
- `actually additions/PORTING/PORTING_LOG.md` → related localisation-key bug (`ModUtil.MOD_ID` capitalised vs `MOD_ID_LOWER`); `staging/_audit/actually-additions.md` line 57.
- `staging/_audit/baubles-friendlychests.md` → line 130, line 432.
## Limitations
The regex is quoted as documented; the exact `LanguageRegistry` line is not reproduced.

---

# API-005 — `GuiContainer.drawScreen` applies its own background dim (avoid a second `drawDefaultBackground()`)
## Origin
- Original mod: Baubles
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `### M3b fix: baubles GUI background darker than vanilla (screenshot evidence)`
## Problem
The ported GUI's world/HUD behind it was "nearly black vs normal dim behind vanilla inventory".
## Root Cause
The port's `drawScreen` called `drawDefaultBackground()` **and** `super.drawScreen()`, as the source
did. In 1.8.9 `GuiContainer.drawScreen` already dims the background itself (verified first statement
of vanilla `drawScreen`), whereas 1.12's does not — so the dim was applied twice.
## Incorrect Approaches
Keeping the explicit `drawDefaultBackground()` alongside `super.drawScreen()`.
## Correct Solution
Drop the explicit `drawDefaultBackground()`; `super` dims exactly once.
## Technical Explanation
`super.drawScreen` includes the dim in 1.8.9, so an explicit call double-dims.
## Applicability
- Universal: Yes for any port whose `drawScreen` adds an explicit background dim before `super`.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla `GuiContainer`).
- Mod-specific: No.
## Verification
Screenshot evidence; fix "identical pixels to a vanilla container screen". Client-observed failure, fix
verified by parity reasoning; not independently re-tested in the quoted entry ("NOT committed (commit M3b after this retest)").
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M3b fix …`.
- `staging/_audit/baubles-friendlychests.md` → line 131, line 432.
## Limitations
The exact `GuiContainer.drawScreen` line is cited generically ("first statement of vanilla drawScreen"), not by line number.

---

# API-006 — `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` while `theWorld == null`
## Origin
- Original mod: Legacy Fixer (`legacyfixer`) — a client-side 1.8.9 fix mod, not a port; upstream reference mezz/NoPotionShift
- Original Minecraft version: N/A (fix project for 1.8.9; upstream reference is 1.9+)
- Target Minecraft version: 1.8.9 (verified on both Forge 11.15.1.1855 and 11.15.1.2318)
- Source document: `1.8.9fix/docs/INVESTIGATION.md`
- Relevant section: `## 1. Root cause (summary)`; `## 6. Why the substitution exists (do NOT remove it)`; `## 7. Distinguishing transient vs legitimate menu opens (fix rationale)`
## Problem
Joining a world flashes the main menu (and later iterations produced a frozen create-world screen)
during the transition.
## Root Cause
`Minecraft.displayGuiScreen(null)` **substitutes a fresh `GuiMainMenu` whenever `theWorld == null`**
(`Minecraft.java:962-965`). The single-player join flow calls `displayGuiScreen(null)` twice while
`theWorld == null` (existing-world: `GuiSelectWorld.java:182` then `launchIntegratedServer:2335`;
new-world: `GuiCreateWorld.java:214` then `:2335`), so `currentScreen` becomes a real rendered
`GuiMainMenu` mid-transition. The post-boot window is not one frame: the local FML handshake takes
several round-trips.
## Incorrect Approaches
- Rewriting/removing the substitution via ASM — the doc says do **not** remove it (it guarantees
  something renders when there is no world: startup, shutdown, disconnect races) and it would risk
  black screens.
- A first fix iteration that merely cancelled the transient opens and kept the selection screen — the
  main-menu flash disappeared, but the user then saw the world-creation screen "flash instead of the
  main menu" (multi-tick window).
## Correct Solution (labelled workaround)
Intercept with normal Forge events — no ASM: cancel/swap the `GuiOpenEvent` for a fresh
`GuiMainMenu` that was never previously shown while the old screen is a join-flow screen
(`GuiSelectWorld`, `GuiCreateWorld`, `GuiOldSaveLoadConfirm`). The final iteration **swaps** the
transient menu for a neutral `JoinHoldScreen` (dirt background + `menu.loadingLevel` "Loading world",
no buttons, ESC swallowed, `doesGuiPauseGame()==false`) so the multi-tick window reads as loading. No
ASM/coremod; one hold screen only.
## Technical Explanation
`GuiOpenEvent` is `@Cancelable` and fires after the null-substitution but before `old.onGuiClosed()` /
`currentScreen` assignment (`Minecraft.java:971-988`) — the exact interception point. Cancelling
leaves `currentScreen` unchanged.
## Applicability
- Universal: Yes (vanilla 1.8.9 behaviour; documented as vanilla, not Forge-caused).
- Minecraft-version-specific: 1.8.9 (identical in 1855 and 2318).
- Forge-version-specific: N/A beyond `GuiOpenEvent`.
- Mod-specific: The hold screen is this mod's chosen remedy.
## Verification
Live-test addendum `2026-09-13`: the first fix iteration was verified live ("the main-menu flash is
gone"); the hold-screen necessity is documented. This record has **runtime/user evidence**, unlike most.
## Evidence
- `1.8.9fix/docs/INVESTIGATION.md` → `## 1` (root cause, `Minecraft.java:962-965`), `## 6`, `## 7`, `## 9` (live-test addendum).
- `1.8.9fix/docs/ARCHITECTURE.md` → `## Runtime behavior` (`JoinGuard`), `## Why no ASM`.
## Limitations
The multi-start ordering in the doc is single-player-specific; multiplayer is documented as
unaffected. The exact fix source code is referenced by file but not reproduced in the doc.

---

# API-007 — 1.8.9 has no `PotionShiftEvent`
## Origin
- Original mod: Legacy Fixer (`legacyfixer`); upstream reference mezz/NoPotionShift `d162265` (1.9+)
- Original Minecraft version: N/A (fix project for 1.8.9)
- Target Minecraft version: 1.8.9 (absent in both Forge 11.15.1.1855 and 11.15.1.2318)
- Source document: `1.8.9fix/docs/ARCHITECTURE.md`
- Relevant section: `## Runtime behavior` → `PotionShiftGuard`
## Problem
The 1.9+ approach of cancelling `GuiScreenEvent.PotionShiftEvent` cannot be used, so the vanilla
potion-effect GUI shift cannot be suppressed the same way.
## Root Cause
1.8.9 has no `PotionShiftEvent` (verified absent in both target Forge builds). Vanilla
`InventoryEffectRenderer.updateActivePotionEffects` unconditionally shifts `guiLeft` to centered+60
when any `Potion.shouldRender` effect is active. Only `GuiInventory` and `GuiContainerCreative` extend
it, and both re-apply the shift every tick from `updateScreen()`.
## Incorrect Approaches
Cancelling `GuiScreenEvent.PotionShiftEvent` (1.9+ idiom) — the event does not exist.
JEI took the alternate route of **dropping** its PotionShift suppression entirely (documented
deviation, `JEI/PORTING/PORTING_LOG.md` S3 / behavioral deviations item 2) rather than backporting it.
## Correct Solution (labelled workaround)
Re-center with events + reflection, no ASM: `InitGuiEvent.Post` re-centers `guiLeft` to
`(width - xSize) / 2` for the first frame (including dependents created at shifted coordinates, e.g.
the creative `searchField` and page buttons moved by the same delta); `TickEvent.ClientTickEvent END`
re-centers after vanilla's per-tick shift and before the next render/input, so clicks and frames see
the centered GUI. `ObfuscationReflectionHelper` accesses `guiLeft` (`field_147003_i`), `xSize`
(`field_146999_f`), and `searchField` (`field_147062_A`). `hasActivePotionEffects` stays `true`
(icons still render at `guiLeft - 124`); only the +60 shift is removed. Reflection failures log and
skip, never crash.
## Technical Explanation
The missing event means the shift must be undone after the fact each tick.
## Applicability
- Universal: The absent-event fact is universal; the reflection workaround targets vanilla
  `GuiInventory`/`GuiContainerCreative`.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: absent in Forge 11.15.1.1855 and 11.15.1.2318.
- Mod-specific: The `PotionShiftGuard` implementation is this mod's.
## Verification
The fix is documented; the potion-shift matrix in `1.8.9fix/docs/TESTING.md` is **blank**
(`Actual:`/`Result:` empty), and `CHECKPOINTS.md` repeatedly notes "PotionShiftGuard (untested live)".
So this workaround is **not runtime-verified** in the sources read.
## Evidence
- `1.8.9fix/docs/ARCHITECTURE.md` → `## Runtime behavior`, `## Why no ASM`.
- `1.8.9fix/docs/INVESTIGATION.md` → `§9` (mentions for context).
- JEI deviation: `JEI/PORTING/PORTING_LOG.md` (S3 & behavioral deviations item 2); `staging/_audit/jei.md`.
- `staging/_audit/offhand-189fix.md` → line 402, line 479.
## Limitations
Untested live per the mod's own testing files. The backport's exact success/failure on edge cases
(small screens, many effects) is not documented.

---

# API-008 — `ForgeHooks.onPickBlock` matches the hotbar by strict `isItemEqual` (item + damage) + tags
## Origin
- Original mod: Extra Utilities
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `extrautilities-1.8.9/PORTING_LOG.md`
- Relevant section: `## Milestone 3k -- Pick-block duplication (canonical damage 0)`
## Problem
Middle-clicking a placed spike never selected the existing hotbar spike; it always gave a new stack.
## Root Cause
`ForgeHooks.onPickBlock` matches the hotbar via strict `isItemEqual` (item + damage) + tags.
`getPickBlock` returned `getDrops`, whose `damageDropped` preserves full block meta 0–11 (faithful
1.7.10 default semantics), while the creative tab holds damage 0 — so only facing-0 ever matched.
Facing is orientation, not a subtype.
## Incorrect Approaches
Returning `getDrops` (full-meta damage) from `getPickBlock`.
## Correct Solution
`getPickBlock` (both overloads) returns a canonical `ItemStack(itemSpike, 1, 0)` plus ench NBT if the
TE is enchanted. Placement ignores damage (side-driven) and restores the enchanted state from NBT, so
it is lossless. Drops keep full-meta damage.
## Technical Explanation
The hotbar match compares damage; a non-canonical damage value can never match the creative-provided
stack.
## Applicability
- Universal: Yes for any block whose drops carry subtype/`damageDropped` data but whose pick stack is canonical.
- Minecraft-version-specific: 1.8.9 (Forge hook behaviour; also proven in 1.7.10 Forge sources).
- Forge-version-specific: Forge `ForgeHooks.onPickBlock`.
- Mod-specific: The spike/enchant NBT handling is Extra Utilities'.
## Verification
"User-verified fixed." Runtime/user-verified.
## Evidence
- `extrautilities-1.8.9/PORTING_LOG.md` → `## Milestone 3k …`.
- `extrautilities-1.8.9/RENDERING.md` → line 70 (`pick-block is canonical damage 0 per M3k, drops still need all 11`).
- `staging/_audit/extrautilities.md` → line 236.
## Limitations
The exact `ForgeHooks.onPickBlock` source lines are not quoted.

---

# API-009 — `Item.getRegistryName()` / `Block.getRegistryName()` return a `String` in 1.8.9 (not `ResourceLocation`)
## Origin
- Original mods: IC2 Classic (1.10.2); JEI (1.10.2)
- Original Minecraft version: 1.10.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source documents: `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`; `JEI/PORTING/PORTING_LOG.md`
- Relevant section: `porting ic2c…/API_DELTA.md` → `### 1.31`; `JEI/PORTING/PORTING_LOG.md` → S6 bullet ("`getRegistryName` String→ResourceLocation wraps")
## Problem
Compile error "incompatible types: String cannot be converted to ResourceLocation."
## Root Cause
`Item.getRegistryName()` / `Block.getRegistryName()` return a `String` in 1.8.9 (verified at
`Item.java:1164`, `Block.java:2450`), not a `ResourceLocation` as in later versions/reobf names.
## Incorrect Approaches
Assigning the result directly to a `ResourceLocation` (fails in JEI's `StackHelper`, `ModIdUtil`,
`CommandUtil`, `CommandUtilServer`, `ErrorUtil`, `ItemStackHelper`).
## Correct Solution
Wrap it: `new ResourceLocation(getRegistryName())`.
## Technical Explanation
The 1.8.9 getter's return type predates the `ResourceLocation` return.
## Applicability
- Universal: Yes for ports expecting `ResourceLocation`.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla getter).
- Mod-specific: No. JEI's per-site fixes (6 files) are noted as the same root cause across call sites.
## Verification
Verified against the 1.8.9 sources (`[V]`); JEI fixed via `fixbatch3.ps1`; `BUILD_VERIFIED` (green build).
## Evidence
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.31`.
- `JEI/PORTING/PORTING_LOG.md` → S6 bullet and behavioral deviations.
- `staging/_audit/jei.md` → line 166, line 257, line 328 (with `fixbatch3.ps1` and `compile1.log`).
- `staging/_audit/ic2-classic.md` → line 303.
## Limitations
No runtime effect is documented — this is a compile trap.

---

# API-010 — Forge 1.8.9 events expose public fields, not getters
## Origin
- Original mods: Baubles; BuildCraft; IC2 Classic; JEI; Friendly Chests
- Original Minecraft version: 1.12.2 / 1.5.2 / 1.10.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source documents: `baubles/Baubles 1.8.9/PORTING_LOG.md`; `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md`; `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`; `JEI/PORTING/PORTING_LOG.md`; `Friendly-Chests-1.8.9/docs/PORTING_LOG.md`
- Relevant section: `baubles…/PORTING_LOG.md` → `### Events` and `### GUI`; `BuildCraft…/API_DELTA.md` → Slice 2/5; `porting ic2c…/API_DELTA.md` → `### 1.16`, `### 1.19`, `### 1.11`, `### 1.26`; `JEI/PORTING/PORTING_LOG.md` → S4/S6; `Friendly-Chests…/PORTING_LOG.md` → `## Session 3`
## Problem
Event getters used by the newer source do not exist; the code does not compile or reads `null`.
## Root Cause
Forge 1.8.9 event classes store their data in public fields rather than accessor methods. Confirmed
examples: `WorldEvent.world` (no `getWorld()`), `ConfigChangedEvent.modID` (no `getModID()`),
`GuiOpenEvent.gui`, `PlaySoundEvent` (`name`/`sound`/`result`), `InitGuiEvent` (`gui`/`buttonList`),
`AttachCapabilitiesEvent.Item` (`getObject()` returns the `Item`; use `getItemStack()`),
`DrawScreenEvent` (fields used where `BackgroundDrawnEvent` getters kept), `Clone.original`,
`StartTracking.target/entityPlayer`, `EntityJoinWorldEvent.entity`, `PlayerDropsEvent.*`,
`TooltipEvent.itemStack/toolTip`, `CommandEvent.exception`, `MessageContext` packet/handler fields.
## Incorrect Approaches
Calling the newer getters (`event.getWorld()`, `eventArgs.getModID()`, etc.).
## Correct Solution
Read the public field directly (`event.world`, `event.modID`, `event.gui`, `event.itemStack`, …).
## Technical Explanation
Accessor methods were introduced later; 1.8.9's event classes are field-based.
## Applicability
- Universal: Yes (all 1.8.9 Forge events).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318 event classes.
- Mod-specific: The listed events span multiple mods, so the pattern is general.
## Verification
Verified via `javap` in multiple ports (`[F]`/`javap` tags); builds green. `BUILD_VERIFIED`.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### Events` ("StartTracking.target/entityPlayer, EntityJoinWorldEvent.entity, PlayerDropsEvent.entityPlayer/drops fields replace getters"); `### GUI` ("InitGuiEvent: event.gui / event.buttonList FIELDS").
- `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md` → Slice 2 (`TileEntity.worldObj` protected; `getWorld()`) and Slice 5.
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.16` (`WorldEvent.getWorld()` absent → field), `### 1.19` (`ConfigChangedEvent.OnConfigChangedEvent.getModID()` → field), `### 1.13`/`### 1.26` (`GuiOpenEvent.gui`, `PlaySoundEvent` fields).
- `JEI/PORTING/PORTING_LOG.md` → S4 ("BackgroundDrawnEvent getters kept, DrawScreenEvent fields used"), S6 ("event.packet/handler fields"; "CommandEvent.exception field").
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 3` ("`WorldEvent.getWorld()` (absent)→`event.world` field").
## Limitations
The list is the union of examples found; it is not claimed exhaustive.

---

# API-011 — `ItemStack.stackTagCompound` is private in 1.8.9; use accessors
## Origin
- Original mod: Thermal Expansion / CoFH (1.5.2)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/API_DELTA.md`; `archive/thermal series/ARCHITECTURE.md`
- Relevant section: `thermal expansion classic/…/API_DELTA.md` → `## General (all slices)`; `archive/thermal series/ARCHITECTURE.md` → `### 13.1`
## Problem
Direct reads/writes of `stackTagCompound` do not compile/would violate encapsulation.
## Root Cause
1.8.9 makes `ItemStack.stackTagCompound` **private**.
## Incorrect Approaches
Direct field access (`stack.stackTagCompound = …`).
## Correct Solution
Use `hasTagCompound()`/`getTagCompound()`/`setTagCompound()`/`setTagInfo()`; the CoFH helper methods
were updated accordingly ("grep-clean").
## Technical Explanation
The field was public in 1.5.2, private in 1.8.9.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla `ItemStack`).
- Mod-specific: The CoFH `setTagInfo` helper is Thermal Expansion/CoFH-specific.
## Verification
`MECHANICAL` classification; "verified by grep". `BUILD_VERIFIED`.
## Evidence
- `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/API_DELTA.md` → `## General (all slices)`.
- `archive/thermal series/ARCHITECTURE.md` → `### 13.1` (line 30).
- `archive/thermal series/SESSION_HANDOFF.md` → `## 6. Important discoveries` (line 155).
- `staging/_audit/thermal-expansion.md` → line 438.
## Limitations
None documented.

---

# API-012 — `ICrafting.sendProgressBarUpdate` carries a `short` (16-bit truncation)
## Origin
- Original mod: Thermal Expansion / CoFH (1.5.2); IC2 Classic (1.10.2)
- Original Minecraft version: 1.5.2 / 1.10.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source documents: `archive/thermal series/ARCHITECTURE.md`; `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/PORTING_LOG.md`; `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`
- Relevant section: `archive/thermal series/ARCHITECTURE.md` → `### 13.3 Networking`; `thermal expansion classic/…/PORTING_LOG.md` → `S1-D8` table + `S31`; `porting ic2c…/API_DELTA.md` → `### 1.20`, `### 1.23`
## Problem
A large energy/tank value sent through a window-property/`sendProgressBarUpdate` bar displays a
clamped/wrong value (observed: energy cell showing wrong reading; MFSU 10M EU overflows).
## Root Cause
`ICrafting.sendProgressBarUpdate(Container,int,int)` carries a **short** (16-bit); values above the
short range truncate on the wire.
## Incorrect Approaches
Sending a full 32-bit value through one bar; reading it back as the intended full value.
## Correct Solution
Split each value into 16-bit halves and send **capacity first** so the client never displays a clamped
value. Thermal Expansion: 0=canAccess, 1+2=capacity lo/hi, 3+4=energy lo/hi, 5=processMax,
6=processRem, 7=isActive, 8=facing, 9–14=sideCache, 15=rsMode (16 indices; masking reassembles;
harness-verified at 120000 RF). IC2: "sync as two 16-bit halves (`id 0` low, `id 1` high)"; the
128000 mB steam tank is likewise split.
## Technical Explanation
The vanilla container window-property channel transports shorts; the client must reassemble.
## Applicability
- Universal: Yes for any 1.8.9 GUI syncing values > 32767 through container bars.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla `ICrafting`/`Container`).
- Mod-specific: The index maps are per-mod.
## Verification
Thermal Expansion: "harness-verified at 120000 RF" (runtime/harness). IC2: fixes recorded in slice
notes; `BUILD_VERIFIED`.
## Evidence
- `archive/thermal series/ARCHITECTURE.md` → `### 13.3 Networking` ("S31 truncates to short on the wire; masking reassembles. Harness-verified at 120000 RF").
- `archive/thermal series/SESSION_HANDOFF.md` → `## 6. Important discoveries`.
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.20`, `### 1.23`.
- `staging/_audit/thermal-expansion.md` → line 485, line 662.
## Limitations
The exact number of bars differs between Thermal Expansion copies (16 bars vs "bars 20–25") — the
audit flags a documentation contradiction; the capacity-first 16-bit pairing is the constant.

---

# API-013 — `World.getWorldTime()` is time-of-day; `getTotalWorldTime()` is monotonic (cross-reference)
## Origin
- Original mod: BuildCraft (also Thermal Expansion/CoFH)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md`; `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/PORTING_LOG.md`
- Relevant section: `BuildCraft…/API_DELTA.md` → `## Slice 7 behavioral notes` items 18 and 30; `thermal expansion classic/…/PORTING_LOG.md` → `S1-D8`
## Problem
Timers/periodic scans that should fire repeatedly fire once and never again on a world with
`doDaylightCycle=false` or a fixed `/time set` (e.g. "tank fill/drain sync after the first bucket";
"the scan never runs and the pump never extends its tube").
## Root Cause
In 1.5.2 `World.getWorldTime()` was the ever-increasing total world time. 1.8.9 splits it:
`getWorldTime()` is time-of-day (`WorldInfo.worldTime`, 0..23999, frozen when `doDaylightCycle` is off),
while `getTotalWorldTime()` is monotonic.
## Incorrect Approaches
Using `getWorldTime()` where total time is meant (hit `SafeTimeTracker`, `TilePump`, and
`PipeTransportPower.step()` in BuildCraft; machine ticking in Thermal Expansion).
## Correct Solution
Use `getTotalWorldTime()` for intervals/deltas. BuildCraft ported the 1.8 `SafeTimeTracker` API
using `getTotalWorldTime()` for `markTimeIfDelay`/`markTime`; `TilePump` uses
`getTotalWorldTime() % 100`.
## Technical Explanation
Time-of-day can be frozen; only total time is monotonic, so time-of-day is unsafe for elapsed-time logic.
## Applicability
- Universal: Yes for interval/timer code.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla `World`).
- Mod-specific: The affected trackers/pumps are per-mod.
## Verification
BuildCraft: ported from the 1.8 BuildCraft reference; the failure was observed as stopped sync. Thermal
Expansion `S1-D8` recorded. `BUILD_VERIFIED` incl. smoke references.
## Evidence
- `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md` → `## Slice 7 behavioral notes` items 18 and 30.
- `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/PORTING_LOG.md` → `S1-D8`.
- `staging/_audit/buildcraft.md` → line 263, line 305, line 437, line 539.
## Limitations
Cross-reference: this trap may also be recorded by the TileEntity subsystem file (per the assignment
brief) and should not be double-counted.

---

# API-014 — `GuiContainer` / `GuiButton` / `Slot` 1.8.9 surface differences
## Origin
- Original mod: Baubles (also IC2 Classic)
- Original Minecraft version: 1.12.2 / 1.10.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`; `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`
- Relevant section: `baubles…/PORTING_LOG.md` → `### GUI (GuiPlayerExpanded, GuiEvents, GuiBaublesButton)` and `### M2 verification evidence`; `porting ic2c…/API_DELTA.md` → `### 1.14`, `### 1.30`
## Problem
Several GUI/slot methods used by the newer source are absent or have different arities/types, causing
compile errors or wrong rendering.
## Root Cause
1.8.9 differences:
- `GuiContainer` has no `getGuiLeft`/`getGuiTop` (protected fields `guiLeft`/`guiTop` /
  `field_147003_i`/`field_147009_r` only) and no `renderHoveredToolTip` (the hovered-slot tooltip is
  already rendered inside `super.drawScreen`).
- `GuiButton.drawButton(Minecraft,int,int)` is 3-arg (no `partialTicks`); `xPosition`/`yPosition`
  fields; `hovered` is protected; `mc.fontRendererObj`.
- `Slot.onPickupFromSlot` returns **void** (not `ItemStack`); `onTake` similarly.
- `mc.player` is `mc.thePlayer`; `TextFormatting` → `EnumChatFormatting`.
- `Container.crafters` (`List<ICrafting>`) replaces `Container.listeners`; `Container.onCraftGuiOpened(ICrafting)` replaces `addListener`.
## Incorrect Approaches
Calling the newer getters/arities (`getGuiLeft()`, 4-arg `drawButton`, treating `onPickupFromSlot` as
returning `ItemStack`).
## Correct Solution
Read protected fields via `ReflectionHelper` with verified stable_22 names for `getGuiLeft`/`getGuiTop`
(both `GuiBaublesButton` and the source already use reflection for `oldMouseX`); drop the redundant
`renderHoveredToolTip()` call; use the 3-arg `drawButton`; treat `onPickupFromSlot`/`onTake` as void
(remainder is `itemstack1` itself); use `EnumChatFormatting`; use `Container.crafters`.
## Technical Explanation
The API surface was smaller/different in 1.8.9; the hovered tooltip moved into `super.drawScreen`.
## Applicability
- Universal: Yes for GUI-heavy ports.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla GUI).
- Mod-specific: The reflection field names are the verified stable_22 names.
## Verification
Baubles: "Compile caught one memory error: 1.8.9 `Slot.onPickupFromSlot` returns void (not ItemStack)
- fixed and rebuilt (evidence-beats-memory applied)"; `javap` two-direction reobf check; client check
pending at the entry. `BUILD_VERIFIED` with a compile-caught memory error (not runtime).
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### GUI …`; `### M2 verification evidence`; `## M3b`.
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.14` (`Container.listeners` → `crafters`; GUI field sync), `### 1.30` (`Container.addListener` → `onCraftGuiOpened`).
- `staging/_audit/baubles-friendlychests.md` → lines 132–133, 252–254.
## Limitations
The exact `ReflectionHelper` stable_22 names are given for `guiLeft`/`guiTop` (`field_147003_i`/`field_147009_r`) but not for every field.

---

# API-015 — Physical vs logical side: `FMLCommonHandler.getSide()` is physical; use `getEffectiveSide()` in single-player
## Origin
- Original mod: Applied Energistics 1 (also IC2 Classic)
- Original Minecraft version: 1.5.2 / 1.10.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `archive/Applied Energistics 1/AE-1.8.9/PORTING/STATE.md`; `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`
- Relevant section: `AE-1.8.9/PORTING/STATE.md` → `## Root-cause fix 3b-4`; `porting ic2c…/API_DELTA.md` → `### 1.11 Registration / lifecycle`
## Problem
Single-player grid never formed (controller stayed at 0) while every dedicated-server smoke passed.
IC2: machines faced DOWN and GUIs never opened in single-player because the client-side flag was a
constant.
## Root Cause
`FMLCommonHandler.getSide()` returns the **physical** side. In single-player, code can execute on the
integrated server yet see the client physical side (or vice versa). The thread-based
`getEffectiveSide()` distinguishes the actual effective side.
## Incorrect Approaches
- Using `getSide()` for side-dependent gate logic.
- A constant `true` in `PlatformClient` for `isRendering()` (IC2): "A constant `true` in `PlatformClient`
  breaks single-player (integrated server skipped `onBlockPlacedBy` → machines faced DOWN;
  `onBlockActivated` never opened GUIs)."
## Correct Solution
Use `FMLCommonHandler.instance().getEffectiveSide()` (thread-based: `"Server thread"`/`"Netty Server IO*"`
→ SERVER). IC2 implemented it as `!isSimulating()` (source semantics).
## Technical Explanation
Physical side is fixed per JVM (client or dedicated server); single-player runs both a client and an
integrated server in one JVM, so only the effective (thread-derived) side is correct for logic that
must run on the server thread.
## Applicability
- Universal: Yes (any side-gated logic).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: FML `FMLCommonHandler` in Forge 11.15.1.2318.
- Mod-specific: The IC2 `isRendering`/`isSimulating` shape is IC2-specific.
## Verification
AE: "Root-cause fix 3b-4" (single-player grid formed after the fix). IC2: "verified via internal test +
`javap` (Slice 1c rev2)". Runtime evidence exists.
## Evidence
- `archive/Applied Energistics 1/AE-1.8.9/PORTING/STATE.md` → `## Root-cause fix 3b-4`.
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.11`.
- `staging/_audit/ae1-189.md` → line 153; `staging/_audit/_HARVEST_knowledge.md` → §K ("Physical vs logical side").
## Limitations
The IC2 `isSimulating()` source semantics are described but not quoted in full.

---

# API-016 — 1.9+ text / potion / mob-effect constants were renamed
## Origin
- Original mods: IC2 Classic (1.10.2); Actually Additions (1.11.2); Baubles (1.12.2)
- Original Minecraft version: 1.10.2 / 1.11.2 / 1.12.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source documents: `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`; `actually additions/PORTING/API_DELTA.md`; `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `porting ic2c…/API_DELTA.md` → `### 1.4`, `### 1.12`, `### 1.22`; `actually additions/PORTING/API_DELTA.md` → `## 1. Text / chat`, `## 10`, `## 12`
## Problem
Compile errors/NPEs from using the newer constant classes (`TextFormatting`, `ITextComponent`,
`MobEffects`, `Enchantments`, `SoundEvents`).
## Root Cause
1.8.9 predates the 1.9+ initialisation classes:
- `ITextComponent` → `IChatComponent`; `TextComponentString` → `ChatComponentText`;
  `TextComponentTranslation` → `ChatComponentTranslation`; `TextFormatting` → `EnumChatFormatting`;
  `entity.sendMessage(ITextComponent)` → `addChatMessage(IChatComponent)`.
- `MobEffects.HASTE` → `Potion.digSpeed.id`; `MobEffects.INVISIBILITY` → `Potion.invisibility`;
  `MobEffects.NAUSEA` has **no equivalent** (1.9+) → substitute `Potion.confusion` (labelled deviation).
- `Enchantments` / `net.minecraft.init.Enchantments` absent → constants live on
  `net.minecraft.enchantment.Enchantment` (`Enchantment.fortune`, `Enchantment.efficiency`,
  `Enchantment.unbreaking`); `EnchantmentHelper.getEnchantmentLevel(int effectId, ItemStack)`.
- `SoundEvents` / `SoundEvent` absent → string sound names (see `actually additions/PORTING/API_DELTA.md` `## 7`).
- `net.minecraft.util.text.translation.I18n` absent → `StatCollector`.
## Incorrect Approaches
Importing/using the 1.9+ classes directly.
## Correct Solution
Use the 1.8.9 counterparts above; for `NAUSEA` use `Potion.confusion` and log it as a deviation.
## Technical Explanation
The init/registry constant classes were reorganised after 1.8.9.
## Applicability
- Universal: Yes for 1.9+→1.8.9 ports.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: N/A (vanilla classes).
- Mod-specific: No.
## Verification
All marked `[V]`/`V` (verified against 1.8.9 sources/decompiled trees) in the deltas; builds green.
`BUILD_VERIFIED`.
## Evidence
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.4` (renames), `### 1.12` (enchantments), `### 1.22`.
- `actually additions/PORTING/API_DELTA.md` → `## 1. Text / chat`, `## 10. Items / tools / interaction` (`MobEffects.NAUSEA` → `Potion.confusion`), `## 12`.
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M1b` (`ITextComponent`→`IChatComponent`), `## M3b` (`TextFormatting`→`EnumChatFormatting`), `### ItemRing` (`MobEffects.HASTE`→`Potion.digSpeed.id`).
## Limitations
The full constant-by-constant mapping is split across several delta tables; this record lists the
cross-cutting classes, not every field.

---

## Open Questions
- API-004: the exact `LanguageRegistry` lookup/regex line is quoted only in prose; the precise vanilla
  site is not reproduced.
- API-006: the fix's exact source (JoinGuard thresholds, the hold screen's lifecycle) is referenced by
  file but not reproduced; multiplayer edge cases are documented as unaffected but not exhaustively tested.
- API-007: `PotionShiftGuard` is untested live per `1.8.9fix/docs/TESTING.md` and `CHECKPOINTS.md`;
  the backport's behaviour on unusual screens/effect counts is unknown.
- API-008: the exact `ForgeHooks.onPickBlock` source lines and the second `getPickBlock` overload are
  not quoted.
- API-010: the event-field list is a union of documented examples, not a vetted exhaustive list.
- API-012: Thermal Expansion's own docs contradict the total bar count (16 vs "bars 20–25"); only the
  capacity-first 16-bit split is consistent across sources.
- API-013: cross-reference status with the TileEntity subsystem file is unresolved; this trap may be
  owned there.
