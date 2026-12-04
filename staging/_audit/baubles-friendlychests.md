# Documentation Audit — Baubles (1.8.9) & Friendly Chests (1.8.9)

Scope: read-only audit of the documentation shipped with two mod porting projects.
Source roots audited:
- `baubles/Baubles 1.8.9/` and `baubles/Baubles 1.12.2/`
- `Friendly-Chests-1.8.9/docs/`

Rules applied: no file was modified/moved; doc claims are not treated as verified; proposed is not treated as done; contradictions are reported without resolution; "NOT STATED" marks absence. All citations give the file path (relative to `minecraft mods`) and the enclosing heading or line.

---

# MOD 1 — Baubles

## A. Document Inventory Table

Paths are relative to `minecraft mods`.

| Path | Purpose / Type | Size | Notes |
|---|---|---|---|
| `baubles/Baubles 1.8.9/ARCHITECTURE.md` | Port architecture narrative | 2705 B | Modules, key design points, 1.8.9 adaptations. Opening line calls it a "Faithful port of Baubles 1.5.2 (1.12.2)". |
| `baubles/Baubles 1.8.9/DEPENDENCIES.md` | Dependencies / toolchain | 1300 B | Required runtime, build toolchain, license/manifest notes. |
| `baubles/Baubles 1.8.9/FEATURES.md` | Feature parity table | 1801 B | "parity vs 1.12.2 source 1.5.2"; per-row VERIFIED / code-verified / LOSS. |
| `baubles/Baubles 1.8.9/PORTING_LOG.md` | Detailed milestone/fix log (primary evidence) | 27463 B | Milestones M1–M3b, fix entries, hashes, javap evidence. |
| `baubles/Baubles 1.8.9/PORTING_STATUS.md` | Milestone checklist / status | 1360 B | Checklist with approval notes and standing user decisions. |
| `baubles/Baubles 1.8.9/RENDERING.md` | Rendering-specific notes | 2276 B | Item model, textures, player layer, GUI screen. |
| `baubles/Baubles 1.12.2/README.md` | Upstream readme (source) | 381 B | Describes upstream mod and license. |
| `baubles/Baubles 1.12.2/src/main/resources/changelog.txt` | Upstream changelog (source) | 9 lines | Top entry 1.5.2. |

### Noise (excluded, not documentation)
- `baubles/Baubles 1.8.9/build/tmp/retromapReplacedMain/rangelog*.txt` (14 files) — ForgeGradle build artifacts; generated, not prose.
- `baubles/Baubles 1.12.2/build/...` (build outputs) — build artifacts.
- `.java`, `.gradle`, `.bat`, `gradlew`/`gradlew.bat`, `*.properties`, `.png`, `.lang`, `.json`, `pack.mcmeta`, `mcmod.info` — code/asset/build (excluded by scope).
- License files: none present. `baubles/Baubles 1.8.9/DEPENDENCIES.md` §"Not required / not integrated" states: "source ships no LICENSE file (README states CC BY-NC-SA 3.0); the port adds none".
- Texture placeholder `.txt`: none present.
- `build/tmp/**/MANIFEST.MF` — build artifact, not prose.

## B. Mod Facts

| Fact | Value | Citation |
|---|---|---|
| Mod name | Baubles | `baubles/Baubles 1.8.9/ARCHITECTURE.md` (title "# Baubles 1.8.9 — ARCHITECTURE") |
| Original MC version | 1.12.2 | `ARCHITECTURE.md` opening: "Faithful port of Baubles 1.5.2 (1.12.2) to Minecraft 1.8.9 / Forge 11.15.1.2318." |
| Target MC version | 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 | `baubles/Baubles 1.8.9/PORTING_LOG.md` header "Target: Minecraft 1.8.9, Forge 11.15.1.2318, MCP stable_22, JDK 8, ForgeGradle 2.1, Gradle 2.7." |
| Upstream source version | 1.5.2 (by Azanor) | `PORTING_LOG.md` header: "Source (READ-ONLY): `Baubles 1.12.2` (Baubles 1.5.2 by Azanor)."; version retained: "VERSION kept at `1.5.2` per user decision (faithful port, no version fork)." |

### PORT STATUS (exact quotes + file + heading)
- `baubles/Baubles 1.8.9/PORTING_STATUS.md` §(checklist item) "Docs (PORTING_LOG, ARCHITECTURE, FEATURES, RENDERING, DEPENDENCIES) + §33 review... Committed as M3b batch — **PORT DONE**."
- `baubles/Baubles 1.8.9/PORTING_LOG.md` heading "M1 — Scaffold + core API (`baubles/api/*`) — DONE (build GREEN, awaiting user approval)".
- `PORTING_LOG.md` heading "M2 - Server core - DONE (build GREEN, awaiting user test + approval)".
- `PORTING_LOG.md` heading "M3a - Item visuals (ring name + model + held size) - AWAITING USER TEST".
- `PORTING_LOG.md` heading "M3b - Client: keybind, tooltip, GUI, button, render layer - AWAITING USER TEST".
- `baubles/Baubles 1.8.9/FEATURES.md` §intro: "All user-verified in Prism 1.8.9(9), Forge 11.15.1.2318 unless noted."
- Individual rows marked "VERIFIED", "code-verified", or "accepted LOSS" (e.g. `FEATURES.md` table rows). Note: the top-line "All user-verified ... unless noted" is qualified by several rows that are only "code-verified" (see §P).

## C. Implemented Subsystems
Per `baubles/Baubles 1.8.9/ARCHITECTURE.md` §"Modules (mirror source packages)" and `PORTING_LOG.md`:
- `baubles.api` — public API (`BaubleType`, `IBauble`, `BaublesApi`, `inv/BaublesInventoryWrapper`, `cap/*`, `render/IRenderBauble`). (`ARCHITECTURE.md` §Modules; `PORTING_LOG.md` §"M1b. Core API — files ported (11 files...)").
- `baubles.common` — `@Mod` class `Baubles`, `CommonProxy`, `ClientProxy`, `Config`, `container/`, `event/`, `network/`, `items/ItemRing`. (`ARCHITECTURE.md` §Modules).
- `baubles.client` — `ClientEventHandler`, `BaublesRenderLayer`, `gui/`. (`ARCHITECTURE.md` §Modules).
- Capability storage + sync: "Baubles live in a Forge player capability (`BaublesContainer`, an `ItemStackHandler` with change flags + event block), persisted as `Items`/`Size` NBT... synced per slot." (`ARCHITECTURE.md` §"Key design points").
- Network ("open-GUI packets C→S, slot sync S→C"), `/baubles` command (view/clear/help + aliases), container + bauble slots, ItemRing behavior. (`ARCHITECTURE.md` §Modules; `FEATURES.md` table; `PORTING_STATUS.md` M2).
- Client: keybind (B), tooltip, expanded GUI + toggle button, render layer, model bind. (`PORTING_STATUS.md` M3b; `RENDERING.md`).

