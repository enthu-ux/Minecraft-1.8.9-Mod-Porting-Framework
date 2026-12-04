# STATUS — Thermal Expansion (Copy B, "archive / Thermal Series")

> Scope: **Copy B only** — Thermal Expansion 1.7.10R4.1.5 ("TE 4.1.5"), source MC 1.7.10 → target MC 1.8.9.
> Source tree: `archive\thermal series\`. This is a **different upstream port** from `mods\thermal-expansion-classic\`
> (Copy A, 2.4.6.0 / CoFH Core 1.5.2.5, 1.5.2-based); the two are not merged. Audit: `staging\_audit\thermal-expansion.md`.

- Original Minecraft version: 1.7.10 — `ARCHITECTURE.md` title "1.7.10 architecture (as-found) + 1.8.9 Pulverizer port (as-built)"; `PORTING_STATUS.md` title.
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318, Java 8, stable_22) — `PORTING_STATUS.md` §2.
- Upstream source version: TE "v1.7.10R4.1.5" (a.k.a. "TE 4.1.5"); CoFHLib `1.7.10R1.2.1` commit `6b24c7d` — `ARCHITECTURE.md` §1; `DEPENDENCIES.md` §1.1.
- Source location (path/jar/commit): source tree `archive\thermal series\` (contains `ThermalExpansion-1.7.10\`, `CoFHCore-1.7.10\`, `CoFHLib-1.7.10\`, `ThermalFoundation-1.7.10\`, `RedstoneFlux-API-1.8-master\`, and the port `ThermalExpansion-1.8.9\`); TE jar/commit NOT STATED beyond the version. CoFHLib commit `6b24c7d`.
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / stable_22 / JDK 8 / FG 2.1 / Gradle 2.7
- Current port status (as documented): `PORTING_STATUS.md` §1 — "Phase: **Energy Cells: IMPLEMENTED + USER-VERIFIED + COMMITTED 2026-10-24 (2739ba6), pushed**"; `ThermalExpansion-1.8.9/` holds "thirteen machines … plus the complete device family … **plus the complete Dynamo family (Steam, Magmatic, Compression, Reactant, Enervation)**". **Documentation claims; the port is not marked complete here.**
- Documented milestone/phase: session-based (`PORTING_LOG.md` sessions 1–22; `SESSION_HANDOFF.md` "State 2026-10-24 (session 22)"). Build artifact: `build/libs/ThermalExpansion-1.8.9R0.1.0.jar` — `PORTING_STATUS.md` §10.
- Completed milestones: analysis + persistence + git init + CoFHLib vendored; 1.8.9 scaffold; Pulverizer port + 44/44 server test + user-verified; Frame basic-only (session 6); native NEI pulverizer handler (user-verified 2026-09-11); 13 machines + device family "ALL COMMITTED + pushed"; Energy Cells (sessions 20–22) "user-verified + committed as 2739ba6"; Dynamo family (5) "IMPLEMENTED + BUILD + DEPLOYED, pending user test loop" — `PORTING_STATUS.md` §1–§3; `SESSION_HANDOFF.md` header.
- Current milestone: Energy Cells finished; "Next scope is the user's choice (cell-frame family remains deferred per D12)" — `PORTING_STATUS.md` §14; `SESSION_HANDOFF.md` §10.
- Remaining work: `FEATURES.md` `[ ]` items (Hardened/Illuminated Glass, Rockwool, invisible air blocks, machine tiers, Portable Tank, Cache, Strongbox, Workbench, Tesseract, Plates, Illuminator/Lumium Lamps, Sponge, Capacitor, Satchel, Florb, Wrench/Battle Wrench, Multimeter, Miner, RF/fluid handling, FuelManager + 5 dynamo fuel handlers, crafting/secure/upgrade recipes, public API surface, GUIs, networking, config, special effects); `RENDERING.md` stubs R4/R6–R15 `[ ] NOT STARTED` — audit §E.
- Known blockers: "None blocking" — `PORTING_STATUS.md` §14; `SESSION_HANDOFF.md` §10. One open bug: white-dot shimmer at fluid-window seams, parked documented-open — `PORTING_STATUS.md` §5.
- Verification level of the above (ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED / REJECTED): **PARTIALLY_VERIFIED**. Per docs: BUILD_VERIFIED (reobf jar + hash) + SERVER_VERIFIED (deleted-after-run "temp probe" dedicated-server rounds) + USER_ATTESTED (user PrismLauncher rounds "PRIMARY evidence"). Dynamo family is "pending user test loop". The `FIX_SUMMARY.md` energy fix is USER_ATTESTED ("it worked"), single-issue, no version/date. No agent-run client test exists. — `PORTING_STATUS.md` §10/§11; `SESSION_HANDOFF.md` §4; audit §J.
- Evidence summary (paths/record IDs): primary audit `staging\_audit\thermal-expansion.md` §A–§Q; `archive\thermal series\{PORTING_STATUS,PORTING_LOG,ARCHITECTURE,DEPENDENCIES,FEATURES,RENDERING,SESSION_HANDOFF}.md` + `ThermalExpansion-1.8.9\FIX_SUMMARY.md`; extraction records `ENERGY-005`, `ENERGY-006`, `ENERGY-010`, `NET-005`, `RENDER-012`, `RENDER-021`, `MODEL-001/012/013`, `ITEM-011`, `API-011/012`, `REG-015`.
- Last updated (from source docs): `PORTING_STATUS.md` "Last updated: 2026-10-24"; `SESSION_HANDOFF.md` "State 2026-10-24 (session 22)".
- Contradictions in status (link conflicts, `staging\07_DOCUMENTATION_CONFLICTS.md`):
  - Energy-cell sync described two ways; bar count "16" vs "bars 20–25" — CONFLICT-122 (audit §P8).
  - Dynamo status COMPLETE vs IMPLEMENTED vs "pending user verification" — CONFLICT-123 (audit §P9).
  - "No other feature may begin until the Pulverizer…" rule vs thirteen machines already committed — CONFLICT-124 (audit §P10).
  - Deploy instance inside `PORTING_LOG.md` (`1.8.9(6)`) vs `PORTING_STATUS.md` D13 (`1.8.9`) — CONFLICT-125 (audit §P11).
  - Two different stated fixes for the `EnergyStorage.setCapacity` symptom (reflection vs `EnergyStorageAdv`) — CONFLICT-126 (audit §P13); **not resolved**.
  - Cross-copy version/upstream (Copy A 2.4.6.0 vs Copy B 1.7.10R4.1.5) — CONFLICT-127; different deploy instances — CONFLICT-128.
