# KNOWN_ISSUES — Tinkers' Construct + Mantle

> Only Feature 1 exists; issues below are its known problems and unresolved items. **Nothing here is marked fixed-and-verified.**

## Existing bugs
From `BACKPORT_STATUS.md` §Known Problems (lines 388–402):
1. **Armor-slot ghost icons** — `getSlotTexture` override deployed, **UNVERIFIED** (first thing to confirm).
2. **Blue-tint flash** — blend/rescale leak closed in `DEV.2e4944d`, **UNVERIFIED** (no explicit blue-flash confirmation → stays open).
3. **Knapsack tab needs reopen after equipping** — faithful 1.7.10 behaviour (accepted, not a defect).
4. **Knapsack has no crafting recipe** (needs unported `toughRod`; creative only) and `key.tarmor` keybind not ported.
5. **Still untested:** knapsack GUI persistence + death drops; potion-offset alignment; smeltery/tool GUI regression.

## Known root causes
- **Round-4 ghost icons:** `SlotArmorCopy` dropped the 1.7.10 `getBackgroundIconIndex` override under a **wrong backport note** ("no 1.8 equivalent"); fixed by `getSlotTexture` mirroring `ContainerPlayer$1` (§Testing R4, lines 309–316). — underlying cause known; fix UNVERIFIED.
- **Round-1 knapsack model/icon/huge-hand:** single root cause — `ArmorProxyClient.preInit()` overrode `CommonProxy.preInit()` **without `super`** (§Testing R1, lines 369–383).
- **Round-1 player position:** removed the 1.7.10 `yOffset` translate (§Testing R2).
- **Round-2/3 blue tint / brightening:** raw `GL11`/`OpenGlHelper` copied from 1.7.10 desynced the 1.8.9 `GlStateManager` cache; fixed by full `GlStateManager` conversion (§Testing R3, lines 319–337) — record `RENDER-006`. Brightening fix **user-confirmed**; blue-flash unconfirmed.
- **GL leak repeated across files:** occurred in both `AbstractTab` and the armor GUI (§Testing R2/R3).

## Failed fixes
- **Recreation attempt reverted:** §Investigation (lines 66–67) — "First attempt (recreated approach) was fully reverted on user correction — no recreations".
- **Wrong "no 1.8 equivalent" note** for the slot background (removed `getBackgroundIconIndex`) — R4.
- **Missing `super` call** in `ArmorProxyClient.preInit()` — R1.
- **Raw GL copied from 1.7.10** — R3.

## Unresolved problems
- **Armor-slot ghost icons** and **blue-tint flash** are not confirmed (audit §O).
- **Round-1 lighting guard** "NOT yet verified — user to confirm" (line 383).
- **Mantle build wiring** Maven-vs-embedded — `staging/07` **CONFLICT-148** (unresolved).
- **Mantle tree existence** (deleted vs edited) — `staging/07` **CONFLICT-149** (unresolved).
- **Feature-status self-contradiction** — `staging/07` **CONFLICT-147** (unresolved).
- General cross-refs: `staging/06_UNRESOLVED_QUESTIONS.md`.
