# Thermal Expansion port documentation audit

Read-only audit of Thermal Expansion port documentation in two top-level locations:

- **Copy A — "classic"** (`thermal expansion classic\`): a port of **Thermal Expansion 2.4.6.0 /
  CoFH Core 1.5.2.5 (MC 1.5.2)** to MC 1.8.9.
- **Copy B — "archive"** (`archive\thermal series\`): a port of **Thermal Expansion
  1.7.10R4.1.5 (MC 1.7.10)** to MC 1.8.9.

They are **different upstream ports**, not (only) copies of each other. Findings below cite
exact paths and headings. Where a fact is absent, **NOT STATED** is written. Contradictions are
quoted but deliberately **not resolved**.

---

## A. Document Inventory Table

Sizes are bytes. Paths are relative to `minecraft mods\`.

### Copy A — `thermal expansion classic\` (1.5.2 → 1.8.9)

| Path | Purpose / type | Size | Notes |
| --- | --- | --- | --- |
| `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\API_DELTA.md` | 1.5.2→1.8.9 symbol delta tables | 10528 | §General, §Energy, §Fluids, §Events, §Open API work |
| `...\PORTING\ARCHITECTURE.md` | Architecture adaptations forced by 1.8.9 | 4318 | Package layout, registry, tiles, energy, net, fluids, rendering |
| `...\PORTING\ASSUMPTIONS.md` | Phase-0 mission parameters + legal gate | 4034 | MOD_NAME, versions, INFERRED marker |
| `...\PORTING\CLIENT_TEST.md` | User client test scripts, slices 3–6 | 14903 | All headings mark CLOSED |
| `...\PORTING\DEPENDENCIES.md` | Dependency table + notes | 2707 | BuildCraft API, CoFHCore, optional plugins |
| `...\PORTING\FEATURES.md` | Feature parity tracker table | 2681 | Status "from STATE.md" |
| `...\PORTING\FEATURE_LEDGER.md` | Full feature ledger (C01..C17, T01..T20, S1..S6) | 18131 | Statuses vary; Top 5 risks |
| `...\PORTING\HANDOFF.md` | Quick resume sheet | 9610 | "Last updated: 2026-11-30"; harness notes |
| `...\PORTING\PORTING_LOG.md` | Per-feature chronological log | 105165 | 1184 lines; §Slice 1..6 + fix passes |
| `...\PORTING\PORTING_STATUS.md` | Status roll-up | 3541 | §Completed / In progress / Blocked / Not started / Known bugs |
| `...\PORTING\PORT_PLAN.md` | Build plan + slices 1–6 + rules | 24087 | §Phase order .. §Rules |
| `...\PORTING\RENDERING.md` | Rendering adaptation record | 24605 | §Machine block .. §Model/asset gotchas |
| `...\PORTING\STATE.md` | "authoritative status" (per HANDOFF) | 18692 | "Last updated: 2026-11-20" |
| `...\PORTING\TEST_MATRIX.md` | Per-slice test matrix + evidence index | 22567 | §Phase 0, Slice 1..6 |
| `...\PORTING\evidence\mj_compat_smoke_summary.txt` | MJ interop assertion summary | 1038 | `MJ_COMPAT_PASS=True` |
| `...\evidence\mj_compat_smoke_commands.txt` | Exact command sequence | 840 | |
| `...\evidence\mj_compat_smoke_feedback.txt` | Command feedback lines | 610 | |
| `...\evidence\slice{1..6}_smoke_summary.txt` | Smoke assertion summaries | 493/572/934/959/1575/990 | slice6 `asserts_matched=7` |
| `...\evidence\slice{1..6}_smoke_commands.txt` | Exact command sequences | 408/522/1018/803/1798/954 | |

> Note: `HANDOFF.md` and `TEST_MATRIX.md` reference additional evidence files (`.ps1`, `.log`) that
> are **NOT present** in the `evidence\` directory (only the `.txt` summaries/commands were found).
> Cited but unverified in this audit.

### Copy B — `archive\thermal series\` (1.7.10 → 1.8.9)

| Path | Purpose / type | Size | Notes |
| --- | --- | --- | --- |
| `archive\thermal series\ARCHITECTURE.md` | 1.7.10 as-found + 1.8.9 Pulverizer as-built | 16258 | §13 as-built; §1–12 reference; PROPOSED markers |
| `archive\thermal series\DEPENDENCIES.md` | Dependency extraction record + decision log | 12324 | §1 inventory, §2 per-decision log |
| `archive\thermal series\FEATURES.md` | Feature inventory with status key | 10233 | `[x]` used but not in legend (legend defines `[ ]`,`[~]`,`[✓]`,`[!]`,`[?]`,`[-]`) |
| `archive\thermal series\PORTING_LOG.md` | Chronological work record | 156864 | 1971 lines; sessions 1–22 |
| `archive\thermal series\PORTING_STATUS.md` | Status roll-up | 24129 | §1..§16; "Last updated: 2026-10-24" |
| `archive\thermal series\RENDERING.md` | Special-rendering investigation record | 20707 | §R1..§R15 |
| `archive\thermal series\SESSION_HANDOFF.md` | Immediate continuation instructions | 16853 | "State 2026-10-24 (session 22)" |
| `archive\thermal series\ThermalExpansion-1.8.9\FIX_SUMMARY.md` | Client energy GUI sync fix record | 1669 | Issue/Root Cause/Fix/Verification |
| `archive\thermal series\ThermalExpansion-1.8.9\README.txt` | Upstream ForgeGradle install readme | 3028 | Boilerplate, not port-specific |
| `archive\thermal series\CoFHCore-1.7.10\README.md` | CoFH "Don't Be a Jerk" license text | 2751 | License/noise |
| `archive\thermal series\CoFHLib-1.7.10\README.md` | CoFHLib library blurb | 899 | Not port-specific |
| `archive\thermal series\ThermalFoundation-1.7.10\README.md` | CoFH license text | 2751 | License/noise |
| `archive\thermal series\ThermalExpansion-1.7.10\README.md` | CoFH license text | 2751 | License/noise |
| `archive\thermal series\RedstoneFlux-API-1.8-master\README.md` | RF API blurb | 572 | API notice |

### Excluded as noise (listed, not audited)

- **Licenses:** `CoFHCore-1.7.10\LICENSE - {ART,CODE}.txt`, `CoFHLib-1.7.10\LICENSE - LGPLv3.txt`,
  `ThermalExpansion-1.7.10\LICENSE - {ART,CODE}.txt`, `RedstoneFlux-API-1.8-master\LICENSE - LGPLv3.txt`,
  `ThermalExpansion-1.8.9\{LICENSE-fml.txt,MinecraftForge-License.txt,MinecraftForge-Credits.txt,
  CREDITS-fml.txt,Paulscode IBXM Library License.txt,Paulscode SoundSystem CodecIBXM License.txt}`.
- **Upstream Forge changelog:** `ThermalExpansion-1.8.9\forge-1.8.9-11.15.1.2318-1.8.9-changelog.txt` (585506).
- **Texture placeholder `.txt`:** `...\thermal+cofh decompiled 1.5.2\...\textures\**\*.txt`,
  `ThermalExpansion-1.8.9\src\...\textures\items\Bucket*.txt`, and the `build\resources\...` copies.
- **Java/Gradle/json/png assets and build outputs** (the overwhelming majority of both trees).
- **Runtime artifacts:** `...\build\tmp\retromapReplacedMain\rangelog*.txt` (0 bytes, many);
  `archive\thermal series\ThermalExpansion-1.8.9\run\crash-reports\crash-*.txt` (5 files, 4.7–5.6 KB);
  `run\options.txt`, `run\eula.txt`.

---

## B. Mod Facts

### Copy A — `thermal expansion classic\`

| Fact | Value | Citation |
| --- | --- | --- |
| Mod name / id | "Thermal Expansion (`ThermalExpansion`) v2.4.6.0 + CoFH Core (`CoFHCore`) v1.5.2.5" | `...\PORTING\ASSUMPTIONS.md` §(table) line 7 |
| Original MC version | "1.5.2 (Forge 7.8.1.738 era)" | `ASSUMPTIONS.md` §table (SOURCE_VERSION) |
| Source loader | "Forge (old `cpw.mods.fml` API + `@NetworkMod`)" | `ASSUMPTIONS.md` §table |
| Upstream source version | "1.5.2", located at `../../thermal+cofh decompiled 1.5.2` (381 `.java`) | `ASSUMPTIONS.md` §table (SOURCE_LOCATION); `FEATURE_LEDGER.md` §Classification "CLASS A-extended (1.5.2 -> 1.8.9)" |
| Target MC version | "Minecraft 1.8.9, Forge 11.15.1.2318, MCP `stable_22`, JDK 8, source level 1.8" | `ASSUMPTIONS.md` §table (TARGET) |
| Objective | "Faithfully port Thermal Expansion 2.4.6.0 and CoFH Core 1.5.2.5 from Minecraft 1.5.2 / Forge 7.8.1.738 to Minecraft 1.8.9 / Forge 11.15.1.2318. Behaviour port, not a rewrite." | `STATE.md` §Objective |

**PORT STATUS (exact quotes):**

- `PORTING_STATUS.md` §Completed: **"Slice 6 (Fluids: Magma Crucible + Liquid Transposer + TE liquids): implemented, server-smoke verified … deployed, and client-verified/closed by the user (2026-11-30)"**.
- `PORTING_STATUS.md` §In progress: **"None. Slice 6 closed 2026-11-30; the next slice is the user's choice (lamp/portable tank device, Powered Furnace, or the Liquiduct)."**
- `HANDOFF.md` §Current state: **"Slice 6 (Fluids: Magma Crucible + Liquid Transposer + TE liquids) is CLOSED (user-verified 2026-11-30)."**
- `STATE.md` §Gate status: **"Phase 4 slice 6 - client (user) | PASS (user client test 2026-11-30 - "pass, its fixed"; all four fix passes accepted; slice 6 CLOSED …)"**.
- `STATE.md` §Next action (same file): **"Slice 6 (Fluids) is awaiting the user's client test."** — see Contradictions §P.

### Copy B — `archive\thermal series\`

| Fact | Value | Citation |
| --- | --- | --- |
| Mod name | Thermal Expansion (from CoFHCore-based 1.7.10 source) | `ARCHITECTURE.md` §1 "Mod entry (`cofh.thermalexpansion.ThermalExpansion`, v1.7.10R4.1.5)" |
| Original MC version | "1.7.10" | `ARCHITECTURE.md` title "1.7.10 architecture (as-found) + 1.8.9 Pulverizer port (as-built)"; `PORTING_STATUS.md` title "Thermal Expansion 1.7.10 → 1.8.9 Port" |
| Upstream source version | TE "v1.7.10R4.1.5" (a.k.a. "TE 4.1.5"); CoFHLib `1.7.10R1.2.1` commit `6b24c7d` | `ARCHITECTURE.md` §1; `DEPENDENCIES.md` §1.1 |
| Target MC version | "1.8.9" (Forge 11.15.1.2318, Java 8, stable_22) | `PORTING_STATUS.md` §2 "1.8.9 scaffold (Forge 11.15.1.2318, Java 8, stable_22)" |
| Build artifact | `build/libs/ThermalExpansion-1.8.9R0.1.0.jar` | `PORTING_STATUS.md` §10 |

**PORT STATUS (exact quotes):**

- `PORTING_STATUS.md` §1: **"Phase: **Energy Cells: IMPLEMENTED + USER-VERIFIED + COMMITTED 2026-10-24 (2739ba6), pushed**"**.
- `PORTING_STATUS.md` §1: **"`ThermalExpansion-1.8.9/` holds thirteen machines … plus the complete device family … **plus the complete Dynamo family (Steam, Magmatic, Compression, Reactant, Enervation)**."**
- `SESSION_HANDOFF.md` header: **"**Energy Cells IMPLEMENTED + USER-VERIFIED + COMMITTED (feature 2739ba6), pushed**"**.
- `FEATURES.md` §Dynamos: **"[x] COMPLETE (milestone, deployed + built, pending user test loop)"**.
- `RENDERING.md` §R2: **"Dynamo … [~] IMPLEMENTED (built + jar-verified, pending user test loop)"**.
- `FIX_SUMMARY.md` §Verification: **"User confirmed: "it worked" — GUI energy display now shows correct RF/t without world reload"**.

---

## C. Implemented Subsystems

### Copy A (`thermal expansion classic\`) — per `STATE.md` §"What slice N delivers" and `PORTING_STATUS.md` §Completed

- CoFH Core minimum (config, localization, utils, packet framework, GUI framework, icon/render registry) — `STATE.md` §"What slice 1 delivers".
- TE base block/tile roots, inventory, redstone control, creative tab, machine block + Pulverizer — `STATE.md` §"What slice 1 delivers".
- Energy Cell device — `STATE.md` §"What slice 2 delivers".
- Steam + Magmatic Engines + first fluid subsystem slice (water/lava) — `STATE.md` §"What slice 3 delivers".
- Redstone Energy Conduit (`type 0`) + Crescent Hammer (wrench) — `STATE.md` §"What slice 4 delivers".
- Tesseracts (energy, liquid, item) + registry + GUI — `STATE.md` §"What slice 5 delivers".
- Fluids slice: Magma Crucible, Liquid Transposer, three TE fluids + fluid blocks + buckets, Hardened Glass, deferred recipe chains — `STATE.md` §"What slice 6 delivers".
- Machine Frame block + Illuminator Frame cube (user requests) — `PORTING_STATUS.md` §Completed (Sl 3).

### Copy B (`archive\thermal series\`) — per `FEATURES.md` / `PORTING_STATUS.md`

- 13 machines (Pulverizer, Redstone Furnace, Sawmill, Induction Smelter, Magmatic Crucible, Fluid Transposer, Glacial Precipitator, Igneous Extruder, Aqueous Accumulator, Sequential Assembler, Energetic Infuser, Phytogenic Insolator) — `FEATURES.md` §Machines; `PORTING_STATUS.md` §11.
- Device family (Activator/Terrain Smasher/Acquisition Apparatus/Nullifier/Item Allocator) — `FEATURES.md` §Devices `[✓]`.
- Complete Dynamo family (5) — `FEATURES.md` §Dynamos.
- Energy Cells (5 tiers + Creative) — `PORTING_STATUS.md` §1/§3; `FEATURES.md` §Storage.
- GUI framework (GuiBase/elements/tabs/slots), NEI pulverizer handler, schematic system, RF 1.8 API embedded, TF dust/rod shim — `PORTING_STATUS.md` §2/§8.
- **Augments explicitly excluded** — `FEATURES.md` §Augments "`[-]` EXCLUDED: entire system".

---

## D. Completed Milestones

### Copy A

| Milestone | Status / date | Citation |
| --- | --- | --- |
| Phase 1 inventory | Completed | `PORTING_STATUS.md` §Completed |
| Phase 2 delta (slice 1) | Completed | `PORTING_STATUS.md` §Completed |
| Phase 3 plan | Completed | `PORTING_STATUS.md` §Completed |
| Phase 0 toolchain gate | "build green; artifact verified" | `PORTING_STATUS.md` §Completed |
| Slice 1 (Pulverizer) | "client-verified by the user (2026-11-15)" | `PORTING_STATUS.md` §Completed |
| Slice 2 (Energy Cell) | "client-verified/closed by the user (2026-11-16)" | `PORTING_STATUS.md` §Completed |
| Slice 3 (Engines) | "client-verified/closed by the user (2026-11-16)" | `PORTING_STATUS.md` §Completed |
| Slice 4 (Conduit + Hammer) | "client-verified/closed by the user (2026-11-20)" | `PORTING_STATUS.md` §Completed |
| Slice 5 (Tesseracts) | "client-verified/closed by the user (2026-11-20)" | `PORTING_STATUS.md` §Completed |
| Slice 6 (Fluids) | "client-verified/closed by the user (2026-11-30)" | `PORTING_STATUS.md` §Completed |

### Copy B

| Milestone | Status | Citation |
| --- | --- | --- |
| Analysis + persistence + git init + CoFHLib vendored | Completed | `PORTING_STATUS.md` §2 |
| 1.8.9 scaffold | Completed | `PORTING_STATUS.md` §2 |
| Pulverizer port + 44/44 server test + user-verified | Completed | `PORTING_STATUS.md` §2 |
| Frame basic-only (session 6) | Completed | `PORTING_STATUS.md` §2 |
| Native NEI pulverizer handler | Completed ("user-verified working 2026-09-11") | `PORTING_STATUS.md` §2 |
| 13 machines + device family | "ALL COMMITTED + pushed" | `SESSION_HANDOFF.md` header |
| Energy Cells (sessions 20–22) | "user-verified + committed as 2739ba6" | `PORTING_STATUS.md` §1 |
| Dynamo family (5) | "IMPLEMENTED + BUILD + DEPLOYED, pending user test loop" | `PORTING_STATUS.md` §3 |

---

## E. Remaining / Incomplete Milestones

### Copy A — `PORTING_STATUS.md` §Not started / §Blocked

- **Not started:** "Machines: furnace, sawmill, smelter, ice/rock/water gen, assembler, charger";
  "Devices: lamp, portable tank"; "Conduits: liquid (Liquiduct); item"; "Plates"; "Ores /
  storage / glass / rockwool (simple blocks)"; "Tools: multimeter, painter, buckets, diagram …
  armor"; "Entity bomb; world generation"; "BuildCraft plugin (pipes/triggers); other soft
  plugins (CC, Forestry, IC2, Metallurgy, MFR, NEI)"; "CoFH extras: skins/capes, player heads,
  world features/ore-gen framework, commands, fluid blocks." — `PORTING_STATUS.md` §Not started.
- **Blocked:** "The Induction Smelter is not implemented, so Hardened Glass uses a direct-craft
  stand-in (`S6-D7`); the Smelter lands in a later slice"; "The Liquiduct and the item conduit
  base remain pending; the TE liquids' full interaction edge cases are later work." —
  `PORTING_STATUS.md` §Blocked.
- `FEATURES.md` §(table): "Remaining machines … not-started"; "Devices (lamp/tank) … not-started";
  "Plates … not-started"; "World generation … not-started"; "BuildCraft plugin … not-started".
- **Docs-side incomplete work:** many CoFH Core (C01..C17) and TE framework (T01..T20) ledger rows
  remain "not-started" in `FEATURE_LEDGER.md`, despite `FEATURES.md` marking the framework "done"
  (see Contradictions §P).

### Copy B — `FEATURES.md` / `PORTING_STATUS.md` §4

- `PORTING_STATUS.md` §4: "Everything else in FEATURES.md. No other feature may begin until the
  Pulverizer is implemented, tested, visually verified, polished, documented, and committed (user
  directive)." (stale — machines/devices already ported; see §Q).
- `FEATURES.md` `[ ]` items: Hardened/Illuminated Glass, Rockwool, invisible air blocks, machine
  tiers, Portable Tank, Cache, Strongbox, Workbench, Tesseract, Plates, Illuminator/Lumium Lamps,
  Sponge, Capacitor, Satchel, Florb, Wrench/Battle Wrench, Multimeter, Miner, RF/fluid handling,
  FuelManager+5 dynamo fuel handlers, crafting/secure/upgrade recipes, public API surface, GUIs,
  networking, config, special effects. — `FEATURES.md` (various sections).
- `RENDERING.md` stubs still `[ ] NOT STARTED`: R4 Light, R6 Plate, R7 Sponge, R8 Strongbox,
  R9 Tank, R10 Tesseract, R11 Florb entity, R12 Florb item, R13 Schematic, R14 Portal particle,
  R15 TorchTransformation.

---

## F. Known Bugs

### Copy A

- `PORTING_STATUS.md` §Known bugs: **"- (none)"**.
- `TEST_MATRIX.md` lists open/partial items (not framed as "bugs"):
  - `S1.8` / `S2.5` / `S3.7`: "PARTIAL (… full restart round-trip pending)".
  - `S1.7` secondary-output chance "NOT ASSERTED".
  - `S3.16` BuildCraft interop "NOT ASSERTED this slice".
- Documented known limitations (by design), `CLIENT_TEST.md` §Notes / known limitations:
  - "The 1.5.2 dispenser bucket behaviours are not ported; the glowstone 'condense into Glowstone'
    update-tick branch is not ported." (`CLIENT_TEST.md` slice 6 notes; also `PORTING_LOG.md` `S6-D7`).
  - "The Liquiduct (liquid conduit) and the item conduit base are later slices."
- `PORTING_STATUS.md` §Blocked also records the Smelter/Hardened Glass stand-in.

### Copy B — `PORTING_STATUS.md` §5 Known bugs (port)

- **White-dot shimmer at fluid-window seams:** "PARKED as documented-open (user order 2026-09-22,
  may return later) … Prime suspect open: environmental/driver-level". — `PORTING_STATUS.md` §5;
  also `SESSION_HANDOFF.md` §5.
- "Transposer running face: CLOSED 2026-09-22" — `PORTING_STATUS.md` §5 (resolved, listed under known bugs).
- "Cell item brightness/trim: CLOSED 2026-10-24" — `PORTING_STATUS.md` §5.
- `PORTING_STATUS.md` §5: "All-tin frames RETIRED …"; "B-INV, B-HELD outcomes SUPERSEDED by the
  session-4 rebuild … 'Tabs absent by design' SUPERSEDED by session 5 …".
- `FIX_SUMMARY.md` documents a fixed bug (client energy GUI sync, `NoSuchMethodError:
  cofh.api.energy.EnergyStorage.setCapacity(I)V`; reflection fallback used `getField()` instead of
  `getDeclaredField()`) — `FIX_SUMMARY.md` §Issue/§Root Cause.
- Runtime crash reports present (5) in `ThermalExpansion-1.8.9\run\crash-reports\`; e.g.
  `crash-2026-09-22_18.17.02-server.txt` shows `NoClassDefFoundError:
  cofh/thermalexpansion/test/TestPrecipExtruder` from `ThermalExpansion.java:147` (a dev harness
  leftover, not a shipped bug). Not referenced in any prose doc.

---

## G. Previously Solved Problems

### Copy A (`PORTING_LOG.md` / client fix passes)

- Every model missingno from 1.9+ `"scale": 0.55` scalar (must be a JsonArray) — `S1-F1` / `CF1-1`
  in `PORTING_LOG.md` §"Slice 1 client fix pass 1".
- TESR-only `-1` render type drew nothing — `CF1-2` (§Slice 1 client fix pass 1).
- Machine item flat sprite → 3D block model — `CF1-4`.
- Six coplanar nested cubes z-fighting → one cube, one quad per face — `CF2-1`
  (§Slice 1 client fix pass 2).
- Opaque orange-brown front face from a trim quad with a transparent `Config_None` sprite —
  `CF2-2`; same root cause as the archive's R5/R4 record (`PORTING_LOG.md` §Slice 1 client fix pass 2).
- Double texture registration orphaning a sprite (zero-area UVs → atlas (0,0) orange) — `CF2-9`;
  recurrence guarded in `RENDERING.md` §Known deviations ("Never register the same texture file twice").
- GUI title = info text; tooltip offset; missing tab icons — `CF2-6/7/8`.
- Engine render type `2` (legacy chest path) causing mirrored/flipped oversized held item — `S3-F4-1`
  (`PORTING_LOG.md` §Slice 3 client fix pass 4; `RENDERING.md` §Engines).
- GUI water tint darkening `water_still` — `S3-F5-1`.
- Conduit item invisible 3rd person; z-fight; sneak-dismantle needing `doesSneakBypassUse` —
  `S4-F1-1..6`.
- 1.9+ `item/generated` parent missing → `builtin/generated` — `S6-F1-1`.
- Forge fluid blockstates ignoring `custom` without `"forge_marker": 1` → every fluid loaded as
  water — `S6-F1-3`.
- `MachineModel` cache key masking 24 bits truncating the fluid index (ender→lava) — `S6-F3-1`.
- `null` sprite lookup under never-registered icon names leaving a see-through window — `S6-F4-1`.
- Glowstone/ender effects casting to `EntityLiving` instead of `EntityLivingBase` (client crash) —
  `S6-F2-4`.
- Bucket animated strips missing `.png.mcmeta` — `S6-F2-2`.

### Copy B (`PORTING_LOG.md` sessions / `FIX_SUMMARY.md`)

- B-FRAME: any model with both `parent` and `elements` throws `JsonParseException("...found both")`
  in Forge 1.8.9 `ModelBlock.Deserializer` — `PORTING_LOG.md` §"2026-09-08 — Session 3".
- B-INV: `getMetaFromState` returning constant 0 collapsed 8 states onto one global id (chunk
  corruption) — fixed with bijective 0–7 mapping — same section.
- TESR overlay F3+A flicker → replaced by baked two-pass `BakedMachineModel` — `RENDERING.md` §R5.
- GUI energy short-truncation (S31) → capacity+energy split across 4 bars, capacity first —
  `SESSION_HANDOFF.md` §6.
- ActuallyAdditions-class RF-API `EnergyStorage.setCapacity` `NoSuchMethodError` → own
  `EnergyStorageAdv` subclass — `PORTING_STATUS.md` §6; `FIX_SUMMARY.md`.
- Energy NBT load-clamp (up-tier data loss) — `PORTING_STATUS.md` §6.
- Accumulator rain: Forge `getTopSolidOrLiquidBlock`/`canSeeSky` return incorrect results; replaced
  with a direct column scan — `PORTING_STATUS.md` §6.
- FML `RecipeSorter.getPriority()` infinite-hang on unregistered recipe classes — `SESSION_HANDOFF.md`
  §6; `PORTING_LOG.md` §"2026-10-23 — Session 21".
- Cell item all-Creative metadata collapse (damageable item → `ItemModelMesher.getMetadata` returns 0)
  — `SESSION_HANDOFF.md` §6; `PORTING_LOG.md` §"2026-10-24 — Session 22".
- Cell item GUI orientation mismatch `R_x(210)*R_y(-45)` vs `R_x(210)*R_y(-135)` → `display.gui.rotation
  [0,90,0]` — `SESSION_HANDOFF.md` §6.
- Cell item tint via `getColorFromItemStack` (RenderItem overwrites vertex colours) — same section.

---

## H. Unresolved Technical Questions / Assumptions / Risks

### Copy A

- `ASSUMPTIONS.md` §LEGAL GATE: no LICENSE file in the source tree; "**INFERRED / needs user
  confirmation if distribution is ever intended.**"
- `FEATURE_LEDGER.md` §Top 5 risks: Networking framework (C05), Rendering (C09/T16), Energy
  semantics (T08), Metadata→blockstate (T05), GUI framework breadth (C06).
- `PORTING_LOG.md` `S4-D4`: the 1.5.2 `IPipeTile` exclusion "cannot be checked because the shipped
  BC API subset has no `IPipeTile`".
- `PORTING_LOG.md` `S5-D6`: BuildCraft item-pipe insertion "stays stubbed"; BC gate triggers wait
  for the plugin slice; `S4-D8`: BC pipes/gates do not recognise the hammer as a wrench yet.
- `PORTING_LOG.md` `S5-D8`: `PowerProviderTesseract`'s 1.5.2 static initialiser "inverts
  `energyRequest` twice … looks unintended but is the shipped behaviour and is preserved verbatim."
- `PORTING_STATUS.md` §Blocked: "the TE liquids' full interaction edge cases are later work."
- `API_DELTA.md` §Open API work: later slices "gates/triggers, transport pipes, tesseract linking
  (done), fluids, Conduit grids, engines, NEI handlers" — a mixed tense list (see §Q).

### Copy B

- `PORTING_STATUS.md` §14: "None blocking. … Next scope is the user's choice (cell-frame family
  remains deferred per D12)."
- `SESSION_HANDOFF.md` §10: "None blocking. Next scope decision (user picks …). Cell-frame family
  … is deferred per D12."
- `FEATURES.md` open investigation items: Pump, Extender, Workbench-false proxy, ChunkLoader/Lexicon
  (each `[?] NEEDS INVESTIGATION`); Miner "appears unregistered/dead in 1.7.10".
- `RENDERING.md` unresolved: R4 "Unresolved: halo approach; do LAST among statics"; R9 "Unresolved:
  TESR vs baked-fluid decision"; R13 "Unresolved: exact trigger UX".
- `ARCHITECTURE.md` §11/§12 are "**PROPOSED, not implemented**" (dependency replacements and
  tile-entity architecture for 1.8.9).
- White-dot shimmer parked as documented-open — `PORTING_STATUS.md` §5.
- `DEPENDENCIES.md` §1.7: CCL/CCModel path "slated for removal"; not yet implemented.

---

## I. Architecture Decisions

### Copy A (`ARCHITECTURE.md`, `ASSUMPTIONS.md`, `API_DELTA.md`, `PORTING_LOG.md` `Sx-D` rows)

- **One jar, two mod containers** (`CoFHCore` + `ThermalExpansion`) — `ARCHITECTURE.md` §"One jar,
  two mod containers"; `ASSUMPTIONS.md` §Other assumptions #1.
- **Registry model:** numeric id + 4-bit metadata → name + `IBlockState` + `IProperty`; machine
  type as `IProperty<Integer>`; facing property — `ARCHITECTURE.md` §Registry model.
- **Tile entities:** `updateEntity()` → `ITickable.update()`; coords → `pos`; description packet →
  `SPacketUpdateTileEntity` — `ARCHITECTURE.md` §Tile entities.
- **Energy:** ships the shaded BuildCraft API subset under the real `buildcraft.api` namespace
  (MJ interface identity) — `ARCHITECTURE.md` §Energy; `API_DELTA.md` §Energy; `PORTING_LOG.md`
  `S2-D7` (states it supersedes `S1-D1`).
- **Networking:** `SimpleNetworkWrapper` on channel "CoFH"; CoFH packet id space preserved;
  main-thread scheduling — `ARCHITECTURE.md` §Networking; `S1-D3`.
- **Fluids:** `net.minecraftforge.liquids` → Forge fluid API; `LiquidTankAdv` over `IFluidTank` —
  `ARCHITECTURE.md` §Fluids; `S3-D1`.
- **Rendering:** IIcon/`registerIcons`/`RenderBlocks`/ISBRH replaced by baked models + TESR —
  `ARCHITECTURE.md` §Rendering; `RENDERING.md`.
- Scope decisions `S2-D5`, `S4-D3`, `S5-D3` (deferred recipes), later replaced by `S6-D6` —
  `PORTING_LOG.md`.

### Copy B (binding decisions `D1..D13`)

- `PORTING_STATUS.md` §15 / `SESSION_HANDOFF.md` §7:
  - **D1** Augments permanently excluded; side-config, redstone control, auto-output restored as
    always-on base-machine abilities.
  - **D3** Faithful port; original PNGs reused unmodified.
  - **D4** CoFH packets replaced by vanilla description NBT + container bars (server→client) and one
    minimal `SimpleNetworkWrapper` channel `TEPackets` (client→server).
  - **D5** lowercase modId/registry names.
  - **D7** No `runClient` without explicit user approval.
  - **D8** Single repo; `-1.7.10` trees pristine.
  - **D9** NEI = machine pages only, JEI = workbench recipes + tab-shift.
  - **D10** Exactly two creative tabs, never more.
  - **D11/D12** cells in Thermal Expansion tab; cell-frame family deferred.
  - **D13** deploy instance `PrismLauncher instances\1.8.9\` (older `1.8.9(6)` refs stale).
- Rendering architecture decisions `R5` (baked two-pass machine), `R5b` (fluid-machine face recipe),
  `R1` (cell) — `RENDERING.md`; `ARCHITECTURE.md` §13.
- RF 1.8 API ("12 files, embed-permitted") embedded — `ARCHITECTURE.md` §13.1; `DEPENDENCIES.md` §1.4/§2.

---

## J. Testing Procedures and Results

### Copy A — `TEST_MATRIX.md`, `PORTING_LOG.md`, `evidence\*.txt`

- Harness: scripted `runServer` server smokes with assertions; "Never `runClient`,
  `setupDecompWorkspace`, or `gradlew clean`" — `HANDOFF.md` §Constraints / ritual.
- `TEST_MATRIX.md` results (all PASS unless noted): Phase 0 `P0.1` (jar 830,798 B, SHA256 `8C1582E6...`);
  slice 1 `S1.1`–`S1.17`; slice 2 `S2.1`–`S2.14` (incl. MJ interop `MJ_COMPAT_PASS=True`); slice 3
  `S3.1`–`S3.24`; slice 4 `S4.1`–`S4.14`; slice 5 `S5.1`–`S5.15`; slice 6 `S6.1`–`S6.15`.
- Evidence summaries confirm: slice1 `sand_output_assert=True`, `exceptions=0`; slice2 same;
  slice3 both engines `sand_output_assert=True`; slice4 `block_placements=4`, `asserts_matched=6`;
  slice5 `block_placements=11`, `asserts_matched=10`; slice6 `block_placements=4`, `asserts_matched=7`;
  `mj_compat_smoke_summary.txt` `MJ_COMPAT_PASS=True`.
- **Note:** `slice6_smoke_summary.txt` reports "`asserts_matched=7 (expected 6)`", while
  `TEST_MATRIX.md` §Slice 6 describes it as PASS — a wording mismatch, quoted in §P.
- Build/deploy: "One jar carries both mod containers"; deploy to
  `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods`; verify Prism hash — `HANDOFF.md` §Constraints;
  `PORT_PLAN.md` §Rules.
- Full jar hashes recorded per slice (e.g. slice 6 final 1,062,806 B, SHA256 `4844538C...`) —
  `STATE.md` §Gate status; `PORTING_STATUS.md` §Completed.

### Copy B — `PORTING_STATUS.md` §11, `SESSION_HANDOFF.md` §4, `PORTING_LOG.md`

- Multiple "temp probe" dedicated-server runs, each deleted after the run: Pulverizer 82/82; Furnace
  21/21; Sawmill 30/30; Smelter 39/39; Crucible 51/51; Transposer 52/52; Precipitator/Extruder 68/68;
  Accumulator/Charger 43/43; Assembler/Insolator 80/80; Device 70/70 — `PORTING_STATUS.md` §11.
- User PrismLauncher game rounds are "PRIMARY evidence" — `SESSION_HANDOFF.md` §4/§6; screenshots
  under `ThermalExpansion-1.8.9/run/screenshots/` — `RENDERING.md` header.
- `runClient` PARKED throughout (D7) — `SESSION_HANDOFF.md` §4.
- Reproduction gotchas recorded ("placed tiles tick naturally AND manually (2× speed — gate exact-math
  asserts to fixed N jobs)"; "bars tests need a FakePlayer-capturing listener") — `SESSION_HANDOFF.md` §6.
- Build: `gradlew build` runs `reobfJar`; jar-content audit + hash before deploy — `PORTING_STATUS.md`
  §10; `SESSION_HANDOFF.md` header.

---

## K. Reusable Technical Knowledge

### General MC 1.8.9

- `BlockContainer.getRenderType()` is `-1` in 1.8.9; `BlockRendererDispatcher.renderBlock` only
  renders the baked model when `getRenderType() == 3` — `RENDERING.md` §Machine block; `PORTING_LOG.md`
  `CF1-2`.
- Render type `2` is the legacy **chest** path; `LayerHeldItem` composes a chest transform; use `3`
  + `canRenderInLayer()==false` (or `-1`, which drops digging particles) — `RENDERING.md` §Engines;
  `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S3-F4-1`.
- Multi-frame texture (height ≠ width) must ship `.png.mcmeta` (`{"animation":{}}`) or the stitcher
  rejects it (`broken aspect ratio and not an animation`) — `RENDERING.md` §Model/asset gotchas;
  `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S2-F1-3`.
- 1.8.9 stitches blocks and items into one atlas; `TextureStitchEvent.Pre` fires once —
  `RENDERING.md` §Known deviations.
- Item model scalar `"scale"` must be a JsonArray — `PORTING_LOG.md` `CF1-1`.
- Registry names must be lowercase; blockstate file name follows the state mapper, not the registry
  name — `SESSION_HANDOFF.md` §6 (Copy B); `RENDERING.md` §Model/asset gotchas (Copy A).
- `ModelLoader.setCustomModelResourceLocation` in `init` is too late; must be end of preInit —
  `SESSION_HANDOFF.md` §6 (Copy B).
- `ItemStack.stackTagCompound` is private → use accessors — `ARCHITECTURE.md` §13.1 (Copy B);
  `API_DELTA.md` (Copy A).
- 1.8.9 flat-item parent is `builtin/generated`, never `item/generated` (1.9+) — `STATE.md`
  §Reference notes; `PORTING_LOG.md` `S6-F1-1`.
- `EntityPlayer`/`EntityPlayerSP` extend `EntityLivingBase`, not `EntityLiving` — `PORTING_LOG.md`
  `S6-F2-4`; `CLIENT_TEST.md` §Fix pass 2.
- `Item.doesContainerItemLeaveCraftingGrid` does not exist in 1.8.9 (added 1.9) — `DEPENDENCIES.md`
  §2 (Copy B).
- `ItemStack.stackTagCompound`/numeric metadata behaviour: a damageable item collapses metadata via
  `ItemModelMesher.getMetadata`; durability bar can be kept via `showDurabilityBar` — `SESSION_HANDOFF.md`
  §6 (Copy B); `STATE.md` §Reference notes (Copy A).
- 1.8.9 `RenderItem` overwrites vertex colours for tinted quads (`LightUtil.renderQuadColor` /
  `WorldRenderer.putColor4`) → supply shade via `getColorFromItemStack` tint indices — `SESSION_HANDOFF.md`
  §6 (Copy B); `STATE.md` §Reference notes (Copy A).
- `/setblock` requires the `replace` keyword before the NBT (7th arg); 1.9 `[state=...]` not accepted —
  `HANDOFF.md` §Harness notes; `PORTING_LOG.md` §Harness notes.
- With no players connected only the spawn region loads; `setworldspawn` first — `HANDOFF.md`
  §Harness notes; `PORTING_LOG.md` §Harness notes.
- `testforblock` list matching semantics ("each pattern element matches some actual element"; empty
  pattern requires empty actual list) — `STATE.md` §Reference notes.

### General Forge

- `TextureMap.registerSprite` caches by location **string** but looks up by location **object**:
  registering the same file twice orphans the first sprite (zero-area UVs, samples atlas (0,0)) —
  `RENDERING.md` §Known deviations; `STATE.md` §Reference notes; `PORTING_LOG.md` `CF2-9`.
- Forge blockstate `custom` data needs `"forge_marker": 1`; the vanilla parser drops `custom` —
  `STATE.md` §Reference notes; `PORTING_LOG.md` `S6-F1-3`.
- A blockstate variant's `"model"` is a path under `models/block/`; a model's `"parent"` is a full
  path — `RENDERING.md` §Engines.
- A GUI element drawing an atlas sprite must bind the block atlas first (`RenderUtils.setBlockTextureSheet()`)
  — `RENDERING.md` §Engines.
- `getRenderType()` `-1` drops `EffectRenderer.addBlockHitEffects`/`EntityBlockDustFX.Factory` (digging
  particles) — `RENDERING.md` §Engines.
- `OreDictionary.getOres` returns `List`, not `ArrayList` — `API_DELTA.md` §General.
- Forge `Configuration` retained (same class in 1.8.9) — `API_DELTA.md` §General.
- Forge 1.8.9 `ModelBlock.Deserializer` rejects a model with both `parent` and `elements` — Copy B
  `PORTING_LOG.md` §"Session 3".
- FML `RecipeSorter.getPriority()` bug: unknown recipe classes can hang the server at load-complete —
  Copy B `SESSION_HANDOFF.md` §6; `PORTING_LOG.md` §"Session 21".

### Version-specific (1.5.2 → 1.8.9)

- Entire 1.5.2 `net.minecraftforge.liquids` package gone → Forge fluid API; `ITankContainer.fill(int,..)`
  overloads dropped, `canFill`/`canDrain` added — `API_DELTA.md` §Fluids; `S3-D1`/`S6-D5`.
- `@NetworkMod`/`Packet250CustomPayload` → `SimpleNetworkWrapper` — `API_DELTA.md` §General; `S1-D3`.
- `ForgeDirection` → `EnumFacing`; 4-bit metadata → `IBlockState`/`IProperty` — `API_DELTA.md` §General.
- 1.5.2 `ICrafting.sendProgressBarUpdate` shorts truncate to 16-bit → split values into capacity-first
  bars — Copy B `SESSION_HANDOFF.md` §6; `ARCHITECTURE.md` §13.3.
- A wooden BuildCraft engine cannot feed a TE machine (`maxEnergyExtracted`=1 vs TE
  `minEnergyReceived`=2) — `HANDOFF.md` §Harness notes; `PORTING_LOG.md` `S2-D8`.
- 1.5.2 TE `PowerProviderAdv.configure(0, 2, …)` semantics preserved verbatim — `API_DELTA.md` §Energy.
- 1.5.2 `cofh.block.BlockFluidClassic` was upstreamed into Forge — `PORTING_LOG.md` `S6-D1`.

### Mod-specific (Thermal Expansion / CoFH)

- Block item vs plain item icons: 1.5.2 drew block items via the ISBRH `renderInventoryBlock`
  (per-type sprite + core), plain items via `IItemRenderer.renderItem` — `STATE.md` §Reference notes;
  `CLIENT_TEST.md` `S5-F1-1`; `RENDERING.md` §Tesseracts.
- The energy cell/tesseract frame is a 12-quad **hollow shell** (outer + 6 inner plates), not a
  cut-out ring — `RENDERING.md` §Energy cell.
- Core UVs must be copied verbatim from `CCModel.generateBlock` (block-space UVs), not a per-face
  round robin — `RENDERING.md` §Energy cell / §Tesseracts.
- Fluid-machine running face recipe (Copy B, "BINDING recipe for Nullifier-class ports", user-verified
  2026-09-22): per-type measured transparent window, +1 texel overlap, flush CUTOUT frame, recessed
  SOLID fluid, 0.5 UV insets, transparent-RGB-flooded art — `RENDERING.md` §R5b.
- 1.7.10 blocks atlas auto-prepends `textures/blocks/` (items: `textures/items/`); 1.8.9 JSONs use
  literal `thermalexpansion:blocks/...` paths with the SAME files — `DEPENDENCIES.md` §2; Copy B
  `RENDERING.md` §R5.
- CoFH config overlay icons ARE the trim art; top default trim is BLUE (`defaultSides[1]=1`) —
  Copy B `SESSION_HANDOFF.md` §6; Copy A `RENDERING.md` §Machine block.

---

## L. Duplicate Information

**Between Copy A and Copy B (top-level copies):**

- Both target MC 1.8.9 / Forge 11.15.1.2318 / Java 8 / stable_22 — Copy A `ASSUMPTIONS.md`, Copy B
  `PORTING_STATUS.md` §2.
- Both use a `runServer` smoke harness + user PrismLauncher client rounds as primary evidence —
  Copy A `HANDOFF.md` §Constraints; Copy B `SESSION_HANDOFF.md` §4.
- Both document the **same rendering discoveries** (energy-cell/tesseract hollow shell; the
  opaque orange-brown front trim; double registration orphaning a sprite; multi-frame `.png.mcmeta`;
  engine atlas split; render-type-2 chest trap; RenderItem blending item models) — Copy A
  `RENDERING.md` (cites the archive as the origin) vs Copy B `RENDERING.md` §R1/§R5/§R5b.
- Both faced the RF-API `EnergyStorage.setCapacity` classpath conflict (Copy A embeds the shaded
  BC API; Copy B embeds the RF 1.8 API and adds `EnergyStorageAdv`) — Copy A `API_DELTA.md` §Energy;
  Copy B `PORTING_STATUS.md` §6 / `FIX_SUMMARY.md`.

**Within each copy:**

- Status repeated across `PORTING_STATUS.md`, `STATE.md`, `HANDOFF.md`/`SESSION_HANDOFF.md`,
  `FEATURES.md`, `FEATURE_LEDGER.md`, `CLIENT_TEST.md`, `TEST_MATRIX.md`, `PORTING_LOG.md`
  (frequent drift; see §P/§Q).
- `FEATURES.md` states "Status from STATE.md" (Copy A) — an explicit duplication of `STATE.md`.

**Copy A internal duplication:** `STATE.md` §Gate status duplicates `TEST_MATRIX.md` per-slice rows;
`PORTING_STATUS.md` §Completed duplicates `FEATURES.md` rows; `CLIENT_TEST.md` slice sections restate
`PORTING_LOG.md` fix passes.

**Copy B internal duplication:** `PORTING_STATUS.md` §11 duplicates `SESSION_HANDOFF.md` §4;
`FEATURES.md` duplicates `PORTING_STATUS.md` §2/§3.

---

## M. Repeated Mistakes

### Copy A (recurring traps)

- **Missing `.png.mcmeta` on an animated strip** recurs: `S2-F1-3` (energy cell liquid),
  `S3-F1-1` (engine atlas), `S6-F2-2` (buckets) — `PORTING_LOG.md`.
- **9-vs-1.8.9 model syntax** (`renderItem` blending, `item/generated`, JsonArray scale) recurs —
  `CF1-1`, `S5-F3-1`, `S6-F1-1`.
- **Silent `null` sprite → see-through hole** recurs — `S6-F2-1` then again `S6-F4-1`
  (`PORTING_LOG.md` §Slice 6 client fix passes 2 and 4; explicitly called "the `S6-F2-1`-class trap again").
- **Packed-state cache key masking too few bits** — `S6-F3-1`.
- **Registers the same texture file twice** — `CF2-9` (and warned as `S2-F2-9`; `S6-D4` avoids it).

### Copy B (recurring traps)

- **"NO defect" rounds** — repeated user reports investigated and closed as non-defects
  (`Session 10` trim thread, `Session 3 round 2` "placeable frames", `Session 14` white dots)
  — `PORTING_LOG.md` headings.
- **Stale deploy** recurred: "the deployed jar was stale (my fault)" (`Session 14 round 4`) and
  "stale incremental build shipped old diag (my fault)" (`Session 10 round 13`) — `PORTING_LOG.md`.
- **Fixed the wrong files** — `Session 7 (round 2)`: "fixed the WRONG files — live models found via
  getModelName".
- **Charge/tint brightness rework** took multiple passes — `SESSION_HANDOFF.md` §6; `PORTING_LOG.md`
  §"Session 22".
- **Frame/trim misrender** cost multiple rounds before `BakedMachineModel` — `RENDERING.md` §R5.

---

## N. Repeated Solutions

- **Resolve sprites from the owning object** (Forge `Fluid.getStill()`) rather than by icon name —
  Copy A `S6-F4-1`, citing Copy B's `BakedMachineModel.resolveFluidSprite` — `PORTING_LOG.md` §Slice 6
  fix pass 4; `RENDERING.md` §Fluid blocks.
- **Share one sprite object between keys that resolve to the same file** — `RENDERING.md` §Known
  deviations; `CF2-9`.
- **Split non-square/non-atlas art into a square atlas copy + a `particle` crop** — `RENDERING.md`
  §Engines (`make_engine_atlas.ps1`).
- **Bake two render passes into one `ISmartBlockModel` over `ExtendedBlockState`** — Copy A
  `RENDERING.md` §Machine block; Copy B `RENDERING.md` §R5 (`BakedMachineModel`).
- **Opaque animated sprite copies** (`EnergyCell_Core`/`Tesseract_Core`, `make_opaque_core.ps1`) because
  `RenderItem` blends item models — `STATE.md` §Reference notes; `RENDERING.md` §Energy cell.
- **RecipeSorter.register for every custom `IRecipe` class** — Copy B `SESSION_HANDOFF.md` §6.
- **FakePlayer-capturing listener / manual clock advance / spaced test spots** in probes — Copy B
  `SESSION_HANDOFF.md` §6.

---

## O. Unverified Assumptions

### Copy A

- `ASSUMPTIONS.md` §LEGAL GATE: license situation "INFERRED"; "No original license text exists to
  copy; this is recorded as a known deviation."
- `ASSUMPTIONS.md` §Other assumptions: "the earlier 'classpath collision' worry was unfounded"
  (#2); "Source baseline | SOURCE-DERIVED (no 1.5.2 runtime available)" (`STATE.md` §Gate status).
- `ASSUMPTIONS.md` #6–8: "No client launch from here"; "`setupDecompWorkspace` is never run";
  "`runClient` is never run".
- `PORTING_LOG.md` `S5-D8`: `energyRequest` double-inversion "looks unintended but is the shipped
  behaviour and is preserved verbatim."
- Untested edges acknowledged: `TEST_MATRIX.md` `S1.7` secondary-chance roll "NOT ASSERTED";
  `S3.16` BC interop "NOT ASSERTED"; restart round-trips `S1.8`/`S2.5`/`S3.7` "PARTIAL".

### Copy B

- `DEPENDENCIES.md` §1.6/§1.7: external integrations "null-guarded/reflective; none needed"; CCL path
  "slated for removal" (not yet done).
- `ARCHITECTURE.md` §11/§12 explicitly "PROPOSED, not implemented".
- `FEATURES.md` items marked `[?] NEEDS INVESTIGATION` (Pump, Extender, Workbench-false, ChunkLoader/
  Lexicon, Miner "appears unregistered/dead").
- `PORTING_STATUS.md` §14: "None blocking."
- Copy B `RENDERING.md` §R4/R9/R13 unresolved approach decisions.

---

## P. Contradictory Statements (both quotes, not resolved)

1. **Copy A — slice 6 pending vs closed (within `STATE.md`).**
   - `STATE.md` §Next action: "**Slice 6 (Fluids) is awaiting the user's client test.**"
   - `STATE.md` §Gate status: "**Phase 4 slice 6 - client (user) | PASS (user client test 2026-11-30
     … slice 6 CLOSED …)**".
   - Also `STATE.md` header: "Last updated: 2026-11-20" vs the 2026-11-30 closure recorded inside.

2. **Copy A — "baked models cannot blend" (within `RENDERING.md` vs `STATE.md`).**
   - `RENDERING.md` §Energy cell: "Opaque also makes the placed block match the item icon **(baked
     models cannot blend)**."
   - `STATE.md` §Reference notes: "**"baked models cannot blend" is false** (the block layer's alpha
     test is what differs)."

3. **Copy A — machine block rendering (within `PORTING_LOG.md` vs `RENDERING.md`).**
   - `PORTING_LOG.md` `S1-D4`: "the machine block is drawn by a TESR (`RenderMachine`), and the block
     model is `builtin/entity`".
   - `RENDERING.md` §Machine block: "Rendering intent is preserved with the 1.8.9 pipeline … 1.8.9
     implementation (`thermalexpansion.render.MachineModel` …)" (baked model, no TESR). `CF1-3`
     deletes `RenderMachine`.

4. **Copy A — energy API collision (within `PORTING_LOG.md`).**
   - `S1-D1`: local namespace kept "instead of preserving the shaded `buildcraft.api.power` package.
     Reason: … would collide on the classpath".
   - `S2-D7`: "the collision fear was unfounded … The shaded `buildcraft.api.power` types are back."
     (`S1-D1` is struck through but its text remains alongside `S2-D7`.)

5. **Copy A — slice 6 smoke assertion count.**
   - `evidence\slice6_smoke_summary.txt`: "asserts_matched=7 **(expected 6)**".
   - `TEST_MATRIX.md` §Slice 6: "`asserts_matched=7`, 0 exceptions" (reported as PASS with no
     "expected" mention).

6. **Copy A — CoFH Core / framework completion (`FEATURES.md` vs `FEATURE_LEDGER.md`).**
   - `FEATURES.md`: "CoFH Core framework | adapted | **done** (slice 1; grows per slice)";
     "TE base block/tile classes | adapted | **done** (slice 1…)".
   - `FEATURE_LEDGER.md` §CoFH Core foundation: rows C01..C17 mostly "**not-started**"; §Thermal
     Expansion framework rows T01..T10/T14/T16/T17/T19/T20 "**not-started**".

7. **Copy A — deploy target.** `HANDOFF.md` §Where things are / `STATE.md` §Environment /
   `PORT_PLAN.md` §Rules: `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods`; Copy B
   `PORTING_STATUS.md` D13: `PrismLauncher instances\1.8.9\` ("Older doc references to `1.8.9(6)`
   were stale"). (Across copies, different instances.)

8. **Copy B — energy cell synchronisation described two ways.**
   - `ARCHITECTURE.md` §13.3: "GUI sync: vanilla `ICrafting.sendProgressBarUpdate` shorts, 16 indices
     … 3+4=energy lo/hi (**capacity FIRST …**)".
   - `SESSION_HANDOFF.md` §6: "S31 progress bars truncate to short: capacity+energy split across 4
     bars, capacity first; full live map is now **16 bars**" vs `PORTING_STATUS.md` §3/§13: "bars
     **20-25** 16-bit pairing" for the Cells container.

9. **Copy B — Dynamo status.**
   - `FEATURES.md` §Dynamos: "[x] **COMPLETE** (milestone, deployed + built, pending user test loop)".
   - `RENDERING.md` §R2: "**[~] IMPLEMENTED** (built + jar-verified, pending user test loop)".
   - `PORTING_STATUS.md` §1: "Dynamo build SHA256 **pending user verification**".

10. **Copy B — "no feature may begin" (stale rule vs completed work).**
    - `PORTING_STATUS.md` §4: "No other feature may begin until the Pulverizer is implemented, tested,
      visually verified, polished, documented, and committed (user directive)."
    - `PORTING_STATUS.md` §1: thirteen machines + device family + dynamos already committed.

11. **Copy B — deploy instance inside `PORTING_LOG.md` vs `PORTING_STATUS.md`.**
    - `PORTING_LOG.md` §"Session 2": deployed to "`PrismLauncher/instances/1.8.9(6)/minecraft/mods/`".
    - `PORTING_STATUS.md` D13: "Deploy/test instance is PrismLauncher `instances\1.8.9\` … Older doc
      references to `1.8.9(6)` were stale." (later override of an earlier statement).

12. **Cross-copy — mod version / upstream source.**
    - Copy A `ASSUMPTIONS.md`: MOD_ID "v2.4.6.0 + CoFH Core v1.5.2.5"; SOURCE_VERSION "1.5.2".
    - Copy B `ARCHITECTURE.md` §1: "v1.7.10R4.1.5"; `DEPENDENCIES.md`: "TE 4.1.5".

13. **Copy B — `FIX_SUMMARY.md` fix vs `PORTING_STATUS.md`.** `FIX_SUMMARY.md` §Verification states
    "BUILD SUCCESSFUL" and "User confirmed: 'it worked'". `PORTING_STATUS.md` §6 records the same class
    ("ActuallyAdditions RF-API classpath crash (`EnergyStorage.setCapacity` NoSuchMethodError)") as
    resolved via "own `EnergyStorageAdv` subclass", while `FIX_SUMMARY.md` describes reflection
    fallbacks in `TileMachineBase.applyClientEnergy()`. Two different stated fixes for the same
    classpath symptom (not resolved here).

---

## Q. Outdated / Deprecated Docs

### Copy A

- **`STATE.md` "Last updated: 2026-11-20"** — stale vs the 2026-11-30 slice-6 closure recorded in
  `PORTING_STATUS.md`, `HANDOFF.md`, `CLIENT_TEST.md`, `TEST_MATRIX.md`, and within `STATE.md` itself
  (§Gate status). §Next action still says "awaiting the user's client test".
- **`API_DELTA.md` §Open API work** — mixed tense: "Later slices: gates/triggers, transport pipes,
  **tesseract linking (done)**, fluids, **Conduit grids, engines**" although conduits/engines/tesseracts
  are already done (per `PORTING_STATUS.md`).
- **`FEATURE_LEDGER.md`** — many C/T rows still "not-started" and S-rows' prose predates closure
  (e.g. `S2.7` "deferred", `T09` "not-started") while `FEATURES.md`/`PORTING_STATUS.md` mark them done.
- **`PORTING_LOG.md` `S1-D4`** — describes `RenderMachine` TESR + `builtin/entity`, superseded by
  `CF1-2`/`CF1-3` (baked model, TESR deleted) but the row text is not struck through.
- **`PORTING_LOG.md` `S1-D1`/`DEV-04`** — kept as struck-through text after `S2-D7` reverted them.
- **`PORT_PLAN.md` §Phase order item 4** — lists a forward sequence ("devices (energy cell, then
  engines, then lamp, tank)") that partly contradicts actual order (slice 4 = conduit+hammer,
  slice 5 = tesseracts, slice 6 = fluids) — plan vs execution.
- **`TEST_MATRIX.md`** references multiple `evidence\*.ps1`/`.log`/phase files that are absent from
  disk (only `.txt` present).
- **`ASSUMPTIONS.md`** number skipping: assumptions jump "#2 … #4" (no #3) — a numbering defect.

### Copy B

- **`PORTING_STATUS.md` §4 "Not started"**: "No other feature may begin until the Pulverizer is
  implemented…" — obsolete; pulverizer+machines+devices committed.
- **`ARCHITECTURE.md`** header: "§11 plans were decided during implementation; outcomes recorded in
  §13" while §11/§12 remain "PROPOSED, not implemented" text.
- **`FEATURES.md`** header "State as of 2026-10-24" but the status key does not define `[x]` used in
  §Dynamos.
- **`SESSION_HANDOFF.md`** still framed around session 2 ("What we were trying to accomplish (session
  2…)") with later state layered on top; deploy-instance line names `1.8.9` while `PORTING_LOG.md`
  §Session 2 still shows `1.8.9(6)`.
- **`DEPENDENCIES.md` §1.7** — CCL/CCModel "slated for removal" while the port already ships no CCL
  path (per `FEATURES.md`/`PORTING_STATUS.md`).
- **`FIX_SUMMARY.md`** — a single-issue snapshot ("# Fix Summary: Client Energy GUI Sync") that does
  not state the mod version or date; narrow in scope relative to the other status docs.

---

## Notes on scope limits of this audit

- Only prose `.md` and documentation `.txt` files were read in full or sampled; `.java`, `.json`,
  `.png`, `.gradle`, licenses, the Forge changelog, texture placeholders and build outputs were
  excluded as instructed.
- `PORTING_LOG.md` files (105 KB and 157 KB) were read at their first ~130 lines, all headings via
  grep, and the decision/bug/fix sections; not every line was read.
- No claim of completeness is made. Absence of a topic in a doc is recorded as NOT STATED for that
  doc, not as evidence the topic is absent from the code.
