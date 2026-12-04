# 08 — FINAL DOCUMENTATION ARCHITECTURE
### Minecraft 1.8.9 Mod Porting Framework — proposed structure for review

- **Status:** proposal only. **No final documentation is populated here.**
- **Inputs reviewed:** `staging/00_DOCUMENTATION_INVENTORY.md`; all 12 files under `staging/extractions/` (216 records); `staging/01_UNIVERSAL_CANDIDATES.md`; `staging/02_SUBSYSTEM_PATTERNS.md`; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md`; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md`; `staging/05_REJECTED_APPROACHES.md`; `staging/06_UNRESOLVED_QUESTIONS.md`; `staging/07_DOCUMENTATION_CONFLICTS.md`.
- **All original documents and source remain unmodified.**

---

## 1. Design principles

1. **One authoritative home per fact or rule.** Every technical explanation lives in exactly one final document. All other documents reference it by filename + heading (or by record ID).
2. **Separation of concerns.** Universal rules, vanilla reference, Forge reference, subsystem recipes, failures, limitations, mod docs, workflow, build/test, and AI instructions are distinct documents.
3. **Entry point is thin.** `SKILL.md` routes; it does not restate technical content.
4. **Evidence is frozen, not copied.** `staging/` remains the immutable evidence layer (audit + extraction records + analysis). Final docs *cite* record IDs; they do not re-quote raw evidence at length.
5. **Claims carry a verification level** drawn from one taxonomy (home: `docs/BUILD_AND_TESTING.md`).
6. **Contradictions are preserved, never silently resolved.** Their live summary home is `docs/KNOWN_LIMITATIONS.md`; the full register stays in `staging/07_DOCUMENTATION_CONFLICTS.md`.
7. **No cross-mod transfer without evidence.** Mod docs and subsystem docs must state applicability; universal claims must be traceable to ≥2 independent mods.
8. **Separation of "fact", "recipe", and "process".** Vanilla/Forge reference = facts; subsystem files = recipes/decision trees; workflow/build = process.

---

## 2. Proposed directory tree

```
Minecraft-1.8.9-Mod-Porting-Framework/
├── SKILL.md                              # Entry point + routing + workflow summary (skill frontmatter)
├── AGENTS.md                             # AI operating instructions (behaviour, guardrails, evidence discipline)
├── README.md                             # Human overview + document map
├── MAINTENANCE.md                        # How to add/update docs, authority rules, review, ID scheme
├── PROVENANCE.md                         # Where evidence lives; audit trail; version of the framework
├── docs/
│   ├── PORTING_RULES.md                  # 1. Universal porting rules (principles/policy)
│   ├── GLOSSARY.md                       # Terms: MCP, SRG, RF, TESR, AT, mixin, etc.
│   ├── PORTING_WORKFLOW.md               # 8. Process, phases, milestones, gates, status model
│   ├── BUILD_AND_TESTING.md              # 9. Toolchain, build, reobf, deployment, verification taxonomy
│   ├── REJECTED_APPROACHES.md            # 5. Common mistakes & rejected approaches
│   ├── KNOWN_LIMITATIONS.md              # 6. Known limitations, open gaps, conflict summaries
│   ├── reference/
│   │   ├── MINECRAFT_1.8.9.md            # 2. Vanilla 1.8.9 technical reference
│   │   └── FORGE_1.8.9.md                # 3. Forge 1.8.9 technical reference
│   └── subsystems/                       # 4. Reusable subsystem implementation patterns
│       ├── REGISTRIES_AND_LIFECYCLE.md
│       ├── EVENTS.md
│       ├── CLIENT_SERVER_SEPARATION.md
│       ├── MODELS_AND_TEXTURES.md
│       ├── BLOCKS_AND_ITEMS.md
│       ├── ITEMS_AND_INVENTORY.md
│       ├── RENDERING.md
│       ├── TILE_ENTITIES_AND_DATA.md
│       ├── NETWORKING.md
│       ├── GUI_AND_CONTAINERS.md
│       ├── ENERGY_AND_CAPABILITIES.md
│       ├── WORLDGEN.md
│       ├── CONFIGURATION.md
│       ├── COMPATIBILITY.md
│       └── MIXINS_AND_ACCESS_TRANSFORMERS.md
├── mods/                                 # 7. Individual mod documentation
│   ├── INDEX.md                          # Mod inventory + status board (single source of mod status)
│   ├── <mod-id>.md                       # one per mod (created from templates/MOD_DOC_TEMPLATE.md)
│   └── ...
├── templates/                            # Documents that are copied, not read
│   ├── MOD_DOC_TEMPLATE.md
│   ├── KNOWLEDGE_RECORD_TEMPLATE.md      # the 11-field record used in staging/extractions
│   ├── EVIDENCE_TEMPLATE.md              # how to record build/hash/smoke evidence
│   └── MODULE_STATUS_TEMPLATE.md         # per-milestone status entry
└── staging/                              # FROZEN evidence layer (not rewritten)
    ├── 00_DOCUMENTATION_INVENTORY.md
    ├── 01..07 analysis
    ├── _audit/
    └── extractions/
```