## D. Completed Milestones
- M1 — Scaffold + core API; "Committed (b6f995a). Approved." (`baubles/Baubles 1.8.9/PORTING_STATUS.md`).
- M2 — Server core; "Approved (equip + haste user-tested)." (`PORTING_STATUS.md`). "M2+M3a committed as a9a34e9 after user verification." (`PORTING_LOG.md` end of M2 fixes).
- M3a — Item visuals; "Approved." (`PORTING_STATUS.md`).
- M3b — Client; "Approved." (`PORTING_STATUS.md`).
- Docs — PORTING_LOG/ARCHITECTURE/FEATURES/RENDERING/DEPENDENCIES; "Committed as M3b batch — PORT DONE." (`PORTING_STATUS.md`).

## E. Remaining/Incomplete Milestones
- `PORTING_LOG.md` §"Remaining (milestones regrouped — command+container folded into M2...)": "M3: client...; M4: ItemRing model + textures + lang assets. M5: full gameplay/save-load/client-server verification, final docs, deploy to `1.8.9(9)`." (This list is superseded later in the same file and by `PORTING_STATUS.md`; see §Q.)
- Standing user decision (not a milestone): "8th slot temporary — revert when offhand backport reclaims (96, 62)." (`PORTING_STATUS.md`).
- `PORTING_LOG.md` §"M3b fix 2 (user-directed)": "TEMPORARY status (user note): the 8th slot exists only until the user's offhand-backport project reclaims position (96, 62); revert then...".
- Equip/unequip sounds remain absent by user decision (not scheduled): `PORTING_STATUS.md` — "confirmed SILENT by user decision... No code change; overrides stay absent."

## F. Known Bugs
- `PORTING_STATUS.md` §"Known issues / standing user decisions": equip/unequip sounds SILENT (accepted); 8th slot temporary.
- `PORTING_LOG.md` §"M3b investigation (no change): death-drop distance perception" — reported as perception, "No systematic difference exists... perceived distance is small-sample RNG"; user-accepted, no fix.
- No confirmed functional bug is recorded as open; prior bugs are logged as fixed (see §G). `FEATURES.md` row: "Slot sync + autosync ... code-verified, no desync reported" (report-based, not test-proven — see §O).

## G. Previously Solved Problems
All cited from `baubles/Baubles 1.8.9/PORTING_LOG.md` unless noted.
- M2 fix 1 — Forge dependency gate case: "The mod baubles requires mods [forge]" fixed by "required-after:Forge@[11.15.1.2318,);" (§"M2 fix 1").
- M2 fix 2 — flat ring right-click no-op: "the nested-Item subscription never fires... the fix uses the proven channel"; `itemCapabilityAttach` re-subscribed to the parent `AttachCapabilitiesEvent` (§"M2 fix 2").
- M3a fix — lang filenames: "all 23 files renamed to uppercase region (en_US, de_DE, zh_CN, ...)" after keying by exact filename (§"M3a fix: unlocalized name persisted despite lang in jar").
- M3b fix — GUI double-dim: "1.8.9 GuiContainer.drawScreen dims the background itself... so the dim applied twice"; fixed by dropping explicit `drawDefaultBackground()` (§"M3b fix: baubles GUI background darker than vanilla").
- Held-size (missingno placeholder) resolved by real flat model (`PORTING_LOG.md` §M3a; `RENDERING.md` §"Item model (`ring.json`)").
- Slot-7 icon divider artifact repainted to `c6c6c6` (`PORTING_LOG.md` §"M3b fix 2"; `RENDERING.md` §Textures).
- `Slot.onPickupFromSlot` return-type memory error: "1.8.9 `Slot.onPickupFromSlot` returns void (not ItemStack) - fixed and rebuilt (evidence-beats-memory applied)." (§"M2 verification evidence").

## H. Unresolved Technical Questions / Assumptions / Risks
- Item-capability attach asymmetry: `PORTING_LOG.md` §"M2 fix 2": "Root mechanism not fully explained (registration is silent either way; the EventBus/EventSubscriptionTransformer path was inspected but the exact Item-vs-Entity asymmetry is unresolved)".
- 8th bauble slot is a known temporary deviation pending an offhand backport (`PORTING_STATUS.md`; `PORTING_LOG.md` §"M3b fix 2"; `RENDERING.md` §Textures).
- No dedicated-server runtime test claimed: `FEATURES.md` (end) — "Dedicated-server execution path kept safe ... verified by server-side mod load in single-player integrated server + @SideOnly where the source pattern requires it." (integrated server, not a real dedicated server).
- `ARCHITECTURE.md` §"1.8.9 adaptations" item 3 asserts the nested-Item subscription "provably never fires on 1.8.9", while `PORTING_LOG.md` calls the exact mechanism "unresolved" (see §P).
- Untested/“code-verified” items: config GUI, clone on death/dimension, slot sync (`FEATURES.md` rows).

## I. Architecture Decisions
From `baubles/Baubles 1.8.9/ARCHITECTURE.md` §"Key design points" and §"1.8.9 adaptations" unless noted:
- Baubles stored in a Forge player capability (`BaublesContainer`, `ItemStackHandler` with change flags), persisted as `Items`/`Size` NBT, cloned on death/dimension, synced per slot.
- Items opt in via the `IBauble` item capability (auto-wrapped for `instanceof IBauble` at LOWEST priority).
- Container = vanilla inventory + 4 armor slots + bauble column(s) + main + hotbar; shift-click routing is source logic with 1.8.9 slot math.
- "No `EntityEquipmentSlot`/offhand: armor via int-index vanilla pattern; shield slot dropped (FEATURE-LOSS), its GUI position reused by the user-directed 8th (ring) slot." (`ARCHITECTURE.md` §adaptations item 1).
- "8 bauble slots instead of 7 (user-directed, temporary...)": `BAUBLE_SLOTS=8`, `RING(1,2,7)`, `TRINKET(0..7)`, `SlotBauble(7)` at (96, 62) (`ARCHITECTURE.md` §adaptations item 2).
- Item capability attach subscribes to the parent `AttachCapabilitiesEvent` (nested-Item never fires) and keys off `event.getItem()` (`ARCHITECTURE.md` §adaptations item 3).
- Registry/command/GUI/model use 1.8.9 counterparts (`GameRegistry`, `CommandBase` renames, `IModGuiFactory`, direct `ModelLoader` bind at preInit end); null replaces `ItemStack.EMPTY` (`ARCHITECTURE.md` §adaptations item 4).
- No coremod/AT/FMLAT; default ForgeGradle manifest (`DEPENDENCIES.md` §"Not required / not integrated"; `PORTING_STATUS.md` docs checklist).
- Version kept at `1.5.2` (no version fork) (`PORTING_LOG.md` header).

