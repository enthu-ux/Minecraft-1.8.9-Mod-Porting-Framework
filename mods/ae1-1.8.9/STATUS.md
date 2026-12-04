# STATUS — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> **Not complete.** Phases 2 and 4 are in progress; slices 4 & 5 are code-complete/deployed but
> their **combined client retest is still pending**. Slices 6–11 are not started.

- Original Minecraft version: **MC 1.5.2** (AE `rv14.dev2`) — `ASSUMPTIONS.md` §1: "SOURCE_VERSION (A) | MC **1.5.2**, AE **rv14.dev2**"; `README.md`: "Faithful port of Applied Energistics 1 rv14.dev2 (Minecraft 1.5.2)".
- Target Minecraft version: **MC 1.8.9**, Forge `11.15.1.2318`, MCP `stable_22`, JDK 8, FG 2.1, Gradle 2.7 — `ASSUMPTIONS.md` §1 TARGET.
- Upstream source version: AE **`rv14.dev2`** (decompiled, SRG names) — `ASSUMPTIONS.md` §1; `README.md` line 3. Resource domain `appliedenergistics`; mod ID `AppliedEnergistics` (`ARCHITECTURE.md` Invariants).
- Source location (path/jar/commit): `archive\Applied Energistics 1\AE-1.8.9\`; reference decompiled source `archive\Applied Energistics 1\Applied Energistics 1.5.2\` (read-only, no prose docs).
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (`docs/core/TARGET_ENVIRONMENT.md` §2). Note: this is the **AE1 1.5.2** port — distinct from the **AE1 1.6.4 → 1.7.10** port in `mods\ae1-1.7.10\` (`staging/_audit/ae1-189.md` §L).
- Current port status (as documented): Phase board — 0 DONE (client row user-deferred); 1 DONE; 2 IN PROGRESS (top-level done; per-slice sweep pending); 3 DRAFT; 4 **IN PROGRESS** — "slices 1, 2, 3a, 3b CLOSED/CLIENT-VERIFIED; slices 4 (storage & cells) and 5 (terminals/GUIs/networking) code-complete and deployed; user tests 4+5 together"; 5/6/7 NOT STARTED (`PORTING_STATUS.md` H2 Board).
- Documented milestone/phase: 11-slice plan (`PORT_PLAN.md`); slices 1–5 attempted; 6–11 not started.
- Completed milestones: slices 1, 2, 3a, 3b **CLOSED / CLIENT-VERIFIED** (user, 2026-11-28/29: "i dont see any issues", "all good", "good", "finally fixed") (`STATE.md` Slice 1/2/3a/3b; audit §D); slices 4 & 5 code-complete + server-verified + deployed (`TEST_MATRIX.md` §Slice status rows 4/5 "PASS"); client fixes 1–5 + quartz-glass renderer implemented/deployed (awaiting retest).
- Current milestone: **slices 4 + 5 combined client retest** (`STATE.md` H2 HANDOFF / Next action).
- Remaining work: Phase 2 per-slice API sweep; client retest of slices 4+5; slices 6–11; autocrafting (slice 6) awaits explicit approval; rendering-polish deferrals; integrations (slice 10); Phase 5/6/7 (`PORTING_STATUS.md`; `PORT_PLAN.md`).
- Known blockers: legal/permission unresolved (no licence file, private-use only); Phase 2 sweep is large (slice-by-slice); client verification user-driven (`STATE.md` Blockers 1–3).
- Verification level of the above: **SERVER_VERIFIED** (slices 1–5) and **USER_ATTESTED** (slices 1–3b client); slices 4/5 client **PARTIALLY_VERIFIED / PENDING**; no agent client test. `staging/00_DOCUMENTATION_INVENTORY.md` §1.2 #20 tags it `CONTESTED`.
- Evidence summary: `archive\Applied Energistics 1\AE-1.8.9\README.md`; `...\PORTING\{STATE,PORTING_STATUS,PORTING_LOG,PORT_PLAN,TEST_MATRIX,API_DELTA,FEATURES,FEATURE_LEDGER,RENDERING,FINAL_REPORT}.md`; `...\PORTING\evidence\*`; records `TE-008`, `MODEL-005`, `RENDER-011`, `RENDER-012`; audit `staging/_audit/ae1-189.md` §A–Q; `staging/00` §1.2 #20; `staging/03` §B.1; `staging/07` §1.19.
- Last updated (from source docs): `NOT STATED` (no explicit header date).
- Contradictions in status (link conflicts, **not resolved**):
  1. **Artifact size/count/SHA** — README `203 classes / 415,086 B / B9B822E9…` vs STATE/PORTING_STATUS `213 / 441,981 / 42D60FBD…` vs resume checklist `6C0444BD… 422,610 B`. `staging/07` **CONFLICT-129/131/132**.
  2. **What the client retest covers** — "after fix 4" vs "after fix 5" vs "after fix 3". `staging/07` **CONFLICT-130/134**.
  3. **`FINAL_REPORT.md` next steps** still at slice 1. `staging/07` **CONFLICT-133**.
  4. **Cable rendering** TESR vs baked (in-file supersession). `staging/07` **CONFLICT-135**.
  5. **Slice-5 summary self-supersession**. `staging/07` **CONFLICT-136**.
  6. **Phase 0 client verification** PASSED vs UNVERIFIED-CLIENT. `staging/07` **CONFLICT-138**.