**Why this improves on the current layout:** today the knowledge is spread across ~150 port documents plus the staging analysis, with no authority boundaries. This tree gives each of the ten required separations exactly one directory/file, keeps `staging/` as an immutable citation target, and makes `SKILL.md` a routing layer rather than a mega-doc.

**Optional skill installation:** the tree root doubles as an OpenCode skill package. If installed under `.opencode/skills/minecraft-1.8.9-mod-porting/`, only `SKILL.md`, `AGENTS.md`, `docs/`, `mods/`, and `templates/` need ship; `staging/` can remain in the source repo as provenance.

---

## 3. Document specifications

Each entry: **Filename · Purpose · Scope · Audience · Should contain · Must not contain · Relationships.**

### 3.0 `SKILL.md` — entry point and workflow guide
- **Purpose:** the single entry point an agent/human opens first; routes to the right document and summarises the porting workflow.
- **Scope:** orientation, routing, the high-level phase list, hard rules, and a "when to read what" table. **Not** technical detail.
- **Audience:** AI agents (primary), new contributors.
- **Should contain:** skill frontmatter (name/description/triggers); a routing table (task → document); a one-screen workflow summary (Phase 0→N, gates); the top ~10 hard rules (evidence discipline, one-home rule, no cross-mod transfer, no silent conflict resolution); links to `AGENTS.md` and `docs/PORTING_WORKFLOW.md`.
- **Must not contain:** API facts, per-subsystem recipes, per-mod status, build commands, evidence tables. (Those live in the referenced docs.)
- **Relationships:** links to every top-level doc; nothing links "up" into `SKILL.md` except `README.md`.

### 3.1 `README.md` — human overview
- **Purpose:** human-facing introduction and map.
- **Scope:** what the framework is, the directory map, how the docs relate, where evidence lives.
- **Audience:** humans; secondary for agents.
- **Should contain:** short overview; rendered document map; the authority matrix (or link to `MAINTENANCE.md` §authority).
- **Must not contain:** technical content; duplicated workflow.
- **Relationships:** mirrors `SKILL.md` in human form; links to `MAINTENANCE.md` and `PROVENANCE.md`.

### 3.2 `AGENTS.md` — AI operating instructions
- **Purpose:** how an AI agent must behave while porting.
- **Scope:** operating discipline, guardrails, evidence requirements, status/claim rules, when to stop and ask.
- **Audience:** AI agents.
- **Should contain:** the seven epistemic rules from the audit (never assume completeness; proposed ≠ verified; no cross-mod transfer; never invent; never silently resolve contradictions; preserve source docs); the verification taxonomy (referencing `BUILD_AND_TESTING.md`); how to record evidence and write mod status; how to open an unresolved question; the requirement to cite record IDs; the "one-home" reference rule.
- **Must not contain:** subsystem recipes, API facts, or per-mod histories.
- **Relationships:** referenced by `SKILL.md`; references `docs/BUILD_AND_TESTING.md` (taxonomy) and `docs/KNOWN_LIMITATIONS.md` (open items).

