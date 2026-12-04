# Documentation Audit — Logistics Pipes, Tinkers' Construct, AE1

Scope: read-only audit of the documentation found alongside three mod-porting projects.
Paths are given relative to `C:\Users\wassi\Desktop\minecraft mods`.
Nothing in this report is verified by inspecting compiled code unless explicitly stated; all findings are doc-based and cited.
Rule followed: doc claims are not treated as verified; proposed ≠ verified; solutions are not assumed to transfer between mods; contradictions are reported, not resolved; absent data is marked **NOT STATED**.

---

# PROJECT 1 — Logistics Pipes (lp)

## A. Document Inventory Table

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
|---|---|---|---|
| `lp\LP_1.8.9_PORT_DELTA.md` | Porting delta & checklist (plan) | 26,930 B / 367 lines | Primary doc. LP (Krapht/RS485, MC 1.5.2, BC 3.7.1) → MC 1.8.9. Contains global sweeps S1–S9, subsystem plan, prune list, slice order.
| `lp\LP_1.8.9_VERIFICATION_MATRIX.md` | Verification evidence table | 7,989 B / 94 lines | 27 source-checked API claims (A), corrections to the delta (B), BC-contract claims (C), items still to verify (D). |
| `lp\LogisticsPipes-4eb0b5df56f8e38afc85cb77512b45c4940a57df\README.md` | Upstream LP README (reference) | 1,732 B / 46 lines | Build via Ant; lists required dev APIs (CC/Forestry/IC2/Thaumcraft/TE). |
| `lp\BuildCraft-7.2.x\README.md` | Upstream BuildCraft 7.2.x README (reference) | 5,542 B / 125 lines | BC 7.2.x = the 1.8.9 BC line. Documents `deobfCompile` dependency on BC 7.2.5. |
| `lp\BuildCraft-7.2.x\BuildCraft-Localization\README.md` | BC localization README (reference) | 842 B | UTF-8-no-BOM rule. |
| `lp\BuildCraft-7.2.x\BuildCraftAPI\README.md` | BC API README (reference) | 66 B | "The API for BuildCraft. Versions 7.2.0 and above." |
| `lp\BuildCraft-3601df84df77c0e110ef85b988714c3db7284298\README.md` | Upstream BuildCraft 3.7.x-era README (reference) | 2,232 B / 59 lines | Ant build; matches the BC branch LP 1.5.2 depended on. |

Excluded as noise (listed, not audited):
- Licenses: `lp\LogisticsPipes-4eb0b5df...\LICENSE.md` (3,112 B), `lp\BuildCraft-3601...\buildcraft_resources\LICENSE.txt` (3,144 B).
- BuildCraft texture placeholders: `lp\BuildCraft-3601...\buildcraft_resources\mods\buildcraft\textures\blocks\oil.txt`, `oil_flow.txt`; `...\textures\items\fuel.txt` (150 B each).
- BuildCraft changelog/version metadata: `lp\BuildCraft-7.2.x\buildcraft_resources\versions.txt` (95 B); `lp\BuildCraft-7.2.x\guidelines\header.txt` (310 B).
- In-game guide content (`.md` under `buildcraft_resources\assets\buildcraftcore\guide`): `block\engine_stone.md` (0 B), `block\engine_wood.md` (16 B), `block\en_PT\engine_iron.md` (64 B), `item\ironGearItem.md` (109 B), `item\stoneGearItem.md` (417 B), `item\woodenGearItem.md` (375 B).

## B. Project Facts

