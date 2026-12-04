# DECISIONS — Tinkers' Construct + Mantle

> Recorded from `BACKPORT_STATUS.md`. Format: decision | reason | alternatives considered | evidence.

1. **Faithful backport, not a rewrite; port every used 1.7.10 API whole.** | Reason: 1.8.9 tree is the TCon 2 rewrite, so faithfulness = re-implement 1.7.10 (`tconstruct`) semantics in 1.8.9. | Alternatives: adapt to TCon 2 idioms. | Evidence: §Current Feature lines 40–42; §Investigation lines 66–67.
2. **Sever only where unported content blocks compilation (user-approved per point).** | Reason: controlled scope; avoid recreations. | Alternatives: stub or delete wholesale. | Evidence: §Current Feature lines 41–42; §Investigation lines 72–100.
3. **Mantle embedded as source, not a Maven dependency.** | Reason: single `@Mod`-per-class load from one jar; standalone build. | Alternatives: local-Maven wiring (described then marked **SUPERSEDED**). | Evidence: §Mantle embedding lines 202–224. **Conflict CONFLICT-148 unresolved.**
4. **Pulsar architecture for the armor module.** | Reason: `@SidedProxy` split; GUI IDs 100/101/102; `TConstructAPI.PROP_NAME` at pulse init. | Alternatives: NOT STATED. | Evidence: §Investigation lines 121–124.
5. **Fallthrough GUI handler required.** | Reason: "REQUIRED so existing 1.8.9 TE GUIs keep working". | Alternatives: NOT STATED. | Evidence: §Investigation lines 169–171.
6. **Build env: FG 2.1-SNAPSHOT, Gradle 2.7, JDK 8 Temurin; Forge 1761/1722 + `snapshot_20151212`.** | Reason: project baseline. | Alternatives: framework baseline Forge 2318 / `stable_22` — **not used** (documented deviation). | Evidence: §Project lines 9–11; §Build lines 296–297.
7. **Keep 1.7.10 behaviour faithful rather than "fixing" it** (knapsack reopen, `getPotionOffset` verbatim). | Reason: faithful port principle. | Alternatives: improve UX. | Evidence: §Investigation lines 172–177; §Testing lines 353–357.
8. **Do not start another feature until Feature 1 is confirmed.** | Reason: milestone gating. | Alternatives: parallel feature work. | Evidence: §Next Action lines 406–411.

Framework policy references (do not restate): `docs/core/PORTING_PRINCIPLES.md` (R-B1, R-B2, R-C1), `docs/core/SOURCE_AUTHORITY.md` §6 (deviations), `staging/07` §1.22.