### 3.3 `docs/PORTING_RULES.md` — 1. Universal porting rules
- **Purpose:** the durable, cross-mod principles derived from Category A.
- **Scope:** rules demonstrated to apply broadly to 1.8.9 Forge porting (the ~24 candidates, distilled to rules).
- **Audience:** all porters.
- **Should contain:** one rule per section, each stated as a rule + rationale + applicability (universal / version-specific / Forge-specific / mod-specific) + the candidate IDs (U-0xx) and underlying record IDs it derives from. Examples: "verify reobf by two-direction `javap`, never trust `:reobfJar` ran"; "separate client-only code from common/`@ObjectHolder`"; "use explicit `display` transforms"; "substitute RF/mod-local for absent Forge Energy".
- **Must not contain:** the underlying API detail (link to `reference/*`); the step-by-step build procedure (link to `BUILD_AND_TESTING.md`); per-mod narratives (link to `mods/*`).
- **Relationships:** derives from `staging/01_UNIVERSAL_CANDIDATES.md`; each rule points to the subsystem file that implements it and to the reference file that documents the underlying fact.

### 3.4 `docs/reference/MINECRAFT_1.8.9.md` — 2. Vanilla technical reference
- **Purpose:** the authoritative home for **vanilla 1.8.9 engine/API facts**.
- **Scope:** vanilla classes/behaviours that ports repeatedly hit: JSON model/blockstate rules (`parent` XOR `elements`, `builtin/generated`, `block/cube`, `display`), texture stitching/atlas dimensions, `ItemStack` shape (no `isEmpty`/`EMPTY`, private tag), `World.getWorldTime` vs `getTotalWorldTime`, `Item`/`Block.getRegistryName()` returning `String`, `ICrafting.sendProgressBarUpdate` short, GUI base behaviour (`GuiContainer` self-dim), TESR base / `GlStateManager`, chunk packets carrying only `writeToNBT`, NBT id-as-string, comparator formula, worldgen determinism traps (HashMap order, RNG draw order, biome transposition, height-map rule, fdlibm math).
- **Audience:** porters and subsystem-doc authors.
- **Should contain:** per-fact entry with: identity, 1.8.9 behaviour, contrast with later versions, evidence citation (record ID), version applicability.
- **Must not contain:** Forge-only APIs (→ `FORGE_1.8.9.md`); implementation recipes (→ subsystem files); toolchain/build (→ `BUILD_AND_TESTING.md`).
- **Relationships:** consumed by all subsystem docs and by `FORGE_1.8.9.md`; the single home for U-005/U-006/U-008/U-013/U-015/U-024-class facts.

### 3.5 `docs/reference/FORGE_1.8.9.md` — 3. Forge technical reference
- **Purpose:** the authoritative home for **Forge 1.8.9 API facts**.
- **Scope:** registry model (`GameRegistry`+`setRegistryName`, lowercase, no `RegistryEvent.Register`, no `IForgeRegistry*`), `@ObjectHolder` force-load/injection timing, FML `SideTransformer`, two event buses, `@Mod.EventHandler`, capabilities (`AttachCapabilitiesEvent` asymmetry, no `Capability.cast`), `SimpleNetworkWrapper`/`IMessageHandler`/`addScheduledTask`, access transformers + `FMLAT`/`FMLCorePlugin`, `FMLMissingMappings`/`MissingMapping`, absent Forge Energy, `MCMultiPart`, `isModLoaded`, entity renderer registration (`IRenderFactory`), worldgen hooks, capital-`Forge` id.
- **Audience:** porters and subsystem-doc authors.
- **Should contain:** per-API entry with identity, 1.8.9 form, contrast with later versions, evidence citation, applicability.
- **Must not contain:** vanilla facts (→ `MINECRAFT_1.8.9.md`); recipes (→ subsystems); build/reobf mechanics (→ `BUILD_AND_TESTING.md`).
- **Relationships:** links to `MINECRAFT_1.8.9.md` for vanilla bases; consumed by subsystems.

### 3.6 `docs/subsystems/*.md` — 4. Reusable subsystem implementation patterns
- **Purpose:** the authoritative home for **how to implement each subsystem** (recipes, decision trees, checklists), referencing the two reference files for facts.
- **Scope:** one file per subsystem (list below).
- **Audience:** porters implementing that subsystem.
- **Should contain (each file):** a short "what this subsystem covers"; a decision tree/flow; the pattern(s) with applicability and **failure modes** (link to `REJECTED_APPROACHES.md`); required references into `reference/*`; verification expectations; a checklist; and the relevant record ID ranges.
- **Must not contain:** restated vanilla/Forge API facts (reference them); the build/deploy procedure (→ `BUILD_AND_TESTING.md`); per-mod status (→ `mods/*`); the full failed-approach catalogue (summarise and link).
- **Relationships:** reference `MINECRAFT_1.8.9.md`/`FORGE_1.8.9.md`; referenced by `mods/*` and by rules in `PORTING_RULES.md`.

