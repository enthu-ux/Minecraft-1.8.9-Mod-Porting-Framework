# KNOWN_ISSUES — OpenBlocks
## Existing bugs
From `openblocks/OpenBlocks-1.8.9/docs/KNOWN_ISSUES.md` (single table):
- #8 — "Modded GUIs (Vacuum Hopper, Auto Anvil, Auto Enchantment Table) background way darker than vanilla Chest/Crafting … Removed the redundant explicit `drawDefaultBackground()` call; parent chain calls it once like vanilla" — Status "FIXED 2026-10-29 — rebuild deployed" (**not user-verified**; see `GUI-001`).
- #1–#7 are marked Closed (some "user confirmed FIXED"). Not open.
- `PORT_STATUS.md` "Current problem: none — no open problems, no TEMPORARY code" sits against #8 not being user-verified and `FEATURES.md` Auto Anvil "deployed, awaiting retest" (CONFLICT-095; not resolved).
- Additional bugs recorded only inside `PORTING_LOG.md` fix-loop entries (no standalone row), e.g. tank invisible block, item-fluid hotbar crash, hopper untextured nozzles, sponge init crash (`staging/_audit/openblocks.md` §F/§G).

## Known root causes
- Tank placed invisible: `BlockContainer.getRenderType()` = -1 → override to 3 (MODEL) (`RENDER-002`; `PORTING_LOG.md` Tank fix loop 1).
- Item models missing / TPP broken: 1.8.9 model-registry timing + variant form + `item/generated` absent → `builtin/generated`; body rotation conjugated into `RenderLivingEvent.Pre` (`RENDER-018`; `MODEL-002`).
- Hopper untextured nozzles: lazily-baked sprites never stitched → stitch at `TextureStitchEvent.Pre` (`RENDER-019`).
- Fan break particles: render type 2 ships no baked model; add blockstate + particle-only model (`RENDER-003`; `PORTING_LOG.md` Fan fix loop 2).
- Fan dropped item micro-sized: `registerTESRItemStack` renders under the item GL matrix (0.5 scale + GROUND transform) → remove it, standard item path (`PORTING_LOG.md` Fan fix loop 3).
- Sponge init crash: `addShapelessRecipe` accepts ItemStack/Item/Block only, not ore-dict strings (`PORTING_LOG.md` Sponge fix loop 1).
- Last Stand only shows max-level book: override `displayAllReleventItems` (vanilla typo) + `EnchantmentUtils.addAllBooks` (`PORTING_LOG.md` Last Stand fix loop 1).

## Failed fixes
- Fan baked-model + GL-yaw first render path: produced detached blades / fixed facing; **root cause NEVER isolated**; replaced by the 1.8.X Techne/TESR approach (`staging/06_UNRESOLVED_QUESTIONS.md` UQ-RENDER-6; `RENDER-007`; `staging/05_REJECTED_APPROACHES.md`).
- Copying 1.12.2 `item/generated` parent and literal 1.12.2 `thirdperson_righthand` display numbers — user-REJECTED (tiny/flat/floating); fixed with `builtin/generated` + vanilla 1.8.9 display (`RENDER-018`).
- Custom `HeldBlockPerspective` for held blocks — deleted; use verbatim vanilla block-item `display` (`PORTING_LOG.md` XP Drain fix loop 3).
- Item blockstates added then deleted repeatedly ("useless for item variants") (`staging/_audit/openblocks.md` §M).

## Unresolved problems
- Fan root cause "NEVER isolated" (`staging/_audit/openblocks.md` §H).
- Hang Glider survival hand-hiding "exact mechanism unproven; not chased further" (CONFLICT-102).
- Tank empty-drop cause "unknown statically"; fix is a stash workaround (`TE-011`).
- Item-model first-probe file-lookup failure cause `NOT STATED` (`MODEL-024`).
- KNOWN_ISSUES #8 not user-verified; Auto Anvil texture color-bleed retest pending.
- `ARCHITECTURE.md` `## Open` still lists two items (lib wiring undecided; scaffold nonexistent) that `## Decided` / `KNOWN_ISSUES.md` #1/#2 mark resolved (CONFLICT-092/093).
- `ARCHITECTURE.md` §Fan retains the first render-path description and references deleted files (`FanBlockModel`, `FanRenderState`, `fan.json`/`fan_frame.json`/`fan_blades.json`) (CONFLICT-171).
- "`git subtree push` fails on auth from this environment" (GitHub auth limitation; `PORT_STATUS.md`).

> Contradictions (CONFLICT-092…102, 171) are catalogued in `staging/07_DOCUMENTATION_CONFLICTS.md` §1.13 and not resolved here.
