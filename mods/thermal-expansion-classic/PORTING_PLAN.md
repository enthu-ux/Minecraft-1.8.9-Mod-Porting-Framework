# PORTING_PLAN — Thermal Expansion (Copy A, "classic")

> Copy A: TE 2.4.6.0 + CoFH Core 1.5.2.5, MC 1.5.2 → 1.8.9. Source tree `thermal expansion classic\`.
> Audit `staging\_audit\thermal-expansion.md`; plan sources `PORT_PLAN.md`, `STATE.md`, `PORTING_STATUS.md`.

## Porting milestones
- Phase 0 — toolchain gate: "build green; artifact verified" — `PORTING_STATUS.md` §Completed.
- Slice 1 — CoFH Core minimum (config, localization, utils, packet framework, GUI framework, icon/render registry) + TE base block/tile roots, inventory, redstone control, creative tab, machine block + Pulverizer — `STATE.md` §"What slice 1 delivers"; user client-verified 2026-11-15.
- Slice 2 — Energy Cell device — `STATE.md` §"What slice 2 delivers"; user 2026-11-16.
- Slice 3 — Steam + Magmatic Engines + first fluid subsystem slice (water/lava); Machine Frame + Illuminator Frame (user requests) — `STATE.md` §"What slice 3 delivers"; user 2026-11-16.
- Slice 4 — Redstone Energy Conduit (`type 0`) + Crescent Hammer (wrench) — `STATE.md` §"What slice 4 delivers"; user 2026-11-20.
- Slice 5 — Tesseracts (energy, liquid, item) + registry + GUI — `STATE.md` §"What slice 5 delivers"; user 2026-11-20.
- Slice 6 — Fluids: Magma Crucible, Liquid Transposer, three TE fluids + fluid blocks + buckets, Hardened Glass (direct-craft stand-in `S6-D7`), deferred recipe chains — `STATE.md` §"What slice 6 delivers"; documented closed 2026-11-30 (awaiting-vs-closed conflict, `staging\07` CONFLICT-115).
- Next slice (documented as the user's choice): lamp/portable tank device, Powered Furnace, or the Liquiduct — `PORTING_STATUS.md` §In progress.
- Known plan/execution drift: `PORT_PLAN.md` §Phase order item 4 lists a forward sequence ("devices (energy cell, then engines, then lamp, tank)") that partly contradicts the actual order (slice 4 = conduit+hammer, slice 5 = tesseracts, slice 6 = fluids) — audit §Q.

## Dependencies between milestones
- Slice 1 (CoFH Core minimum + TE base classes + registry/blockstate model) underpins every later slice — `STATE.md` §"What slice 1 delivers".
- Slice 3 introduces the fluid subsystem that slice 6 extends (Crucible/Transposer + TE liquids) — `STATE.md` §"What slice 3 delivers"/§"What slice 6 delivers".
- Slice 6 is blocked on the Induction Smelter (not implemented) → Hardened Glass stand-in; the Liquiduct and item conduit base remain pending — `PORTING_STATUS.md` §Blocked.
- Scope decisions: earlier deferred-recipe rows `S2-D5`, `S4-D3`, `S5-D3` were later replaced by `S6-D6` — `PORTING_LOG.md`; audit §I.

## Required investigations (unresolved API/behaviour questions)
- BuildCraft interop: the 1.5.2 `IPipeTile` exclusion cannot be checked (no `IPipeTile` in the shipped BC API subset) (`S4-D4`); item-pipe insertion "stays stubbed" (`S5-D6`); BC gate triggers wait for the plugin slice; BC pipes/gates do not recognise the hammer as a wrench (`S4-D8`) — audit §H.
- `PowerProviderTesseract` static initialiser double-inversion "looks unintended but is the shipped behaviour and is preserved verbatim" (`S5-D8`) — audit §H.
- TE liquids' full interaction edge cases are later work — `PORTING_STATUS.md` §Blocked.
- Legal: no LICENSE file; "INFERRED / needs user confirmation if distribution is ever intended" — `ASSUMPTIONS.md` §LEGAL GATE.
- `API_DELTA.md` §Open API work is mixed-tense (lists already-completed items such as tesseract linking, conduits, engines) — stale — audit §Q.

## Implementation scope (in / out of scope; exclusions)
- **In scope (implemented as documented):** slices 1–6 above; one-jar two-mod-container layout.
- **Out of scope in the current documented state (not started):** remaining machines, devices, conduits, plates, simple blocks, tools, entity bomb, world generation, BuildCraft plugin and soft plugins, CoFH extras — `PORTING_STATUS.md` §Not started.
- **Exclusions / documented limitations:** the 1.5.2 dispenser-bucket behaviours and the glowstone "condense into Glowstone" update-tick branch are not ported; the Liquiduct and the item conduit base are later slices — `CLIENT_TEST.md` slice 6 notes; `PORTING_LOG.md` `S6-D7`; audit §F.
- **Framework references:** phase/milestone process in `docs\core\PORTING_WORKFLOW.md`; scope/reuse rules in `docs\core\PORTING_PRINCIPLES.md`; build/verify gates in `docs\core\VALIDATION_AND_TESTING.md`.
