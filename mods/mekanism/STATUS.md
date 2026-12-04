# STATUS — Mekanism

> Populated only from the frozen evidence in `staging/` (audit reports + extraction records).
> Missing information is written `NOT STATED`. Finished/unfinished handling per `docs/core/PORTING_WORKFLOW.md`
> and `docs/core/DOCUMENTATION_STANDARDS.md` §5. This file records **status**; verification is recorded
> separately and never promoted (see §verification below). Contradictions are referenced, **not resolved**.

- **Original Minecraft version:** 1.7.10. `mekanism/PORTING/STATE.md` → "Mission": "Port **Mekanism** from
  **1.7.10** to **Minecraft 1.8.9 / Forge 11.15.1.2318**." (`staging/_audit/mekanism.md` §B)
- **Target Minecraft version:** 1.8.9 (Forge 11.15.1.2318).
- **Upstream source version:** The real source tree is the original author's **abandoned, unreleased 1.8.9
  branch**; `Mekanism-1.7.10/` is the 1.7.10 reference.
  - `STATE.md` → "Mission": "This is *not* a green-field port: `Mekanism-1.8.9/` is the original author's
    abandoned, unreleased 1.8.9 branch. It builds and is mostly functional, but it is buggy and has
    missing features. Work is **continuation + repair**, not a rewrite."
  - `ASSUMPTIONS.md` → `SOURCE_LOCATION`: "`Mekanism-1.8.9/` (real sources, 1406 Java files).
    `Mekanism-1.7.10/` is the 1.7.10 reference."
- **Source location (path/jar/commit):** `mekanism/Mekanism-1.8.9/` (real sources, 1406 Java files);
  reference tree `mekanism/Mekanism-1.7.10/`. Commit/hash: `NOT STATED`. (`staging/_audit/mekanism.md` §B)
- **Target baseline:** MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / ForgeGradle 2.1 / Gradle 2.7.
  (`ASSUMPTIONS.md` table row `TARGET`; `docs/core/TARGET_ENVIRONMENT.md`)
- **Current port status (as documented):**
  - `STATE.md` → "Current phase": "Phase 4 (implementation loop) in progress — currently fixing **P0
    dedicated-server crashes**."
  - `STATE.md` → "Blockers / open P0 items": "**None remaining.** Startup crashes and every client-facing
    issue you have reported so far are fixed and in-game verified: P0-1..P0-5 (FIX-1..FIX-5), teleporter
    missingno (FIX-6), portable-teleporter disconnect (FIX-7), Factory Installer unusable machine (FIX-8,
    **user-confirmed fixed**). Dropbox/update code removed (FIX-9). Smoke test passes; asset linter clean;
    jars deployed."
  - `PORTING_STATUS.md` → "In progress": "Dedicated-server smoke test hardening…"; "First user-visible
    deployment for in-game testing."
  - `PORTING_STATUS.md` → "Not started": "Client rendering/asset parity audit…; Per-feature gameplay parity
    (user-driven bug list); Multipart/transmitter subsystem audit…; World gen / multiblock / networking
    verification; Release-artifact test in a real non-dev Prism install (after deploy)."
  - **Both are recorded as documented; they are not reconciled here** (see §Contradictions).
- **Documented milestone/phase:** Phase 4 (implementation loop), preceded by Phase 0 (preflight), Phase 1
  (inventory), Phase 2/3 (delta + plan, done at subsystem level). (`STATE.md`)
- **Completed milestones:** (`PORTING_STATUS.md` → "Completed")
  - "Phase 0 toolchain: JDK 8 + Gradle 2.7 wrapper + ForgeGradle 2.1, offline."
  - "Phase 0 license: MIT, credited." — "Phase 1 inventory: module structure, registries, proxies, coremod,
    assets, multipart." — "Phase 2/3 delta + plan at subsystem level."
  - "Build green; release jars produced." — "Dedicated-server boot; all three modules load."
  - "Reobfuscation verified." — "4 P0 crash fixes + 3 build fixes (see PORTING_LOG.md)."
  - Change-level: `PORTING_LOG.md` BUILD-1..BUILD-3, FIX-1..FIX-9 (`staging/_audit/mekanism.md` §D, §G).
  - Passed gates (`STATE.md` → "Last passed gate"): "Phase 0 gate: license cleared (MIT), toolchain proven";
    "P0 gate: dedicated server boots clean and loads all 3 modules."
