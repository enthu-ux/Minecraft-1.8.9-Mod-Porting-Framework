# KNOWN_ISSUES — 1.8.9fix (Legacy Fixer)

## Existing bugs

- **World-join main-menu flash (fixed).** The original complaint; fixed by v1/v2. [audit §F/§G; `API-006`]
- **Potion-shift displacement (fix unverified).** Vanilla shifts `guiLeft` to "centered + 60"; `PotionShiftGuard` targets it, but the fix is **untested live**. [audit §F; `API-007`]
- **Enchanted held-item dark seams + transparency gaps (feature removed).** Recorded in the held-item saga; "dark-seam vs gap trade proved unresolvable inside baked quads"; the feature was removed. [audit §F; `MIXIN-013`]
- **Residual held gaps also present without the mod.** `CHECKPOINTS.md` §2026-09-19 CLOSED: "mod-removed baseline … shows the same flickering gaps — pre-existing pipeline look, not our regression." [audit §F]
- **StartupQuery-abort deviation** and **GuiNotification-during-launch keeps the vanilla flash** — documented edge cases. [audit §F]

## Known root causes

- **Menu flash:** `Minecraft.displayGuiScreen(null)` substitutes a fresh `GuiMainMenu` when `theWorld == null`; SP join calls it twice while world is null; multi-tick handshake. [audit §K; `API-006`]
- **Potion shift:** `InventoryEffectRenderer.updateActivePotionEffects` unconditionally shifts `guiLeft` +60; only `GuiInventory`/`GuiContainerCreative` extend it. No `PotionShiftEvent` exists to cancel. [audit §K; `API-007`]
- **Held-item dark seams/gaps:** root cause **not established** ("residue is not a flipped sign or offset this time"; "v1 slits' true nature is unproven"). Now moot (feature removed). [audit §H]
- **Coremod production no-op:** transformers run before FML runtime deobfuscation → MCP/SRG matching on Notch bytes silently skipped everything. Root cause documented; mechanism now historical. [audit §F/§K; `MIXIN-012`]

## Failed fixes

- **Held-item regression cycle v1→v9** — "each seal bought a new artifact"; over-broad full-bake replacement. [audit §M; `MIXIN-013`]
- **Depth-clamp theory** — caused coplanar z-fight flicker and was reverted ("lesson logged"). [audit §M]
- **v3 sign error** — Y fin recess pointed outward (solid-side sign flip); fixed in v4. [audit §M]
- **Dead delegate name** — `buildSideQuadSized` → `buildSideQuad` never resolved at runtime. [audit §M]
- **Wrong seal size** — "v2's 0.008 seal was sized for the wrong phenomenon". [audit §M]
- **"Coplanar = safe" theory** — disproved by v4 shimmer. [audit §M]
- **Cancel-only first iteration** — removed the main-menu flash but exposed the create-world screen multi-tick window; required the hold screen. [audit §G; `API-006`]
- **Prior transforms reverted one by one** (tint restore, cull flip, face remap, depth clamp). [audit §M]

## Unresolved problems

- **Potion-shift live verification** — matrix P1–P5 blank; "untested live"; edge cases unknown (`API-007`; UQ-API-2).
- **T1–T11 join matrix** not run item-by-item; T3 "covered by design" but unrun (UQ-API-3 area). [audit §E/§O]
- **Exact `displayGuiScreen(null)` interception code / join thresholds**; multiplayer edge cases not exhaustively tested. (UQ-API-3)
- **Residual risk: mod-opened fresh menus over select screens would be held** (not exhaustively tested). [audit §H/§O]
- **No genuine vanilla-enchanted observation; modded-test-environment confound** (OptiFine active + ModelFix + FoamFix + Nothirium + entityculling; differing settings). [audit §H]
- **Contradictions not resolved** — `staging/07` §1.12 CONFLICT-084–091 (unreleased vs deployed; two fixes vs coremod history; "No ASM" vs coremod exception; v8 CLOSED vs REMOVED; jar/mod name; potion tested vs untested; complete vs matrix unrun).