Per-file specs:

| File | Authoritative for | References (facts) | Must not restate |
|---|---|---|---|
| `REGISTRIES_AND_LIFECYCLE.md` | preInit registration, registry-name rules, `@ObjectHolder` usage, save-compat remaps | Forge ref (registries, `@ObjectHolder`, `FMLMissingMappings`) | vanilla ItemStack etc. |
| `EVENTS.md` | choosing/registering handlers, bus selection, instance registration, side-safe events | Forge ref (buses, `SideTransformer`) | networking scheduling |
| `CLIENT_SERVER_SEPARATION.md` | proxy structure, side annotations, keep client types out of common classes | Forge ref (`SideTransformer`, `@ObjectHolder`), MC ref (`ModelResourceLocation`) | model recipes |
| `MODELS_AND_TEXTURES.md` | JSON model/blockstate authoring, bake registration, stitching, asset layout | MC ref (model rules, stitching, ItemStack-not) | rendering/TESR |
| `BLOCKS_AND_ITEMS.md` | block/item construction, blockstate variants, render types, drops/pick-block | MC ref, Forge ref | held transforms (see ITEMS) |
| `ITEMS_AND_INVENTORY.md` | item models/`display` transforms, item NBT, inventory slots, offhand, armor | MC ref (ItemStack, display), Forge ref (capabilities) | TE container internals |
| `RENDERING.md` | baked vs TESR decision, `ISmartBlockModel`, `GlStateManager`, vertex formats, layers, entity renderers | MC ref, Forge ref (`IRenderFactory`) | model JSON rules |
| `TILE_ENTITIES_AND_DATA.md` | TE registration, NBT, `shouldRefresh`, metadata, sync, chunk guards | MC ref (NBT, chunk packets, World time), Forge ref | networking specifics |
| `NETWORKING.md` | SNW setup, message classes, discriminators, main-thread scheduling, TE sync | Forge ref (SNW, addScheduledTask) | TE NBT layout |
| `GUI_AND_CONTAINERS.md` | GuiContainer base, slot mapping, shift-click, progress bars, tabs | MC ref (GuiContainer, `sendProgressBarUpdate`) | networking sync internals |
| `ENERGY_AND_CAPABILITIES.md` | energy abstraction choice, decoupling from version-unstable bases, RF vendoring, capabilities | Forge ref (absent Forge Energy, capabilities) | cross-mod license policy (see COMPATIBILITY) |
| `WORLDGEN.md` | determinism rules, structure phases, biome registry, cascading-generation guard | MC ref (determinism traps), Forge ref (biome hooks) | brainstorming project details (link to `mods/`) |
| `CONFIGURATION.md` | config handling and key-preservation (documented gap — see §10) | Forge ref | — |
| `COMPATIBILITY.md` | soft-deps, `isModLoaded` guards, vendoring policy, classpath-clash mitigation | Forge ref (`isModLoaded`), subsystem ENERGY | energy math |
| `MIXINS_AND_ACCESS_TRANSFORMERS.md` | mixin wiring, SRG-direct/refmap-less, AT re-derivation, coremod policy | Forge ref (ATs, coremod manifest) | build reobf procedure |

### 3.7 `docs/REJECTED_APPROACHES.md` — 5. Common mistakes & rejected approaches
- **Purpose:** the authoritative catalogue of approaches that failed, and why.
- **Scope:** definitive in-game rejections and conditional/environment-specific failures, plus recurring "mistake classes".
- **Audience:** porters and reviewers.
- **Should contain:** grouped by subsystem; each entry: what was attempted, why it failed (or "cause not established"), what replaced it, definitive vs conditional, evidence citation/record ID; a top summary of definitive rejections (baked-cable prototype, coremod removal, etc.); the "silent failure" traps (e.g. `register(Class)` no-op) even if technically not "rejected".
- **Must not contain:** the working solution in full (link to the subsystem file); unproven guesses presented as fact.
- **Relationships:** derives from `staging/05_REJECTED_APPROACHES.md`; referenced from subsystem "failure modes" and from `KNOWN_LIMITATIONS.md`.

