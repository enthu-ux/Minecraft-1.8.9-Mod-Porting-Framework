# PORTING_PRINCIPLES
### Minecraft 1.8.9 Mod Porting Framework — universal porting core

- **Status:** populated from the approved architecture (`staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md`).
- **Evidence base:** `staging/01_UNIVERSAL_CANDIDATES.md` (candidates `U-001`…`U-024`) and the 216 records in `staging/extractions/`. Every rule below cites the evidence it is derived from.
- **Scope:** durable, cross-mod principles and rules. This document **does not** restate API facts (→ `TARGET_ENVIRONMENT.md` and the planned `docs/reference/*`), implementation recipes (→ planned `docs/subsystems/*`), or build steps (→ `VALIDATION_AND_TESTING.md`).
- **Unresolved items are marked** `UNRESOLVED`; nothing is invented to fill gaps.

---

## 1. Purpose

This is the authoritative home for the porting **principles** that apply across all Minecraft 1.8.9 Forge mod ports. It tells a porter *what must be true of a good port*, and points to where the mechanism lives. It is the first document an agent reads after `SKILL.md`.

## 2. The eight project principles (canonical)

These are the controlling principles. Everything else in this document derives from them.

1. **Faithful port, not rewrite.** Preserve the original mod's architecture and behavior as far as the target environment permits. Do not introduce unnecessary redesigns or new features.
2. **Source authority.** The original mod source is authoritative for intended behavior, mechanics, formulas, recipes, state, NBT, GUI, networking, and rendering intent. The verified target environment is authoritative for 1.8.9 and Forge implementation details.
3. **No guessing.** Do not invent APIs, methods, fields, or behavior. Investigate uncertain details through source inspection, mappings, `javap`, and build/runtime evidence.
4. **Controlled modifications.** Work incrementally using documented milestones. Implement only the current milestone.
5. **Server safety.** Pay particular attention to client/server separation, dedicated-server safety, networking, synchronization, and common side-related crashes.
6. **Evidence-based decisions.** Clearly distinguish verified facts, assumptions, proposed solutions, and unresolved questions.
7. **Documentation.** Every significant implementation decision, discovered problem, and new reusable solution must be documented.
8. **Failure handling.** Prefer explicit failure over silent corruption or invented fallback behavior.

The authority hierarchy behind principle 2 is expanded in `SOURCE_AUTHORITY.md`. The target baseline behind the target environment is in `TARGET_ENVIRONMENT.md`.

## 3. How to decide applicability

Every rule carries an applicability class. Do **not** assume a solution transfers between mods (see §4.A). Classes:

- **UNIVERSAL** — demonstrated across ≥2 independent mods with corroborated root cause.
- **TARGET-VERSION** — a property of 1.8.9/Forge, applied to every port.
- **FORGE-VERSION** — tied to ForgeGradle 2.1 / Forge 2318 / MCP `stable_22`.
- **SOURCE-VERSION** — depends on the original version (1.5.2 / 1.7.10 / 1.9 / 1.10.2 / 1.11.2 / 1.12.2 …).
- **MOD-SPECIFIC** — applies to one mod/architecture only (→ mod docs / `staging/04_MOD_SPECIFIC_KNOWLEDGE.md`).

A pattern is promoted to UNIVERSAL only with ≥2 independent mods and a corroborated root cause (`staging/01_UNIVERSAL_CANDIDATES.md` §0).

---

## 4. Universal porting rules

### A. Authority and evidence (principles 2, 3, 6)

- **R-A1 — Behaviour follows the source; implementation follows the target.** Reproduce the source's formulas, recipes, state layout, NBT keys, GUI layout, and rendering intent; implement them with verified 1.8.9 APIs. *(Principle 2; expanded in `SOURCE_AUTHORITY.md`.)*
- **R-A2 — Never invent an API, method, field, or behaviour.** If an API cannot be located in the target sources/mappings, it is `UNRESOLVED`, not assumed. Evidence: the audit's "no guessing" failures — e.g. the `Capability.cast()` assumption (`REG-013`, `ITEM-010`) and the absent `ModelRegistryEvent` (`API-003`).
- **R-A3 — Prefer explicit failure over an invented fallback.** A missing method/class/asset must fail visibly (`NoSuchMethodError`/`NoClassDefFoundError`/missingno) during testing rather than be masked. *(Principle 8; failure examples `BUILD-010`, `REG-005`, `ENERGY-001`.)*
- **R-A4 — Do not treat a documentation claim as verified.** "Port complete" and "user-verified" are claims until backed by evidence. Evidence: the contested completions in `staging/00_DOCUMENTATION_INVENTORY.md` §3 and the conflicts in `staging/07_DOCUMENTATION_CONFLICTS.md`.
- **R-A5 — Do not transfer a solution between mods without independent evidence.** Applicability must be argued, not assumed. *(Principle 6; basis of `staging/01` equivalence verdicts.)*
- **R-A6 — Record uncertainty; never silently resolve a contradiction.** Preserve both statements and the investigation needed. Evidence: `staging/06_UNRESOLVED_QUESTIONS.md`, `staging/07_DOCUMENTATION_CONFLICTS.md`.