## J. Testing Procedures and Results
- Test instance: "Prism `1.8.9(9)` (Forge 2318)." (`PORTING_LOG.md` header).
- Build/verification method: `gradlew build --offline` (JDK 8) + two-direction `javap` reobf checks + jar SHA256 verify-before/after deploy (`PORTING_LOG.md` §"M1 verification evidence", §"M2 verification evidence", §"M3b verification evidence").
- M2 smoke test scope: "mod loads, /baubles help|view|clear, ring in Tools creative tab, right-click equip, haste effect, death-drop, keepInventory respect." (§"M2 deployment (smoke test)").
- Save/load: "Save/load (relog persistence) user-tested during M3b." (`FEATURES.md` end note).
- Results claimed: equip + haste user-tested (`PORTING_STATUS.md` M2); M1/M2/M3a/M3b all "Approved" (`PORTING_STATUS.md`).
- `FEATURES.md` per-row results: most rows "VERIFIED"; three rows "code-verified" (clone on death/dimension; slot sync + autosync; config toggle + config GUI).
- Note: the `PORTING_LOG.md` M3a/M3b headings say "AWAITING USER TEST" while `PORTING_STATUS.md` marks them Approved (see §P).

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9
- `ItemStack` has no `isEmpty()` and no `EMPTY`; empty slots hold `null` (`PORTING_LOG.md` §M1b item 1; `DEPENDENCIES.md`/`ARCHITECTURE.md` §adaptations item 4).
- `IInventory` has no `isEmpty()`; no `ITextComponent` (use `IChatComponent`/`ChatComponentText`) (`PORTING_LOG.md` §M1b item 3).
- `Capability` has no `cast()`; use unchecked `(T)` cast (`PORTING_LOG.md` §"Pre-verified for M2").
- `AttachCapabilitiesEvent` is not generic; `AttachCapabilitiesEvent.Item.getObject()` returns the `Item`, use `getItemStack()` (`PORTING_LOG.md` §"Pre-verified for M2"; §Events).
- Nested `AttachCapabilitiesEvent.Item` subscription never fires; subscribe to the parent and filter `instanceof Item` (`PORTING_LOG.md` §"M2 fix 2"; `ARCHITECTURE.md` §adaptations item 3).
- No `ModelRegistryEvent`; register models via `ModelLoader.setCustomModelResourceLocation` at end of preInit (`PORTING_LOG.md` §M3a; `RENDERING.md` §"Item model").
- `@ObjectHolder` injection happens AFTER preInit; look items up with `GameRegistry.findItem` inside preInit (`PORTING_LOG.md` §M3a; `RENDERING.md` §"Item model").
- Mod `.lang` files are keyed by EXACT (case-sensitive) locale filename; lookup uses UPPERCASE locale code (`en_US`) (`PORTING_LOG.md` §"M3a fix").
- `GuiContainer.drawScreen` dims the background itself (avoid a second `drawDefaultBackground()`) (`PORTING_LOG.md` §"M3b fix").
- `GuiContainer` has no `getGuiLeft`/`getGuiTop` (protected fields) and no `renderHoveredToolTip`; hovered tooltip is rendered inside `super.drawScreen` (`PORTING_LOG.md` §GUI).
- `GuiButton.drawButton(Minecraft,int,int)` is 3-arg (no partialTicks) (`PORTING_LOG.md` §GUI).
- `Slot.onPickupFromSlot` returns void (`PORTING_LOG.md` §"M2 verification evidence").
- General names: `isUseableByPlayer`, `mc.thePlayer`, `Potion.digSpeed`, `Potion.invisibility` replace 1.12 counterparts (`PORTING_LOG.md` §M1b/§M2/§M3b).

### General Forge
- On 1.8.9 the Forge mod ID is capital-`Forge` (case-sensitive dependency lookup) (`PORTING_LOG.md` §"M2 fix 1"; `DEPENDENCIES.md` §Required).
- `CapabilityManager.register(Class, IStorage, Callable)` exists; lambda works (`PORTING_LOG.md` §"Pre-verified for M2").
- `ItemStackHandler.serializeNBT/deserializeNBT` use `"Items"`/`"Size"` keys (`PORTING_LOG.md` §M1b item 2).

### Version-Specific
- `ITextComponent`→`IChatComponent`, `TextComponentTranslation`→`ChatComponentTranslation`, `TextFormatting`→`EnumChatFormatting` (`PORTING_LOG.md` §M1b, §Command, §Client proxy).
- `MobEffects.HASTE`→`Potion.digSpeed.id`, `MobEffects.INVISIBILITY`→`Potion.invisibility` (`PORTING_LOG.md` §ItemRing, §Render layer).
- Command method renames: `getName/getUsage/getAliases/execute`→`getCommandName/getCommandUsage/getCommandAliases/processCommand` (`PORTING_LOG.md` §Command).
- `pack.mcmeta` `pack_format` 1 for 1.8.9 vs 3 for 1.12 (`PORTING_LOG.md` §M1a).
- `ModelResourceLocation` package `net.minecraft.client.resources.model` on 1.8.9 (`PORTING_LOG.md` §M3a).
- `item/generated` model parent does not exist; use `builtin/generated` (`RENDERING.md` §"Item model").

### Mod-Specific
- Equip/unequip sound `ITEM_ARMOR_EQUIP_DIAMOND` has no 1.8.9 equivalent → stays silent (`FEATURES.md`; `PORTING_LOG.md` §ItemRing).
- Binding-curse armor lock dropped (no curses on 1.8.9) (`FEATURES.md`; `PORTING_LOG.md` §Container + slots).
- Offhand/shield slot dropped (no offhand on 1.8.9); position (96,62) reused for the 8th ring slot (`ARCHITECTURE.md` §adaptations items 1–2).