### 3.8 `docs/KNOWN_LIMITATIONS.md` — 6. Known limitations
- **Purpose:** the authoritative summary of what the framework **cannot yet** rely on: open gaps, unproven claims, and documentation conflicts.
- **Scope:** limitations, unresolved questions, verification gaps, and conflict summaries (full register in staging).
- **Audience:** porters, reviewers, maintainers.
- **Should contain:** (a) ecosystem limitations (absent APIs, competing ports with no authority, dangling evidence); (b) open questions with required investigation; (c) a conflict summary table (`CONFLICT-ID`, topic, status, blocking?) linking to `staging/07_DOCUMENTATION_CONFLICTS.md`; (d) a "do not rely on these claims yet" list.
- **Must not contain:** resolutions (there are none); restated technical rules; the full 182-item register (link to staging).
- **Relationships:** summarises `staging/06_UNRESOLVED_QUESTIONS.md` + `staging/07_DOCUMENTATION_CONFLICTS.md`; referenced by `SKILL.md`/`AGENTS.md` and by subsystem docs.

### 3.9 `docs/PORTING_WORKFLOW.md` — 8. Porting workflow and milestones
- **Purpose:** the authoritative process document.
- **Scope:** phases, milestones, gates, milestone approval, status model, handoff, feature-slicing.
- **Audience:** porters and AI agents.
- **Should contain:** Phase 0 (scaffold/toolchain) → Phase N (release) with entry/exit gates; milestone pattern (one feature per milestone, user picks next — the EU/BuildCraft pattern); status vocabulary (asserted/build/server/user/verified) referencing `BUILD_AND_TESTING.md`; a status-file template pointer (`templates/MODULE_STATUS_TEMPLATE.md`); handoff checklist.
- **Must not contain:** build commands (link to `BUILD_AND_TESTING.md`); API facts.
- **Relationships:** referenced by `SKILL.md`; uses `templates/MODULE_STATUS_TEMPLATE.md`; mod docs follow it.

### 3.10 `docs/BUILD_AND_TESTING.md` — 9. Build and testing procedures
- **Purpose:** the authoritative home for the **toolchain, build/reobf, deployment, and verification taxonomy**.
- **Scope:** ForgeGradle 2.1 / Gradle 2.7 / JDK 8 / Forge 11.15.1.2318 / MCP `stable_22`; offline mirror; clean-build discipline; reobfuscation and two-direction `javap`; deploy-before-smoke + hash receipts; dedicated-server smoke; asset lint; evidence recording; the verification taxonomy; AT re-derivation; coremod policy.
- **Audience:** porters and AI agents.
- **Should contain:** pinned toolchain contract; step-by-step build/verify/deploy ritual; the verification taxonomy (single home); evidence template guidance; known toolchain pitfalls (record IDs `BUILD-*`).
- **Must not contain:** subsystem implementation recipes; API facts; per-mod status.
- **Relationships:** the ONLY home of the verification taxonomy; referenced by every status/evidence discussion; uses `templates/EVIDENCE_TEMPLATE.md`.

### 3.11 `mods/INDEX.md` and `mods/<mod>.md` — 7. Individual mod documentation
- **`mods/INDEX.md` purpose:** the single source of mod inventory and status.
- **Scope:** one row per mod: name, source version → 1.8.9, location, authored status, verification level, doc link.
- **Must not contain:** subsystem recipes or API facts.
- **`mods/<mod>.md` purpose (per mod):** that mod's architecture, status, milestones, known issues, and its **deviations**.
- **Scope:** mod-specific only.
- **Audience:** anyone continuing that mod.
- **Should contain (from `templates/MOD_DOC_TEMPLATE.md`):** identity/provenance; target stack; architecture summary; milestone/status table; implemented subsystems; known issues; mod-specific deviations (e.g. offhand slot, Baubles 8th slot, Tinkers Mantle); testing evidence; **links** to the subsystem/reference docs it relies on; unresolved items.
- **Must not contain:** restated universal rules, API facts, or other mods' content. Mod-specific technical facts (`ITEM-001`…, `WORLDGEN-017/018/019`, `GUI-004`, etc.) live **only** here.
- **Relationships:** references `docs/subsystems/*` and `docs/reference/*`; `INDEX.md` references each mod doc.

