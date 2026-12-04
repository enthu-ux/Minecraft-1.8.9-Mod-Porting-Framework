# STATUS — Logistics Pipes

> **This is a PLAN-ONLY mod: there is NO implementation.** The two source documents are a
> pre-implementation port delta + verification matrix. No `src`, `build.gradle`, or release
> artifact is present in the audited `lp\` tree (`staging/_audit/lp-tinkers-ae1.md` §B/§C).

- Original Minecraft version: **MC 1.5.2**, depending on **BuildCraft 3.7.1** (`LP_1.8.9_PORT_DELTA.md` title block, lines 3–4).
- Target Minecraft version: **MC 1.8.9 / Forge 11.15.1.2318**, against the faithful BuildCraft 3.7.4 → 1.8.9 port (same quote).
- Upstream source version: git tree `LogisticsPipes-4eb0b5df56f8e38afc85cb77512b45c4940a57df`; build-scaffold version string `0.7.3` (`LP_1.8.9_PORT_DELTA.md` §6, line 223); **628 Java files** (`common/logisticspipes`, §intro lines 6–7).
- Source location (path/jar/commit): `lp\LogisticsPipes-4eb0b5df56f8e38afc85cb77512b45c4940a57df\common\logisticspipes`; upstream build is **Ant + jarjar** (guava/gson) — `LP_1.8.9_PORT_DELTA.md` §6, line 218.
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / MCP `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (see `docs/core/TARGET_ENVIRONMENT.md`).
- Current port status (as documented): **plan only** — a delta + verification matrix; **no implementation claimed**. `LP_1.8.9_PORT_DELTA.md` §0 (lines 33–34): "This is a *port*, not a rewrite."; no artifact/`src` in `lp\` (`staging/00_DOCUMENTATION_INVENTORY.md` §1.2 #18; `staging/07` §1.21).
- Documented milestone/phase: slice order **L0–L9** proposed with a "Gate" column; **no slice marked done** (`LP_1.8.9_PORT_DELTA.md` §7, lines 235–249). Phases per `docs/core/PORTING_WORKFLOW.md` are not applied by name in the LP docs.
- Completed milestones: **the API-shape analysis only** — 27 source-checked API claims (`LP_1.8.9_VERIFICATION_MATRIX.md` §A), four corrections C1–C4 (§B), BC-contract claims (§C). These are verification acts, not code milestones (`staging/_audit/lp-tinkers-ae1.md` §D). **Implementation milestones: NOT STATED.**
- Current milestone: **NOT STATED** (none started).
- Remaining work: global sweeps S1–S9 (`LP_1.8.9_PORT_DELTA.md` §1, lines 42–113); subsystem plan (§2, lines 121–148); slices L0–L9 (§7); integration removal drop list ≈80 files / 628 → ~548 (§10); ASM coremod removal (§5).
- Known blockers: **NOT STATED** as blockers. Outstanding *verification* items are listed in `LP_1.8.9_VERIFICATION_MATRIX.md` §D (lines 84–91) — see `PORTING_PLAN.md`/`KNOWN_ISSUES.md`.
- Verification level of the above: **ASSERTED** (documentation only; no build, no jar, no run). `staging/00_DOCUMENTATION_INVENTORY.md` §1.1 #18 tags it `ASSERTED (no artifacts)`.
- Evidence summary: `lp\LP_1.8.9_PORT_DELTA.md`; `lp\LP_1.8.9_VERIFICATION_MATRIX.md`; audit `staging/_audit/lp-tinkers-ae1.md` Project 1 §A–Q; extraction records `TE-019`, `NET-003` (see note); `staging/00` §1.2 #18; `staging/07` §1.21.
- Last updated (from source docs): **NOT STATED**.
- Contradictions in status (link conflicts):
  1. **Integration status** — DECISION to drop *all* optional integrations vs the §4 table still giving per-proxy port recommendations. `staging/07` **CONFLICT-145**; audit §P1. **Not resolved.**
  2. **Removal count arithmetic** — "~80 files" vs the enumerated buckets. `staging/07` **CONFLICT-146**; audit §P2. **Not resolved.**

> Record-note: the brief's LP record `TE-019` ("`TileEntity.worldObj` is `protected` on 1.8.9; use `getWorld()`",
> `staging/extractions/07_tileentity_worlddata.md`) is a **target fact** relevant to any LP port; the brief's
> `NET-003` ("1.7.10 has no server `addScheduledTask`") has its **origin in AE1 1.6.4→1.7.10**, not LP
> (`staging/extractions/05_networking_sync.md` NET-003). LP's own networking delta maps to `NET-001`/`NET-002`.