- **Name:** LogisticsPipes (Krapht/RS485) — `lp\LP_1.8.9_PORT_DELTA.md`, title line 1.
- **Original MC version:** MC 1.5.2, depending on BuildCraft 3.7.1 — quote (`LP_1.8.9_PORT_DELTA.md`, title block, lines 3–4): "Target: **LogisticsPipes (Krapht/RS485, MC 1.5.2, BC 3.7.1)** → **MC 1.8.9 / Forge 11.15.1.2318**, against the **faithful BuildCraft 3.7.4 → 1.8.9 port**".
- **Target MC version:** MC 1.8.9 / Forge 11.15.1.2318 — same quote.
- **Upstream source version:** the git-hash tree `LogisticsPipes-4eb0b5d...` (602?). Quote (`LP_1.8.9_PORT_DELTA.md`, §intro, lines 6–7): "Source measured: `LogisticsPipes-4eb0b5df...\common\logisticspipes` (**628 Java files**)." Mod version string in build scaffolding (`§6`, line 223): `version = "0.7.3"   // LP version`.
- **STATUS:** The two LP docs are a **pre-implementation plan + verification matrix**, not a status report.
  - `LP_1.8.9_PORT_DELTA.md` §0 "Headline finding" (lines 33–34): "So the work is almost entirely the Minecraft 1.5.2 → 1.8.9 delta, which is unavoidable but mechanical... This is a *port*, not a rewrite."
  - `LP_1.8.9_PORT_DELTA.md` §7 "Suggested slice order" (lines 235–249) presents slices L0–L9 as a plan with a "Gate" column; no slice is marked done.
  - `LP_1.8.9_VERIFICATION_MATRIX.md` §D (lines 84–91) states what is "Still to verify at implementation time (do NOT assume)".
  - Whether any LP implementation exists is **NOT STATED** in these docs; no build.gradle / `src` / release artifact is present in the audited `lp\` folder.
- **Upstream build system:** Ant + jarjar (delta §6, line 218): "LP 1.5.2 ships `build.xml` (Ant) + jarjar for guava/gson."

## C. Implemented Subsystems

**NOT STATED.** `lp\LP_1.8.9_PORT_DELTA.md` describes subsystems to be ported (§2 table) and `LP_1.8.9_VERIFICATION_MATRIX.md` verifies APIs, but no document claims any LP subsystem is implemented. The only "already done" statement is about the *BuildCraft* dependency, not LP (`LP_1.8.9_PORT_DELTA.md` §0, line 17): "The **BuildCraft-API axis is already neutralized** by the 1.8.9 BC port."

## D. Completed Milestones

- The API-shape analysis is completed (not implementation): `LP_1.8.9_PORT_DELTA.md` §0 (lines 15–34) and `LP_1.8.9_VERIFICATION_MATRIX.md` §A (27 claims) + §C (BC-contract claims).
- `LP_1.8.9_VERIFICATION_MATRIX.md` §B "Corrections to the delta doc" (lines 61–68) records four corrected claims (C1–C4); these are completed verification acts, not code milestones.
- **Implementation milestones: NOT STATED.**

## E. Remaining / Incomplete Milestones

All porting work is remaining; the plan enumerates it:
- Global sweeps S1–S9 (`LP_1.8.9_PORT_DELTA.md` §1, lines 42–113) and the subsystems plan (`§2`, lines 121–148).
- Slice order L0–L9 (`§7`, lines 235–249): L0 scaffold → L9 integrations.
- Integration removal exact drop list (`§10`, lines 280–345): ~80 files to remove (628 → ~548) — planned, not performed.
- ASM coremod removal (`§5`, lines 201–212).

## F. Known Bugs

**NOT STATED.** No bug list exists in either LP doc. The docs intentionally state what is *unverified* rather than buggy (`LP_1.8.9_VERIFICATION_MATRIX.md` §D, lines 84–91).

## G. Previously Solved Problems

- `ForgeDirection` → `EnumFacing` solved in the BC port and available to copy: `LP_1.8.9_PORT_DELTA.md` §1 S1 (lines 47–48): "Your BC port already did this (623 `EnumFacing`, 11 stray `ForgeDirection`). Copy its direction helpers".
- Pipe-layer compatibility already solved by the BC port design: `§3` (lines 154–155): "Because your BC port kept `Pipe` non-generic and `BlockGenericPipe.registerPipe(Class)` intact, LP's pipe hierarchy needs **no architectural change**".
- Receive-filter ASM patch already replaced by a BC hook: `§3` (lines 167–170) and `LP_1.8.9_VERIFICATION_MATRIX.md` §C (line 82): "`IPipeReceiveFilter` added for LP (replaces ASM)".
- Docs explicitly list corrected earlier mistakes: `LP_1.8.9_VERIFICATION_MATRIX.md` §B (C1–C4).

## H. Unresolved Technical Questions / Assumptions / Risks

- `LP_1.8.9_VERIFICATION_MATRIX.md` §D (lines 84–91) — verbatim list of outstanding questions: every `ForgeDirection.*` helper mapping; `TextureMap.registerSprite` overloads (some callers pass `String`); `FluidRegistry`/`FluidContainerRegistry`/`FluidUtil` exact methods; `SimpleNetworkWrapper.registerMessage(...)` signature + `MessageContext` accessors for 126 packets; `GlStateManager` method-for-method on 460 `GL11` calls; `IBlockState`/`PropertyEnum` mapping per block.
- Risk framing: `LP_1.8.9_PORT_DELTA.md` §9 (lines 265–272): "Uniform sweeps (S1/S4/S5/S6) = the bulk of the *volume* ... but are mechanical"; "Hard-but-bounded: icon/model migration (46 files) and liquid migration (23 files)"; "Architecture: **none required**".
- Assumption that the BC-1.8.9 port remains the reference contract: `LP_1.8.9_VERIFICATION_MATRIX.md` §Reference sources, lines 9–17 (reference paths `...\Applied Energistics 1\AE-1.8.9\PORTING\reference\forge-1.8.9-src` and `...\BuildCraft porting\...`).
- Scope risk (`§4`, line 197): "Keeping them in makes every optional-mod API a moving target."

## I. Architecture Decisions

- **Drop all optional integrations** (`LP_1.8.9_PORT_DELTA.md` §4, lines 179–181): "**DECISION (confirmed): every optional-mod integration is dropped.** Only BuildCraft and LP itself remain."
- **Remove the ASM coremod** (`§5`, lines 211–212): "remove the whole `asm/` package, the `FMLCorePlugin` manifest entry, and the `IClassTransformer` registration. This eliminates a coremod from the stack entirely".
- **Keep the pipe hierarchy unchanged**, using the BC port's contracts (`§3`, lines 152–174).
- **Build scaffolding:** Ant/jarjar → ForgeGradle 2.1, MCP `stable_22`, `runDir = "run"` (`§6`, lines 216–231).
- **Ship v1 core-only** then re-add integrations per slice (`§4`, line 196; `§10`).

## J. Testing Procedures and Results

- Declared protocol only (no results): `LP_1.8.9_VERIFICATION_MATRIX.md` §Verification protocol (lines 19–25): "1. Class exists / is absent ... 4. Compile gate — `gradlew build --offline` ... 5. Artifact gate — `javap` the reobfuscated jar ...".
- Gate per slice (`LP_1.8.9_PORT_DELTA.md` §7, lines 237–248), e.g. L0: "server `Done`, no exception"; L1: "offline `build`".
- **Results: NOT STATED** (no run logs or PASS/FAIL evidence in the audited LP docs).

## K. Reusable Technical Knowledge

- **General MC 1.8.9:**
  - `TileEntity.worldObj` is `protected` in 1.8.9; external access must use `getWorld()` (delta §1 S9, lines 109–113; verified in matrix §B C4).
  - No `VertexBuffer` in 1.8.9 (1.9+); `Tessellator.getInstance().getWorldRenderer().begin(...)/endVertex()` + `Tessellator.draw()` (delta §1 S6, lines 87–90; matrix A #12–15).
  - `world.getWorldTime()` is time-of-day; use `getTotalWorldTime()` for intervals (delta §8, line 259; matrix A #26).
  - Model strictness: `"elements":[]` invalid; a model needs either `elements` or `parent`; `parent` resolves under `models/`; UTF-8 BOM rejected; non-square atlas textures rejected; `EnumWorldBlockLayer` cutout needed for transparency (delta §8, lines 254–258).
- **General Forge (1.8.9):**
  - Icons: `Icon`→`TextureAtlasSprite`, `IconRegister`→`TextureMap`, `registerSprite(ResourceLocation)` (delta §1 S2, lines 50–56; matrix A #3–6).
  - Liquids: `LiquidStack`→`FluidStack`, `ITankContainer`→`IFluidHandler` (delta §1 S3, lines 58–62; matrix A #7–8).
  - Networking: `Packet250CustomPayload`/`IPacketHandler` gone → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`/`MessageContext` (delta §1 S4, lines 64–71; matrix A #9–10).
  - FML package moves `cpw.mods.fml.*` → `net.minecraftforge.fml.*`; `@ForgeSubscribe`→`@SubscribeEvent`; tick handlers → `TickEvent.*` (delta §1 S5, lines 73–83; matrix A #21–23).
  - `PlayerInteractEvent.Action` still used in 1.8.9; `EnumHand`/`EnumActionResult` are 1.9+ (delta §1 S5, line 81; matrix §B C1).
  - `LanguageRegistry` still present but `@Deprecated` (delta §1 S7, lines 97–99; matrix §B C3).
- **Version-specific (BC-1.8.9 contract):** `Pipe` non-generic; `TileGenericPipe` superset; `IIconProvider.getIcon(int)→TextureAtlasSprite`/`registerIcons(TextureMap)`; new `IPipeReceiveFilter` (matrix §C, lines 72–82).
- **Mod-specific (LP):** 628 Java files, ForgeDirection 103/514, Icon 46, network 147 (126 packets), `cpw.mods.fml` 150/281, GL11 51/460, proxy 49 (delta Appendix A, lines 354–367).

## L. Duplicate Information

- The `ForgeDirection`→`EnumFacing` and other sweeps are restated in `LP_1.8.9_PORT_DELTA.md` §1 S1/S2/S3 (lines 42–62), §3 (lines 157–173), §9 (lines 267–269), and Appendix A (line 360).
- The receive-filter/ASM replacement is stated in §0 (line 31), §3 (lines 167–170), §5 (lines 201–212), and §10.5 (lines 347–350).
- The integration-drop decision appears in §4 (lines 179–181), §9 (line 271), and §10 (lines 276–335).
- The verification rule is stated in the delta (lines 9–11) and again in the matrix (lines 3–4, 93–94).

## M. Repeated Mistakes

**NOT STATED / not applicable** — no implementation history. The only retrospective content is the "corrections" list (`LP_1.8.9_VERIFICATION_MATRIX.md` §B, lines 61–68): earlier delta claims about `PlayerInteractEvent.Action`, `Tessellator`, `LanguageRegistry`, and `worldObj` were wrong and are corrected.

## N. Repeated Solutions

- Reuse the BC port's patterns repeatedly: direction helpers (delta §1 S1, line 47), liquid reference (`PipeTransportLiquids`, §1 S3, line 62), networking shell (`BuildCraftNetwork` etc., §1 S4, lines 65–69), metadata→properties + `IStateMapper` (§8, line 105–106; §3, lines 163–164), and "runServer smoke + reobfJar discipline" (§6, line 231; §8, line 261).

## O. Unverified Assumptions

- Every delta row not in matrix §A/§C is explicitly unverified: matrix lines 93–94: "if a claim is not in section A/C with a cited path+symbol, it is **unverified** and must be checked before being implemented."
- §D lists the unverified items (see H).
- Assumed compilation compatibility of unchanged APIs is framed as "verify only": delta §1 S8, line 107: "`ISidedInventory` ... `IInventory` ... and `NBTTagCompound` ... are **source-compatible in 1.8.9** — verify only."
- BC port behavior is assumed available at specific paths, but the audited tree contains only BC README references; the referenced `BuildCraft porting\BuildCraft-1.8.9` tree is outside the audited `lp\` folder.

## P. Contradictory Statements

1. **Integration status:** §4 line 179–181: "**DECISION (confirmed): every optional-mod integration is dropped.** Only BuildCraft and LP itself remain." — versus — §4 table (lines 183–194) still lists per-proxy recommendations "port with **S1/S3**", "verify, then port", "port alongside your IC2C", etc. (both in `LP_1.8.9_PORT_DELTA.md` §4). Not resolved.
2. **Documented count consistency:** §10.3 (line 335) says "Run total removed: **~80 files** ... Source drops **628 → ~548**." — versus — the enumerated buckets in §10.1 (17) + §10.2 (lists 1+6+6+3+2+2+5+2+2) + §10.3 (28 dummy + 8 asm) which do not arithmetically total 80 as written (the doc itself notes "− 2 edited" and "5 module/pipe/gui families counted above"). Both quotes in `LP_1.8.9_PORT_DELTA.md` §10.1/§10.2/§10.3. Not resolved.

## Q. Outdated / Deprecated Docs

- **NOT STATED** whether any LP doc is superseded. Internally, `LP_1.8.9_VERIFICATION_MATRIX.md` §B marks four claims in `LP_1.8.9_PORT_DELTA.md` as previously wrong and now corrected — i.e., the delta's original wording was outdated (C1–C4).
- The upstream reference READMEs describe the *old* build systems: `LogisticsPipes-...\README.md` (Ant), `BuildCraft-3601...\README.md` (Ant) — both superseded by Gradle in the target (`BuildCraft-7.2.x\README.md` uses `deobfCompile`).
- `BuildCraft-7.2.x\README.md` notes dependency instructions for BC 7.2.x (1.8.9), explicitly calling the older 7.1.x (1.7.10) instructions a separate document (lines 99–100).

---

# PROJECT 2 — Tinkers' Construct (+ Mantle) backport

## A. Document Inventory Table

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
|---|---|---|---|
| `tinkers construct\BACKPORT_STATUS.md` | Project status / session handoff (primary) | 25,358 B / 416 lines | Feature-1 status, adaptations, Mantle embedding, git, build, testing rounds, known problems, next action. |
| `tinkers construct\TinkersConstruct-1.8.9\README.md` | Upstream TCon 1.8.9 README (target tree) | 2,174 B / 42 lines | Build instructions, IMC, licenses, jar signing. |
| `tinkers construct\TinkersConstruct-1.8.9\changelog.txt` | Upstream changelog prose | 1,164 B / 29 lines | "New Smeltery stuff" list. |
| `tinkers construct\TinkersConstruct-1.8.9\CONTRIBUTING.md` | Upstream FAQ / contribution rules | 1,306 B / 18 lines | Explains 1.8 rewrite ("1.8 and onward is a long term project"). |
| `tinkers construct\Mantle-1.7.10\README.md` | Upstream Mantle README (reference) | 2,073 B / 35 lines | MIT license; build via gradlew. |
| `tinkers construct\TinkersConstruct-1.7.10\README.md` | Upstream TCon 1.7.10 README (reference) | 2,768 B / 47 lines | "UNDERGOING A REWRITE"; lists dev deps (FMP, CClib, NEI dev). |
| `tinkers construct\TinkersConstruct-1.7.10\changelog.txt` | Upstream changelog prose (reference) | 1,164 B / 29 lines | Character-identical to the 1.8.9 changelog (see L). |

Excluded as noise (listed, not audited):
- Credits: `TinkersConstruct-1.7.10\resources\assets\tinker\sounds\Credits.txt` (285 B), `...\textures\items\Credits.txt` (391 B), `...\textures\mob\Credits.txt` (147 B); generated copies under `TinkersConstruct-1.8.9\build\resources\...` (`sounds\Credits.txt` 774 B, `textures\items\materials\Credits.txt` 273 B) and source copies `TinkersConstruct-1.8.9\resources\assets\tconstruct\...`.
- Cape list: `TinkersConstruct-1.7.10\capes.txt` (4,215 B) and `TinkersConstruct-1.8.9\capes.txt` (4,215 B).
- Texture placeholder `.txt`: `TinkersConstruct-1.7.10\resources\assets\tinker\textures\blocks\crops\berry_essence_ripe_fancy.txt`, `berry_essence_ripe_fast.txt`, `textures\items\oreberries\oreberry_essence.txt` (48 B each).
- Build-tool garbage: seven zero-byte files `TinkersConstruct-1.8.9\build\tmp\retromapReplacedMain\rangelog*.txt` (0 B).

## B. Project Facts

- **Name:** Tinkers' Construct + Mantle backport — `tinkers construct\BACKPORT_STATUS.md`, title (line 1): "Backport Status — Tinkers' Construct + Mantle 1.7.10 → 1.8.9 (Faithful Backport)".
- **Original MC version:** MC 1.7.10 — quote (`BACKPORT_STATUS.md`, §Project, line 6): "Source (behavioral reference): Tinkers' Construct 1.7.10 mod `1.8.8` (Forge 10.13.3.1399) + Mantle 1.7.10 mod `0.3.2`".
- **Target MC version:** MC 1.8.9 with Mantle embedded — quote (`§Project`, line 5): "Target Minecraft version: **1.8.9** (Forge 11.15.1.1761 for TConstruct, 11.15.1.1722 for Mantle; mappings `snapshot_20151212`)".
- **Upstream source version:** target tree is upstream TCon 2 rewrite, NOT a 1:1 port — quote (`§Source trees`, lines 24–27): "the 1.8.9 trees are the upstream TCon 2 / Mantle rewrite (`slimeknights.*`), while 1.7.10 is the original (`tconstruct.*` / `mantle.*`). Faithful backporting therefore means re-implementing 1.7.10 behavior (`tconstruct` semantics) inside the 1.8.9 environment".
- **STATUS:** one feature implemented, deployed, and partially user-verified:
  - `BACKPORT_STATUS.md` §Current Feature, lines 43–47: "Status: implemented, compiled, deployed. Test rounds 1–4 done ... armor-slot ghost icons fixed, awaiting user confirmation. Still untested: knapsack GUI persistence + death drops, potion-offset alignment, smeltery/tool GUI regression."
  - `§Completed Features`, line 51: "**(none — first feature in test)**".
  - `§Next Action`, lines 406–411: "Confirm round-4 armor-slot ghost icons with the user ... Do NOT start another feature until the inventory-tab feature is confirmed."

## C. Implemented Subsystems

Feature 1 = "Additional inventory tab" (`BACKPORT_STATUS.md` §Current Feature, line 38: "inventory-screen tab buttons: vanilla / armor / knapsack"). Ported modules listed in §Investigation (lines 69–127):
- `client/tabs/` (TabRegistry, AbstractTab, 3 tabs), `client/ArmorControls` (severed: GUI-open methods only).
- `armor/gui/` (ArmorExtendedGui, KnapsackGui), `armor/inventory/` (ArmorExtendedContainer, KnapsackContainer, SlotAccessory, SlotArmorCopy).
- `armor/player/` (TPlayerStats, ArmorExtended, ArmorExtendedClient, KnapsackInventory; TPlayerHandler severed to lifecycle only).
- `util/network/` (AccessoryInventoryPacket, ArmourGuiSyncPacket), `armor/network/*` (2 packets registered in TinkerNetwork).
- `armor/ArmorProxyCommon` (whole), `armor/ArmorProxyClient` (severed: tabs/GUI/statics only), `armor/items/Knapsack`, `armor/TinkerArmorEvents` (joinWorld sync).
- NEW Mantle: `item/CraftingItem.java` (backported API) (`§Mantle embedding`, lines 204–207).
- Mantle source embedded (63 `.java`) into `TinkersConstruct-1.8.9\src\main\java\slimeknights\mantle\` (`§Mantle embedding`).

## D. Completed Milestones

- Feature 1 implemented, compiled, deployed (`BACKPORT_STATUS.md` §Current Feature, line 43).
- 8 compile errors traced & fixed (`§Build`, lines 286–288): "`gradlew build` SUCCESSFUL after 8 compile errors, each traced to a real 1.8.9 API difference and fixed with actual behavior".
- Mantle embedding completed; standalone build; GitHub publish (`§Mantle embedding`; `§Git`, lines 263–275).
- Test-fix rounds 1–4 (`§Testing`, lines 305–386); GL-leak fix and full `GlStateManager` conversion VERIFIED (line 336: "VERIFIED — user confirmed the brightening is fixed").

## E. Remaining / Incomplete Milestones

- `BACKPORT_STATUS.md` §Next Action (lines 407–411): confirm round-4 ghost icons; then Known Problems / untested items; user decides next feature.
- §Current Feature (lines 46–47): "Still untested: knapsack GUI persistence + death drops, potion-offset alignment, smeltery/tool GUI regression."
- Severed content riding with future features (§Investigation, lines 72–100): keybinds, double-jump, goggles, belt, zoom; armor rendering/HUD hearts/tick handler; `toughRod` crafting recipe; `key.tarmor` keybind.
- Feature 1 only; all other 1.7.10 modules (achievements, armor abilities, mechworks, plugins, weaponry, etc.) not ported (NOT STATED as a structured list, but the module diff is in `§Source trees`, lines 29–31).

## F. Known Bugs

`BACKPORT_STATUS.md` §Known Problems (lines 388–402):
- "Armor-slot ghost icons: `getSlotTexture` override deployed, UNVERIFIED — first thing to confirm".
- "Blue-tint flash: blend/rescale leak closed in `DEV.2e4944d`, UNVERIFIED ... no explicit blue-flash confirmation, so it stays open."
- "Knapsack tab needs reopen after equipping: faithful 1.7.10 behavior".
- "Knapsack has no crafting recipe (needs unported `toughRod`; creative only). `key.tarmor` keybind not ported".
- "Still untested: knapsack GUI persistence + death drops; potion-offset alignment; smeltery/tool GUI regression."

## G. Previously Solved Problems

`BACKPORT_STATUS.md` §Testing:
- Round 1 (lines 369–383): knapsack model/icon/huge-hand single root cause (`super.preInit()`), player position (removed 1.7.10 yOffset translate), blue-tint guard.
- Round 2 (lines 339–357): knapsack model FIXED, player position FIXED; blue tint root cause diagnosed.
- Round 4 (lines 307–317): armor-slot ghost icons; root cause "`SlotArmorCopy` dropped the 1.7.10 `getBackgroundIconIndex` override under a WRONG backport note" — fixed by `getSlotTexture` mirroring `ContainerPlayer$1`.
- Build errors fixed via adaptations (`§Investigation` "Adaptations", lines 128–177).

## H. Unresolved Technical Questions / Assumptions / Risks

- `BACKPORT_STATUS.md` §Known Problems (lines 388–402): unverified ghost icons; unverified blue-flash fix; knapsack reopen behavior; missing recipe/keybind.
- §Testing Round 3 (lines 319–337) GL-state-caching risk: "1.8.9 caches GL state in `GlStateManager` ... Raw calls desync the cache so later vanilla calls are skipped".
- §Project (lines 12–13): deployment path is user environment, "do NOT delete/overwrite unrelated mods there".
- §Git (lines 271–275): tokens were used via one-time header and remain in `~/.local/share/opencode/opencode.db` (stated harmless once revoked).
- §Investigation (lines 82–85) TPlayerHandler severing and dead/unportable APIs (`myEntitySize`/`EnumEntitySize`/`boundingBox` gone in 1.8.9).

## I. Architecture Decisions

- **No recreations; port every used 1.7.10 API whole** (`BACKPORT_STATUS.md` §Current Feature, lines 40–42; §Investigation, lines 66–67).
- **Sever** only where unported content blocks compilation (user-approved per point) (`§Current Feature`, lines 41–42).
- **Mantle embedded as source** (no Maven dependency), single `@Mod`-per-class load from one jar (`§Mantle embedding`, lines 202–224).
- **Pulsar architecture** for the armor module: `@SidedProxy ArmorProxyClient/Common` in the TinkerArmor pulse; GUI IDs 100/101/102; `TConstructAPI.PROP_NAME` assigned in pulse init (`§Investigation`, lines 121–124).
- **Fallthrough GUI handler**: unmapped IDs fall through to Mantle's TE-forwarding handler, "REQUIRED so existing 1.8.9 TE GUIs keep working" (`§Investigation`, line 169–171).
- **Build env:** ForgeGradle 2.1-SNAPSHOT, Gradle wrapper 2.7, JDK 8 Temurin (`§Project`, lines 9–11; `§Build`, lines 296–297).

## J. Testing Procedures and Results

`BACKPORT_STATUS.md` §Testing (lines 305–386) documents rounds 1–4, each with root cause + fix + verification status; and `§Build` (lines 286–295). Results summary:
- Round 1: 5 symptoms; fixes in `DEV.35f6634`; some UNVERIFIED (lines 362–386).
- Round 2: model + position FIXED (line 339); blue tint UNVERIFIED (line 352).
- Round 3: brightening VERIFIED fixed (line 336).
- Round 4: ghost-icon fix "UNVERIFIED — user to confirm" (line 316).
- Build: `JAR: TinkersConstruct-1.8.9/build/libs/TConstruct-1.8.9-2.2.1.DEV.5cb9d67.jar` (line 290); one subsequent compile error fixed (line 294).
- Retest checklist (lines 358–360, 384–386, 401–402).

## K. Reusable Technical Knowledge

- **General MC 1.8.9:**
  - `IInventory` extends `IWorldNameable`; `getStackInSlotOnClosing`→`removeStackFromSlot`; `open/closeInventory(EntityPlayer)`; `getInventoryName`→`getName`; add `getDisplayName` (`BACKPORT_STATUS.md` §Investigation, lines 134–138).
  - Slot background: `getSlotTexture` returning `ItemArmor.EMPTY_SLOT_NAMES[armorType]`, mirroring `ContainerPlayer$1`; `GuiContainer.drawSlot` draws it when empty (lines 143–147, 309–316).
  - `new RenderItem()`→`mc.getRenderItem()`; `mc.fontRenderer`→`mc.fontRendererObj` (lines 141–142).
  - GL must go through `GlStateManager` (never raw `GL11`/`GL12`) because 1.8.9 caches GL state (lines 150–164).
  - `drawPlayerOnGui` needs `setRenderShadow(false/true)` + `prevRotationYawHead` save/restore; `RenderManager.instance`→`getRenderManager`; `playerViewY`→`setPlayerViewY`; `yOffset`→`getEyeHeight` (lines 148–149, 162–164).
  - `InventoryEffectRenderer.updateActivePotionEffects` shifts `guiLeft` by exactly +60 with potions active (lines 174–177).
  - Item model registration: `registerItemModels()` via `ModelLoader`, "inventory" variant, JSON carries texture (lines 130–132).
  - `setMaxDurability`→`setMaxDamage` (line 130).
- **General Forge:** Pulsar architecture / pulse registration; `@SidedProxy`; `mcmod.info` multi-entry array (lines 121–124, 208–210).
- **Version-specific (1.7.10→1.8.9):** `func_146097_a(stack,true,false)`→`dropItem(...)`; `getCommandSenderName()`→`getName()` (lines 139–140). Old 1.7.10 `getBackgroundIconIndex`/`func_94602_b` removed (lines 143–147).
- **Mod-specific:** TCon asset domain `tinker`→`tconstruct` but knapsack item texture keeps `tinker` domain (lines 165–167); `item.tconstruct.storage.knapsack.name` (1.7.10) vs `item.tconstruct.knapsack.knapsack.name` (1.8.9) (lines 115–118).

## L. Duplicate Information

- Mantle embedding is described in `BACKPORT_STATUS.md` §Mantle embedding (lines 202–224), §Build (lines 280–285), §Files Changed (lines 243–248), and §Git (lines 263–267).
- `changelog.txt` in `TinkersConstruct-1.7.10\` and `TinkersConstruct-1.8.9\` are byte-identical 29-line prose (same "New Smeltery stuff" list).
- `TinkersConstruct-1.7.10\README.md` and `TinkersConstruct-1.8.9\README.md` share most boilerplate (IMC/build/issue/license sections).
- The build/JDK/`gradlew build` facts appear in §Project (lines 10–11) and §Build (lines 296–297).

## M. Repeated Mistakes

- **Recreation attempt reverted:** `BACKPORT_STATUS.md` §Investigation Feature 1 (lines 66–67): "First attempt (recreated approach) was fully reverted on user correction — no recreations".
- **Wrong "no 1.8 equivalent" note:** §Testing Round 4 (lines 309–313): "`SlotArmorCopy` dropped the 1.7.10 `getBackgroundIconIndex` override under a WRONG backport note ('no 1.8 equivalent')".
- **Missing `super` call:** §Testing Round 1 (lines 370–375): "`ArmorProxyClient.preInit()` overrode `CommonProxy.preInit()` without `super`".
- **Raw GL copied from 1.7.10:** §Testing Round 3 (lines 322–328): "our ported `drawPlayerOnGui` used raw `GL11`/`OpenGlHelper` calls copied from 1.7.10".
- **GL leak repeated across files:** §Testing Round 2 (lines 346–351) and Round 3 (lines 331–334): the blend/rescale leak class occurred in `AbstractTab` as well as the armor GUI.

## N. Repeated Solutions

- Full `GlStateManager` conversion applied repeatedly (`BACKPORT_STATUS.md` §Testing Round 3, line 334: "all three ported files converted 1:1 to `GlStateManager`").
- Mirroring vanilla 1.8.9 exactly (`ContainerPlayer$1` for slots, `GuiInventory.drawEntityOnScreen` for player rendering) (`§Testing` R3 line 321–328, R4 line 314–316).
- Reusing Mantle's `NetworkWrapper`/`AbstractPacket(Threadsafe)`/`GuiHandler` (`§Investigation`, lines 125–126).
- Keeping 1.7.10 behavior faithful rather than "fixing" it (knapsack reopen, `getPotionOffset` verbatim) (lines 172–177, 353–357).

## O. Unverified Assumptions

- Round-4 ghost icons: "UNVERIFIED — user to confirm" (`BACKPORT_STATUS.md` §Testing, line 316).
- Blue-tint flash: "UNVERIFIED" (`§Testing`, line 352; `§Known Problems`, lines 393–396).
- Round-1 lighting guard: "NOT yet verified — user to confirm" (line 383).
- §Investigation (lines 83–85): "updateSize/setEntitySize omitted (dead in 1.7.10: no callers, commented body; unportable...)" — an inference about dead code.
- §Investigation (line 328–329) module review advisory: "**review**: they reference `SimpleServiceLocator.IC2Proxy`... strip the IC2 calls ... or drop if it is EU-only" (this appears in the LP doc; not TCon).

## P. Contradictory Statements

1. **Feature status vs "In Progress"/"Investigation":**
   - `BACKPORT_STATUS.md` §In Progress (lines 53–55): "Startup/baseline only. No code modified. No feature work started."
   - versus §Current Feature (line 43): "Status: implemented, compiled, deployed."
   - versus §Investigation (lines 59–64): "Baseline only (first session) ... No feature investigation yet." but then immediately documents "Feature 1 ... status: IMPLEMENTED".
   - versus §Completed Features (line 51): "**(none — first feature in test)**".
   - The "In Progress"/"Investigation baseline" text and the "implemented/deployed" text are mutually inconsistent within the same file (`BACKPORT_STATUS.md`). Not resolved.
2. **Mantle Maven dependency:** §Investigation (lines 192–200): "Local Maven (required wiring ...)" and "TCon `build.gradle` lists `mavenLocal()` FIRST so the backport wins over remote upstream." — versus same paragraph (line 199) and §Mantle embedding (lines 204–221): "SUPERSEDED ... the Mantle Maven dependency is removed; TCon builds standalone." Both in `BACKPORT_STATUS.md`. Not resolved.
3. **Mantle tree existence:** §Source trees (lines 17–22) lists `Mantle-1.7.10\` (89 java) and marks `Mantle-1.8.9\` as "**DELETED**"; but §Files Changed (lines 234–248) reports edits to "Mantle-1.8.9: `src/.../CraftingItem.java` (new), `build.gradle`" — i.e., the deleted tree is still cited as edited. Both in `BACKPORT_STATUS.md`. Not resolved.

## Q. Outdated / Deprecated Docs

- `TinkersConstruct-1.7.10\README.md` line 1–3 is explicitly outdated by design: "The current 1.7.10 version ... is the final one for this iteration. Only major bugs will be fixed. The rework is aimed at 1.8".
- `TinkersConstruct-1.8.9\CONTRIBUTING.md` lines 16–18 frames 1.8 as ongoing ("1.8 and onward is a long term project"); not a status source.
- `BACKPORT_STATUS.md` §In Progress / §Investigation "baseline only" text is stale relative to the same file's later status sections (see P1).
- `BACKPORT_STATUS.md` §Investigation local-Maven wiring is superseded by §Mantle embedding ("SUPERSEDED", line 199).
- The reference READMEs (`Mantle-1.7.10`, `TinkersConstruct-1.7.10`) describe Ant/gradlew setup for the old MC line, not the target.

---

# PROJECT 3 — AE1 (Applied Energistics 1, 1.6.4 → 1.7.10)

## A. Document Inventory Table

| Path (relative to `minecraft mods`) | Purpose / type | Size | Notes |
|---|---|---|---|
| `ae1\port-1.7.10\PORTING\FEATURE_LEDGER.md` | Per-class inventory ledger | 73,521 B / 610 lines | 547 class rows + resource rows; Summary table; strategy/status per row. |
| `ae1\port-1.7.10\PORTING\API_DELTA.md` | Verified API delta tables | 7,743 B / 106 lines | Sections A–J (registration, world, icons, TE, networking, events, config, unmapped token, absent systems, per-slice sweep). |
| `ae1\port-1.7.10\PORTING\ARCHITECTURE.md` | Source + target architecture | 6,753 B / 104 lines | Package map, 1.7.10 adaptation decisions, build architecture. |
| `ae1\port-1.7.10\PORTING\ASSUMPTIONS.md` | Inferred assumptions | 4,535 B / 55 lines | Mission parameters, toolchain, behavioural assumptions. |
| `ae1\port-1.7.10\PORTING\DEPENDENCIES.md` | Hard/optional dependency inventory | 3,241 B / 43 lines | ~15 optional mods; packaging + compatibility contract. |
| `ae1\port-1.7.10\PORTING\FINAL_REPORT.md` | Draft final report | 2,139 B / 44 lines | Marked "draft"; parity table; evidence index; blockers. |
| `ae1\port-1.7.10\PORTING\PORTING_LOG.md` | Chronological work log | 8,790 B / 134 lines | Phase 0, slice 2, slice 3, client fixes 3-1/3-2/3-3, decisions owned by user. |
| `ae1\port-1.7.10\PORTING\PORTING_STATUS.md` | Short status | 963 B / 22 lines | Completed / In progress / Blocked / Not started / Known bugs. |
| `ae1\port-1.7.10\PORTING\PORT_PLAN.md` | 9-slice plan | 5,600 B / 88 lines | Scope/risk/acceptance per slice; ordering rule. |
| `ae1\port-1.7.10\PORTING\RENDERING.md` | Rendering strategy | 3,994 B / 56 lines | Legacy pipeline decisions; verification table. |
| `ae1\port-1.7.10\PORTING\STATE.md` | State / phase gate | 6,197 B / 93 lines | Phase gate table; Phase 0 evidence; slice 2/3 state; next action; blockers. |
| `ae1\port-1.7.10\PORTING\TEST_MATRIX.md` | Test methods + per area matrix | 6,710 B / 85 lines | Methods M-*; feature-area matrix; slice 1/2/3 status; client checklist. |
| `ae1\port-1.7.10\PORTING\evidence\*.txt` | Evidence (30 files) | — | See sub-table below. |
| `ae1\port-1.7.10\reference\reports\deobf_report.txt` | Deobfuscation report | 330 B | Duplicate of `evidence\phase0_deobf.txt`. |

Evidence files:
| Path (relative to `minecraft mods`) | Purpose | Size |
|---|---|---|
| `...\evidence\phase0_artifact.txt` | Slice-1 artifact hashes | 438 B |
| `...\evidence\phase0_build.txt` | Offline build log | 3,618 B |
| `...\evidence\phase0_deobf.txt` | Deobf report | 810 B |
| `...\evidence\phase0_server.txt` | Server run summary | 74 B |
| `...\evidence\phase0_smoke_run.txt` | Smoke narrative | 792 B |
| `...\evidence\slice2_build1..5.txt` | Slice-2 build logs | 5,860 / 53,710 / 24,362 / 4,806 / 4,148 B |
| `...\evidence\slice2_artifact.txt` | Slice-2 artifact | 384 B |
| `...\evidence\slice2_assetlint.txt` | Asset lint | 76 B |
| `...\evidence\slice3_build1.txt` | Slice-3 build log | 4,148 B |
| `...\evidence\slice3_artifact.txt` | Slice-3 artifact | 285 B |
| `...\evidence\clientfix3-2_build.txt`, `clientfix3-3_build.txt` | Post-fix build logs | 4,148 B each |
| `...\evidence\smoke-20261204-*.txt` | Server smoke PASS/FAIL reports | 486–692 B each |
| `...\evidence\smoke_debug.txt` | PowerShell debug trace of smoke-test script | 77,094 B |

Excluded as noise (listed, not audited):
- MCP/fernflower tooling docs: `ae1\mcp 1.6.4\docs\README-MCP.TXT` (18,372 B), `README-FF.txt` (2,743 B), `README-ECLIPSE.txt` (338 B), `README-LINUX` (394 B), `README-OSX` (322 B), `docs\fernflower\readme.txt` (4,443 B), `docs\fernflower\license_en.txt` (1,892 B). Purely tooling.
- License: `ae1\mcp 1.6.4\LICENSE.txt` (1,050 B); `reference\1.7.10-src\lgpl-3.0.txt` (7,650 B).
- Vanilla resource prose: `reference\1.7.10-src\assets\minecraft\texts\credits.txt` (1,450 B), `end.txt` (8,913 B), `splashes.txt` (6,221 B).
- `run-server\eula.txt` (11 B).

## B. Project Facts

- **Name:** Applied Energistics 1 (AE1) — `ae1\port-1.7.10\PORTING\STATE.md`, title: "STATE - Applied Energistics 1 (1.6.4 / rv14.finale3) -> 1.7.10".
- **Original MC version:** MC 1.6.4 (source jar reports `rv14.finale3`; `mcmod.info` stale at 1.6.2) — `ASSUMPTIONS.md` §Mission parameters (line 13): "SOURCE_VERSION (A) | **1.6.4** (jar reports `rv14.finale3`, `mcmod.info` says `1.6.2`)".
- **Target MC version:** MC 1.7.10 / Forge 10.13.4.1614 / MCP `stable_12` / JDK 8 — `ASSUMPTIONS.md` (line 16): "TARGET | Minecraft 1.7.10, Forge 10.13.4.1614, MCP `stable_12`, JDK 8 | user instruction".
- **Upstream source version:** a decompiled 1.6.4 jar tree, 547 Java files — `ASSUMPTIONS.md` (line 15): "SOURCE_LOCATION | `...\ae1\ae1 decompiled` | **compiled-jar decompilation only**; no original sources."; `PORTING_LOG.md` (lines 7–17): "547 Java files ... 7,511 SRG token replacements".
- **STATUS (per document, exact quotes):**
  - `PORTING_STATUS.md` §Completed (lines 3–9): "Phase 0 source baseline, deobfuscation, local toolchain, offline scaffold. Phase 1 ledger: 547 classes + 5 resource groups. Phase 2 verified delta set for slices 1-3. Slice 1 code: `@Mod`, proxies, `mcmod.info`, assets, build. Repeatable dedicated-server smoke script."
  - `PORTING_STATUS.md` §In progress (lines 11–14): "Phase 0 dedicated smoke evidence (two runs, same world). Phase 4 slice 1 client handoff."
  - `PORTING_STATUS.md` §Not started (lines 21–25): "Slices 2-9 (registries/gameplay/storage/GUIs/crafting/spatial/recipes). Client verification of any slice. Final packaging/report."
  - `PORTING_STATUS.md` §Known bugs (line 29): "None yet in the port; the scaffold has no gameplay behaviour."
  - `FINAL_REPORT.md` status (lines 3–4): "> Status: **draft**. This file is completed only after all P0/P1 server rows pass and the user has verified the client rows."
  - `STATE.md` §Phase gate table (lines 10–14): Phase 0 "**PASSED**"; Phase 1 "**PASSED**"; Phase 2 "**IN PROGRESS**"; Phase 3 "**PASSED (draft final)**"; Phase 4 "**IN PROGRESS**"; Phase 5–7 "not started".
  - `STATE.md` §Slice 3 (lines 77–92): "Slice 3 (deployed, server-verified)"; `FINAL_REPORT.md` parity (lines 17–29): several rows "PORTED / SERVER-VERIFIED", "REDUCED PORT / SERVER-VERIFIED", most others "NOT STARTED".

## C. Implemented Subsystems

- **Slice 1 scaffold:** `@Mod`, proxies, `mcmod.info`, assets, config surface (SCAFFOLD ONLY), build (`PORTING_STATUS.md` §Completed; `FINAL_REPORT.md` parity line 17–18).
- **Slice 2:** multi-block framework + metadata order, quartz ore/block/glass/lamp/pillar/chiseled, materials item (33 metas) (`FINAL_REPORT.md` lines 19–21; `STATE.md` lines 56–76).
- **Slice 3:** reduced ME grid, cables, controller, power (`STATE.md` lines 77–92; `PORTING_LOG.md` lines 81–99).
- Class-level counts: ledger `SERVER-VERIFIED` = 43 of 547 (mechanical count of the ledger status column); `NOT-STARTED` = 504.

## D. Completed Milestones

- Phase 0 preflight PASSED (license flagged; offline toolchain; build green; release jar inspected; deobf baseline; dedicated smoke PASS 2 runs) — `STATE.md` (line 10).
- Phase 1 inventory PASSED (all 547 classes + 5 resource groups assigned) — `STATE.md` (line 11).
- Phase 3 plan PASSED (draft final, 9 slices) — `STATE.md` (line 13).
- Slice 1 scaffold built + deployed; slice 2 code-complete and SERVER-VERIFIED; slice 3 deployed, server-verified (`STATE.md` lines 14, 56–92).
- Deobfuscation completed: 547 files, 7,511 replacements (`PORTING_LOG.md` lines 11–16; `evidence\phase0_deobf.txt`).

## E. Remaining / Incomplete Milestones

- Phase 2 delta analysis IN PROGRESS; Phase 4 IN PROGRESS; Phases 5–7 not started (`STATE.md` lines 12–17).
- Slices 4–9 not started (`PORT_PLAN.md` lines 55–123; `FINAL_REPORT.md` lines 24–28).
- Client verification of every slice (`STATE.md` line 105: "**Client verification** is user-driven by design").
- Optional integrations STUBBED/deferred (`FINAL_REPORT.md` line 29; `DEPENDENCIES.md`).
- Final packaging/report (`PORTING_STATUS.md` lines 24–25).

## F. Known Bugs

- `PORTING_STATUS.md` §Known bugs (line 29): "None yet in the port; the scaffold has no gameplay behaviour."
- `STATE.md` §Known slice-2 rendering deviations (lines 72–75): "quartz glass uses the legacy transparent cube instead of the source's frame renderer; pillar UV rotation is not yet applied; matrix-frame special renderer is not yet added."
- Three client/server crashes recorded and fixed (see G): render recursion, cable faces/connections/hit box, chunk-load stack overflow (`PORTING_LOG.md` lines 101–147).
- Open items `STATE.md` §Blockers (lines 101–110): legal/private-use; client verification user-driven; `mcmod.info` version mismatch; optional integrations stubbed.

## G. Previously Solved Problems

`PORTING_LOG.md`:
- Client crash 3-1 (lines 101–111): `StackOverflowError: Rendering item`; `renderInventoryBlock`→`renderBlockAsItem` recursion; fixed with manual `Tessellator` box.
- Client fix 3-2 (lines 113–131): controller see-through (forced `renderAllFaces`); cable connections stale (live compute); hit box (override `setBlockBoundsBasedOnState`/`getSelectedBoundingBoxFromPool`).
- Client fix 3-3 (lines 133–147): `StackOverflowError` in server tick loop; `TileCableBase.validate()` probing unloaded chunks; guard with `ChunkProvider.chunkExists` + lazy rebuild.
- Smoke harness noise fixed: `PORTING_LOG.md` (lines 46–47): Forge offline version-check `JsonSyntaxException` excluded by prefix; early smoke FAILs traced to exit-code/log checks (`evidence\smoke-20261204-155202.txt` …).
- Quartz placement test failures resolved: `evidence\smoke-20261204-163404.txt`/`163447.txt` FAIL → later PASS (`evidence\smoke-20261204-164108.txt`).

## H. Unresolved Technical Questions / Assumptions / Risks

- `STATE.md` §Blockers (lines 101–110): legal confirmation; client verification; `mcmod.info` stale `1.6.2`; optional integration APIs.
- `PORTING_LOG.md` §Decisions still owned by the user (lines 149–155): license; which optional integrations to restore; whether a 1.6.4 world save must load; whether obsolete numeric-ID config keys should be removed or kept inert.
- `ASSUMPTIONS.md` §Toolchain (lines 27–40): local Gradle cache assumed prepared; two compile-only artifacts substituted (`jsr305:1.3.9`→3.0.2; `authlib:1.5.16`→1.5.21); `--offline` still triggers one 404 for `1.7.10.json`.
- `ASSUMPTIONS.md` §Behavioural (lines 44–62): one unmapped token `field_82253_i`; `mcmod.info` version stale; numeric config keys inert; integrations stubbed; the existing 1.8.9 AE project is "a **previous port of a different source (1.5.2) to 1.8.9** ... not authoritative".
- `ARCHITECTURE.md` §World/storage dimension (lines 104–110): "These are H-risk and are deferred to the spatial-storage slice."
- `RENDERING.md` §Verification (lines 63–70): most checks pending/WAITING-USER.
- Test-method evidence referenced but not present (risk to traceability): `TEST_MATRIX.md` §Methods references `evidence/artifact_*.txt`, `evidence/*_registry.txt`, `evidence/*_world.txt`, `evidence/*_nbt.txt`, `evidence/*_behaviour.txt`, `evidence/*_packets.txt`, `evidence/*_logaudit.txt`, `evidence/slice2_smoke.txt`, `evidence/slice3_smoke.txt`, `evidence/client_*`; `TEST_MATRIX.md` §Slice 2/3 cells cite `evidence/slice2_smoke.txt` and `evidence/slice3_smoke.txt`, and `FINAL_REPORT.md` (line 42) cites `evidence/slice2_smoke.txt`. None of those exact files exist in `evidence\` (the directory listing shows only `phase0_*`, `slice2_artifact/assetlint/build1-5`, `slice3_artifact/build1`, `clientfix3-2/3-3`, `smoke-*`, `smoke_debug`). The closest matches are `smoke-20261204-164108.txt` (slice-2 PASS) and `smoke-20261204-165756.txt` (slice-3 PASS).

## I. Architecture Decisions

- Keep `appeng.*` packages, class names, TE registry strings, NBT keys, config keys, unlocalized names, and the `AE` channel; renames only when forced, each logged (`ARCHITECTURE.md` §Package/source identity, lines 112–117).
- Preserve the sub-block-per-metadata model (`AppEngMultiBlock`/`AppEngSubBlock`); register via `GameRegistry.registerBlock(block, ItemBlock.class, name)` (`ARCHITECTURE.md` lines 36–44).
- Legacy rendering pipeline only; no JSON blockstate/models (`ARCHITECTURE.md` lines 55–56; `RENDERING.md` lines 19–20).
- Networking: `SimpleNetworkWrapper` with a tick-drained server queue because no `MinecraftServer.addScheduledTask` exists in 1.7.10 (`ARCHITECTURE.md` lines 71–84; `API_DELTA.md` §E lines 78–85; `PORTING_LOG.md` D002 line 54).
- Coremod/optional integrations: prefer local stubs + `Loader.isModLoaded`; ASM "retained only if a verified 1.7.10 `IClassTransformer` path is required" (`ARCHITECTURE.md` lines 94–102).
- Config numeric IDs become inert (`ARCHITECTURE.md` lines 30–34; `PORTING_LOG.md` D001 line 53).
- Vertical slices; "No slice starts until the previous slice's server-testable acceptance passes" (`PORT_PLAN.md` lines 125–129).

## J. Testing Procedures and Results

- Methods defined in `TEST_MATRIX.md` §Methods (lines 9–21): M-BUILD, M-ART, M-SMOKE, M-REG, M-WORLD, M-NBT, M-BEHAV, M-PACKET, M-LOG, M-ASSET, M-CLIENT.
- Separation rule (`TEST_MATRIX.md` line 3): "A server test never implies a client pass."
- Results (evidence files):
  - Slice-1 smoke: initially FAIL (`smoke-20261204-155202.txt`, `155836.txt`, `160130.txt`) then PASS (`smoke-20261204-160313.txt`, failures 0).
  - Slice-2: `slice2_artifact.txt` classes=38, sha `d0a1faa7...`; `slice2_assetlint.txt` "asset checks: 239 / ASSET LINT: PASS"; smoke PASS `smoke-20261204-164108.txt` (sha `d0a1faa7...`).
  - Slice-3: `slice3_artifact.txt` classes=54, sha `d229f08f...`; smoke PASS `smoke-20261204-165756.txt` (sha `d229f08f...`, failures 0).
  - Post-fix smoke PASS `smoke-20261204-170402.txt` (sha `d56e03a7...`).
  - Build logs show `BUILD SUCCESSFUL` and the recurring ForgeGradle 404 (`phase0_build.txt`, `slice2_build5.txt`, `slice3_build1.txt`).
- Client tests: `WAITING-USER` throughout (`TEST_MATRIX.md` §Client-only checklist, lines 91–99).

## K. Reusable Technical Knowledge

- **General MC 1.7.10 (from `API_DELTA.md` §A–G):**
  - `Block(Material)`/`Item()` (no id ctors); `Block.blocksList[]`→`Block.blockRegistry`; `Item.itemsList[]`→`Item.itemRegistry` (§A).
  - `world.getBlockId`→`world.getBlock`; `getBlockTileEntity`→`getTileEntity`; `setBlock` takes `Block` (§B).
  - `Icon`→`IIcon`; `IconRegister`→`IIconRegister`; `registerIcons` name unchanged; no JSON model pipeline (§C).
  - `IInventory.getInvName`→`getInventoryName`; `isInvNameLocalized`→`hasCustomInventoryName`; `onInventoryChanged`→`markDirty`; `ISidedInventory.getAccessibleSlotsFromSide`→`getSlotsForFace` (§D).
  - `@NetworkMod`/`IPacketHandler`/`Packet250CustomPayload`/`PacketDispatcher` removed → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`; handler runs on Netty thread; no server `addScheduledTask` → tick-drained queue (§E).
  - Tick registration bus split: `FMLCommonHandler.instance().bus()` for `TickEvent`, `MinecraftForge.EVENT_BUS` for world events (§F).
  - `Configuration.getItem/getBlock` removed → `get(category,key,default)`; `WorldGenMinable` ctor now `(Block,int,int,Block)` (§G).
  - Systems that must NOT be invented in 1.7.10: `BlockPos`, `EnumFacing`, `IBlockState`, `IProperty`, `ITickable`, `EnumHand`, JSON blockstates/models, capability handlers (§I).
- **General Forge:** `GameRegistry.registerBlock/registerTileEntity`; `MinecraftForge.setBlockHarvestLevel`; `FMLCorePlugin` manifest (`API_DELTA.md` §A; `ASSUMPTIONS.md` line 14).
- **Version-specific (1.6.4→1.7.10):** the full mechanical mapping in `API_DELTA.md`; `field_82253_i`→`field_146123_n`/`hovered` (§H).
- **Mod-specific (AE1):** four multi-blocks (`blockMulti`, `blockMulti2`, `blockMulti3`, `blockWorld`) with metadata 0–15 (`ARCHITECTURE.md` lines 22–26); asset namespace `appeng` although mod ID is `AppliedEnergistics` (`RENDERING.md` lines 24–26); exact `blockWorld` order 0–9 (`STATE.md` lines 60–62); `blockMultiA` 16-slot order (`PORTING_LOG.md` lines 85–88); controller buffer 10000 ME, drain `6 + cables/16` (`STATE.md` line 83).

## L. Duplicate Information

- `evidence\phase0_deobf.txt` and `reference\reports\deobf_report.txt` contain the same deobfuscation report (byte-similar).
- Networking semantics stated four times: `ARCHITECTURE.md` (lines 71–84), `API_DELTA.md` §E (lines 78–85), `PORTING_LOG.md` D002 (line 54), `PORT_PLAN.md` slice 5 (lines 67–77).
- Slice 2/3 status restated in `STATE.md`, `TEST_MATRIX.md`, `PORTING_LOG.md`, `FINAL_REPORT.md`, and `PORTING_STATUS.md`.
- The metadata orders are duplicated between `STATE.md` and `PORTING_LOG.md`.
- Integration-stub policy restated in `ASSUMPTIONS.md` (lines 56–59), `DEPENDENCIES.md` (lines 36–39), `ARCHITECTURE.md` (lines 94–102), `PORTING_LOG.md` D004 (line 55), `STATE.md` (lines 108–110).

## M. Repeated Mistakes

- **Two separate `StackOverflowError` recursion bugs:** rendering recursion (`PORTING_LOG.md` fix 3-1, lines 101–111) and chunk-load recursion (`PORTING_LOG.md` fix 3-3, lines 133–147).
- **Repeated smoke failures on the same hook/log/exit checks:** `smoke-20261204-155202` (4 failures, "log has no unexplained errors (3 hit(s))"), `155836` (2), `160130` (4), then PASS `160313`.
- **Repeated quartz read-back failures:** `smoke-20261204-163317`, `163404`, `163447` all FAIL with the same four "quartz ... placed and read back" lines, then PASS `164108`.
- **Repeated evidence-reference drift:** the same non-existent evidence filenames are cited across `TEST_MATRIX.md` and `FINAL_REPORT.md` (see H).

## N. Repeated Solutions

- Manual `Tessellator` rendering to bypass `renderBlocks`/ISBRH recursion (`PORTING_LOG.md` 3-1).
- Guard neighbour chunk loads with `ChunkProvider.chunkExists` + lazy rebuild (`PORTING_LOG.md` 3-3).
- Live-compute cable connections rather than trusting persisted masks (`PORTING_LOG.md` 3-2).
- One central queued network dispatcher instead of per-packet ad-hoc scheduling (`ARCHITECTURE.md` lines 78–84).
- Reuse `local-maven/` mirror for offline builds (`ASSUMPTIONS.md` §Toolchain; `ARCHITECTURE.md` §Build).

## O. Unverified Assumptions

- All client behavior: `WAITING-USER` (`TEST_MATRIX.md` lines 25–55, 91–99).
- Most ledger rows: 504 of 547 `NOT-STARTED`; 43 `SERVER-VERIFIED` (computed from `FEATURE_LEDGER.md` status column).
- `ASSUMPTIONS.md` §Mission parameters (line 22): confirm exhaustive list; `SAVE COMPAT` "a raw 1.6.4 world is **not** promised to load ... No 1.6.4 test world is available."
- `ASSUMPTIONS.md` (line 10): "Anything not stated by the user was inferred from the repository and is recorded here."
- `STATE.md` line 106–107: "`mcmod.info` says `1.6.2` while the code is 1.6.4-era" — inferred target.
- The two substituted compile-only artifacts (`jsr305`, `authlib`) are assumed API-compatible (`ASSUMPTIONS.md` lines 33–37).

## P. Contradictory Statements

1. **Slice 2–9 status:**
   - `PORTING_STATUS.md` §Not started (lines 23–24): "Slices 2-9 (registries/gameplay/storage/GUIs/crafting/spatial/recipes)."
   - versus `STATE.md` §Slice 3 (line 77): "Slice 3 (deployed, server-verified)" and §Phase gate (line 14): "slice 2 quartz/multi-block/items code-complete and SERVER-VERIFIED".
   - Both in the AE1 PORTING docs. Not resolved.
2. **Phase 0 smoke status:**
   - `PORTING_STATUS.md` §In progress (line 13): "Phase 0 dedicated smoke evidence (two runs, same world)."
   - versus `STATE.md` §Phase gate (line 10): Phase 0 "**PASSED** ... dedicated smoke PASS (2 runs, same world)".
   - Not resolved.
3. **Slice-3 artifact hash:**
   - `STATE.md` §Slice 3 (lines 89–92): "Artifact SHA-256 `d56e03a7...` after client crash fix 3-1 ... Prism copy hash matches."
   - versus `evidence\slice3_artifact.txt`: "sha256=d229f08fe576ec55dd8fb45af45e9b51a702b4bf2db6a5dbc40a7816d451bbf9" and `TEST_MATRIX.md` §Slice 3 (line 84) citing `evidence/slice3_build1.txt` for the slice-3 artifact.
   - versus `PORTING_LOG.md` §Slice 3 (line 99) SHA `d229f08f...`, then fix 3-1 SHA `d56e03a7...` (line 111), fix 3-2 SHA `af78fbe7...` (line 131), fix 3-3 SHA `88e7f8a4...` (line 147).
   - `STATE.md` labels `d56e03a7` as the slice-3 artifact whereas the slice-3 artifact evidence file records `d229f08f`. Not resolved.
4. **Slice-3 state completeness:**
   - `STATE.md` ends slice 3 at fix 3-1 (`d56e03a7`, line 90) and §Next action is "User client test of slice 3".
   - versus `PORTING_LOG.md` recording fixes 3-2 (`af78fbe7`) and 3-3 (`88e7f8a4`) after that artifact — suggesting `STATE.md` predates those fixes. Not resolved.
5. **Ledger summary vs per-row statuses:**
   - `FEATURE_LEDGER.md` §Summary (line 10): strategy counts `| 547 | 55 | 199 | 293 | 450 | 18 | 29 | 50 |` (port 450, adapt 18, reimplement 29, stub 50). Confirmed by column parse: port 450 / adapt 18 / reimplement 29 / stub 50.
   - Status column parse shows only `SERVER-VERIFIED` (43) and `NOT-STARTED` (504); **no row carries status `STUBBED`**, though 50 rows use strategy `stub`. The two columns are different axes, but the doc's own §Intro (lint `PORTING_STATUS.md`/`DEPENDENCIES.md`) describes integrations as "stubbed" — a terminology collision. Reported, not resolved.
6. **`PORTING_STATUS.md` §Known bugs (line 29):** "None yet in the port; the scaffold has no gameplay behaviour." — versus — `PORTING_LOG.md` recording multiple client/server crashes and fixes (sections 3-1/3-2/3-3). Both are in AE1 docs. Not resolved.

## Q. Outdated / Deprecated Docs

- `PORTING_STATUS.md` appears stale relative to `STATE.md`/`PORTING_LOG.md` (it lists slices 2–9 as "not started" and Phase 0 smoke as "in progress"). Not resolved (see P1/P2).
- `STATE.md` §Slice 3 appears to predate fixes 3-2/3-3 (see P3/P4).
- `FINAL_REPORT.md` is explicitly "draft" (line 3) and not final.
- `TEST_MATRIX.md` "Per-slice sweep status" in `API_DELTA.md` §J (lines 127–134) still marks slices 2 and 3 "NOT STARTED" while `STATE.md`/`TEST_MATRIX.md` §Slice 2/3 report them PASS/SERVER-VERIFIED — the `API_DELTA.md` §J table is out of date.
- `ASSUMPTIONS.md` (lines 60–62) marks the separate `AE-1.8.9` project as "a previous port of a different source (1.5.2) to 1.8.9" and non-authoritative — i.e., that tree's docs are out of scope/outdated for this port.
- `mcmod.info` version metadata is stale (`1.6.2`) per `STATE.md` (lines 106–107).

---

## Executive Summary

1. Three unrelated porting efforts were audited: LP (1.5.2→1.8.9), Tinkers' Construct+Mantle (1.7.10→1.8.9), and AE1 (1.6.4→1.7.10). Only the latter two are in a 1.8.9-relevant/hosted context; the Tinkers project is the only one targeting 1.8.9 with implementation.
2. **Logistics Pipes: documentation only — a plan + verification matrix; no implementation artifacts or status.** 27 API claims verified (`LP_1.8.9_VERIFICATION_MATRIX.md` §A), all integrations decided dropped, ASM coremod to be removed, slices L0–L9 proposed but not done.
3. **Tinkers' Construct: one feature (Additional inventory tab) is implemented, built, deployed and partly user-verified**; §Current Feature says "implemented, compiled, deployed" while §Completed Features says "(none)". Round-4 armor-slot ghost icons and the blue-tint flash remain UNVERIFIED.
4. **AE1: Phases 0/1/3 passed, Phase 2/4 in progress; slices 1–3 built and SERVER-VERIFIED; client verification entirely WAITING-USER.** Ledger: 43/547 rows SERVER-VERIFIED, 504 NOT-STARTED.
5. All three docs stress a "verify against source, never assume" discipline (LP matrix, AE1 `API_DELTA.md`/`ASSUMPTIONS.md`).
6. Contradictions are pervasive and left unresolved: Tinkers `BACKPORT_STATUS.md` self-contradicts on feature status and on whether Mantle is Maven-based or embedded; AE1 `PORTING_STATUS.md` contradicts `STATE.md` on slice/phase status and slice-3 hashes.
7. AE1 `TEST_MATRIX.md` and `FINAL_REPORT.md` cite evidence files (`slice2_smoke.txt`, `slice3_smoke.txt`, `artifact_*.txt`, `*_registry/nbt/behaviour/packets/logaudit/world.txt`, `client_*`) that do not exist in `PORTING\evidence\`.
8. Recurring transferable lessons: `GlStateManager` caching is a hard requirement in 1.8.9; 1.7.10 legacy rendering/network APIs differ fundamentally (no `addScheduledTask`); integration stubbing via local stubs + `isModLoaded`.
9. Repeated failures worth generalizing: ISBRH/render recursion (fixed with manual `Tessellator`), chunk-load recursion (fixed with `chunkExists` guards), and targeted substitution of missing offline compile artifacts.
10. Reusable, well-cited knowledge clusters in `LP_1.8.9_VERIFICATION_MATRIX.md` (1.8.9 API truth) and `API_DELTA.md` (1.6.4→1.7.10 mappings), but none of it should be assumed to transfer between mods without re-verification.
