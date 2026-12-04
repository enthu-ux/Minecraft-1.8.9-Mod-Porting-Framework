# KNOWN_ISSUES — Logistics Pipes

> **No LP implementation exists**, so there are no code bugs, no root causes, no failed fixes.
> This file records the plan's *unresolved verification questions* (not bugs).

## Existing bugs
- **NOT STATED.** No bug list exists in either LP doc (`staging/_audit/lp-tinkers-ae1.md` §F). The docs intentionally state what is *unverified* rather than buggy (`LP_1.8.9_VERIFICATION_MATRIX.md` §D, lines 84–91).

## Known root causes
- **NOT STATED** (no implementation; no defects diagnosed).

## Failed fixes
- **NOT STATED / not applicable** — no implementation history (`staging/_audit/lp-tinkers-ae1.md` §M). The only retrospective content is the corrections list `LP_1.8.9_VERIFICATION_MATRIX.md` §B (C1–C4): earlier delta claims about `PlayerInteractEvent.Action`, `Tessellator`, `LanguageRegistry`, and `worldObj` were wrong and are corrected. These are corrected *documentation claims*, not code fixes.

## Unresolved problems
Open API/behaviour questions that must be settled **before** implementation (`LP_1.8.9_VERIFICATION_MATRIX.md` §D, lines 84–91):
1. Every `ForgeDirection.*` helper mapping.
2. `TextureMap.registerSprite` overloads (some callers pass `String`).
3. `FluidRegistry` / `FluidContainerRegistry` / `FluidUtil` exact methods.
4. `SimpleNetworkWrapper.registerMessage(...)` signature + `MessageContext` accessors for **126 packets**.
5. `GlStateManager` method-for-method on **460 `GL11` calls**.
6. `IBlockState`/`PropertyEnum` mapping per block.

Unverified assumptions (must not be treated as fact) — audit §O:
- Every delta row not in matrix §A/§C is unverified (matrix lines 93–94).
- Source-compatibility of unchanged APIs is "verify only" (§1 S8, line 107).
- The BC-1.8.9 port's contracts are *assumed* available (the referenced `BuildCraft porting\BuildCraft-1.8.9` tree is outside the audited `lp\` folder).

Cross-references: `staging/06_UNRESOLVED_QUESTIONS.md`; `staging/07_DOCUMENTATION_CONFLICTS.md` §1.21 (**CONFLICT-145** integration status; **CONFLICT-146** removal-count arithmetic) — **both unresolved**.
