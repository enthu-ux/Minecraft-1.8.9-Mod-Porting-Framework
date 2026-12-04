# STATUS — Thermal Expansion (Copy A, "classic")

> Scope: **Copy A only** — Thermal Expansion 2.4.6.0 + CoFH Core 1.5.2.5, source MC 1.5.2 → target MC 1.8.9.
> Source tree: `thermal expansion classic\`. This is **not** the same upstream as the `archive\thermal series\` port
> (Thermal Series B, 1.7.10R4.1.5); see `mods\thermal-series\`. Audit: `staging\_audit\thermal-expansion.md`.

- Original Minecraft version: 1.5.2 (Forge 7.8.1.738 era) — audit §B; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\ASSUMPTIONS.md` §table (SOURCE_VERSION)
- Target Minecraft version: Minecraft 1.8.9 / Forge 11.15.1.2318 / MCP `stable_22` / JDK 8 / source level 1.8 — `ASSUMPTIONS.md` §table (TARGET)
- Upstream source version: Thermal Expansion 2.4.6.0 + CoFH Core 1.5.2.5 ("1.5.2") — audit §B; `FEATURE_LEDGER.md` §Classification "CLASS A-extended (1.5.2 -> 1.8.9)"
- Source location (path/jar/commit): decompiled 1.5.2 tree `../../thermal+cofh decompiled 1.5.2` (381 `.java`) — `ASSUMPTIONS.md` §table (SOURCE_LOCATION). No jar/commit recorded. Registry baseline "SOURCE-DERIVED (no 1.5.2 runtime available)" — `STATE.md` §Gate status.
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / stable_22 / JDK 8 / FG 2.1 / Gradle 2.7
- Current port status (as documented): all six slices are documented as client-verified/closed; `PORTING_STATUS.md` §Completed records Slice 6 (Fluids) "implemented, server-smoke verified … deployed, and client-verified/closed by the user (2026-11-30)". **This is a documentation claim, not independently verified here; the port is not marked complete.**
- Documented milestone/phase: Phase 4 (implementation), slices 1–6; earlier phases (0 toolchain, 1 inventory, 2 delta, 3 plan) recorded completed in `PORTING_STATUS.md` §Completed.
- Completed milestones: Phase 1 inventory; Phase 2 delta (slice 1); Phase 3 plan; Phase 0 toolchain gate ("build green; artifact verified"); Slice 1 (Pulverizer, user 2026-11-15); Slice 2 (Energy Cell, 2026-11-16); Slice 3 (Steam + Magmatic Engines + first fluid subsystem, 2026-11-16); Slice 4 (Redstone Energy Conduit type 0 + Crescent Hammer, 2026-11-20); Slice 5 (Tesseracts energy/liquid/item + registry + GUI, 2026-11-20); Slice 6 (Magma Crucible + Liquid Transposer + TE liquids + fluid blocks/buckets + Hardened Glass stand-in, 2026-11-30). Also Machine Frame block + Illuminator Frame cube (user requests). — `PORTING_STATUS.md` §Completed; audit §C/§D.
- Current milestone: documented as none in progress — `PORTING_STATUS.md` §In progress: "None. Slice 6 closed 2026-11-30; the next slice is the user's choice (lamp/portable tank device, Powered Furnace, or the Liquiduct)."
- Remaining work:
  - Not started — machines (furnace, sawmill, smelter, ice/rock/water gen, assembler, charger); devices (lamp, portable tank); conduits (liquid Liquiduct; item); plates; ores/storage/glass/rockwool simple blocks; tools (multimeter, painter, buckets, diagram, armor); entity bomb; world generation; BuildCraft plugin (pipes/triggers); other soft plugins (CC, Forestry, IC2, Metallurgy, MFR, NEI); CoFH extras (skins/capes, player heads, world features/ore-gen framework, commands, fluid blocks). — `PORTING_STATUS.md` §Not started.
  - Docs-side — many CoFH Core rows C01..C17 and TE framework rows T01..T20 remain "not-started" in `FEATURE_LEDGER.md` while `FEATURES.md` marks the framework "done". — audit §E/§P6.
- Known blockers: Induction Smelter not implemented, so Hardened Glass uses a direct-craft stand-in (`S6-D7`); the Liquiduct (liquid conduit) and the item conduit base remain pending; the TE liquids' full interaction edge cases are later work. — `PORTING_STATUS.md` §Blocked.
- Verification level of the above (ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED / REJECTED): **PARTIALLY_VERIFIED**. Per docs: BUILD_VERIFIED (per-slice jar hashes recorded, e.g. slice 6 final 1,062,806 B, SHA256 `4844538C…`) + SERVER_VERIFIED (`runServer` smoke, evidence `.txt` summaries) + USER_ATTESTED (user client rounds). No agent-run client test exists (corpus-wide). Several cited `evidence\*.ps1`/`.log` files are absent (only `.txt` present). — audit §A/§J; `staging\00` §9. (See `TESTING.md` for status/verification separation.)
- Evidence summary (paths/record IDs): primary audit `staging\_audit\thermal-expansion.md` §A–§J; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\{PORTING_STATUS,STATE,HANDOFF,CLIENT_TEST,TEST_MATRIX,PORTING_LOG,RENDERING,API_DELTA,FEATURES,FEATURE_LEDGER,ASSUMPTIONS}.md` and `evidence\*.txt`; extraction records `NET-005`, `MODEL-012/013/014/015/019`, `RENDER-002/012/022`, `ITEM-011/015`, `ENERGY-009`, `REG-009/015`, `API-011`.
- Last updated (from source docs): `HANDOFF.md` "Last updated: 2026-11-30"; `STATE.md` "Last updated: 2026-11-20" (stale versus the 2026-11-30 closure recorded inside it).
- Contradictions in status (link conflicts, all in `staging\07_DOCUMENTATION_CONFLICTS.md`):
  - Slice 6 awaiting vs closed — CONFLICT-115 (within `STATE.md` §Next action vs §Gate status; audit §P1).
  - "baked models cannot blend" vs "false" — CONFLICT-116 (audit §P2).
  - Machine block TESR vs baked — CONFLICT-117 (audit §P3).
  - Energy API collision real vs unfounded — CONFLICT-118 (audit §P4).
  - Slice 6 smoke "expected 6" vs "asserts_matched=7" — CONFLICT-119 (audit §P5).
  - Framework "done" vs `FEATURE_LEDGER` "not-started" — CONFLICT-120 (audit §P6).
  - Deploy instance `1.8.9(1)` vs Copy B `1.8.9` — CONFLICT-121/128.
