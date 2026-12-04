# KNOWN_ISSUES — Thermal Expansion (Copy A, "classic")

> Copy A: TE 2.4.6.0 + CoFH Core 1.5.2.5, MC 1.5.2 → 1.8.9. Source tree `thermal expansion classic\`.
> Audit `staging\_audit\thermal-expansion.md`; conflicts in `staging\07_DOCUMENTATION_CONFLICTS.md`. Contradictions are recorded, not resolved.

## Existing bugs
- `PORTING_STATUS.md` §Known bugs records: "- (none)" — a documentation claim only.
- `TEST_MATRIX.md` lists open/partial items (not framed as bugs):
  - `S1.8` / `S2.5` / `S3.7` — "PARTIAL (… full restart round-trip pending)".
  - `S1.7` secondary-output chance — "NOT ASSERTED".
  - `S3.16` BuildCraft interop — "NOT ASSERTED this slice".
  — audit §F.

## Known root causes
- Missing `.png.mcmeta` on animated strips recurs: `S2-F1-3` (energy-cell liquid), `S3-F1-1` (engine atlas), `S6-F2-2` (buckets) — `MODEL-013`; audit §M.
- Six coplanar nested cubes z-fighting → one cube, one quad per face (`CF2-1`); opaque orange-brown front face from a trim quad with a transparent `Config_None` sprite (`CF2-2`) — `RENDER-012`; audit §G.
- Double texture registration orphaning a sprite (zero-area UVs → samples atlas (0,0) orange) (`CF2-9`) — `MODEL-014`.
- `MachineModel` cache key masking 24 bits, truncating the fluid index (ender→lava) (`S6-F3-1`) — audit §G.
- `null` sprite lookup under never-registered icon names, leaving a see-through window (`S6-F4-1`); an explicit recurrence of the `S6-F2-1` class — audit §M.
- Glowstone/ender effects casting to `EntityLiving` instead of `EntityLivingBase` (client crash) (`S6-F2-4`) — audit §G.
- Engine render type `2` (legacy chest path) causing a mirrored/flipped oversized held item (`S3-F4-1`) — `ITEM-015`; audit §G.
- 1.9+ model syntax recurrences: `CF1-1` (`scale` scalar), `S5-F3-1` (renderItem blending), `S6-F1-1` (`item/generated`) — audit §M.

## Failed fixes
- "baked models cannot blend" rationale (`RENDERING.md` §Energy cell) is declared **false** by `STATE.md` §Reference notes — recorded both ways, **not resolved** (`staging\07` CONFLICT-116).
- `S1-D1` local-namespace energy decision superseded by `S2-D7`; the struck-through `S1-D1`/`DEV-04` text remains alongside `S2-D7` — `staging\07` CONFLICT-118.
- `S1-D4` `RenderMachine` TESR + `builtin/entity` superseded by `CF1-2`/`CF1-3` (baked model; TESR deleted) but the `S1-D4` row is not struck through — `staging\07` CONFLICT-117; audit §Q.
- TESR-only `-1` render type drew nothing (`CF1-2`); machine item flat sprite → 3D block model (`CF1-4`) — audit §G.

## Unresolved problems
- Slice 6 smoke assertion count: `evidence\slice6_smoke_summary.txt` "asserts_matched=7 (expected 6)" vs `TEST_MATRIX.md` §Slice 6 "asserts_matched=7, 0 exceptions" PASS with no "expected" mention — `staging\07` CONFLICT-119.
- CoFH Core framework "done" (`FEATURES.md`) vs `FEATURE_LEDGER.md` rows C01..C17 / T01..T20 "not-started" — `staging\07` CONFLICT-120.
- `TEST_MATRIX.md`/`HANDOFF.md` cite `evidence\*.ps1`/`.log`/phase files that are absent from disk (only `.txt` present) — audit §A/§Q.
- Legal/licence basis INFERRED; no LICENSE file — `ASSUMPTIONS.md` §LEGAL GATE; `docs\core\SOURCE_AUTHORITY.md` §4.
- TE liquids' full interaction edge cases are later work — `PORTING_STATUS.md` §Blocked.
- `TEST_MATRIX.md`/`STATE.md` per-slice rows are the only "regression" evidence; no dedicated regression suite is documented (NOT STATED).
- Framework cross-references: `docs\subsystems\MODELS_AND_TEXTURES.md` (`MODEL-012/013/015/019`), `docs\subsystems\RENDERING.md` (`RENDER-012`/`ITEM-011`/`ITEM-015`), `docs\core\VALIDATION_AND_TESTING.md` §7.
