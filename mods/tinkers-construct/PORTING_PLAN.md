# PORTING_PLAN — Tinkers' Construct + Mantle

> The plan is milestone-style ("one feature at a time"). **Feature 1 only** has been attempted;
> the port is far from complete. All other 1.7.10 modules remain unported (see below).

## Porting milestones
Source: `BACKPORT_STATUS.md` §Current Feature / §Next Action. Per `docs/core/PORTING_WORKFLOW.md`, milestone gating = scope + acceptance + approval before next.

| # | Feature | Scope (documented) | Status |
|---|---|---|---|
| 1 | Additional inventory tab | vanilla/armor/knapsack tabs (see `SOURCE_ARCHITECTURE.md`) | implemented/compiled/deployed; **not complete** — armor-slot ghost icons awaiting user confirmation; untested items remain (§Current Feature lines 43–47; §Known Problems lines 388–402) |
| 2+ | NOT STATED | future features not enumerated; user decides next after Feature 1 | NOT STARTED |

**Module boundary (source, §Source trees lines 29–31):** the 1.8.9 tree is the TCon 2 rewrite, so 1.7.10 modules (achievements, armor abilities, mechworks, plugins, weaponry, etc.) are not a 1:1 mapping. A structured list of "all modules not ported" is **NOT STATED**.

## Dependencies between milestones
- Feature 1 depends on **Mantle** being available (embedded as source) and on the TinkerArmor pulse/proxy + GUI-handler fallthrough (§Investigation lines 121–124, 169–171).
- Future features depend on content currently **severed** (keybinds, double-jump, goggles, belt, zoom; armor rendering/HUD hearts/tick handler; `toughRod` recipe; `key.tarmor`) being ported (§Investigation lines 72–100, 198).
- Approval dependency: "Do NOT start another feature until the inventory-tab feature is confirmed" (§Next Action lines 406–411).

## Required investigations (unresolved API/behaviour questions)
From `BACKPORT_STATUS.md` §Known Problems and §Testing (audit §H/§O):
- **Armor-slot ghost icons** — fix deployed, **UNVERIFIED (user to confirm)** (line 316).
- **Blue-tint flash** — leak closed in `DEV.2e4944d`, **UNVERIFIED** (no explicit blue-flash confirmation) (lines 352, 393–396).
- **Knapsack GUI persistence + death drops**, **potion-offset alignment**, **smeltery/tool GUI regression** — untested (§Current Feature lines 46–47).
- **GL-state caching** risk: "1.8.9 caches GL state in `GlStateManager` … Raw calls desync the cache" (§Testing R3, lines 319–337) — record `RENDER-006`.
- Dead/unportable 1.7.10 APIs: `myEntitySize`/`EnumEntitySize`/`boundingBox` gone in 1.8.9 (§Investigation lines 82–85).
- Missing recipe (`toughRod`) and keybind (`key.tarmor`) unresolved.

## Implementation scope (in / out of scope; exclusions)
- **In scope (attempted):** Feature 1 only — inventory-tab/knapsack/armor GUI path.
- **Out of scope (so far):** every other 1.7.10 module (see module boundary).
- **Severing policy:** port every used 1.7.10 API **whole**; **sever** (user-approved per point) only where unported content blocks compilation (§Current Feature lines 40–42; §Investigation lines 66–67).
- **No recreations:** the first "recreated approach" attempt was fully reverted on user correction — "no recreations" (§Investigation lines 66–67; audit §M).
- **Mantle:** embedded as source (deviation from a Maven library dependency); **CONFLICT-148 unresolved**.
- **Build deviation:** Forge 1761/1722 + `snapshot_20151212` instead of the framework baseline (`BACKPORT_STATUS.md` §Project).
