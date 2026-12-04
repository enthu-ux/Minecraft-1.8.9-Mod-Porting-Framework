# SOURCE_ARCHITECTURE — JustEnoughItems (JEI)

> Mod identity and provenance only (per `docs/core/DOCUMENTATION_STANDARDS.md` §8). Reusable 1.8.9/Forge facts are referenced, not restated: `docs/reference/MINECRAFT_1.8.9.md`, `docs/reference/FORGE_1.8.9.md`, `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`, `docs/subsystems/*`. Evidence: `staging/_audit/jei.md` §B/§C/§K.4; `staging/00_DOCUMENTATION_INVENTORY.md` §1.1 (#11).

## Original mod architecture
- JEI is an **item and recipe viewing mod** "with a focus on stability, performance, and ease of use"; **not a coremod and no dependencies other than Forge** — `JEI/JustEnoughItems-1.10/README.md` (cited `staging/_audit/jei.md` §B).
- Port class: **CLASS B — backport** (1.10.2 → 1.8.9) — `JEI/PORTING/STATE.md` §Mission parameters.
- Source size: **242 `.java` files** plus resources, AT, `mcmod.info`, `LICENSE.txt` — `JEI/PORTING/ASSUMPTIONS.md` item 1 (record `BUILD-018` context).
- The port copies the **full source tree (architecture preserved)** and adapts per `API_DELTA.md`; "No refactors, no rebalance." — `JEI/PORTING/PORTING_LOG.md` header; `staging/_audit/jei.md` §I.
- JEI registers **no blocks/items/tiles/entities/biomes/dimensions/worldgen/loot/commands; no TESR/ISBRH/IIcon; no sounds.json; no owned GUI containers** — `FEATURE_LEDGER.md` §Explicitly absent (cited `staging/_audit/jei.md` §K.4).

## Important classes and systems
Documented in `staging/_audit/jei.md` §A/§C/§G/§K.4 and the records cited:
- Entry point / lifecycle: `mezz.jei.JustEnoughItems` (`@Mod`); version/dependency constants `acceptedMinecraftVersions = "[1.8.9]"`, `dependencies = "required-after:Forge@[11.15.1.2318,);"` (`staging/_audit/jei.md` §I).
- Plugin discovery: **ASM annotation scan** via `AnnotatedInstanceUtil` and `event.getAsmData()` — `PORT_PLAN.md` §Slice 2 acceptance; runtime log shows `VanillaPlugin`, `JEIInternalPlugin` registered (`staging/_audit/jei.md` §C).
- Startup/registry wiring: `VanillaPlugin`, `JEIInternalPlugin`, ingredient registry, vanilla ingredients, recipe registry, item filter/runtime — `PORTING_LOG.md` S3; `staging/_audit/jei.md` §C.
- GUI / input: overlay GUI + batched renderer + input/search (S4); recipe GUI, crafting, furnace, brewing reimplementation (S5). Classes named in evidence include `InputHandler`, `RecipesGui`, `GuiEventHandler`, `TooltipRenderer`, `HoverChecker`, `GuiUtils`, `ProgressManager` — `staging/_audit/jei.md` §G/§K.
- Network / transfer / cheat path (S6): channel name `"JEI"` preserved; `BasicRecipeTransferHandlerServer`, `FakeClientPlayer`/`FakeClientWorld` stubs — `staging/_audit/jei.md` §F/§G/§K.4.
- Utils touched by 1.10.2→1.8.9 fixes: `StackHelper`, `ModIdUtil`, `CommandUtil`, `CommandUtilServer`, `ErrorUtil`, `ItemStackHelper`, `SubtypeRegistry` — `staging/_audit/jei.md` §G.

## Dependencies (required/optional/embedded; licenses)
- **Required:** Forge only (no other dependency) — `README.md`; `@Mod` dependency `required-after:Forge@[11.15.1.2318,);` (`staging/_audit/jei.md` §I).
- **Optional / soft dependency:** JEI itself is a soft-dependency target for other ports (`COMPAT-004`); within this port no optional integrations are documented as added.
- **Embedded / vendored:** none documented — "No new dependencies … Port adds no libraries, telemetry, or network calls" — `ASSUMPTIONS.md` item 10.
- **License:** MIT (Copyright (c) 2014-2015 mezz); porting permitted with notice; marked **CLEARED** — `STATE.md` §Mission parameters; `JEI/JustEnoughItems-1.10/LICENSE.txt`.
- **Access transformer:** JEI ships `jei_at.cfg` (runtime log "Loaded 7 rules") — record `MIXIN-014`; see `IMPLEMENTATION_NOTES.md`.

## Mechanics and data flow
- **Plugin/category model:** plugins are discovered by ASM annotation scan; each plugin registers ingredients/recipes/categories that the overlay and recipe GUI render — `PORT_PLAN.md` §Slice 2/§Slice 3; `staging/_audit/jei.md` §C.
- **Ingredients:** registered into an ingredient registry; vanilla ingredient handlers are the internal plugin's job (S3) — `PORTING_LOG.md` S3.
- **Overlay → recipes GUI:** overlay GUI + batched renderer + input/search (S4) feed the recipe GUI; recipe categories craft/furnace/brewing reimplemented on 1.8.9 metadata APIs (S5) — `staging/_audit/jei.md` §C.
- **Network / recipe transfer:** S6 adds network + recipe transfer + cheat path; channel name `"JEI"` kept; MP transfer/cheat paths left **UNVERIFIED** — `PORTING_LOG.md` §Remaining; `FEATURE_LEDGER.md` F10.
- **No registry/dataflow footprint:** JEI stores only config + search history (`SAVE COMPAT = N/A`) — `ASSUMPTIONS.md` item 5.

## Important source locations
- Source (1.10.2): `JEI/JustEnoughItems-1.10/` (242 `.java` files; `gradle.properties`, `README.md`, `LICENSE.txt`).
- Port tree (1.8.9): `JEI/JEI-1.8.9/` (`src/main/java/mezz/jei/...`, `src/main/resources/jei_at.cfg`, `build.gradle`, `gradle.properties`). Ships **no prose documentation** — `staging/_audit/jei.md` §A.4.
- Port documentation set: `JEI/PORTING/` (`STATE.md`, `PORT_PLAN.md`, `PORTING_LOG.md`, `FEATURE_LEDGER.md`, `API_DELTA.md`, `ASSUMPTIONS.md`, `TEST_MATRIX.md`) and `JEI/PORTING/evidence/` (logs + scripts) — `staging/_audit/jei.md` §A.
- 1.8.9 API authority used by the port: `JEI/JEI-1.8.9/reference/mc-sources/**` (2,171 `.java`) — `staging/_audit/jei.md` §A.3.
