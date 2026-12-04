# PORTING_PLAN — Logistics Pipes

> **Plan only. No implementation exists or is claimed.** Milestones below are *proposed*, not done.

## Porting milestones
Source: `LP_1.8.9_PORT_DELTA.md` §7 "Suggested slice order" (lines 235–249) — presented as a plan with a "Gate" column; **no slice is marked done** (`staging/_audit/lp-tinkers-ae1.md` §B/§D).

| Slice | Scope (as documented) | Gate (as documented) | Status |
|---|---|---|---|
| L0 | scaffold | server `Done`, no exception | proposed — NOT STARTED |
| L1 | (first sweep batch) | offline `build` | proposed — NOT STARTED |
| … | … | … | proposed — NOT STARTED |
| L9 | integrations | (per doc) | proposed — NOT STARTED; integrations **dropped** per §4 |

Global sweeps (run across all slices): **S1–S9** (`LP_1.8.9_PORT_DELTA.md` §1, lines 42–113) — `ForgeDirection`→`EnumFacing`; `Icon`→`TextureAtlasSprite`; `LiquidStack`→`FluidStack`; packet stack; FML package moves + `@ForgeSubscribe`→`@SubscribeEvent`; Tessellator/GL; `LanguageRegistry`; registration/state; `worldObj`/time. Subsystem plan: §2 (lines 121–148).

Phases as named in `docs/core/PORTING_WORKFLOW.md` (P0–P6) are **not** applied by the LP docs; do not invent a phase status for LP.

## Dependencies between milestones
- **Cross-cutting dependency:** all slices depend on the BuildCraft 1.8.9 contract (`Pipe` non-generic; `TileGenericPipe` superset; `IIconProvider`→`TextureAtlasSprite`; new `IPipeReceiveFilter`) — `LP_1.8.9_VERIFICATION_MATRIX.md` §C (lines 72–82); `LP_1.8.9_PORT_DELTA.md` §3 (lines 152–174).
- **L0 scaffold** (ForgeGradle 2.1 / `stable_22` / `runDir "run"`, §6) precedes code slices.
- **Integration removal** (§10, ~80 files, talent from 628 → ~548) depends on the confirmed "drop all integrations" decision (§4, lines 179–181).
- **ASM coremod removal** depends on the BC hook that replaced the LP receive-filter ASM patch (§3 lines 167–170; §5 lines 201–212).
- **Verification gate per slice** (§7) follows `docs/core/VALIDATION_AND_TESTING.md` (build → explicit reobf → `javap` gate → hash → deploy).

## Required investigations (unresolved API/behaviour questions)
`LP_1.8.9_VERIFICATION_MATRIX.md` §D (lines 84–91) — "Still to verify at implementation time (do NOT assume)":
- every `ForgeDirection.*` helper mapping;
- `TextureMap.registerSprite` overloads (some callers pass `String`);
- `FluidRegistry`/`FluidContainerRegistry`/`FluidUtil` exact methods;
- `SimpleNetworkWrapper.registerMessage(...)` signature + `MessageContext` accessors for **126 packets**;
- `GlStateManager` method-for-method on **460 `GL11` calls**;
- `IBlockState`/`PropertyEnum` mapping per block.

Matrix rule (lines 93–94): "if a claim is not in section A/C with a cited path+symbol, it is **unverified** and must be checked before being implemented." See also `staging/06_UNRESOLVED_QUESTIONS.md` and `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.

## Implementation scope (in / out of scope; exclusions)
- **In scope:** LP core + the BuildCraft dependency only (§4, lines 179–181).
- **Out of scope (dropped):** every optional-mod integration — CC/Forestry/IC2/Thaumcraft/TE (§4). *(See CONFLICT-145.)*
- **Removed:** the `asm/` package, the `FMLCorePlugin` manifest entry, the `IClassTransformer` registration — "eliminates a coremod from the stack entirely" (§5, lines 211–212).
- **Prune list:** §10 (lines 280–345) — ~80 files planned to be removed; **planned, not performed**. Arbitration of the count is CONFLICT-146.
- **Ship strategy:** ship v1 core-only, then re-add integrations per slice (§4, line 196; §10).
- **Licensing/permission:** NOT STATED (see `SOURCE_ARCHITECTURE.md`).
