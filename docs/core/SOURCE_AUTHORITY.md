# SOURCE_AUTHORITY
### Minecraft 1.8.9 Mod Porting Framework — authority, provenance, and conflicts

- **Status:** populated from the approved architecture (`staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md`).
- **Evidence base:** `staging/00_DOCUMENTATION_INVENTORY.md`, `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md`, `staging/04_MOD_SPECIFIC_KNOWLEDGE.md`, `staging/06_UNRESOLVED_QUESTIONS.md`, `staging/07_DOCUMENTATION_CONFLICTS.md`, and the `staging/extractions/` records cited inline.
- **Scope:** defines *what is authoritative for what*, how to obtain evidence, and how to handle competing sources and contradictions. It does not restate technical mechanisms (→ `TARGET_ENVIRONMENT.md`, `VALIDATION_AND_TESTING.md`).

---

## 1. Purpose

To make every port decision traceable to a defined authority, and to prevent two failure modes observed across the audited ports: (a) **inventing** implementation details, and (b) **treating a claim as verified**. This implements project principles 2 (source authority), 3 (no guessing), and 6 (evidence-based decisions).

## 2. Authority hierarchy

When two sources disagree, the higher authority wins **for the scope it governs** (see §3). If neither is authoritative for a question, the question is `UNRESOLVED`.

| Rank | Authority | Governs | Not authoritative for |
|---|---|---|---|
| 1 | **Original mod source** (the version being ported) | Intended behaviour, mechanics, formulas, recipes, state layout, NBT keys, GUI layout/logic, networking intent, rendering intent, config semantics | 1.8.9 API shape (that is rank 2) |
| 2 | **Verified target environment** (Minecraft 1.8.9 + Forge 11.15.1.2318) | API/class/method/field facts, engine behaviour, sync semantics, side behaviour, model/asset rules | game design/intent (that is rank 1) |
| 3 | **Decompiled target sources + mappings + `javap`/bytecode** | Concrete proof of what exists in the target (names, descriptors, presence/absence) | design intent |
| 4 | **Port documentation & evidence logs** (build logs, smokes, hashes) | Evidence that something was built/tested; status claims | intended behaviour; API truth |
| 5 | **Later-version source (1.9+/1.12+)** | A hint of intent — **never** a 1.8.9 API fact | anything on 1.8.9 |

Rules:
- **Behaviour → rank 1.** If the source defines a formula/recipe/state, the port reproduces it even if it looks odd (`R-B2`, `R-B3`; e.g. preserved BuildCraft source bugs; `TE-013`).
- **Implementation → rank 2.** If the source calls an API that does not exist on 1.8.9, the target defines the replacement; the port adapts (`R-A1`).
- **Presence/absence → rank 3.** Claims like "`ModelRegistryEvent` absent" are settled by reading the target sources / `javap`, not by memory (`API-003`, `REG-011`, `REG-016`, `REG-013`).
- **Rank 4 is evidence, not truth.** A doc saying "complete" is a claim; see §5.

## 3. Scope boundaries between rank 1 and rank 2

| Question type | Authority | Example |
|---|---|---|
| "What should the machine do / how is energy computed?" | source (rank 1) | CoFH energy formulas; `TE-015` comparator formula |
| "What NBT keys / state layout?" | source (rank 1) | disk-state persistence; `TE-010`, `TE-005` |
| "What does the GUI look like / which slots?" | source (rank 1) | offhand slot layout from 1.9; `GUI-007`, `ITEM-005` |
| "How do I register a block on 1.8.9?" | target (rank 2) | `REG-015` |
| "Does X class exist?" | target (rank 3) | `MODEL-009`, `API-002` |
| "How does the 1.8.9 atlas treat a 64×32 sprite?" | target (rank 2) | `MODEL-012` |
| "Which handling guide do I get from a milestone?" | workflow | `PORTING_WORKFLOW.md` |

When the source's design cannot be preserved on 1.8.9, record an **explicit deviation** (see §6) rather than silently redesigning.

## 4. Provenance

Every port must record, before implementation:

- **Upstream mod name and exact version** being ported (e.g. Refined Storage 0.7.19; BuildCraft 3.7.4; Extra Utilities 1.2.12).
- **Original Minecraft version** of that source.
- **Where the source lives** (decompiled tree, jar, repository, commit).
- **Target baseline** (see `TARGET_ENVIRONMENT.md`).
- **Embedded/vendored dependencies and their licenses** (e.g. RedstoneFlux 1.8 under LGPLv3, `ENERGY-008`; Mantle, `COMPAT-007`; `baubles.api`; IC2 API).
- **Permission/licence status** of the original mod.

**Known provenance gaps (mark, do not invent):**
- Friendly Chests upstream version is `NOT STATED` in its docs.
- Refined Storage Tree B's source "1.4.21" is `UNRESOLVED` (its changelog tops out at 1.4.20; `staging/07`).
- Extra Utilities has no LICENSE/README in the tree.
- AE1 permission basis is "not stated".
- Baubles ships no LICENSE file.