## L. Duplicate Information
- The 1.8.9 adaptations/8th-slot are restated in `baubles/Baubles 1.8.9/ARCHITECTURE.md` §"1.8.9 adaptations", `FEATURES.md` (row 1 + end note about "user-directed deviation"), `PORTING_STATUS.md` §"Known issues", `PORTING_LOG.md` §"M3b fix 2", and `RENDERING.md` §Textures.
- The Forge gate case-fix is stated both in `DEPENDENCIES.md` §Required ("capital-F `Forge` is the 1.8.9 mod ID") and `PORTING_LOG.md` §"M2 fix 1".
- The nested-Item attach fix is stated in `ARCHITECTURE.md` §adaptations item 3 and `PORTING_LOG.md` §"M2 fix 2".
- No-coremod/AT/license statements duplicated across `DEPENDENCIES.md` §"Not required" and `PORTING_STATUS.md` docs checklist.
- `Slot.onPickupFromSlot` void is noted in `PORTING_LOG.md` §M2 (Container + slots) and again §"M2 verification evidence".

## M. Repeated Mistakes
- Language files originally shipped lowercase (`en_us.lang`) despite 1.8.9 requiring uppercase — described as copied from the 1.12+ convention (`PORTING_LOG.md` §"M3a fix").
- Registering config listener statically: "static Class registration silently fails on 1.8.9 per env rule" (`PORTING_LOG.md` §Config).
- Contents of the M3a fix list (e.g. "lang files were simply not ported yet") indicate assets were initially omitted and had to be pulled forward (`PORTING_LOG.md` §M3a).

## N. Repeated Solutions
- Transparent-RGB flood-fill for textures applied to both `ring.png` (verified a no-op) and `expanded_inventory.png` (needed) (`RENDERING.md` §Textures; `PORTING_LOG.md` §M3a and §M3b GUI).
- Two-direction `javap` reobf verification repeated at M1, M2, M3b (`PORTING_LOG.md` §"M1/M2/M3b verification evidence").
- SHA256 computed before and after copy to Prism, with "no Gradle op between verification and deployment", repeated every deploy (`PORTING_LOG.md` §M1/M2 deployment notes).
- "Evidence-beats-memory" rebuild-on-compile-error loop (`PORTING_LOG.md` §"M2 verification evidence").

## O. Unverified Assumptions
- `baubles/Baubles 1.8.9/FEATURES.md` §intro claims "All user-verified ... unless noted", yet several rows are only "code-verified": clone on death/dimension ("code-verified (death path user-tested)"), slot sync + autosync ("code-verified, no desync reported"), config toggle + GUI ("code-verified").
- "no desync reported" is an absence-of-report, not a positive test result (`FEATURES.md`).
- Dedicated-server safety is asserted from an integrated-server load, not a real dedicated server (`FEATURES.md` end note).
- `ARCHITECTURE.md` §adaptations item 3 states the nested-Item subscription "provably never fires on 1.8.9", but `PORTING_LOG.md` §"M2 fix 2" says the exact mechanism is "unresolved" (see §P).
- `PORTING_LOG.md` §"M3b fix 2" asserts slot-count paths "key off `getSlots()`/slotShift/BAUBLE_SLOTS (verified)" and that old 7-slot NBT stays loadable — stated as verified by inspection, not runtime save/load test.

## P. Contradictory Statements
Do NOT resolve — reported as found.
1. Overall status:
   - `baubles/Baubles 1.8.9/PORTING_STATUS.md` (docs checklist): "Committed as M3b batch — **PORT DONE**."
   - `baubles/Baubles 1.8.9/PORTING_LOG.md` headings: "M3a - Item visuals ... - **AWAITING USER TEST**" and "M3b - Client ... - **AWAITING USER TEST**"; M2 heading also says "awaiting user test + approval".
2. Item-attach mechanism certainty:
   - `ARCHITECTURE.md` §"1.8.9 adaptations" item 3: nested-Item subscription "provably never fires on 1.8.9".
   - `PORTING_LOG.md` §"M2 fix 2": "the exact Item-vs-Entity asymmetry is unresolved".
3. Feature verification level:
   - `FEATURES.md` §intro: "All user-verified in Prism 1.8.9(9)... unless noted."
   - `FEATURES.md` rows: three features explicitly only "code-verified".
4. Slot count vs upstream description:
   - `baubles/Baubles 1.12.2/README.md`: "A mod api that adds 7 bauble slots to the players inventory."
   - `baubles/Baubles 1.8.9/FEATURES.md`/`ARCHITECTURE.md`: port ships 8 slots ("8 bauble slots instead of 7").
5. Source API "unchanged" vs additive:
   - `DEPENDENCIES.md` §"Not required": "No Baubles addon API changes: `BaubleType`/`IBauble`/`BaublesApi` signatures preserved".
   - Same sentence: "(only additive slot 7 on RING/TRINKET, user-directed)."
6. Remaining-milestone list vs completed work:
   - `PORTING_LOG.md` §"Remaining" lists "M4: ItemRing model + textures + lang assets" as future.
   - `PORTING_LOG.md` §M3a: "Pulled ahead of M3b ... All 23 source .lang files copied" and model/textures done.

## Q. Outdated / Deprecated Docs
- `baubles/Baubles 1.8.9/PORTING_LOG.md` §"Remaining (milestones regrouped...)" lists M3/M4/M5 as future work; superseded by the later M3a/M3b sections and by `PORTING_STATUS.md` ("PORT DONE").
- `PORTING_LOG.md` M2/M3a/M3b headings "awaiting user test"/"AWAITING USER TEST" appear stale relative to `PORTING_STATUS.md` approvals.
- `ARCHITECTURE.md` §"1.8.9 adaptations" item 2 and `RENDERING.md` §Textures describe the 8th slot as temporary pending an offhand backport; still flagged open in `PORTING_STATUS.md`.
- `DEPENDENCIES.md` §"Build toolchain" pins a machine-specific path (`C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot`); environment-specific and may not hold elsewhere.

---

# MOD 2 — Friendly Chests

## A. Document Inventory Table

Paths are relative to `minecraft mods`.

| Path | Purpose / Type | Size | Notes |
|---|---|---|---|
| `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` | 1.12.2 vs 1.8.9 architecture + planned hooks | 5421 B | Sections marked VERIFIED / INFERRED (strong) / NOT yet implemented. |
| `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` | Blockers, compat limits, uncertainties | 2146 B | License blocker; migration residual risks. |
| `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` | Session-by-session port log | 12719 B | Sessions 1–12, root causes and fixes. |
| `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` | Current status / build / test / next action | 2851 B | Feature status, build evidence, test result. |