### 3.12 `docs/GLOSSARY.md`
- **Purpose:** shared vocabulary (MCP, SRG, RF, TESR, TEISR, AT, mixin, `@ObjectHolder`, `ISmartBlockModel`, etc.).
- **Scope:** terms used across the docs; one definition each.
- **Must not contain:** tutorials or API detail.
- **Relationships:** linked from `SKILL.md`; referenced by all docs.

### 3.13 `templates/*`
- **`KNOWLEDGE_RECORD_TEMPLATE.md`:** the 11-field record (Origin/Problem/Root Cause/Incorrect Approaches/Correct Solution/Technical Explanation/Applicability/Verification/Evidence/Limitations) — matches `staging/extractions`.
- **`EVIDENCE_TEMPLATE.md`:** how to record build logs, hashes, smoke output, screenshots.
- **`MODULE_STATUS_TEMPLATE.md`:** per-milestone status entry using the verification taxonomy.
- **`MOD_DOC_TEMPLATE.md`:** the mod-doc skeleton.
- **Purpose/scope:** copy-only documents; not read as reference. **Must not contain** project-specific content.

### 3.14 `MAINTENANCE.md`
- **Purpose:** how the documentation system is maintained.
- **Scope:** the authority matrix; the one-home rule; how to add a fact/rule; how to update a mod doc; how to open/close an unresolved question; how to add a conflict without resolving it; when to promote a pattern to universal; ID conventions.
- **Audience:** maintainers.
- **Must not contain:** technical content.
- **Relationships:** referenced by `README.md`; governs all docs.

### 3.15 `PROVENANCE.md`
- **Purpose:** record where the framework's knowledge came from and how confident it is.
- **Scope:** the chain audit → extraction → analysis; the frozen `staging/` layer; the framework version/date; the list of source mods.
- **Must not contain:** technical rules.
- **Relationships:** links to `staging/` files; cited by evidence entries.

---

## 4. Authority matrix (single home per topic)

| Topic | Authoritative home | Everywhere else |
|---|---|---|
| Vanilla 1.8.9 engine/API facts | `docs/reference/MINECRAFT_1.8.9.md` | reference it |
| Forge 1.8.9 API facts | `docs/reference/FORGE_1.8.9.md` | reference it |
| Universal porting principles | `docs/PORTING_RULES.md` | reference it |
| Subsystem recipes/decision trees | `docs/subsystems/<file>.md` | reference it |
| Build/reobf/deploy/reobf mechanics | `docs/BUILD_AND_TESTING.md` | reference it |
| Verification taxonomy | `docs/BUILD_AND_TESTING.md` | reference it |
| Failed approaches | `docs/REJECTED_APPROACHES.md` | link to it |
| Open gaps / conflicts | `docs/KNOWN_LIMITATIONS.md` (summary) + `staging/07` (full) | link to it |
| Process/milestones/gates | `docs/PORTING_WORKFLOW.md` | reference it |
| Per-mod architecture/status/deviations | `mods/<mod>.md` | `mods/INDEX.md` summarises |
| AI behaviour/guardrails | `AGENTS.md` | `SKILL.md` links |
| Document map/routing | `SKILL.md` (agent) / `README.md` (human) | — |
| Evidence (raw) | `staging/` (frozen) | cited by record ID |

### 4.1 Worked examples of the one-home rule
- **"A model cannot declare both `parent` and `elements`."** → defined once in `MINECRAFT_1.8.9.md`; `subsystems/MODELS_AND_TEXTURES.md` says "see MINECRAFT_1.8.9 §<model rules>"; `REJECTED_APPROACHES.md` lists the failure with a link.
- **"`EventBus.register(Class)` registers nothing on 1.8.9."** → defined once in `FORGE_1.8.9.md`; `subsystems/EVENTS.md` and `REJECTED_APPROACHES.md` reference it.
- **"Forge Energy does not exist in 1.8.9."** → `FORGE_1.8.9.md`; `subsystems/ENERGY_AND_CAPABILITIES.md` gives the RF/`EnergyStorageAdv` recipe referencing it.
- **"Verify reobf with two-direction `javap`."** → `BUILD_AND_TESTING.md`; `PORTING_RULES.md` states the rule and links.
- **"Baubles ships 8 slots."** → `mods/baubles.md` only.
- **"Offhand NBT slot 150 / byte −106."** → `mods/offhand.md`; `subsystems/ITEMS_AND_INVENTORY.md` links to it as the worked example.