(Reference: `staging/00_DOCUMENTATION_INVENTORY.md` §1, §6; `staging/07_DOCUMENTATION_CONFLICTS.md`.)

## 5. The source-authority violations observed (why this document exists)

The audit found recurring violations of principle 2/3. Each is a warning:

- **Later-version idiom assumed to exist** — e.g. `item/generated` parent, `Capability.cast()`, `ItemStack.EMPTY`, `ModelRegistryEvent`, `RegistryEvent` (`MODEL-002`, `REG-013`, `API-002`, `API-003`, `REG-011`).
- **A port doc claim treated as fact** — "Port complete"/"user-verified" contradicted inside the same files (`staging/00` §3; `staging/07`).
- **A proposed solution treated as verified** — e.g. reflection energy fallback presenting as a fix (`ENERGY-005`, `UNRESOLVED` as a *proper* solution).
- **Silent fallback masking a failure** — `register(Class)` no-op looked like success; `getField()` reflection silently missed protected fields (`REG-007`, `ENERGY-005`). Principle 8 forbids this.

## 6. Handling deviations

A **deviation** is any place the port does not reproduce source behaviour or architecture. Each deviation must record:

1. Source behaviour and where it is defined (file/commit).
2. Why the target cannot preserve it (cite the target fact).
3. The chosen target behaviour.
4. Whether it affects save compatibility, networking, or balance.
5. Verification status.

Examples of documented deviations: offhand additive storage instead of a unified index (`ITEM-001`); Baubles' 8-slot temporary deviation (`ITEM-008`); EU's "source quirks stay unfixed" policy; JEI's world-independent tint deviation (`ITEM-018`). Mod deviations live in the mod's own document (`mods/<mod>.md`), not here.

## 7. Competing sources (multiple ports of one mod)

The corpus contains mods with **two independent ports of the same name and target**:

- **Refined Storage** — Tree A (0.7.19 / 1.9.4) vs Tree B (1.4.21 / 1.11.2).
- **Thermal Expansion** — Classic (2.4.6.0 / CoFH Core 1.5.2.5, from 1.5.2) vs archive (1.7.10R4.1.5, from 1.7.10).
- **IC2 Classic** — 1.7.10 line (JAR 1.2.6) vs 1.10.2 line (v2.6.800).

**Policy:** do **not** choose arbitrarily and do **not** merge their code. Record that both exist, name which repository/branch each tracks, and treat the question of authority as `UNRESOLVED` until a maintainer decides. (`staging/07_DOCUMENTATION_CONFLICTS.md` Part 2.)

## 8. Conflicts between documents

When two documents disagree:

1. **Record both statements** with exact path + heading.
2. **Record their sources** and versions.
3. **Do not resolve** unless a higher-authority artifact (source/javap/runtime) settles it.
4. **State the investigation required** (open `X.md` §Y; regenerate evidence; re-run smoke; confirm deployed hash; name the authoritative repository).
5. If a resolution is later obtained, add the fact to its authoritative home and annotate the conflict entry (do not delete it).

The full register is `staging/07_DOCUMENTATION_CONFLICTS.md`; the live summary is `docs/KNOWN_LIMITATIONS.md`. Verified facts extracted from conflicts belong in `TARGET_ENVIRONMENT.md` or a subsystem doc.

## 9. How to obtain authority (investigation methods)

Use, in order of strength:

1. **Read the target source** (`net.minecraft.*`, `net.minecraftforge.*`) from the mapped/decompiled 1.8.9 tree.
2. **`javap`** the compiled target classes or a built jar to confirm presence, signature, and (for reobf) mapped names.
3. **Mappings** (`joined.srg`, `methods.csv`, `fields.csv`, `stable_22`) to resolve names/descriptors.
4. **Source inspection** of the original mod for behaviour.
5. **Build/run evidence** (compile logs, `runServer`/`runClient`, crash reports) for observed behaviour.
6. **Oracle comparison** (run the real jars) for determinism-sensitive behaviour (the `brainstorming` methodology, `WORLDGEN-015`).

Methods 1–3 establish **implementation authority**; method 4 establishes **behaviour authority**; methods 5–6 establish **evidence**.

## 10. Unresolved authority questions

- Which of the competing ports (Refined Storage / Thermal / IC2) is authoritative — `UNRESOLVED`.
- Several upstream versions/permission bases are not stated (see §4).
- The decompile pipeline detail (`BUILD-022`) is single-source `UNVERIFIED`.

## 11. References

- `PORTING_PRINCIPLES.md` §4.A — the rules this document implements.
- `TARGET_ENVIRONMENT.md` — the verified target (rank 2).
- `VALIDATION_AND_TESTING.md` — how to produce rank-4 evidence.
- `DOCUMENTATION_STANDARDS.md` — how to record deviations and conflicts.
- `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` — source→target deltas.
- `staging/07_DOCUMENTATION_CONFLICTS.md` — the conflict register.

*Populated from the approved architecture; no technical fact invented. Unresolved items marked.*