### Noise (excluded, not documentation)
- `Friendly-Chests-1.8.9/build/tmp/retromapReplacedMain/rangelog*.txt` (9 files) — ForgeGradle build artifacts; generated, not prose.
- `Friendly-Chests-1.8.9/build/...` (decompiled `recompileMc/sources/**`, `expandedArchives/**`) — build artifacts.
- `.java`, `.gradle`, `.bat`, `gradlew`/`gradlew.bat`, `*.properties`, `mcmod.info`, `friendly_chests_at.cfg` — code/build/config (excluded by scope).
- License files: none present. `docs/KNOWN_ISSUES.md` §Blockers refers to the upstream "Mod Permissions License v1" but no license file is in the tree.
- Texture placeholder `.txt`: none present.

## B. Mod Facts

| Fact | Value | Citation |
|---|---|---|
| Mod name | Friendly Chests | `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` title "# PORT_STATUS — Friendly Chests 1.8.9 (private backport)". |
| Original MC version | 1.12.2 | `docs/ARCHITECTURE.md` title "# ARCHITECTURE — Friendly Chests 1.12.2 vs 1.8.9"; `docs/PORTING_LOG.md` §"Session 1": "Established: MC 1.12.2, RetroFuturaGradle 1.4.1, stable_39, Java 8". |
| Target MC version | 1.8.9 / Forge `1.8.9-11.15.1.2318-1.8.9` / mappings stable_22 | `docs/PORT_STATUS.md` §"Build status": "Gradle 2.7 wrapper, Forge `1.8.9-11.15.1.2318-1.8.9`, mappings `stable_22`." |
| Upstream source version | NOT STATED | No version number for the 1.12.2 original appears in any doc (author is "jbRedwards" — `docs/KNOWN_ISSUES.md` §Blockers). |

### PORT STATUS (exact quotes + file + heading)
- `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Current feature": "Status: **implemented, built, deployed — awaiting user runtime test**."
- `docs/PORT_STATUS.md` §"Latest test result": "User-verified 2026-09-13: doubles place + render correctly, sneak-place keeps chests individual, no crashes. No auto-merge of adjacent singles."
- `docs/PORT_STATUS.md` §"Latest test result": "ALL CHECKS PASSED. User acceptance (short testing): behaves like 1.12.2. Awaiting user's explicit feature sign-off."
- `docs/PORTING_LOG.md` §"Session 12: all checks passed": "Full matrix green: placement, sneak-individual, no auto-merge, doubles render+open, migration, trapped, break-half, no crashes. Awaiting explicit feature sign-off per scope rules."
- Note the tension between §"Current feature" ("awaiting user runtime test") and §"Latest test result" ("User-verified ... ALL CHECKS PASSED") — see §P.

## C. Implemented Subsystems
From `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Implementation status" and `docs/PORTING_LOG.md` §"Session 3":
- `api/` — `ChestType`, `IChestMatchable`, `BlockSource` (adapted).
- Coremod — `ASMHandler` + `IASMClassTransformer` + 3 vanilla transformers (`TransformerBlockChest`, `TransformerTileEntityChest`, `TransformerVanillaDoubleChestItemHandler`).
- Access transformer — `friendly_chests_at.cfg` (`isBlocked`, `setNeighbor`; later `field_145847_g`).
- `ChestMigrationHandler` (ChunkDataEvent Load/Save).
- `ClientHandler` (fresh `StateMap` ignoring TYPE).
- Mod class (`FriendlyChests`).
- Explicit `ChestType` blockstate (`UNDEFINED/SINGLE/LEFT/RIGHT`, meta `facing | type<<2`) replacing implicit neighbor-scan merging (`docs/ARCHITECTURE.md` §1).

## D. Completed Milestones
- All twelve logged sessions completed (`docs/PORTING_LOG.md` headings "Session 1" through "Session 12").
- Implementation, build, and deployment completed: "Feature JAR `build/libs/Friendly-Chests-1.8.9-0.1.0.jar` (37233 bytes) + sources JAR." (`docs/PORT_STATUS.md` §"Build status").
- Test matrix green: "placement, sneak-individual, no auto-merge, doubles render+open, migration, trapped, break-half, no crashes." (`docs/PORTING_LOG.md` §"Session 12").
- Migration verified on a clean fixture: "`Migrated 2+6+3+7+1+1+1+1 = 22` chests across 8 chunks" (`docs/PORTING_LOG.md` §"Session 11").

## E. Remaining/Incomplete Milestones
- Feature sign-off: "Awaiting user's explicit feature sign-off." (`docs/PORT_STATUS.md` §"Latest test result"; `docs/PORTING_LOG.md` §"Session 12").
- Distribution permission blocker unresolved: "A public repo or public JAR of this backport is NOT permitted without jbRedwards' explicit permission. Project remains strictly private until then." (`docs/KNOWN_ISSUES.md` §Blockers).
- Uncertain behaviors to resolve during implementation (per doc): `correctFacing` TYPE-aware variant; `shouldRefresh` for modded subclasses; client state-mapper ignore. (`docs/KNOWN_ISSUES.md` §"Uncertain behavior"; `docs/ARCHITECTURE.md` §5).
- Migration residual risks (a)(b)(c) tracked (`docs/KNOWN_ISSUES.md` item 7).
- Optional/out-of-scope: "Atum-on-1.8.9 support is possible but not planned." (`docs/KNOWN_ISSUES.md` item 3).

## F. Known Bugs
- `docs/PORT_STATUS.md` §"Known problems": "None confirmed. Untested areas tracked in `KNOWN_ISSUES.md`."
- Split-second pairing delay: `docs/PORTING_LOG.md` §"Session 7": "a split-second visual delay before two placed chests render connected"; analyzed as vanilla-parity, "no change made".
- Earlier bugs are documented as resolved: client-render singles (Session 6), migration splits (Session 8), migration never ran (Session 9), contamination false alarm (Session 10) — see §G.

## G. Previously Solved Problems
All cited from `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` unless noted.
- Compile errors from 1.8.9 API gaps (§"Session 3"): "43 compile errors, all in predicted 1.8.9-gap spots" — e.g. `util.math.BlockPos`→`util.BlockPos`; `FMLLaunchHandler.isDeobfuscatedEnvironment` absent → `Launch.blackboard`; `WorldEvent.getWorld()` absent → `event.world`; `IChunkProvider.getLoadedChunk` absent → `ChunkProviderServer chunkExists+provideChunk`.
- Mod-construction crash (§"Session 4"): FML `JavaAdapter` "requires a public @Mod constructor, ours was `private`"; fixed to public.
- Client renders singles / server pairs (§"Session 6"): root cause `isChestAt` read `tile.getBlockMetadata()` (render-stripped on client); fixed to read raw `tile.blockMetadata` via AT `TileEntity.field_145847_g`.
- Migration split pre-mod doubles (§"Session 8"): fixer rewritten to "tryPair tries all 4 directions"; predecessor only tried two sides.
- Migration never ran (§"Session 9"): "`register(Class)` inspects `java.lang.Class`'s methods, finds no @SubscribeEvent, and registers NOTHING — silently." Fixed with public constructor + instance `@SubscribeEvent` methods + `register(new ChestMigrationHandler())`.
- Contaminated-fixture false alarm (§"Session 10"): "no code change — the flag design is airtight on a normal timeline"; recipe given for a clean retest.
- Break-one-half verified (§"Session 12"): "survivor renders/opens as a correct single."

