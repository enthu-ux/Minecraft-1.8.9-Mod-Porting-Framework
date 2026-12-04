# KNOWN_ISSUES — Offhand Backport

## Existing bugs

- **Invisible death drops until relog.** `offhand/FEATURES.md` §Known transients: "One-off invisible death drops until relog (2026-09-27); vanished, no mechanism found, no code changed. Reopen with evidence if it resurfaces." Elaborated in `PORTING_LOG.md` §M4 as "death drops (main AND offhand) invisible until quit+rejoin"; closed as transient. (`ITEM-004`; audit §F)
- **M5 first-person renders nothing; third-person misplaced (later fixed).** `PORTING_LOG.md` §M5 records multiple entries; third-person later "FIXED (user-confirmed)"; both hands now render in FPV with a residual "Offhand too high/flat vs 1.9". (`ITEM-006`; audit §F)
- **Startup `MixinApplyError` — wrong field id.** The `itemToRender` accessor used `field_78450_g` (equippedItemSlot, int); correct is `field_78453_b`. Fixed in `2F3A5BCE`. (`ITEM-006`/`MIXIN-003`; audit §F)
- **M2 crash `IllegalClassLoadError`** — the mixin config `package` covered the whole mod package. Fixed (`MIXIN-006`; audit §F).
- **M2 refmap rejected by CleanMix.** "Invalid REFMAP JSON … Expected a string but was BEGIN_OBJECT". Fixed by refmap deletion (`MIXIN-002`; audit §F).
- **Crash without MixinBooter** — `ClassCastException: InventoryPlayer cannot be cast to OffhandInventoryAccess`. Mitigated by the hard dependency (`MIXIN-007`; audit §F).
- **Two startup crashes from a mixin extending its own target** (`MIXIN-005`; audit §F).
- **`copyInventory` clone** is code-only verified (no runtime line) — see Unresolved problems.

## Known root causes

- **Armor-math constraint (not a bug):** `ContainerPlayer` derives armor from `getSizeInventory()-1-k`, so the unified 1.9 index cannot be bolted on → additive storage (`ITEM-002`).
- **Missing shield sprite:** the 1.8.9 client jar lacks `empty_armor_slot_shield`; supplied by texture override + wrapper slot (`ITEM-005`).
- **Wrong field id (`field_78450_g` vs `field_78453_b`):** incorrect SRG by hand under the AP-less approach (`MIXIN-003` limitation; `ITEM-006`).
- **Mixin-apply failures** (package ownership, superclass member, extends-own-target): documented Mixin constraints (`MIXIN-004`/`005`/`006`/`008`).
- **Root cause NOT established:** silent-skip suspicion for the extends clause (`MIXIN-005`); mechanism of the one-off invisible death drops ("no mechanism found", `ITEM-004`); first-person placement ("too high/flat vs 1.9", `ITEM-006`).

## Failed fixes

- **First-person render attempts** across many probe builds (`E2F92373`, `E4A10F52`, `7145A44F`, `B22B037C`, `54E1FED6`, `2F3A5BCE`, `B9A77DB7`, `C0B6BE28`, `BFF072BE`, `5ADBB87D`, `20521391`) before the working approach (`ITEM-006`; audit §M).
- **Vacuous diagnostic control** — "the control was vacuous, zero CONTEXT info" (main hand empty during the test) (`ITEM-006`; audit §M).
- **Mixin extending its own target** → recurring startup crashes; eliminated project-wide (`MIXIN-005`).
- **Hand-written classic refmap** and `@Shadow` expecting a refmap entry → rejected at boot (`MIXIN-001`/`002`; `BUILD-015`).
- **`@Invoker`/`@Accessor` on a superclass member** (`func_75146_a` lives in `Container`) → apply failure (`MIXIN-004`).
- **Placing the offhand slot at 1.9 coordinates without moving the layout/texture** → "glued under the grid — not like 1.9" (`GUI-007`; audit §M).
- **Casting to the `@Mixin` class** to reach the added field → `ClassCastException` (`MIXIN-008`).

## Unresolved problems

- **First-person offhand placement root cause** — not established; M5 in progress (`ITEM-006`; `staging/06` UQ-ITEM-2).
- **`copyInventory` clone-on-death/dimension** — accepted on code-equivalence only; direct runtime line pending (`ITEM-004`; UQ-ITEM-3).
- **Offhand `storeItemStack` pickup-merge / `decrementAnimations`** — explicitly deferred, `UNVERIFIED` (`ITEM-007`; UQ-ITEM-4).
- **GUI texture-override pixel description** — contradiction 18×18 vs full block (`ITEM-005`; UQ-ITEM-5; CONFLICT-081).
- **Unified index space** — deferred; needs `ContainerPlayer` armor-math rework (`ITEM-002`).
- **M6 sync** — not started; remote players pending (`staging/03` §B.4).
- **Refmap requirement** — contradictory note retained, not resolved (`MIXIN-002`/`003`; CONFLICT-083).
- Status/mixin/authority contradictions — see `STATUS.md` and `staging/07` §1.11 (CONFLICT-076–083). Not resolved here.
