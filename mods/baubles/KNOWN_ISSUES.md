# KNOWN_ISSUES — Baubles
## Existing bugs
- No confirmed open functional bug is recorded; prior bugs are logged as fixed (`staging/_audit/baubles-friendlychests.md` §F/§G).
- Accepted standing items (not bugs): equip/unequip sounds SILENT by user decision; 8th slot temporary pending an offhand backport (`PORTING_STATUS.md` §Known issues / standing user decisions).
- `FEATURES.md` row "Slot sync + autosync … code-verified, no desync reported" — an absence-of-report, not a positive test result (`staging/_audit/baubles-friendlychests.md` §O).

## Known root causes
- Nested `AttachCapabilitiesEvent.Item` never fires (fixed by parent-subscription workaround) — **root mechanism not fully explained/unresolved** (`REG-012`/`ITEM-009`; `PORTING_LOG.md` §M2 fix 2).
- Forge dependency gate case: fixed by using capital-`Forge` (`API-001`).
- Flat-ring right-click no-op: fixed via parent `AttachCapabilitiesEvent` (`REG-012`).
- Lang filename case: fixed by renaming to uppercase region codes (`API-004`).
- GUI double-dim: fixed by dropping explicit `drawDefaultBackground()` (`GUI-001`).
- Slot-7 divider artifact: repainted to `c6c6c6` (`GUI-002`; `RENDERING.md` §Textures).

## Failed fixes
- Nested-`AttachCapabilitiesEvent.Item` subscription (never fired) — the incorrect approach preserved (`REG-012`; `staging/05_REJECTED_APPROACHES.md` REG-012).
- Lowercase `en_us.lang` (copied from the 1.12+ convention) — rejected (`API-004`; `MODEL-017`).
- Keeping both `drawDefaultBackground()` and `super.drawScreen()` — rejected (`GUI-001`).
- `Slot.onPickupFromSlot` expected to return `ItemStack` — corrected to `void` ("evidence-beats-memory") (`PORTING_LOG.md` §M2 verification evidence).

## Unresolved problems
- Exact Item-vs-Entity `AttachCapabilitiesEvent` asymmetry — `staging/06_UNRESOLVED_QUESTIONS.md` UQ-REG-4.
- No dedicated-server runtime test claimed; only integrated-server load + `@SideOnly` reasoning (`staging/_audit/baubles-friendlychests.md` §H/§O).
- "code-verified" (not runtime-tested): config GUI, clone on death/dimension, slot sync (`FEATURES.md`).
- 8 vs 7 slot deviation vs upstream README; old 7-slot NBT loadability is asserted "verified by inspection", not runtime save/load (`ITEM-008`).

> Contradictions (CONFLICT-010…015) are catalogued in `staging/07_DOCUMENTATION_CONFLICTS.md` §1.2 and are not resolved here.