---

## 5. Duplication-avoidance rules

1. A fact/rule appears in **one** document. Any other mention is a **link** (filename + heading) or a **record ID**.
2. Subsystem docs may state a *consequence* of a reference fact but must link to the reference for the fact itself.
3. `SKILL.md` contains no technical detail; `README.md` contains no technical detail.
4. Mod docs contain no shared rules; they link out and only own mod-specific facts.
5. `REJECTED_APPROACHES.md` owns failures; subsystem docs summarise at most one line and link.
6. `KNOWN_LIMITATIONS.md` owns open items; it never resolves them.
7. Evidence quotes live in `staging/`; final docs cite `RECORD-ID` and at most one short quote.
8. If two final docs need the same explanation, it is extracted to the reference file (fact) or subsystem file (recipe) and both link to it.

---

## 6. Verification taxonomy (single home)

`docs/BUILD_AND_TESTING.md` defines and owns the levels: `ASSERTED`, `BUILD_VERIFIED`, `SERVER_VERIFIED`, `USER_ATTESTED` (documentation), `PARTIALLY_VERIFIED`, `UNVERIFIED`, `REJECTED`, and the original extraction labels (`VERIFIED`, `RUNTIME_VERIFIED`). All status/evidence discussions reference it. This closes the drift noted in the analysis (some docs treated compile success as verification).

---

## 7. ID and citation scheme

- **Record IDs** (`BUILD-001`, `MODEL-014`, `RENDER-020`, …) remain defined in `staging/extractions/`. Final docs cite them; they are not renumbered.
- **Candidate IDs** (`U-001`…) live in `staging/01_UNIVERSAL_CANDIDATES.md`; `PORTING_RULES.md` cites them for provenance.
- **Conflict IDs** (`CONFLICT-001`…) live in `staging/07_DOCUMENTATION_CONFLICTS.md`; `KNOWN_LIMITATIONS.md` cites them.
- **Subsystem cross-references** use filename + heading, e.g. `reference/FORGE_1.8.9.md §Registries`.

---

## 8. Handling contradictions and unknowns (maintenance policy)

- A contradiction is **recorded**, never silently resolved. The summary lives in `KNOWN_LIMITATIONS.md`; the full entry stays in `staging/07`.
- A contradiction is only removed when a **new evidence artifact** resolves it; the resolution then becomes a fact in the appropriate reference/subsystem doc, and the `staging/07` entry is annotated (not deleted) with a pointer.
- Unknown root causes are stated verbatim ("root cause not established in the documentation") and carry an **investigation action**.

---

## 9. Content migration map (staging → final)