## H. Unresolved Technical Questions / Assumptions / Risks
All from `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` unless noted.
- `correctFacing`: "whether the vanilla 1.8.9 facing fixup needs a TYPE-aware variant (it runs on placement paths; check interplay with new `onBlockPlaced`)." (item 4; also `docs/ARCHITECTURE.md` §5).
- `shouldRefresh` for modded `BlockChest` subclasses: "non-vanilla TEs use state-inequality → TYPE-only change would wipe inventory without the hook." (item 5).
- Client state-mapper ignore: "the added property may still need a `StateMap` ignore for the blockstate JSON variants. Verify at first render test." (item 6).
- Migration residual risks: (a) chunk-border straddle stays split; (b) crash between pairing and autosave can re-pair legit pair + adjacent intentional single; (c) parallel-axis pre-mod pairs adopt a perpendicular facing. (item 7).
- Scope limit: "Only vanilla chests + `BlockChest` subclasses inherit support automatically... Non-`BlockChest` chest mods need per-mod ASM." (item 2).
- `docs/ARCHITECTURE.md` §4 "Why ASM is still required — INFERRED (strong)" is explicitly inferred, not verified.
- `docs/ARCHITECTURE.md` §5 "Planned 1.8.9 hook set (NOT yet implemented)" — status marker that conflicts with `PORT_STATUS.md` (§P).

## I. Architecture Decisions
From `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` and `docs/PORTING_LOG.md`.
- Coremod + `@Mod` + AT, no mixins: "Type: coremod (`IFMLLoadingPlugin`, SortingIndex 1001) + `@Mod` + AT." (`ARCHITECTURE.md` §1; `PORTING_LOG.md` §"Session 1").
- Replace implicit neighbor-scan merging with explicit `ChestType` blockstate (`UNDEFINED/SINGLE/LEFT/RIGHT`, meta `facing | type<<2`) (`ARCHITECTURE.md` §1; `PORTING_LOG.md` §"Session 1").
- Bypass vanilla `canPlaceBlockAt` gate; delete it (`ARCHITECTURE.md` §2; `PORTING_LOG.md` §"Session 3").
- Minimal ASM scope: "3 vanilla classes + AT. No new ASM beyond that." (`ARCHITECTURE.md` §4).
- Migration without capabilities/DataFixers: `ChunkEvent.Load` scan pairing pre-existing vanilla doubles into LEFT/RIGHT (`ARCHITECTURE.md` §5; `docs/PORTING_LOG.md` §"Session 3").
- No Quark/Lootr/CarryOn transformers (post-1.8.9 mods) (`ARCHITECTURE.md` §1/§5; `KNOWN_ISSUES.md` item 3).
- 1.8.9-idiomatic event registration: instance `@SubscribeEvent` methods (`PORTING_LOG.md` §"Session 9").
- Fidelity/minimal-change rule applied: client-side pairing prediction deliberately not added (`PORTING_LOG.md` §"Session 7").

