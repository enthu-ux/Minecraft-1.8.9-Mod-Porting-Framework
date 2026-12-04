# Documentation Audit — offhand (1.9→1.8.9) & 1.8.9fix (Legacy Fixer)

Read-only audit. All findings are cited to an exact relative path and heading/line.
No existing file was modified, moved, renamed, or deleted. "NOT STATED" is used where
the docs are silent. Per instructions, contradictions are listed but **not resolved**,
proposed work is **not** treated as verified, and no claim is assumed complete.

Paths below are relative to `C:\Users\wassi\Desktop\minecraft mods\`.

---

# Project 1 — offhand (Offhand Backport)

## A. Document Inventory Table

| Path | Purpose / type | Size | Notes |
|---|---|---|---|
| `offhand/ARCHITECTURE.md` | Architecture / design note | ~2.5 KB, 34 lines | 1.9 source architecture + 1.8.9 adaptations |
| `offhand/DEPENDENCIES.md` | Dependency contract | ~0.6 KB, 11 lines | Required (Forge 11.15.1.2318, MixinBooter 11.17) / optional |
| `offhand/FEATURES.md` | Feature parity tracker | ~1.0 KB, 16 lines | "Done / Deferred / Known transients" |
| `offhand/PORTING_LOG.md` | Chronological engineering log | ~28.4 KB, 378 lines | M0–M5; large file; probed iteratively |
| `offhand/PORTING_STATUS.md` | Status dashboard | ~2.6 KB, 37 lines | Milestones, authorities, open items |
| `offhand/RENDERING.md` | Rendering strategy | ~1.6 KB, 24 lines | M4 slot visuals; M5 strategy line |
| `offhand/MixinBooter-main/README.md` | Vendored upstream dependency README | ~3.9 KB, 89 lines | Upstream (zone.rong/MixinBooter), not project-authored |
| `offhand/MixinBooter-main/CHANGELOG.md` | Vendored upstream changelog | ~8.2 KB, 308 lines | Upstream release history 8.4–11.17 |
| `offhand/MixinBooter-main/consumer-test/README.md` | Vendored upstream test-harness README | ~2.3 KB, 48 lines | Consumer-maven verification, not project-authored |

Supporting non-doc artifacts consulted for facts (not prose docs):
`offhand/build.gradle`, `offhand/src/main/resources/mcmod.info`,
`offhand/src/main/resources/mixins.offhand.json`.

### Noise / excluded (per audit rules)
- Licenses: `offhand/MixinBooter-main/LICENSE`, `offhand/MixinBooter-main/consumer-test/LICENSE`.
- Java: all `offhand/src/**/*.java`, `offhand/build/sources/**/*.java`, `offhand/build/classes/**/*.class`.
- Gradle/build scripts: `offhand/build.gradle`, `offhand/gradlew`, `offhand/gradlew.bat`, `offhand/gradle/wrapper/*`, `offhand/MixinBooter-main/*.gradle`, `offhand/MixinBooter-main/consumer-test/**/*.gradle`, `tags.properties`, `gradle.properties`.
- Generated build prose/text: `offhand/build/tmp/retromapReplacedMain/rangelog*.txt` (~34 files),
  `offhand/build/**/MANIFEST.MF`, `offhand/.gradle/gradle.log`, `offhand/build/taskLogs/*.log`.
- Config/resource: `.gitignore`, `microphone`-style `.lang` (`assets/offhand/lang/en_US.lang`), `.png` textures.
- **No prose `*.txt` documentation exists** outside the generated build tree. No texture placeholder `.txt` was found (textures are `.png`).

## B. Project Facts

- **Name:** "Offhand Backport" — `offhand/src/main/resources/mcmod.info` (`"name"`), modid `offhand`.
- **Original MC version:** 1.9 (vanilla). `offhand/PORTING_STATUS.md` heading `# Offhand Backport — Status (vanilla 1.9 -> 1.8.9 Forge)`; `offhand/ARCHITECTURE.md` §intro: "Source architecture (vanilla 1.9, CircuitLord/Minecraft-1.9-MCP)".
- **Target MC version:** 1.8.9. `offhand/ARCHITECTURE.md`: title + intro; `offhand/build.gradle`: `version = "1.8.9-11.15.1.2318-1.8.9"`, `mappings = "stable_22"`.
- **Forge version:** 11.15.1.2318. `offhand/DEPENDENCIES.md` §Required: "Minecraft 1.8.9 + Forge 11.15.1.2318 (contract)." `offhand/PORTING_STATUS.md` §Scope lock.
- **Upstream source version:** CircuitLord/Minecraft-1.9-MCP (MCP-named 1.9 sources). `offhand/PORTING_STATUS.md` §Authorities: "1.9 MCP sources (CircuitLord/Minecraft-1.9-MCP, user-provided)". Also the genuine 1.9 client jar for textures (`offhand/RENDERING.md` §M4).

**STATUS — exact quotes, per claim:**

- `offhand/PORTING_STATUS.md` heading `## Milestones`:
  - "[x] M0 SCOPE LOCK (slot-first, mixin, shield deferred, FG 2.1, published MixinBooter)"
  - "[x] M1 SCAFFOLD (committed 007a6d0)"
  - "[in progress → awaiting commit approval] M2 SLOT + PERSISTENCE ... final jar `2E3CD56E`"
  - "[in progress → awaiting final smoke + commit approval] M3 SWAP KEY ... final jar `FC7BFB9F`"
  - "[in progress → awaiting compact gameplay round + commit approval] M4 INVENTORY GUI SLOT + 1.9 crafting layout ... jar `5CB7E485`"
  - "[in progress → awaiting user test (rendering + M4 regression) + commit approval] M5 RENDERING ... jar `A3C4A613`"
  - "[ ] M6 SYNC (vanilla desc NBT / packets as needed)"
- `offhand/PORTING_LOG.md` heading `## M2 — Offhand slot + persistence (in progress, probe build)`: "Smoke/NBT proof: SUPERSEDED — full M2 matrix proven (round-trip x2, death drop, dep-gate) and committed as **bd646e5**."
- `offhand/PORTING_LOG.md` heading `## M3 — Swap key (in progress, probe build)`: "M3 committed as e7a0368."
- `offhand/PORTING_LOG.md` heading `## M4 — Inventory GUI slot (in progress)`: "M4 COMMITTED on user approval (2026-09-27)".
- `offhand/PORTING_LOG.md` heading `## M5 — Rendering (in progress)`: "FINAL M5 (2026-09-27): all TEMP probes removed ... Awaiting user M4-regression + M5 visual test + commit approval." (then further tune builds follow)
- `offhand/FEATURES.md` heading `## Done (user-verified in production)`: M2, M3, M4 listed as done. (`## Deferred` lists M5 rendering and M6 sync.)
- Scope lock (`offhand/PORTING_STATUS.md` §Scope lock): "Milestone 1: **minimal slot first** — offhand slot + persistence + swap key + inventory GUI + rendering. Full dual use/attack deferred."

NOTE: The two status documents disagree about commit state (see §P). Per rules, unresolved.

## C. Implemented Subsystems

Cited from `offhand/ARCHITECTURE.md` and `offhand/PORTING_LOG.md` (headings noted):

- **Offhand storage (additive)** — `@Unique ItemStack[] offHandInventory = new ItemStack[1]` on `InventoryPlayer` + `OffhandInventoryAccess` API; `getSizeInventory` stays 40. (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2).
- **NBT persistence** — slot id `-106` (unsigned 150); write/read injects on `func_70442_a`/`func_70443_b`. (`offhand/PORTING_LOG.md` §M2).
- **Death drop / clone / clear** — injects into `dropAllItems func_70436_m`, `copyInventory func_70455_b`, `clear func_174888_l`. (`offhand/PORTING_LOG.md` §M2).
- **Swap key** — F keybind via `ClientRegistry` + `KeyInputEvent`; one server-bound `SimpleNetworkWrapper` message `SwapHandsPacket`; server-side spectator validation + 3-line rotate via `addScheduledTask`. (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M3).
- **Inventory GUI slot** — 1-slot `OffhandSlotInventory implements IInventory` wrapper + `Slot(wrapper,0,77,62)` (container idx 45); 1.9 crafting layout port. (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M4).
- **Rendering (M5, in progress)** — first-person camera-attached render, third-person mirrored vanilla chain, HUD slot via `Post(HOTBAR)`. (`offhand/PORTING_LOG.md` §M5).
- **Mixin wiring** — SRG-direct, refmap-less mixins; 8 mixins incl. `MixinModelBiped`. (`offhand/PORTING_LOG.md` §M2, §M5).
- **Sided proxies** — `CommonProxy` / `client.ClientProxy`. (`offhand/ARCHITECTURE.md` §1.8.9 adaptations).
- **Hard mod dependency** — `required-after:mixinbooter`. (`offhand/ARCHITECTURE.md`; `offhand/DEPENDENCIES.md` §Required).

## D. Completed Milestones

Cited (claims only; see §P for status conflict):

- **M0 SCOPE LOCK** — `[x]` in `offhand/PORTING_STATUS.md` §Milestones.
- **M1 SCAFFOLD** — `[x] ... (committed 007a6d0)` in `offhand/PORTING_STATUS.md` §Milestones.
- **M2 SLOT + PERSISTENCE** — "committed as bd646e5" (`offhand/PORTING_LOG.md` §M2); "user smoke" PASS and death-drop VERIFIED (`offhand/PORTING_LOG.md` §M2).
- **M3 SWAP KEY** — "M3 committed as e7a0368" and "Swap VERIFIED by user" (`offhand/PORTING_LOG.md` §M3).
- **M4 INVENTORY GUI SLOT** — "M4 GUI placement VERIFIED by user ... 'exactly like 1.9'." and "M4 COMMITTED on user approval" (`offhand/PORTING_LOG.md` §M4).
- `offhand/FEATURES.md` §Done lists M2/M3/M4 as "user-verified in production".

## E. Remaining / Incomplete Milestones

- **M5 RENDERING** — in progress: `offhand/PORTING_STATUS.md` §Milestones `[in progress ...]`; `offhand/PORTING_LOG.md` §M5 ends mid-tuning ("TUNE batch (probe `BC0A25C1` deployed ...) NEXT: FPV both-hands mirror check").
- **M6 SYNC** — `[ ]` unchecked (`offhand/PORTING_STATUS.md` §Milestones: "M6 SYNC (vanilla desc NBT / packets as needed)").
- Deferred items (`offhand/FEATURES.md` §Deferred): shield item/blocking/slot icon; creative inventory offhand; `hasItemStack`/`clearMatchingItems`/`storeItemStack` offhand coverage; unified index space (`getSizeInventory` 41); offhand pickup animation in `decrementAnimations`; first/third-person offhand rendering (M5); remaining sync hardening (M6).
- Also deferred per M2 reconciliation: 1.9 `hasItemStack/clearMatchingItems/storeItemStack` offhand coverage (commands/stats/pickup-merge). (`offhand/PORTING_LOG.md` §M2 DIVERGENCE).

## F. Known Bugs

- **Invisible death drops until relog** — `offhand/FEATURES.md` §Known transients: "One-off invisible death drops until relog (2026-09-27); vanished, no mechanism found, no code changed. Reopen with evidence if it resurfaces." Elaborated: `offhand/PORTING_LOG.md` §M4 "BUG REPORT (2026-09-27): death drops (main AND offhand) invisible until quit+rejoin." Resolved: "BUG CLOSED as transient".
- **M5 first-person renders nothing; third-person misplaced** — `offhand/PORTING_LOG.md` §M5 multiple entries; third-person later "FIXED (user-confirmed)" and both hands later render in FPV, with residual tuning ("Offhand too high/flat vs 1.9").
- **Startup MixinApplyError — wrong field** — `offhand/PORTING_LOG.md` §M5: "itemToRender accessor used field_78450_g (equippedItemSlot, int), correct is field_78453_b". Fixed in `2F3A5BCE`.
- **M2 crash `IllegalClassLoadError`** — `offhand/PORTING_LOG.md` §M2 (mixin package covered whole mod package). Fixed.
- **M2 refmap rejected by CleanMix** — `offhand/PORTING_LOG.md` §M2: "Invalid REFMAP JSON ... Expected a string but was BEGIN_OBJECT". Fixed by refmap deletion.
- **Crash without MixinBooter** — `offhand/PORTING_LOG.md` §M2: "ClassCastException: InventoryPlayer cannot be cast to OffhandInventoryAccess". Mitigated by hard dep.
- **Two startup crashes from mixin extending its own target** — `offhand/PORTING_LOG.md` §M5: "Two startup crashes fixed along the way (mixin must never extend its own target)."

## G. Previously Solved Problems

- **M2 persistence proof** — writeToNBT/readFromNBT round-trip proven through real playerdata `.dat`; fresh world starts empty (`offhand/PORTING_LOG.md` §M2).
- **M2 death drop / dep-gate** — "Death-drop VERIFIED by user"; "Dep-gate VERIFIED by user ... missing-dependency screen naming mixinbooter, no crash" (`offhand/PORTING_LOG.md` §M2).
- **M3 swap** — "Swap VERIFIED by user: different items visibly exchange on F in both directions → packet path, server rotate, AND container-tick sync-back all proven" (`offhand/PORTING_LOG.md` §M3).
- **M4 slot placement** — "M4 GUI placement VERIFIED by user ... 'exactly like 1.9'" (`offhand/PORTING_LOG.md` §M4).
- **@Invoker superclass failure** — solved via `MixinContainer` + `OffhandContainerAccess` interface forwarder (`offhand/PORTING_LOG.md` §M4; `offhand/ARCHITECTURE.md` §1.8.9 adaptations).
- **Refmap rejection / build recipe** — solved via SRG-direct refmap-less mixins (`offhand/PORTING_LOG.md` §M2; `offhand/DEPENDENCIES.md`).
- **M5 third-person placement** — "third-person FIXED (user-confirmed) via the mirrored vanilla 1.8.9 chain + pre-angles heldItemLeft=1" (`offhand/PORTING_LOG.md` §M5).

## H. Unresolved Technical Questions / Assumptions / Risks

- **1.9 authority timing conflict** — `offhand/PORTING_STATUS.md` §Known open items: "Vanilla 1.9 source authority not yet inspected locally". Versus `offhand/PORTING_LOG.md` §M2: "1.9 AUTHORITY OBTAINED (2026-09-27...)". Unresolved (see §P).
- **First-person rendering parity** — `offhand/PORTING_LOG.md` §M5: first-person "rewritten camera-attached (TAIL + FIXED, no vanilla hand chain, no arm mesh — logged deviations)"; result "Offhand too high/flat vs 1.9". Final visual not confirmed.
- **M6 sync** — not started; remote players pending (`offhand/PORTING_STATUS.md` §Milestones M5 note "remote players pending M6 sync").
- **Unified index space** — deferred; needs ContainerPlayer armor-math rework (`offhand/PORTING_LOG.md` §M2 DIVERGENCE; `offhand/FEATURES.md` §Deferred).
- **Offhand coverage of `hasItemStack`/`clearMatchingItems`/`storeItemStack`** — behavior gap "commands/stats/pickup-merge only — M-later" (`offhand/PORTING_LOG.md` §M2).
- **`decrementAnimations` offhand skip** — cosmetic pickup animation deferred to M5 (`offhand/PORTING_LOG.md` §M2; `offhand/FEATURES.md` §Deferred).
- **Death-drop invisibility mechanism** — "no mechanism found by inspection" (`offhand/PORTING_LOG.md` §M4).
- **Risks:** license stance — pasted Mojang UI chrome, "Private mod, not for distribution" (`offhand/RENDERING.md` §M4).

## I. Architecture Decisions

- **Additive storage, not unified** — storage stays 40; new interface API; rationale 1.8.9 `getSizeInventory()-1-k` armor math (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2).
- **1-slot wrapper for container slot** (`offhand/ARCHITECTURE.md` §1.8.9 adaptations).
- **SRG-direct, refmap-less mixins** — no AP on Gradle 2.7; CleanMix rejects classic refmaps; `remap=false` (`offhand/ARCHITECTURE.md`; `offhand/PORTING_LOG.md` §M2).
- **Mixin-to-superclass rule** — `@Invoker`/`@Accessor` only resolve declared members; use interface forwarder; a mixin may extend target's superclass but never the target (`offhand/ARCHITECTURE.md` §1.8.9 adaptations).
- **Client-only mixin separation** — `MixinGuiInventory` in config `"client"` section (`offhand/ARCHITECTURE.md`; `offhand/PORTING_LOG.md` §M4).
- **Sided proxies** (`offhand/ARCHITECTURE.md`).
- **Networking** — one `SimpleNetworkWrapper` channel, one server-bound message, no client prediction (`offhand/ARCHITECTURE.md`).
- **Texture override** — override `assets/minecraft/textures/gui/container/inventory.png` (`offhand/RENDERING.md` §M4; `offhand/PORTING_LOG.md` §M4).
- **Build contract** — FG 2.1 + Gradle 2.7 + JDK 8, MCP stable_22, offline (`offhand/PORTING_STATUS.md` §Scope lock; `offhand/PORTING_LOG.md` §M0).
- **MixinBooter consumed as published jar, never built/bundled** (`offhand/DEPENDENCIES.md`; `offhand/PORTING_LOG.md` §M0).

## J. Testing Procedures and Results

Procedures cited:
- **Build verification** — `gradlew.bat build --offline` GREEN on JDK 8 (`offhand/PORTING_LOG.md` §M1, §M2).
- **Bytecode verification** — `javap`/`javap -v` on production jars for reobf behavior + annotation survival (`offhand/PORTING_STATUS.md` §Authorities; `offhand/PORTING_LOG.md` §M2).
- **Pixel verification** — "never eyeballed"; Java ImageIO pixel dumps (`offhand/RENDERING.md` §M4).
- **Probe builds + hash-matched deploy** — TEMP probes deployed and removed before commit (`offhand/PORTING_LOG.md` §M2, §M3, §M5).
- **User smoke/gameplay tests** — round-trip, death drop, dep-gate, swap, GUI placement, rendering.

Results cited:
- M2 round-trip PROVEN, death-drop VERIFIED, dep-gate VERIFIED (`offhand/PORTING_LOG.md` §M2).
- M3 swap VERIFIED (`offhand/PORTING_LOG.md` §M3).
- M4 GUI placement VERIFIED "exactly like 1.9" (`offhand/PORTING_LOG.md` §M4).
- M5 third-person FIXED; first-person both hands render; tuning incomplete (`offhand/PORTING_LOG.md` §M5).
- Texture: "2531/2531 px = precisely the differing region" (`offhand/RENDERING.md` §M4).

## K. Reusable Technical Knowledge

**General MC 1.8.9:**
- `ContainerPlayer` derives armor slots from `getSizeInventory()-1-k` (`offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/PORTING_LOG.md` §M2).
- 1.8.9 `InventoryPlayer`: `mainInventory[36]+armorInventory[4]`, size 40, NBT slots 0-35 / 100-103 (`offhand/PORTING_LOG.md` §M1).
- 1.8.9 `ContainerPlayer` slot layout (`offhand/PORTING_LOG.md` §M1).
- 1.8.9 jar LACKS `empty_armor_slot_shield` sprite (`offhand/PORTING_LOG.md` §M4; `offhand/RENDERING.md` §M4).
- 1.8.9 `ContainerPlayer.transferStackInSlot` generic else (merge 9..45) (`offhand/PORTING_LOG.md` §M4).
- `Container.detectAndSendChanges` generic; `addSlotToContainer=func_75146_a` (`offhand/PORTING_LOG.md` §M4).

**General Forge / Mixin / Toolchain:**
- FG 2.1 reobf converts vanilla code refs to SRG; annotation strings survive reobf (`offhand/PORTING_LOG.md` §M2).
- No annotation processor on Gradle 2.7; CleanMix 0.7.2 rejects classic-format refmaps (`offhand/build.gradle` comment; `offhand/PORTING_LOG.md` §M2).
- `@Invoker`/`@Accessor` only resolve members declared in the target class; superclass members require another mixin + interface (`offhand/ARCHITECTURE.md`; `offhand/PORTING_LOG.md` §M4).
- A mixin must never extend its own target; may extend target's superclass (`offhand/ARCHITECTURE.md`).
- MixinBooter discovers a jar via manifest `MixinConfigs`; hard dep `required-after:mixinbooter` yields clean missing-dep screen (`offhand/PORTING_LOG.md` §M2; `offhand/ARCHITECTURE.md`).
- MixinBooter 11.17 uses CleanMix 0.7.2; config supports a `"client"` side section (`offhand/MixinBooter-main/README.md`; `offhand/PORTING_LOG.md` §M4).

**Version-specific (1.9):**
- 1.9 offhand is `ItemStack[1]` `field_184439_c`; NBT `(byte)(k+150)` = unsigned 150 = byte -106 (`offhand/PORTING_LOG.md` §M2).
- 1.9 `getSizeInventory=41` unified index (main 0-35, armor 36-39, offhand 40) (`offhand/PORTING_LOG.md` §M2; `offhand/ARCHITECTURE.md`).
- 1.9 `ContainerPlayer` appends `new Slot(playerInventory, 40, 77, 62)` idx 45 with `getSlotTexture()="minecraft:items/empty_armor_slot_shield"` (`offhand/PORTING_LOG.md` §M4).
- 1.9 swap key: `new KeyBinding("key.swapHands", 33, "key.categories.inventory")`, C07 `SWAP_HELD_ITEMS` (`offhand/PORTING_LOG.md` §M3).
- 1.9 `container index 45`, NBT slot 150 (`offhand/ARCHITECTURE.md` §intro).

**Mod-specific:** concrete SRG target names (`func_70442_a`, `func_70443_b`, `func_70436_m`, `func_70455_b`, `func_174888_l`, `field_70458_d`) (`offhand/PORTING_LOG.md` §M2).

**Upstream MixinBooter (vendored) knowledge:**
- MixinBooter works 1.8–1.12.2 on one build; 11.0 built on CleanMix (`offhand/MixinBooter-main/README.md`).
- As of 11.0, early/late divide removed; `IEarly`/`ILateMixinLoaders` deprecated (`offhand/MixinBooter-main/README.md`).
- Manifest `MixinConfigs` and `MixinConnector` registration; `ModDiscoverer.isModPresent` (`offhand/MixinBooter-main/README.md`).
- 11.17 fix: dev classpath mixin jars hidden from mod discovery (`offhand/MixinBooter-main/CHANGELOG.md` §[11.17]).

## L. Duplicate Information

- **NBT slot 150 / offhand `ItemStack[1]`**: repeated in `offhand/ARCHITECTURE.md` §intro, `offhand/PORTING_LOG.md` §M2, `offhand/FEATURES.md` §Done.
- **SRG-direct / refmap-less rationale**: `offhand/ARCHITECTURE.md`, `offhand/DEPENDENCIES.md` §Required, `offhand/build.gradle` header comment, `offhand/PORTING_LOG.md` §M2.
- **Texture override / slot coords**: `offhand/RENDERING.md` §M4 and `offhand/PORTING_LOG.md` §M4 (described twice).
- **Build contract (FG 2.1 / Gradle 2.7 / JDK 8 / 2318 / stable_22)**: `offhand/PORTING_STATUS.md` §Scope lock, `offhand/DEPENDENCIES.md`, `offhand/build.gradle`, `offhand/PORTING_LOG.md` §M0.
- **Hard dep MixinBooter**: `offhand/ARCHITECTURE.md`, `offhand/DEPENDENCIES.md`, `offhand/PORTING_LOG.md` §M2.
- **Mixin-to-superclass rule**: `offhand/ARCHITECTURE.md` and `offhand/PORTING_LOG.md` §M4.
- **MixinBooter changelog**: also summarized in `offhand/MixinBooter-main/README.md` "Pseudo-Changelog" vs `offhand/MixinBooter-main/CHANGELOG.md`.

## M. Repeated Mistakes

- **Mixin extending its own target** caused startup crashes, noted as recurring ("Two startup crashes fixed along the way") (`offhand/PORTING_LOG.md` §M5).
- **Failed first-person render attempts** across many probe builds (`E2F92373`, `E4A10F52`, `7145A44F`, `B22B037C`, `54E1FED6`, `2F3A5BCE`, `B9A77DB7`, `C0B6BE28`, `BFF072BE`, `5ADBB87D`, `20521391`) before a working approach (`offhand/PORTING_LOG.md` §M5).
- **Vacuous diagnostic control** — "the control was vacuous, zero CONTEXT info" (main hand empty during test) (`offhand/PORTING_LOG.md` §M5).
- **Wrong field id** — `field_78450_g` vs `field_78453_b` (`offhand/PORTING_LOG.md` §M5).
- **Refmap approach attempted before SRG-direct** (`offhand/PORTING_LOG.md` §M2 Failure 2).

## N. Repeated Solutions

- **Interface + forwarder pattern** used for superclass-member access (`OffhandInventoryAccess`, `OffhandContainerAccess`, `OffhandGuiAccess`) (`offhand/PORTING_LOG.md` §M2, §M4, §M5).
- **SRG-direct, refmap-less mixins with `remap=false`** reused throughout (`offhand/PORTING_LOG.md` §M2).
- **TEMP probe → verify → remove before commit** pattern applied M2/M3/M5 (`offhand/PORTING_LOG.md` §M2, §M3, §M5).
- **Hash-matched Prism copy, "no Gradle between verify/copy"** deploy discipline (`offhand/PORTING_LOG.md` §M2–M5).
- **Mirroring vanilla 1.8.9 chains** (third-person render fixed by mirrored right-hand chain) (`offhand/PORTING_LOG.md` §M5).
- **One change at a time** — "transplant prepared but HELD ... (one change at a time)" (`offhand/PORTING_LOG.md` §M5).

## O. Unverified Assumptions

- **M2 1.9 hypotheses** — `offhand/PORTING_LOG.md` §M1: "1.9 authority: PENDING. Hypotheses (unverified, do not implement from): H1/H2/H3". Later marked CONFIRMED in §M2.
- **Clone (copyInventory) acceptance** — `offhand/PORTING_LOG.md` §M2: "accepted on code-equivalence to 1.9 primary source ... Direct runtime line pending".
- **Refmap field entry "load-bearing"** — `offhand/PORTING_LOG.md` §M2 item 2 (annotation-based claim about refmap necessity), later rendered moot by refmap deletion.
- **"silent-skip suspicion unproven"** for extends-clause, yet pattern eliminated anyway (`offhand/PORTING_LOG.md` §M5).
- **Death drop invisible cause** — "no mechanism found by inspection" (`offhand/PORTING_LOG.md` §M4).

## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **Commit state of M2/M3/M4.**
   - `offhand/PORTING_STATUS.md` §Milestones: "[in progress → awaiting commit approval] M2..."; "[in progress → awaiting final smoke + commit approval] M3..."; "[in progress → awaiting compact gameplay round + commit approval] M4...".
   - `offhand/PORTING_LOG.md` §M2: "...committed as bd646e5."; §M3: "M3 committed as e7a0368."; §M4: "M4 COMMITTED on user approval (2026-09-27)".

2. **Whether mixin code exists.**
   - `offhand/PORTING_STATUS.md` §Known open items: "No mixin code yet; MixinBooteryarn/published-jar wiring lands with M2."
   - `offhand/PORTING_LOG.md` §M2–§M5: mixins exist and were proven applied ("APPLY mixins.offhand.json:MixinInventoryPlayer ... -> InventoryPlayer"; "all 6 mixins apply").

3. **Whether 1.9 authority was inspected.**
   - `offhand/PORTING_STATUS.md` §Known open items: "Vanilla 1.9 source authority not yet inspected locally (1.9 NBT slot id, GUI coords, swap-key default, container indices)."
   - `offhand/PORTING_LOG.md` §M2: "1.9 AUTHORITY OBTAINED (2026-09-27...)" plus §M3/M4 primary-source readings.

4. **Whether M5 rendering is "Deferred" vs in progress/proven.**
   - `offhand/FEATURES.md` §Deferred: "First/third-person offhand rendering (M5), remaining sync hardening (M6)."
   - `offhand/PORTING_LOG.md` §M5: "third-person FIXED (user-confirmed)"; "BOTH HANDS RENDER in FPV".

5. **Whether M4 is "Done (user-verified in production)" vs "awaiting commit approval".**
   - `offhand/FEATURES.md` §Done: "M4 Survival inventory slot ..." listed as done.
   - `offhand/PORTING_STATUS.md` §Milestones: M4 "[in progress → awaiting compact gameplay round + commit approval]".

6. **Texture-override pixel descriptions differ.**
   - `offhand/RENDERING.md` §M4: "Override = 1.8.9 base + 1.9's exact (75,7)-(170,78) block pasted at identical coords (2531/2531 px...)."
   - `offhand/PORTING_LOG.md` §M4: "Override = 1.8.9 png + 1.9's exact 18x18 block pasted at (76,61) (322/324 px changed ...)" — vs later in same section / §M4 layout port: "1.9's full crafting block (x75..170 y7..78 = exactly the 2531-px ...)".

7. **GUI slot art: "not code-drawn frames" vs "code-drawn frame".**
   - `offhand/RENDERING.md` §Strategy per feature: "GUI slot art: vanilla-texture override (see M4 below), not code-drawn frames."
   - `offhand/PORTING_LOG.md` §M5: "HUD slot via Post(HOTBAR) with code-drawn frame".

8. **Correctness of refmap requirement.**
   - `offhand/PORTING_LOG.md` §M2 item 2: "@Shadow player declaration keeps MCP name, so the refmap field entry is load-bearing."
   - `offhand/PORTING_LOG.md` §M2 Failure 2 fix: "refmap deleted entirely; mixin is now SRG-direct + refmap-less".

## Q. Outdated / Deprecated Docs

- `offhand/PORTING_STATUS.md` — §Milestones/§Known open items contradict the log (commit state, "no mixin code yet", 1.9 not inspected). Appears stale relative to `offhand/PORTING_LOG.md`.
- `offhand/FEATURES.md` — §Deferred lists M5 rendering as deferred while §Done is present; inconsistent with PORTING_LOG M5 progress.
- `offhand/RENDERING.md` §Strategy: "Nothing animates yet." — superseded by M5 rendering work.
- `offhand/src/main/resources/mcmod.info` — description "Milestone 1 scaffold (no gameplay yet)." (supporting artifact, not `.md`; stale vs M2–M5).
- `offhand/MixinBooter-main/README.md` §For Developers — prescribes `annotationProcessor mixin` + RetroFuturaGradle, which `offhand/DEPENDENCIES.md`/`offhand/build.gradle` say are unavailable/not used (Gradle 2.7). Upstream docs, not applicable here.
- `offhand/PORTING_LOG.md` §M0/§M1 H1–H3 hypotheses marked "PENDING" later queued as confirmed — historical entries retained (not marked deprecated).

---

# Project 2 — 1.8.9fix (Legacy Fixer)

## A. Document Inventory Table

| Path | Purpose / type | Size | Notes |
|---|---|---|---|
| `1.8.9fix/README.md` | Project README | ~1.0 KB, 37 lines | Overview, install, build, developer notes |
| `1.8.9fix/docs/ARCHITECTURE.md` | Architecture | ~4.4 KB, 90 lines | Event-first design; JoinGuard + PotionShiftGuard |
| `1.8.9fix/docs/CHANGELOG.md` | Changelog | ~2.7 KB, 46 lines | 1.0.0 (unreleased); retained held-item history |
| `1.8.9fix/docs/CHECKPOINTS.md` | Engineering checkpoint log | ~23.1 KB, 424 lines | Large; newest-first; held-item saga v1–v9 then removal |
| `1.8.9fix/docs/INVESTIGATION.md` | Root-cause investigation | ~13.0 KB, 251 lines | Large; world-join flicker call flows + hypothesis verdicts |
| `1.8.9fix/docs/TESTING.md` | Test plan / results | ~5.9 KB, 237 lines | P1–P5 potion matrix; T1–T11 join matrix; live results |

Supporting non-doc artifacts consulted for facts: `1.8.9fix/build.gradle`,
`1.8.9fix/src/main/resources/mcmod.info`.

### Noise / excluded (per audit rules)
- License: `1.8.9fix/LICENSE`.
- Java: all `1.8.9fix/src/**/*.java`, `1.8.9fix/build/sources/**/*.java`, `1.8.9fix/build/classes/**/*.class`.
- Gradle/build scripts: `1.8.9fix/build.gradle`, `gradlew`, `gradlew.bat`, `gradle/wrapper/*`.
- Generated build prose/text: `1.8.9fix/build/tmp/retromapReplacedMain/rangelog*.txt` (~25 files), `build/**/MANIFEST.MF`, `.gradle/gradle.log`, `logs/latest.log`, `run/**` (world saves/config/logs, `.dat`, `.mca`, `usercache.json`, `options.txt`).
- Config/resource: `.gitignore`.
- **No prose `*.txt` documentation exists** outside the generated build/run trees. No texture placeholder `.txt` found.

## B. Project Facts

- **Name:** "Legacy Fixer" — `1.8.9fix/src/main/resources/mcmod.info` (`"name"`), modid `legacyfixer`; previously "WorldJoinFix" (`1.8.9fix/docs/CHECKPOINTS.md` heading `## 2026-09-13 — renamed to Legacy Fixer`: "Mod renamed worldjoinfix -> legacyfixer").
- **Original MC version:** NOT STATED (it is a fix project for 1.8.9, not a port from another version). Upstream reference: mezz/NoPotionShift (1.9+) for the potion fix (`1.8.9fix/README.md` §Fixes included; `1.8.9fix/docs/ARCHITECTURE.md` §Basics; `1.8.9fix/docs/CHANGELOG.md`).
- **Target MC version:** Minecraft 1.8.9, Forge 11.15.1.2318, mappings `stable_22`, Java 8 (`1.8.9fix/docs/ARCHITECTURE.md` §Basics; `1.8.9fix/build.gradle`). Originally targeted Forge 11.15.1.1855 then retargeted to 2318 (`1.8.9fix/docs/CHANGELOG.md`: "Retargeted from Forge 11.15.1.1855 to 11.15.1.2318"; `1.8.9fix/docs/CHECKPOINTS.md` §baseline "build.gradle Forge 1855").
- **Upstream source version:** mezz/NoPotionShift `d162265` (1.9+) — `1.8.9fix/docs/CHANGELOG.md`; `1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior. Held-item work referenced Forge 1.12.x `ItemLayerModel`, MehVahdJukaar modelfix, PolyPatcher (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 entries).
- **Version:** 1.0.0 (`1.8.9fix/docs/CHANGELOG.md` heading `## 1.0.0 (unreleased)`).

**STATUS — exact quotes, per claim:**

- `1.8.9fix/README.md` §Fixes included: "**World-join flicker fix** ... **No-potion-shift backport**".
- `1.8.9fix/docs/CHANGELOG.md` heading `## 1.0.0 (unreleased)`: first bullet "Held-item render fix REMOVED (user decision) ... mod is back to event-only fixes."
- `1.8.9fix/docs/CHECKPOINTS.md` heading `## 2026-09-19 — REMOVED held-item coremod per user; mod back to 2 event fixes`: "Mod = JoinGuard + PotionShiftGuard only (both event-based, both user-accepted). ... Done."
- `1.8.9fix/docs/CHECKPOINTS.md` heading `## 2026-09-19 — CLOSED: v8 ships (dark lines fixed, gaps proven baseline)`: "Held-item saga CLOSED, no code changes this turn."
- `1.8.9fix/docs/TESTING.md` §Recorded live results (2026-09-13, fix v2): "Result: PASS ... User confirmed the fix works ('really fixed it')".
- `1.8.9fix/docs/ARCHITECTURE.md` §Basics: "Mod id `legacyfixer`, client-side. `acceptableRemoteVersions = \"*\"`".

## C. Implemented Subsystems

- **JoinGuard (world-join flicker fix)** — `@SubscribeEvent` on `GuiOpenEvent`; swaps transient fresh `GuiMainMenu` for `JoinHoldScreen`; cancels fresh menu over own hold screen while integrated server alive (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior; `1.8.9fix/docs/INVESTIGATION.md` §1, §7).
- **JoinHoldScreen** — neutral static "Loading world" hold, extends `GuiScreen`, no buttons, ESC swallowed (`1.8.9fix/docs/ARCHITECTURE.md` §The hold screen).
- **PotionShiftGuard (no-potion-shift backport)** — re-centers `guiLeft` via `InitGuiEvent.Post` + `TickEvent.ClientTickEvent END` + `ObfuscationReflectionHelper` (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior).
- **Entrypoint** — `LegacyFixerMod` registers handlers on `MinecraftForge.EVENT_BUS` in `preInit`, client side (`1.8.9fix/docs/ARCHITECTURE.md` §Entrypoint; `1.8.9fix/build.gradle` group `com.wassi.legacyfixer`).
- Held-item render coremod — **removed** (`1.8.9fix/docs/CHANGELOG.md`; `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 REMOVED).

## D. Completed Milestones

- **World-join flicker fix v1 (cancel-only)** — live confirmed "Main menu did NOT flash" (`1.8.9fix/docs/TESTING.md` §Recorded live results 2026-09-13 fix v1).
- **v2 neutral loading hold** — "user confirmed fixed ('really fixed it')" (`1.8.9fix/docs/TESTING.md`; `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — v2).
- **Rename to Legacy Fixer** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — renamed.
- **Retarget 1855 → 2318** — `1.8.9fix/docs/CHANGELOG.md`: "gradlew build --offline SUCCESS on 2318."
- **Potion-shift backport implemented** — `1.8.9fix/docs/CHANGELOG.md`; `1.8.9fix/docs/ARCHITECTURE.md`.
- **Held-item coremod v8 (dark lines fixed)** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED; subsequently removed by user decision.
- **Held-item coremod REMOVED, back to 2 event fixes** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — REMOVED; `1.8.9fix/docs/CHANGELOG.md`.

## E. Remaining / Incomplete Milestones

- **T1–T11 join matrix** — not run item-by-item: `1.8.9fix/docs/TESTING.md` §Recorded live results v2 "Full T1-T11 matrix still not run item-by-item"; `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — final "T1-T11 matrix not run (user skipped 2026-09-13)".
- **P1–P5 potion matrix** — blank in `1.8.9fix/docs/TESTING.md` §Potion-shift backport matrix (all `Actual:`/`Result:` empty). `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 repeatedly notes "PotionShiftGuard (untested live)".
- **Live potion-shift verification** — NOT STATED as complete.
- **Automation limitation** — no CI; manual in-game only (`1.8.9fix/docs/TESTING.md` §Automation limits).
- **Gap-seal/held-item work** — "gap chase closed" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED) but entire feature removed, so moot; original dark-seam Vs gap trade "proved unresolvable" (`1.8.9fix/docs/CHANGELOG.md`).

## F. Known Bugs

- **Original bug (fixed): world-join main-menu flash** — `1.8.9fix/README.md`; `1.8.9fix/docs/INVESTIGATION.md` §1.
- **Potion-shift displacement** — `1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior: vanilla "shifts `guiLeft` to centered + 60".
- **Enchanted held-item dark seams + transparency gaps** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 entries; unresolved at object level and ultimately the feature removed (`1.8.9fix/docs/CHANGELOG.md`: "dark-seamVs-gap trade proved unresolvable inside baked quads").
- **Residual held gaps also present without mod** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED: "mod-removed baseline ... shows the same flickering gaps — pre-existing pipeline look, not our regression".
- **StartupQuery-abort deviation** — `1.8.9fix/docs/INVESTIGATION.md` §7 Edge cases; `1.8.9fix/docs/CHECKPOINTS.md` §FEASIBILITY CHECKPOINT "Potential regressions".
- **GuiNotification-during-launch keeps vanilla flash** — same sources.

## G. Previously Solved Problems

- **World-join flash** — solved via `GuiOpenEvent` cancellation/swap (`1.8.9fix/docs/INVESTIGATION.md` §7; `1.8.9fix/docs/TESTING.md` "really fixed it").
- **Held selection UI after cancel-only** — solved by v2 hold screen, necessity case documented (`1.8.9fix/docs/INVESTIGATION.md` §9).
- **Potion-shift backport mechanics** — solved via `InitGuiEvent.Post` + `ClientTickEvent END` + reflection, no ASM (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM).
- **Coremod production deobf issue** — "transformers run before FML's runtime deobfuscation ... Namespace handling rewritten (MCP/SRG/obfuscated...)" (`1.8.9fix/docs/CHANGELOG.md`) — now removed feature.
- **v3 sign error (held-item)** — "v3's brown bow bands diagnosed — Y fin recess pointed OUTWARD (solid-side sign flip)" fixed in v4 (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — v4).

## H. Unresolved Technical Questions / Assumptions / Risks

- **Potion-shift live verification** — multiple "untested live" claims (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines, gap-seal follow-up).
- **Held-item visual root cause** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — thinking turn: "residue is not a flipped sign or offset this time"; "v1 slits' true nature is unproven"; "lip width was sized for that number".
- **No genuine vanilla-enchanted observation** — `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines: "No vanilla-ENCHANTED observation exists anywhere; no matched-distance PolyPatcher A/B exists." "User's 'vainlla 1.8.9' instance is MODDED (OptiFine ACTIVE + ModelFix + FoamFix + Nothirium + entityculling)".
- **Modded-test-environment confound** — settings differ (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines: ao 0v2, clouds off/fast, mipmap 2v4, FOV 0.2v0.0).
- **Residual risk: mod-opened fresh menus over select screens would be held** (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — final: "Known risks: residual"; §FEASIBILITY CHECKPOINT "Potential regressions").
- **T1–T11 not fully executed** (`1.8.9fix/docs/TESTING.md`).
- **Feasibility assumption for double-click path** — `1.8.9fix/docs/INVESTIGATION.md` §7: "Button-id arming would NOT" cover double-click; chosen rule covers it. `1.8.9fix/docs/TESTING.md` §T3 notes "it is covered by design" but is unrun.

## I. Architecture Decisions

- **Event-first; no ASM, no coremod** — `1.8.9fix/docs/ARCHITECTURE.md` §Basics/§Why no ASM: "fix with events wherever an event reaches the interception point." (Held-item coremod was the documented exception, since removed.)
- **Client-side only**, `acceptableRemoteVersions = "*"`, `@SideOnly(Side.CLIENT)` (`1.8.9fix/docs/ARCHITECTURE.md` §Basics).
- **Intercept at `GuiOpenEvent`** — cancelable, fires post-substitution pre-assignment (`1.8.9fix/docs/INVESTIGATION.md` §6/§7; `1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM).
- **Filter transients, keep the substitution mechanism** — "do NOT remove it" (`1.8.9fix/docs/INVESTIGATION.md` §6).
- **Neutral hold screen rather than cancel-only** — necessity documented (`1.8.9fix/docs/INVESTIGATION.md` §9).
- **Potion-shift via reflection** — `guiLeft`/`field_147003_i`, `xSize`/`field_146999_f`, `searchField`/`field_147062_A`; "All reflection failures log and skip, never crash" (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior/§Why no ASM).
- **Build contract** — FG 2.1 + Gradle 2.7 + JDK 8, offline, mappings stable_22 (`1.8.9fix/build.gradle`; `1.8.9fix/README.md` §Build).

## J. Testing Procedures and Results

Procedures cited:
- **In-game manual matrix** — T1–T11 join transitions (`1.8.9fix/docs/TESTING.md` §Matrix), P1–P5 potion-shift matrix (§Potion-shift backport matrix).
- **Result template + environment recording** (`1.8.9fix/docs/TESTING.md`).
- **Offline build verification** — `gradlew build --offline` (`1.8.9fix/docs/CHANGELOG.md`; `1.8.9fix/docs/CHECKPOINTS.md`).
- **Source-level review of transitions** (`1.8.9fix/docs/TESTING.md` §Automation limits).
- **Held-item offline harness** — BakeTest / TxTest (removed) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 entries; explicit "DO NOT COMMIT" harness).
- **A/B baseline control** — mod-removed baseline at identical angles (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED).

Results cited:
- v1: "Main menu did NOT flash"; "Result: PASS on the reported bug" (`1.8.9fix/docs/TESTING.md`).
- v2: "PASS ... 'really fixed it'" (`1.8.9fix/docs/TESTING.md`).
- Held-item v8: "v8 dark seams gone — the original complaint fixed" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED).
- Tests not run: T1–T11 item-by-item, P1–P5 (blank) (`1.8.9fix/docs/TESTING.md`).

## K. Reusable Technical Knowledge

**General MC 1.8.9:**
- `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` when `theWorld == null` (`Minecraft.java:962-965`) (`1.8.9fix/docs/INVESTIGATION.md` §1).
- SP join calls `displayGuiScreen(null)` twice while world null (`GuiSelectWorld.java:182`, `GuiCreateWorld.java:214`, `launchIntegratedServer:2335`) (`1.8.9fix/docs/INVESTIGATION.md` §1–§3).
- `launchIntegratedServer` has a blocking `while (!serverIsInRunLoop())` with `Thread.sleep(200)` on the client thread (`Minecraft.java:2306-2333`) (`1.8.9fix/docs/INVESTIGATION.md` §2).
- `GuiConnecting` never touches `currentScreen` (`GuiConnecting.java:33-49`) (`1.8.9fix/docs/INVESTIGATION.md` §4).
- `GuiScreen.mouseClicked` fires `ActionPerformedEvent` only for `GuiButton`s; world-list double-click bypasses it (`GuiSelectWorld.java:290`) (`1.8.9fix/docs/INVESTIGATION.md` §7; `1.8.9fix/docs/CHECKPOINTS.md` baseline).
- `InventoryEffectRenderer.updateActivePotionEffects` unconditionally shifts `guiLeft` to centered +60; only `GuiInventory` and `GuiContainerCreative` extend it (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior).
- 1.8.9 (both 1855 and 2318) has no `PotionShiftEvent` (`1.8.9fix/docs/ARCHITECTURE.md`; `1.8.9fix/docs/CHANGELOG.md`).
- Vanilla code identical between Forge 1855 and 2318; only Forge patches differ (`1.8.9fix/docs/INVESTIGATION.md` §intro).

**General Forge / events:**
- `GuiOpenEvent` is `@Cancelable`, fires post null-substitution but before `old.onGuiClosed()` / `currentScreen` assignment (`Minecraft.java:971-988`) (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM; `1.8.9fix/docs/INVESTIGATION.md` §7).
- `InitGuiEvent.Post` + `TickEvent.ClientTickEvent END` ordering relative to `GuiScreen.updateScreen()` (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior).
- `ObfuscationReflectionHelper` field names (`guiLeft`/`field_147003_i`, `xSize`/`field_146999_f`, `searchField`/`field_147062_A`) (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM).
- Coremod transformers run before FML runtime deobfuscation (`1.8.9fix/docs/CHANGELOG.md`) — relevant if coremods are ever reintroduced.

**Version/mod-specific (held-item, now removed but documented):**
- 1.8.9–1.12.2 bow is a generated model (`bow.json` `builtin/generated`) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines).
- Forge 1.12.x rewrote `ItemLayerModel` (merged strips, NO positional eps, remap) (`1.8.9fix/docs/CHECKPOINTS.md`).
- Epsilon overlaps ~0.01px at 854×480; depth clamp caused coplanar z-fight flicker (`1.8.9fix/docs/CHECKPOINTS.md`).
- MixinExtras/ModelFix fixes transparency GAPS not dark lines (`1.8.9fix/docs/CHECKPOINTS.md`).
- FML handshake is multi-tick (production log) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — v2; `1.8.9fix/docs/INVESTIGATION.md` §9).
- `menu.loadingLevel` = "Loading world"; `getIntegratedServer()` public (`Minecraft.java:2892`) (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — v2).

## L. Duplicate Information

- **World-join root cause / call flow**: `1.8.9fix/docs/INVESTIGATION.md` §1–§3, `1.8.9fix/docs/CHECKPOINTS.md` §FEASIBILITY CHECKPOINT, `1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM, `1.8.9fix/README.md`.
- **Potion-shift design**: `1.8.9fix/README.md`, `1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior, `1.8.9fix/docs/CHANGELOG.md`.
- **"No ASM" rule**: `1.8.9fix/docs/ARCHITECTURE.md` §Basics/§Why no ASM, `1.8.9fix/docs/CHANGELOG.md`, `1.8.9fix/README.md`.
- **Held-item history**: `1.8.9fix/docs/CHANGELOG.md` and `1.8.9fix/docs/CHECKPOINTS.md` (multiple v1–v9 entries) record the same saga.
- **Build recipe**: `1.8.9fix/README.md` §Build and `1.8.9fix/build.gradle`.
- **Rename**: `1.8.9fix/docs/CHANGELOG.md` and `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — renamed.

## M. Repeated Mistakes

- **Held-item fix regression cycle** — v1→v9, "each seal bought a new artifact" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — v7-minimal: "the full-bake replacement (v1-v6) was over-broad and each seal bought a new artifact").
- **Depth clamp theory error** — "the depth clamp built on that theory caused coplanar z-fight flicker and was reverted (lesson logged)" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines).
- **v3 sign error** — outward fin recess (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — v4).
- **Dead delegate name** — "fixed dead delegate name buildSideQuadSized -> buildSideQuad (never resolved at runtime)" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — gap-seal follow-up).
- **Wrong seal size for the phenomenon** — "v2's 0.008 seal was sized for the wrong phenomenon" (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — gap-seal v3).
- **"coplanar = safe" theory disproven by v4 shimmer** (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — thinking turn).
- **Prior transforms reverted one by one** (tint restore, cull flip, face remap, depth clamp) (`1.8.9fix/docs/CHECKPOINTS.md`; `1.8.9fix/docs/CHANGELOG.md`).

## N. Repeated Solutions

- **One cancellable `GuiOpenEvent` guard** for the join fix (reused across v1/v2) (`1.8.9fix/docs/CHANGELOG.md`; `1.8.9fix/docs/ARCHITECTURE.md`).
- **WeakHashMap "seen menus" identity set** to distinguish transient vs legitimate opens (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior; `1.8.9fix/docs/INVESTIGATION.md` §7).
- **Production-log evidence** to establish multi-tick window and flows (`1.8.9fix/docs/INVESTIGATION.md` §9; `1.8.9fix/docs/CHECKPOINTS.md`).
- **A/B mod-removed baseline** at identical angles to separate regression from pre-existing (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18; §2026-09-19 — CLOSED).
- **Offline harness (BakeTest/TxTest) + triple-namespace verification** for the coremod (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18).
- **Source-level review where in-game can't run** (`1.8.9fix/docs/TESTING.md` §Automation limits).

## O. Unverified Assumptions

- **Double-click join covered "by design"** but T3 unrun (`1.8.9fix/docs/TESTING.md` §T3; `1.8.9fix/docs/INVESTIGATION.md` §7).
- **Disconnect/failure paths "verified by construction + branch audit"** (`1.8.9fix/docs/TESTING.md` §Recorded live results v2 notes).
- **No known vanilla/Forge case of mod-opened fresh menus over select screens** (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — final; §FEASIBILITY CHECKPOINT).
- **Potion-shift correct by mirroring 1.9 cancel semantics** while untested live (`1.8.9fix/docs/ARCHITECTURE.md` §Runtime behavior; `1.8.9fix/docs/CHECKPOINTS.md`).
- **Held-item theories** (filter band, dark fringe, wall shading) marked unproven (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — thinking turn).

## P. Contradictory Statements (both quotes + paths/headings; NOT resolved)

1. **"No ASM, no coremod" vs a documented coremod exception.**
   - `1.8.9fix/docs/ARCHITECTURE.md` §Basics: "No ASM, no coremod." ; §Why no ASM: "Normal Forge hooks fully solve the problem."
   - `1.8.9fix/docs/CHANGELOG.md` §1.0.0 last bullets: "(Held-item fixes are the documented coremod exception — no event reaches those points.)"

2. **Two fixes vs held-item coremod presence in the changelog.**
   - `1.8.9fix/README.md` §Fixes included: only "World-join flicker fix" and "No-potion-shift backport".
   - `1.8.9fix/docs/CHANGELOG.md` §1.0.0: extensive held-item coremod history retained ("History below retained for the record.").

3. **Release state: unreleased vs deployed.**
   - `1.8.9fix/docs/CHANGELOG.md`: heading "## 1.0.0 (unreleased)".
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — REMOVED: "Deployed build/libs/LegacyFixer-1.8.9-1.0.0.jar (DF4A3F9A) to Prism 1.8.9(6)/mods. Done."

4. **Jar/mod name in tests.**
   - `1.8.9fix/docs/TESTING.md` §Recorded live results: "WorldJoinFix-1.8.9-1.0.0.jar" and "WorldJoinFix 1.0.0 (cancel-only)".
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — renamed / §2026-09-19: "LegacyFixer-1.8.9-1.0.0.jar".

5. **Held-item feature: "CLOSED v8 ships" vs "REMOVED".**
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — CLOSED: "Held-item saga CLOSED ... v8 dark seams gone — the original complaint fixed. ... No further geometry work planned."
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 — REMOVED: "REMOVED held-item coremod per user; mod back to 2 event fixes"; `1.8.9fix/docs/CHANGELOG.md`: "Held-item render fix REMOVED (user decision)".

6. **Potion-shift tested vs untested.**
   - `1.8.9fix/docs/CHANGELOG.md`: potion backport listed among included fixes; `1.8.9fix/README.md`: listed under "Fixes included".
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 — bow-lines / gap-seal follow-up: "PotionShiftGuard (untested live)".

7. **World-join status "complete" vs matrix unrun.**
   - `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-13 — final: "Current state: Complete except user-deferred in-game matrix."
   - `1.8.9fix/docs/TESTING.md` §Recorded live results v2: "Full T1-T11 matrix still not run item-by-item."

8. **Coremod necessity framing.**
   - `1.8.9fix/docs/ARCHITECTURE.md` §Basics: "No ASM, no coremod."
   - `1.8.9fix/docs/CHANGELOG.md`: coremod production fix described ("Coremod production fix: transformers run before FML's runtime deobfuscation...") as part of 1.0.0 history (now removed).

## Q. Outdated / Deprecated Docs

- `1.8.9fix/docs/CHANGELOG.md` held-item sections — explicitly retained but no longer current ("History below retained for the record"; feature removed).
- `1.8.9fix/docs/CHECKPOINTS.md` held-item entries (2026-09-18 through 2026-09-19 v8) — superseded by the removal checkpoint; `coremod` files no longer present.
- `1.8.9fix/docs/TESTING.md` — references old `WorldJoinFix` jar name and Forge 1855 v1 results; P1–P5 matrix blank.
- `1.8.9fix/docs/ARCHITECTURE.md` — current for the two event fixes; its "No ASM, no coremod" statement conflicts with retained changelog history (see §P1).
- `1.8.9fix/src/main/resources/mcmod.info` — description still accurate ("Currently: world-join main-menu flicker fix, no-potion-shift backport.").
- `1.8.9fix/docs/CHECKPOINTS.md` §baseline — build.gradle Forge 1855 (now 2318); historical snapshot.

---

# Cross-Project Notes

- Both projects share the same toolchain contract: ForgeGradle 2.1 + Gradle 2.7 + JDK 8, MC 1.8.9, Forge 11.15.1.2318, MCP `stable_22`, `runDir = "run"` (`offhand/build.gradle`, `1.8.9fix/build.gradle`).
- Both use a "proven offline build" discipline and record SHA256/truncated build hashes in logs (`offhand/PORTING_LOG.md`; `1.8.9fix/docs/CHECKPOINTS.md`).
- No significant shared technical conclusions between the two mods are documented; per audit rules this audit does **not** transfer solutions between them.