| Staging source | Feeds |
|---|---|
| `00_DOCUMENTATION_INVENTORY.md` | `PROVENANCE.md`; `mods/INDEX.md`; `KNOWN_LIMITATIONS.md` (gaps) |
| `extractions/01_build…` (`BUILD-*`) | `BUILD_AND_TESTING.md` |
| `extractions/02_models…` (`MODEL-*`) | `reference/MINECRAFT_1.8.9.md` + `subsystems/MODELS_AND_TEXTURES.md` |
| `extractions/03_rendering…` (`RENDER-*`) | `reference/MINECRAFT_1.8.9.md` + `subsystems/RENDERING.md` |
| `extractions/04_registration…` (`REG-*`) | `reference/FORGE_1.8.9.md` + `subsystems/REGISTRIES_AND_LIFECYCLE.md`, `EVENTS.md`, `CLIENT_SERVER_SEPARATION.md` |
| `extractions/05_networking…` (`NET-*`) | `reference/FORGE_1.8.9.md` + `subsystems/NETWORKING.md` |
| `extractions/06_energy…` (`ENERGY-*`, `COMPAT-*`) | `reference/FORGE_1.8.9.md` + `subsystems/ENERGY_AND_CAPABILITIES.md`, `COMPATIBILITY.md` |
| `extractions/07_tileentity…` (`TE-*`) | `reference/MINECRAFT_1.8.9.md` + `subsystems/TILE_ENTITIES_AND_DATA.md` |
| `extractions/08_mixins…` (`MIXIN-*`) | `reference/FORGE_1.8.9.md` + `subsystems/MIXINS_AND_ACCESS_TRANSFORMERS.md` |
| `extractions/09_items…` (`ITEM-*`) | `subsystems/ITEMS_AND_INVENTORY.md` + `mods/offhand.md`, `mods/baubles.md` |
| `extractions/10_gui…` (`GUI-*`) | `subsystems/GUI_AND_CONTAINERS.md` |
| `extractions/11_worldgen…` (`WORLDGEN-*`) | `subsystems/WORLDGEN.md` + `mods/brainstorming.md` |
| `extractions/12_vanilla_api…` (`API-*`) | `reference/MINECRAFT_1.8.9.md` + `reference/FORGE_1.8.9.md` |
| `01_UNIVERSAL_CANDIDATES.md` | `docs/PORTING_RULES.md` |
| `02_SUBSYSTEM_PATTERNS.md` | `docs/subsystems/*.md` (organisation) |
| `03_VERSION_SPECIFIC_KNOWLEDGE.md` | `mods/*` deltas + `reference/*` version contrasts |
| `04_MOD_SPECIFIC_KNOWLEDGE.md` | `mods/<mod>.md` |
| `05_REJECTED_APPROACHES.md` | `docs/REJECTED_APPROACHES.md` |
| `06_UNRESOLVED_QUESTIONS.md` | `docs/KNOWN_LIMITATIONS.md` |
| `07_DOCUMENTATION_CONFLICTS.md` | `docs/KNOWN_LIMITATIONS.md` (summary; full stays in staging) |

---

## 10. Known gaps this architecture must accommodate

- **Configuration** has no dedicated extraction source; `subsystems/CONFIGURATION.md` will be near-empty until source-derived. It is included so the home exists and no other doc absorbs the topic by default.
- **Competing ports** (Refined Storage A/B, Thermal classic/archive, IC2 1.7.10/1.10.2) have no authority. `mods/INDEX.md` and `KNOWN_LIMITATIONS.md` must surface this rather than pick one.
- **No agent-run client verification** exists anywhere; `USER_ATTESTED` is the ceiling and must be labelled as such.
- **LP and parts of Tinkers/AE1** are plan-only; their mod docs must say so.

---

## 11. Maintenance and review process (summary)

1. New knowledge → add a record to `staging/extractions/<subsystem>.md` using `templates/KNOWLEDGE_RECORD_TEMPLATE.md`.
2. If it is a vanilla/Forge fact → add to the matching reference file.
3. If it is a recipe → add to the matching subsystem file.
4. If it is a failure → add to `REJECTED_APPROACHES.md`.
5. If it is open/contradictory → add to `KNOWN_LIMITATIONS.md` and `staging/07`.
6. If it is mod-specific → add to the mod doc only.
7. A pattern becomes universal only with ≥2 independent mods and a corroborated root cause.

---

## 12. Open questions for review (before population)

1. **Granularity:** is 15 subsystem files appropriate, or should models/blocks/items merge (3→1)? Recommendation: keep `MODELS_AND_TEXTURES`, `BLOCKS_AND_ITEMS`, `ITEMS_AND_INVENTORY` separate because they have distinct failure modes.
2. **Forge vs vanilla boundaries:** should `GlStateManager`/TESR base live in the vanilla reference (currently proposed) or a rendering subsystem fact sheet? Recommendation: vanilla reference (it is a vanilla class).
3. **Reobf ownership:** should reobf live in `BUILD_AND_TESTING.md` (proposed) or a `FORGE` sub-doc? Recommendation: build doc, since it is a ForgeGradle behaviour.
4. **Conflict register:** keep the full 182-entry register in `staging/07` (proposed) or promote a live copy? Recommendation: summary in `KNOWN_LIMITATIONS.md`, full in staging.
5. **Skill packaging:** ship `staging/` with the skill, or keep it repo-side? Recommendation: keep repo-side; cite record IDs from the shipped docs.
6. **Mod doc set:** create docs for all 12 core + 5 supplementary projects, or start with the core 12? Recommendation: `INDEX.md` covers all; bodies written when work resumes.

---

*Proposal only. No final documentation populated. The current `staging/` chain (audit → extractions → analysis) is unchanged and remains the frozen evidence layer.*