## J. Testing Procedures and Results
- Build toolchain & commands: `setupDecompWorkspace --offline` BUILD SUCCESSFUL (8m53s); `build --offline` BUILD SUCCESSFUL (`docs/PORT_STATUS.md` §"Build status").
- Artifact: "`build/libs/Friendly-Chests-1.8.9-0.1.0.jar` (37233 bytes) + sources JAR. Manifest verified (FMLCorePlugin/ContainsFMLMod/FMLAT), classes + META-INF AT verified." (`PORT_STATUS.md` §"Build status").
- Deployed to `PrismLauncher\instances\1.8.9(9)\minecraft\mods\` (verified, no conflicts) (`PORT_STATUS.md` §"Build status").
- Latest runtime test: "User-verified 2026-09-13: doubles place + render correctly, sneak-place keeps chests individual, no crashes. No auto-merge of adjacent singles." (`PORT_STATUS.md` §"Latest test result").
- Migration: "Migration verified on clean fixture (22 chests, doubles intact, singles identical, facings kept, no errors). Trapped chests verified by user. Break-one-half verified by user (survivor works as single)." (`PORT_STATUS.md` §"Latest test result").
- Clean-fixture recipe used (jar removed while placing, then re-added) (`PORTING_LOG.md` §"Session 10", §"Session 11").
- AT verification: FML log "Loaded 3 rules" (`PORTING_LOG.md` §"Session 6", §"Session 7").
- House rule for builds: "never run bare `clean` (would nuke `build/tmp/recompileMc` decompiled sources); build with `$env:JAVA_HOME = "<jdk8>"; .\gradlew.bat build --offline`." (`PORT_STATUS.md` §"Next action").

## K. Reusable Technical Knowledge

### General Minecraft 1.8.9
- No `getStateForPlacement`; placement is `onBlockPlaced` + `onBlockPlacedBy` (`ARCHITECTURE.md` §3; `PORTING_LOG.md` §"Session 2").
- `onNeighborBlockChange(World, BlockPos, IBlockState, Block)` has no `fromPos` (`ARCHITECTURE.md` §3; `PORTING_LOG.md` §"Session 2").
- Bounds via `setBlockBoundsBasedOnState(IBlockAccess, BlockPos)`; no AABB fields (`ARCHITECTURE.md` §3).
- `getLockableContainer(World, BlockPos)` replaces `getContainer(...)`; no `allowBlocking` param (`ARCHITECTURE.md` §3).
- Meta uses 3D `getIndex()`; port encodes `getHorizontalIndex() | type<<2` (`ARCHITECTURE.md` §3).
- `createBlockState(): BlockState` (class renamed in 1.9+) (`ARCHITECTURE.md` §3).
- `hasWorldObj()` replaces `hasWorld()` (`ARCHITECTURE.md` §3).
- Trapped chest is `new BlockChest(1)` — same class, zero vanilla subclasses (`ARCHITECTURE.md` §3).
- `util.math.BlockPos` → `util.BlockPos` (`PORTING_LOG.md` §"Session 3").
- `IBlockSource` has no `getBlockState` (`PORTING_LOG.md` §"Session 3").
- `ChunkEvent.Load` exists; capabilities/DataFixers do NOT exist in 1.8.9 (`ARCHITECTURE.md` §3).
- TE `shouldRefresh` default is already block-change-only for vanilla TEs (`PORTING_LOG.md` §"Session 2").
- Client `isRemote` `getBlockMetadata()` returns render-stripped meta (TYPE bits removed) (`PORTING_LOG.md` §"Session 6").

### General Forge
- 1.8.9 `EventBus.register(Class)` inspects `java.lang.Class` methods, finds no `@SubscribeEvent`, and silently registers nothing — use instance `@SubscribeEvent` methods (`PORTING_LOG.md` §"Session 9").
- `FMLLaunchHandler.isDeobfuscatedEnvironment` absent → use `Launch.blackboard` flag (`PORTING_LOG.md` §"Session 3").
- `VanillaDoubleChestItemHandler` exists in 1.8.9 Forge (`ARCHITECTURE.md` §3).
- `BlockSourceImpl`/`IBlockSource` and `Block.isEqualTo` exist in 1.8.9 (`ARCHITECTURE.md` §3).
- `ModelLoader.setCustomStateMapper` exists in 1.8.9 (`ARCHITECTURE.md` §3).
- FML `JavaAdapter` requires a public `@Mod` constructor (`PORTING_LOG.md` §"Session 4").

### Version-Specific (SRG / mapping deltas)
- `onBlockAdded` = `func_176213_c` in 1.8.9, DIFFERS from 1.12.2's `func_180633_a` (`docs/PORT_STATUS.md` §"Implementation status"; `PORTING_LOG.md` §"Session 3").
- `isBlocked` = `func_176457_m` (`PORT_STATUS.md` §"Implementation status"; `PORTING_LOG.md` §"Session 3").
- `TileEntity.field_145847_g` is the raw `blockMetadata` field; needs AT (`PORTING_LOG.md` §"Session 6").
- `WorldEvent` exposes a `world` field, no `getWorld()` (`PORTING_LOG.md` §"Session 3").
- `IChunkProvider.getLoadedChunk` absent → `ChunkProviderServer chunkExists + provideChunk` (`PORTING_LOG.md` §"Session 3").
- `TileEntity.setNeighbor` has no MCP name in either environment (`PORTING_LOG.md` §"Session 3").

### Mod-Specific
- Type-aware merge uses a `ChestType` blockstate with meta `facing | type<<2` (`ARCHITECTURE.md` §1).
- `IChestMatchable` default = `Block.isEqualTo`; generic `BlockChest` subclasses inherit the vanilla transformer (`ARCHITECTURE.md` §1; `PORTING_LOG.md` §"Session 1").
- `isChestAt` must ALSO keep the `chestType` (normal/trapped) equality check (`ARCHITECTURE.md` §3).
- Per-mod ASM in the original: Atum ×5, Quark ×3, Lootr, CarryOn — no 1.8.9 targets (`PORTING_LOG.md` §"Session 1"; `KNOWN_ISSUES.md` item 3).

## L. Duplicate Information
- The 1.8.9 API deltas are stated in `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §3 and again in `docs/PORTING_LOG.md` §"Session 2" (and partially `docs/PORT_STATUS.md` §"Implementation status").
- The license/privacy finding appears in `docs/PORTING_LOG.md` §"Session 1", `docs/KNOWN_ISSUES.md` §Blockers, and `docs/PORT_STATUS.md` §"Known problems".
- Migration history is repeated across `docs/PORTING_LOG.md` Sessions 8–11 and `docs/PORT_STATUS.md` §"Latest test result".
- Build/deploy evidence repeated in `docs/PORTING_LOG.md` §"Session 3" and `docs/PORT_STATUS.md` §"Build status".
- The "planned hook set" in `docs/ARCHITECTURE.md` §5 overlaps the implemented transformer list in `docs/PORT_STATUS.md` §"Implementation status".

## M. Repeated Mistakes
- Self-inflicted private `@Mod` constructor crash (`PORTING_LOG.md` §"Session 4": "ours was `private` (self-inflicted, not a port issue)").
- Self-inflicted duplicated mod-class body (`PORTING_LOG.md` §"Session 3": "one self-inflicted duplicated mod-class body (rewrote file clean)").
- Migration bug requiring repeated fix loops: Session 8 fix then Session 9 root-cause ("the fixer had in fact never executed at all due to the registration bug") — debugging layered on a false premise (`PORTING_LOG.md` §"Session 8" note, §"Session 9").
- Contaminated test fixtures caused misleading results across Sessions 8–10 (`PORTING_LOG.md` §"Session 10").

## N. Repeated Solutions
- 1.8.9-idiomatic event registration (public constructor + instance `@SubscribeEvent` + `register(new ...)`) applied to `ChestMigrationHandler` (`PORTING_LOG.md` §"Session 9").
- "No code change" fidelity decisions repeated: pairing delay (§"Session 7") and contaminated fixture (§"Session 10").
- Rebuild-and-redeploy to `1.8.9(9)` loop across Sessions 4, 6, 8, 9 (`PORTING_LOG.md`).
- SRG verification via `javap` against the 1.8.9 SRG jar (`PORTING_LOG.md` §"Session 3"; `PORT_STATUS.md` §"Implementation status").
- Backup-world + controlled retest recipe reused for migration verification (`PORTING_LOG.md` §"Session 9", §"Session 10").

## O. Unverified Assumptions
- `docs/ARCHITECTURE.md` §4 is labeled "Why ASM is still required — INFERRED (strong)" — not proven.
- `docs/PORTING_LOG.md` §"Session 9": "pre-mod mutual garbage proven impossible, so garbage is always repaired, legit pairs never stolen" — stated as proven within the log, but the geometric proof is not reproduced and no independent verification is shown.
- `docs/PORTING_LOG.md` §"Session 10": "Singles with no adjacent chest provably cannot rotate." — assertion, no external evidence.
- `docs/PORTING_LOG.md` §"Session 10": contamination conclusion rests on screenshots the user provided; "no fixer can distinguish them" is an argument, not a test.
- Migration residual risks are acknowledged as unverified edge cases (`docs/KNOWN_ISSUES.md` item 7).
- The `PORT_STATUS.md` §"Build status" statements ("Manifest verified... classes + META-INF AT verified") are inspection claims, not runtime-validated.