### B. Faithfulness (principle 1)

- **R-B1 — Preserve identity.** Keep registry names, TE ids, NBT keys, config keys, unlocalized names, and the source's architecture unless a rename is required; if renamed, preserve save compatibility deliberately. Evidence: `TE-012`, `REG-014`, `TE-014`.
- **R-B2 — Preserve deliberate source quirks and bugs.** Fix only what the target environment forces; log every deviation. Evidence: BuildCraft preserved source bugs; `staging/00` §7; `TE-013`.
- **R-B3 — Preserve behaviour under identical conditions**, including RNG draw order and iteration order where output is observable. Evidence: `WORLDGEN-001`, `WORLDGEN-002`, `WORLDGEN-008`.
- **R-B4 — No new features and no redesign.** A port may adapt to the target; it may not add or remove gameplay. *(Principle 1.)*

### C. Controlled modification (principle 4)

- **R-C1 — One milestone at a time.** Implement only the current milestone; do not start the next without approval. Evidence: the Extra Utilities / BuildCraft "one feature per milestone, user picks next" pattern (`staging/00` §3; `staging/02` §1).
- **R-C2 — Every milestone has explicit scope and an acceptance gate.** No milestone is "done" until its gate is met under the verification taxonomy (`VALIDATION_AND_TESTING.md`).
- **R-C3 — Commit and hand off per milestone**, recording status, evidence, and the next action. Evidence: the milestone/handoff structure across DartCraft, IC2, BuildCraft, Actually Additions.
- **R-C4 — Keep an open-question queue.** Anything unresolved blocks or informs the next milestone; it must not be hidden in prose. *(Principle 7; `staging/06`.)*

### D. Server safety (principle 5)

- **R-D1 — Separate client-only code from common code.** Client-only types (`IStateMapper`, `ModelResourceLocation`, `TextureAtlasSprite`, etc.) must not appear in common/`@ObjectHolder`/packet class signatures that the dedicated server loads. Evidence: `REG-002`, `REG-006`, `MODEL-009`, `NET-010`.
- **R-D2 — Use a side-aware proxy** for any call to a `@SideOnly(CLIENT)` method reachable from common code. Evidence: `REG-005` (BuildCraft `getCombinedLight` `NoSuchMethodError`).
- **R-D3 — Do not rely on side annotations alone.** FML's `SideTransformer` removes members; a removed static field leaves a dangling `<clinit>` `putstatic`. Evidence: `REG-003`, `MIXIN-016`.
- **R-D4 — Never mutate world/GUI state from a network handler thread.** Schedule onto the game thread. Evidence: `NET-002`, `NET-007`, `GUI-003`.
- **R-D5 — Run a dedicated-server smoke before claiming client/server safety.** Evidence: side bugs caught only by server smokes in Mekanism, IC2, BuildCraft. (`VALIDATION_AND_TESTING.md`.)
- **R-D6 — Use the effective side, not the physical side, in single-player.** Evidence: `TE-008`, `API-015`.

### E. Build and verification (principles 4, 6, 8)

These rules point to the procedure in `VALIDATION_AND_TESTING.md`.

- **R-E1 — Reobfuscation must be explicit and independently verified.** Never trust `:reobfJar` "ran"; verify with two-direction `javap` (mapped call present **and** MCP names absent). Evidence: `BUILD-002`, `BUILD-005`, `BUILD-006`.
- **R-E2 — Deploy the exact artifact you verified, before any dev smoke, with a hash receipt.** Evidence: `BUILD-011`, `BUILD-016`, `BUILD-020`.
- **R-E3 — Do not run bare `gradlew clean`** where it destroys reusable decompiled sources; delete only the stale output subdirectories. Evidence: `BUILD-008`.
- **R-E4 — Call inherited Minecraft methods through `super` or an MC-typed reference**, because reobf does not remap calls owned by the mod class. Evidence: `BUILD-010`.
- **R-E5 — Pin the baseline toolchain; no silent upgrades.** Evidence: `BUILD-001`; baseline in `TARGET_ENVIRONMENT.md`.

### F. Assets and models

