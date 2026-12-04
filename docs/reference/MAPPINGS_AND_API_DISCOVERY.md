# MAPPINGS_AND_API_DISCOVERY
### Method/field discovery and target-API verification for 1.8.9

- **Target:** MCP `stable_22`, Forge 11.15.1.2318, ForgeGradle 2.1, JDK 8.
- **Authority:** establishes authority rank 3 (`docs/core/SOURCE_AUTHORITY.md` §9): how to *prove* a target symbol exists.
- **Scope:** mappings, `methods.csv`/`fields.csv`, `javap`, SRG vs MCP, reobf verification, access-transformer re-derivation. Not a list of APIs (→ `MINECRAFT_1.8.9.md`, `FORGE_1.8.9.md`).

---

## 1. Why this exists

The audit found repeated **presence/absence mistakes** — assuming a later-version API exists. Examples:
- `ModelRegistryEvent` assumed present (`API-003`).
- `RegistryEvent.Register` assumed present (`REG-011`).
- `IForgeRegistryEntry`/`IForgeRegistry` assumed present (`REG-016`).
- `Capability.cast()` assumed present (`REG-013`).
- `ItemStack.isEmpty()`/`EMPTY` assumed present (`API-002`).
- `BrewingRecipeRegistry.getRecipes()` — one doc said absent, another present (`staging/07`, JEI) → **contradiction; must be re-derived from source**.

Rule: **presence/absence is settled by reading the target sources / mappings / `javap`, never by memory or by a later-version API name.**

## 2. The mapping set

The target uses MCP **`stable_22`**. Relevant artifacts:

| Artifact | Use |
|---|---|
| `methods.csv` | MCP method name ↔ SRG name (`func_*`). |
| `fields.csv` | MCP field name ↔ SRG name (`field_*`). |
| `joined.srg` | class/method/field SRG descriptors (the rename map applied by reobf). |
| decompiled/mapped source tree | the readable 1.8.9 sources used as ground truth (the corpus shared `drum-port-1.8.9/build/tmp/recompileMc/sources`). |

**Method (authority rank 3):**
1. Find the human name in `methods.csv`/`fields.csv` and its SRG name.
2. Confirm the member on the decompiled target class (or via `javap`).
3. Confirm the descriptor in `joined.srg`.
4. Where a port references a mapped API, confirm the SRG descriptor before writing ATs or mixin annotation strings.

## 3. SRG vs MCP names and reobfuscation

- **Code references** in mod bytecode become **SRG** names after reobf (`func_*`/`field_*`).
- **Annotation strings** (e.g. mixin `@Inject(method="func_...")`) are **not** rewritten by FG 2.1 reobf — verified with `javap -v` (`MIXIN-003`). Therefore write SRG names directly in annotations.
- Reobfuscation does **not** remap inherited MC calls whose `invokevirtual` owner is the mod class (`BUILD-010`). Call such methods through `super` or an MC-typed reference, and include a probe class that overrides a vanilla method in the `javap` gate.

## 4. Verifying a built jar (the reobf gate)

Never trust `:reobfJar` "ran" (`BUILD-002`). The gate is **two-directional**:

1. **Positive:** `javap` a probe class that *overrides* a vanilla method and confirm a **mapped call** is present (e.g. `setCreativeTab` → `func_77637_a`).
2. **Negative:** scan probe classes for **MCP-name absence** (`setCreativeTab`, `setHardness`, `setResistance`, `setLightLevel`, `setStepSound` = 0 hits). `func_` presence alone is insufficient because an override carries the SRG name regardless of whether the class's constant pool was remapped (`BUILD-005`).
3. **Scan twice** — a single byte-scan can be a transient read; a failed `javap` that yields empty output also scores 0 (`BUILD-006`). A `0` without a present mapped call is rejected as inconclusive.

## 5. Access-transformer re-derivation

AT entries reference SRG names that change between mapping sets. When porting an AT from another mapping set:
- Keep field entries that are unchanged (JEI: 4 field entries verbatim).
- Repath/renumber changed method entries (JEI: 2 `RenderItem` entries repathed `renderer` → `renderer.entity`, SRG `func_175035_a`/`func_175036_a` confirmed in `joined.srg`).
- Verify the count: JEI's docs said "6 entries" but the file and runtime log had **7** (`MIXIN-014`) — **recount from the file**.

Evidence: `BUILD-018`, `MIXIN-014`.

## 6. Finding an absent/renamed API (worked cases)

| Question | How it was answered | Result | Record |
|---|---|---|---|
| Does `ModelRegistryEvent` exist? | grep target sources + `javap` | absent → bind models end of preInit | `API-003` |
| Does `RegistryEvent.Register` exist? | source read | absent (1.9+) → register in preInit | `REG-011` |
| Does `ItemStack.isEmpty()` exist? | decompiled `ItemStack.java` | absent → `null` is empty | `API-002` |
| `getRegistryName()` type? | `Item.java:1164`, `Block.java:2450` | `String` | `API-009` |
| `Slot.onPickupFromSlot` return? | compile + `javap` | `void` | `API-014` |
| `BlockContainer.getRenderType()` default? | `javap` (`iconst_m1`) | `-1` (invisible) | `RENDER-002` |
| Does `BrewingRecipeRegistry.getRecipes()` exist in 1.8.9? | **unresolved** — two docs disagree | re-derive from `stable_22` source | `staging/07` |

## 7. Decompile pipeline (single-source, `UNVERIFIED`)

A described pipeline: `joined.srg` + `stable_22` CSVs → `joined-mcp.srg` → SpecialSource remap → Vineflower decompile (`BUILD-022`). This is documented by one project (`brainstorming`); the audit did **not** reproduce it. Treat as `UNVERIFIED` until exercised. The secondary Forge-patched source tree was "partially mapped, not buildable".

## 8. Pitfalls (warn)

- Using a 1.9+/1.12+ API name as if it exists (`MODEL-002`, `REG-011`, `REG-013`, `API-002`).
- Trusting `:reobfJar` success, or a `func_`-present scan alone (`BUILD-002`, `BUILD-005`).
- Single byte-scan / counting empty `javap` output as clean (`BUILD-006`).
- AT count from memory instead of the file (`MIXIN-014`).
- Mixin refmaps in classic owner-keyed format on CleanMix 0.7.2 (`MIXIN-002`).

## 9. Missing verification

- Exact SRG descriptor for every API used is not enumerated here; derive per need.
- The decompile pipeline is single-source `UNVERIFIED`.
- `Joined.srg` descriptor presence for a few APIs was "inferred, to re-confirm" (`REG-015`).

## 10. References

- `MINECRAFT_1.8.9.md`, `FORGE_1.8.9.md`.
- `docs/core/SOURCE_AUTHORITY.md` §9 (investigation methods).
- `docs/core/VALIDATION_AND_TESTING.md` §3 (build/reobf ritual).
- `staging/extractions/01_build_toolchain_reobf.md` (`BUILD-*`), `08_mixins_asm_at.md` (`MIXIN-*`).
