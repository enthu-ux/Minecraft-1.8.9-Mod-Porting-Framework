# PORTING_PLAN — 1.8.9fix (Legacy Fixer)

## Porting milestones

This project is not a phased port; it is tracked as dated **engineering checkpoints** in `1.8.9fix/docs/CHECKPOINTS.md` (2026-09-13 … 2026-09-19) plus the retained `CHANGELOG.md` §1.0.0 history. "Milestones" below are the documented work units. [audit §A/§B/§D]

| Work unit | Documented state | Evidence |
|---|---|---|
| World-join flicker fix **v1** (cancel-only) | live-confirmed "Main menu did NOT flash" | audit §D/§J; `API-006` |
| World-join flicker fix **v2** (neutral `JoinHoldScreen`) | "user confirmed fixed ('really fixed it')" | audit §D/§J; `API-006` |
| Rename `worldjoinfix` → `legacyfixer` | done | audit §B/§L |
| Retarget Forge 1855 → 2318 | "gradlew build --offline SUCCESS on 2318" | audit §D/§B |
| No-potion-shift backport (`PotionShiftGuard`) implemented | implemented; **untested live** | `API-007`; audit §D/§E |
| Held-item render coremod v1–v9 | v8 "dark lines fixed"; saga CLOSED | audit §D/§M; `MIXIN-012`/`013` |
| Held-item coremod **REMOVED** | "back to 2 event fixes"; `FMLCorePlugin`/ASM deps removed | audit §D; `MIXIN-013` |

## Dependencies between milestones

- v2 depends on v1 (same `GuiOpenEvent` guard) — the hold screen was added because cancel-only exposed a multi-tick gap. [audit §G; `API-006`]
- The potion-shift backport is independent of the join fix (different GUI hooks). [audit §C]
- Held-item removal depended on the (failed) resolution attempt: the "dark-seam vs gap" trade "proved unresolvable inside baked quads", and the mod-removed baseline showed the same gaps. [audit §F; `MIXIN-013`]
- All work shares the same build contract (FG 2.1 / Gradle 2.7 / JDK 8). [audit §Cross-project]

## Required investigations (unresolved API/behaviour questions)

- **Potion-shift live behaviour** — does the reflection workaround work, and on unusual screens/effect counts? Matrix blank; "untested live". (`API-007`; `staging/06_UNRESOLVED_QUESTIONS.md` UQ-API-2)
- **Exact `displayGuiScreen(null)` interception code / hold-screen thresholds**; multiplayer edge cases not exhaustively tested. (`API-006`; UQ-API-3)
- **T1–T11 join matrix** not run item-by-item; T3 (double-click path) "covered by design" but unrun. [audit §E/§O]
- **P1–P5 potion matrix** blank. [audit §E]
- **Held-item visual root cause** — "residue is not a flipped sign or offset"; "v1 slits' true nature is unproven". (Now moot — feature removed.) [audit §H]
- **No genuine vanilla-enchanted observation; modded-test-environment confound** (the "vanilla 1.8.9" test instance is Modded: OptiFine active + ModelFix + FoamFix + Nothirium + entityculling; settings differ). [audit §H]

## Implementation scope (in / out of scope; exclusions)

**In scope (shipped):** World-join flicker fix; No-potion-shift backport. These are both **event-based** and user-accepted. [audit §C/§D]

**Out of scope / removed:** the held-item render coremod (built v1–v9, then removed by user decision); all ASM/bytecode transformation; `FMLCorePlugin` manifest wiring and launchwrapper/ASM dependencies (deleted). [audit §D; `MIXIN-013`]

**Exclusions / notes:** "No ASM, no coremod" is the stated rule for the shipped features; a coremod was previously justified as "the documented exception — no event reaches those points", but that exception was removed (see CONFLICT-084/091, unresolved). Multiplayer is documented as unaffected by the join fix, but not exhaustively tested. The implementation is **not** performed by this documentation pass — all source is read-only.