## P. Contradictory Statements
Do NOT resolve — reported as found.
1. Status within the same file:
   - `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Current feature": "Status: **implemented, built, deployed — awaiting user runtime test**."
   - `docs/PORT_STATUS.md` §"Latest test result": "User-verified 2026-09-13 ... ALL CHECKS PASSED."
2. Test instance conflict within the same file:
   - `docs/PORT_STATUS.md` §"Build status": "(Earlier build was deployed to `1.8.9(6)`; `1.8.9(9)` is the test instance from now on.)"
   - `docs/PORT_STATUS.md` §"Next action": "USER: launch 1.8.9(6) instance, test per checklist above, report results."
3. Architecture completion:
   - `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §5: "## 5. Planned 1.8.9 hook set (NOT yet implemented)"
   - `docs/PORT_STATUS.md` §"Implementation status": "Port implemented: ... coremod (`ASMHandler` + `IASMClassTransformer` + 3 vanilla transformers) ...".
4. Migration status over time:
   - `docs/PORTING_LOG.md` §"Session 8": fix described as complete ("Rebuilt, redeployed"), then same section: "(Superseded by session 9: the fixer had in fact never executed at all due to the registration bug...)".
5. Verification method vs confidence:
   - `docs/KNOWN_ISSUES.md` §"Uncertain behavior (to resolve during implementation)" lists `correctFacing`, `shouldRefresh`, and client state-mapper as unresolved.
   - `docs/PORT_STATUS.md` §"Known problems": "None confirmed."
6. Scope claim vs original:
   - `docs/ARCHITECTURE.md` §1: "Compat: per-mod ASM (Atum/Quark/Lootr/CarryOn)".
   - `docs/KNOWN_ISSUES.md` item 3: "Quark / Lootr / CarryOn transformers from 1.12.2 have no 1.8.9 targets".

## Q. Outdated / Deprecated Docs
- `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §5 "Planned 1.8.9 hook set (NOT yet implemented)" is stale relative to `docs/PORT_STATUS.md` §"Implementation status".
- `docs/PORT_STATUS.md` §"Next action" ("launch 1.8.9(6) instance") contradicts the current test instance `1.8.9(9)` named earlier in the same file.
- `docs/PORTING_LOG.md` §"Session 8" is explicitly superseded by its own note pointing to Session 9.
- `docs/KNOWN_ISSUES.md` §"Uncertain behavior (to resolve during implementation)" header implies work not yet done, while `PORT_STATUS.md` reports implementation and passing tests (items may still be open, but the heading is stale).
- `docs/PORT_STATUS.md` §"Git checkpoint": "See `git log` for implementation commit. Tree clean (verify with `git status` before next session)." — instruction assumes a git repo that is not verifiable from these docs; environment noted as "Is directory a git repo: no" for the framework root.

---

## Cross-Mod Notes (shared, still cited)
- Both ports target the same stack: MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / Gradle 2.7 / ForgeGradle 2.1 (`baubles/Baubles 1.8.9/PORTING_LOG.md` header; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Build status").
- Baubles cites a shared evidence source "decompiled tree at `drum-port-1.8.9/build/tmp/recompileMc/sources`" (`baubles/Baubles 1.8.9/PORTING_LOG.md` header), and Friendly Chests states its 1.8.9 ground truth comes from "`drum-port-1.8.9/build/tmp/recompileMc/sources`" (`Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 2") — the two mods rely on the same decompiled 1.8.9 tree.
- Both note a JDK 8 path `C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot` (`baubles/Baubles 1.8.9/DEPENDENCIES.md` §"Build toolchain"; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Build status").
- Both report deploying to Prism instance `1.8.9(9)` (`baubles/Baubles 1.8.9/PORTING_LOG.md` header; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §"Build status").

---

# Executive Summary (≤20 lines)

1. Baubles docs (8 files: 6 in `Baubles 1.8.9/`, README + changelog in `Baubles 1.12.2/`) claim a complete, user-approved port of Baubles 1.5.2 (1.12.2) to 1.8.9/Forge 2318 (`PORTING_STATUS.md` "PORT DONE").
2. But `PORTING_LOG.md` M3a/M3b headings still read "AWAITING USER TEST", and `FEATURES.md`'s "All user-verified" is qualified by rows that are only "code-verified" — status is internally contradictory.
3. Baubles has one honestly-flagged unresolved mechanism: the nested `AttachCapabilitiesEvent.Item` asymmetry (`PORTING_LOG.md` "M2 fix 2"), called "provably never fires" in `ARCHITECTURE.md`.
4. Baubles carries a deliberate, temporary deviation: 8 bauble slots replacing the ex-offhand slot, pending an offhand backport.
5. Baubles known issues are accepted losses (silent equip sounds, no curse lock, no offhand), not open bugs.
6. Friendly Chests docs (4 files under `Friendly-Chests-1.8.9/docs/`) claim a private 1.8.9 backport that is implemented, built, deployed and "ALL CHECKS PASSED" (`PORT_STATUS.md`).
7. Friendly Chests status is also internally contradictory: same file says "awaiting user runtime test" and "User-verified"; its "Next action" says launch `1.8.9(6)` though the test instance is `1.8.9(9)`.
8. `ARCHITECTURE.md` §5 still labels the hook set "NOT yet implemented" while `PORT_STATUS.md` says implemented — no resolution given (per instructions).
9. Friendly Chests upstream version is NOT STATED; only the 1.12.2 original MC version is given.
10. Both projects are entangled in a distribution-license blocker (Friendly Chests Mod Permissions License; Baubles ships no LICENSE).
11. Both cite the same decompiled 1.8.9 evidence tree (`drum-port-1.8.9`) and same toolchain/JDK path.
12. Friendly Chests documents real fix-loop churn: a never-running migration (`register(Class)` registers nothing on 1.8.9), a client-meta bug fixed via AT, and a contaminated test fixture.
13. Reusable 1.8.9 knowledge is rich in both: capital-F `Forge` ID, no `isEmpty()`/`EMPTY` (null instead), no `ModelRegistryEvent`, uppercase lang filenames, `GuiContainer` self-dim, event registration must be instance-based.
14. Friendly Chests 1.8.9 deltas: no `getStateForPlacement`, no `fromPos`, `getLockableContainer`, `hasWorldObj`, trapped chest same class, no capabilities/DataFixers.
15. Risks/unverified: Friendly Chests `correctFacing`, `shouldRefresh`, client `StateMap` ignore, and three migration edge cases remain explicitly open; `ARCHITECTURE.md` §4 is "INFERRED (strong)".
16. Neither mod's docs show a real dedicated-server test (Baubles only integrated-server; Friendly Chests no server test cited).
17. Recommended follow-up: reconcile each mod's status statements (approval vs awaiting test) and freeze stale sections/headings before treating either port as signed off.