- **R-F1 — Author to the 1.8.9 model rules, not later versions.** No `parent`+`elements` together; flat items use `builtin/generated`; cubes use `block/cube`; item transforms require an explicit `display` block. Evidence: `MODEL-001`, `MODEL-002`, `MODEL-003`, `MODEL-018`; mechanism in `TARGET_ENVIRONMENT.md`.
- **R-F2 — All textures live in one stitched atlas; register non-JSON textures explicitly and never twice.** Evidence: `MODEL-011`, `MODEL-014`, `RENDER-019`.
- **R-F3 — `missingno` is a symptom of case/domain/path mismatch; validate with an asset lint.** Evidence: `MODEL-010`, `MODEL-016`.
- **R-F4 — Reproduce rendering *intent*; choose baked vs TESR for correctness, never for performance alone.** Evidence: `RENDER-001`, `RENDER-020` (rejected baked-cable prototype).

### G. Registration and lifecycle

- **R-G1 — Register during preInit via the 1.8.9 API; there is no `RegistryEvent`.** Evidence: `REG-011`, `REG-015`.
- **R-G2 — Bind models at the end of preInit** (there is no `ModelRegistryEvent`), and do not read `@ObjectHolder` fields before injection. Evidence: `MODEL-020`, `API-003`, `REG-004`.
- **R-G3 — Register an event-handler *instance*, not a class.** Evidence: `REG-007`, `MIXIN-010` (silent no-op).
- **R-G4 — Do not register the same registry id twice** (blocks, items, TEs). Evidence: `REG-017`, `TE-001`.

### H. Networking and data

- **R-H1 — Use the 1.8.9 packet system and schedule handlers onto the game thread.** Evidence: `NET-001`, `NET-002`.
- **R-H2 — Persist client-visible state in the NBT the target actually syncs.** Evidence: `TE-005`, `NET-009`.
- **R-H3 — Guard chunk/neighbour probing with an existence check.** Evidence: `TE-009`, `GUI-009`.
- **R-H4 — Use monotonic world time for intervals.** Evidence: `TE-007`, `API-013`.
- **R-H5 — Treat empty `ItemStack` slots as `null`.** Evidence: `API-002`, `ITEM-013`.

### I. Energy and compatibility

- **R-I1 — Substitute the target's real energy model; do not assume Forge Energy.** Evidence: `ENERGY-002`.
- **R-I2 — Decouple storage from version-unstable third-party API bases** so a classpath clash cannot break you. Evidence: `ENERGY-003`, `ENERGY-004`, `ENERGY-010`.
- **R-I3 — Guard optional integrations behind a mod-loaded check and isolate them in compat classes.** Evidence: `COMPAT-006`.
- **R-I4 — Record embedded/vendored dependencies and their licenses.** Evidence: `ENERGY-008`, `COMPAT-007`.

---

## 5. Handling failure and unknowns (principles 3, 6, 8)

- When a problem's cause is not established, write **"root cause not established in the documentation"** and add an investigation action. Do not fill the gap with a guess. (Examples: `RENDER-020`, `RENDER-006`.)
- When a fix is a **workaround**, label it a workaround (e.g. `ENERGY-005` reflection fallback). A workaround is not a proper solution.
- When evidence conflicts, record both and the investigation required. (`SOURCE_AUTHORITY.md` §conflicts; `staging/07_DOCUMENTATION_CONFLICTS.md`.)

## 6. Documentation duty (principle 7)

Every significant decision, discovered problem, and new reusable solution is recorded using the standards in `DOCUMENTATION_STANDARDS.md` (knowledge-record format, ID scheme, one authoritative home, applicability statement, evidence citation, unresolved marking).

## 7. Non-goals

- Not a rewrite or modernisation.
- Not a feature addition or removal.
- Not a mechanism for resolving undocumented contradictions.
- Not a substitute for source inspection.

## 8. References

- `SOURCE_AUTHORITY.md` — authority hierarchy and provenance.
- `TARGET_ENVIRONMENT.md` — the 1.8.9/Forge baseline and target facts.
- `PORTING_WORKFLOW.md` — phases, milestones, gates.
- `VALIDATION_AND_TESTING.md` — build/verify/deploy and the verification taxonomy.
- `DOCUMENTATION_STANDARDS.md` — how to record knowledge.
- `staging/01_UNIVERSAL_CANDIDATES.md` — the 24 candidates these rules derive from.
- `staging/extractions/` — the 216 underlying records (cite by ID).
- `staging/07_DOCUMENTATION_CONFLICTS.md` — the conflict register (not resolved).

*Populated 2026-12-04 from the approved architecture. No technical fact has been invented; unresolved items are marked.*