- **Current milestone:** Phase 4 implementation/repair loop (dedicated-server-focused). (`STATE.md`)
- **Remaining work:** The `PORTING_STATUS.md` → "Not started" list above; `FEATURE_LEDGER.md` rows A6, A9,
  A10, A11–A31 with status "unknown"; `TEST_MATRIX.md` 25 rows `TODO` (A6, A9–A23, A25–A31) plus A8 `N/A`.
  (`staging/_audit/mekanism.md` §C, §E)
- **Known blockers:** `STATE.md`: "None remaining." `PORTING_STATUS.md` → "Blocked": "(none currently)".
  Genuine gating work remains the not-started audits above (recorded, not resolved).
- **Verification level of the above (ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED /
  UNVERIFIED / REJECTED):**
  - Build: `BUILD_VERIFIED` — toolchain compiles; `--offline` build green (`BUILD-012`, `BUILD-013`,
    `BUILD-014`).
  - Dedicated-server boot/smoke: `SERVER_VERIFIED` (documentation-asserted; see `TESTING.md` for the
    nuance that `runServer-stdout.log` does not itself contain the `Done (` line).
  - Client/gameplay: `USER_ATTESTED` for P0-7 (portable-teleporter disconnect) and P0-8 (Factory Installer)
    ("user-verified"); no agent-run client test exists in the corpus.
  - Overall: `PARTIALLY_VERIFIED` — client rendering/asset parity and per-feature gameplay parity audits are **not
    started** (`PORTING_STATUS.md`).
- **Evidence summary (paths/record IDs):** `mekanism/PORTING/{STATE,PORTING_STATUS,PORTING_LOG,FEATURE_LEDGER,
  TEST_MATRIX,API_DELTA,ASSUMPTIONS,BUILD_AND_DEPLOY}.md`; `mekanism/PORTING/evidence/runServer-{stdout,stderr}.log`;
  `mekanism/Mekanism-1.8.9/run/crash-reports/crash-2026-11-14_*.txt`; records `BUILD-012/013/014`,
  `ENERGY-001`, `REG-001/002/003/017`, `TE-001/002`, `NET-007/010`, `MODEL-009`, `COMPAT-001`
  (`staging/extractions/*`; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.3; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §9).
- **Last updated (from source docs):** `STATE.md` line 3: "Last updated: 2026-11-14 (Phase 0/1 recon + first
  P0 crash-fix pass)" — the header is **stale** relative to its own body (which describes FIX-7/FIX-8/FIX-9).
  (`staging/_audit/mekanism.md` §P7, §Q)
- **Contradictions in status (link conflicts):** `staging/07_DOCUMENTATION_CONFLICTS.md` §1.10:
  - `CONFLICT-067` — asset linter "not yet written" vs built-and-run ("0 missing (372 JSON files)").
  - `CONFLICT-068` — `/mk version` present (`FEATURE_LEDGER.md` A24) vs removed (`PORTING_LOG.md` FIX-9).
  - `CONFLICT-069` — "First user-visible deployment" (`PORTING_STATUS.md`) vs already deployed and
    P0-7/P0-8 user-verified (`STATE.md`).
  - `CONFLICT-070` — "4 P0 crash fixes" (`PORTING_STATUS.md` "Completed") vs nine P0 rows
    (P0-1..P0-9 in the same file's known-bugs table).
  - `CONFLICT-071` — `Mekanism-1.8.9/docs/Development.md` says "developed for Minecraft 1.7.10" vs
    `README.md` "# Mekanism for Minecraft 1.8.9 #".
  - `CONFLICT-072` — Gradle 1.12 (`Development.md`) vs Gradle 2.7 (`BUILD_AND_DEPLOY.md`).
  - `CONFLICT-073` — stale `STATE.md` header vs its own content.
  - `CONFLICT-074` — crash reports load `MekanismAll-*.jar` (which `BUILD_AND_DEPLOY.md` says is "**not**
    deployed").
  - `CONFLICT-075` — `ASSUMPTIONS.md` `SOURCE_VERSION` cell is self-ambiguous.
  - Cross-mod conflict `C15` (`staging/06_UNRESOLVED_QUESTIONS.md` §13) — `MekanismAll` downloaded/deployed
    identity unresolved.

> **Status is not completion.** The strongest documentation says "None remaining" for reported P0 items, but
> the same documentation set lists client/parity, multipart, and worldgen/multiblock/networking verification as
> **not started**. This port is therefore **not marked complete**. (`docs/core/DOCUMENTATION_STANDARDS.md` §5)
