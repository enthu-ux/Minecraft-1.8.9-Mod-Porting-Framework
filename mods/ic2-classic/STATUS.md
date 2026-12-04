# STATUS — IC2 Classic (1.7.10 line)

- **Original Minecraft version:** 1.7.10 (`staging\_audit\ic2-classic.md` §B.1; `ic2 classic\HANDOFF.md` title "IC2 Classic 1.7.10 → 1.8.9 faithful port").
- **Target Minecraft version:** 1.8.9.
- **Upstream source version:** original JAR `IC2Classic-1.7.10-1.2.6-deobf(2).jar` (3,884,625 bytes) (`ic2 classic\reference\decompiled-1.7.10\PROVENANCE.md`). The source also records `VERSION="2.0.395-experimental"` and `@Mod(... version="2.2.999")` (`ic2 classic\ARCHITECTURE.md` §Entry & lifecycle). No single upstream version string beyond the JAR — audit §B.1.
- **Source location (path/jar/commit):** `ic2 classic\` (living tree); decompiled reference `ic2 classic\reference\decompiled-1.7.10\` (763 `.java`, `PROVENANCE.md`). A snapshot `archive\ic2 classic\` is **byte-identical except** `PORTING_LOG.md` (live 147,445 B / 2,183 ln) and `KNOWN_ISSUES.md` (live 32,549 B / 488 ln) — the live tree is newer (`staging\00_DOCUMENTATION_INVENTORY.md` §2.3 / Appendix B).
- **Target baseline:** MC 1.8.9 / Forge 11.15.1.2318 / `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 (`ic2 classic\MILESTONES.md` §Workflow line 4; `docs\core\TARGET_ENVIRONMENT.md` §2).
- **Current port status (as documented):** M01–M11 approved or user-accepted; **M12 (armor) is Phase-B code-complete with the user test PENDING**; M13 Phase A complete (verdict FEASIBLE, no code); M14/M15 not started. (See "Contradictions" below — the source docs disagree on M12/M10.)
- **Documented milestone/phase:** Header of `ic2 classic\PORTING_STATUS.md` reads "M11 user-tested/ACCEPTED, M12 Phase A starting"; the body/newer `KNOWN_ISSUES.md` reads "M12 Phase B code-complete".
- **Completed milestones:** M01 FULLY APPROVED (commit `ce0d17a`), M02–M09 APPROVED (M09 formal commit `c4c2d45`), M10/M11 recorded ACCEPTED (`ic2 classic\PORTING_STATUS.md` lines 161–167; `KNOWN_ISSUES.md` §M10/§M11). M12 code-complete but not accepted.
- **Current milestone:** M12 — armor, wearables & protection (per `PORTING_STATUS.md` line 112) — with M10 retest also outstanding.
- **Remaining work:** M12 user test; M13 Phase B (needs explicit user approval); M14/M15 not started; formal `milestone 10`/`milestone 11`/`milestone 12` commits pending user approval (`KNOWN_ISSUES.md` headings).
- **Known blockers:** M12 user test pending; open cursor-invisible-in-IC2-GUIs bug; untested M04 EU behaviors; M10 crossed-plant retest; M13 E-items need user sign-off. (See `KNOWN_ISSUES.md`.)
- **Verification level of the above:** `USER_ATTESTED` (M01–M11) / `BUILD_VERIFIED` + `SERVER_VERIFIED` (smoke) for deployed milestones; M12 `PARTIALLY_VERIFIED` (code + smoke, client test pending). Labels per `docs\core\VALIDATION_AND_TESTING.md` §2.
- **Evidence summary (paths/record IDs):** audit `staging\_audit\ic2-classic.md` §B.1/§C.1/§D.1/§E.1/§J.1; status `ic2 classic\PORTING_STATUS.md`, `KNOWN_ISSUES.md`; smoke `ic2 classic\scripts\evidence\smoke-*.txt` (8 files; e.g. `smoke-20261130-115415.txt` `[PASS] reobf SRG clean`, `classes=681`, `probe=0`, `sounds ogg=62`). Extraction records: `RENDER-020`, `MODEL-007`, `MODEL-025`, `RENDER-008`, `RENDER-010`, `ITEM-012`, `ITEM-014`/`ITEM-015`, `BUILD-002`/`BUILD-003`/`BUILD-004`/`BUILD-005`/`BUILD-010`/`BUILD-011`/`BUILD-016`/`BUILD-017`, `COMPAT-007`.
- **Last updated (from source docs):** source tree dates run 2026-09-14 → 2026-11-30 (`ic2 classic\PORTING_LOG.md`); audit dated 2026-12-04.
- **Contradictions in status (link conflicts — NOT resolved here):**
  - M12 phase: `PORTING_STATUS.md` "Phase A investigation starting; no code, no smoke" vs `KNOWN_ISSUES.md` "Phase B code-complete".
  - M10: `KNOWN_ISSUES.md` M10 "user-tested ... ACCEPTED" vs `TESTING.md` M10 "USER RETEST PENDING".
  - Last deployed jar: `B3850939` (`PORTING_STATUS.md`) vs `12190A73` (`HANDOFF.md`).
  - Within-doc M12: "no code, no smoke / 0 of 2 runs" vs "smoke Done (2.364s)".
  - TESR: `RENDERING_MIGRATION.md` "backport ... zero `bindTileEntitySpecialRenderer` calls" vs `porting ic2c...\PORTING\RENDERING.md` "machines ... TESR".
  - Full catalogue: `staging\07_DOCUMENTATION_CONFLICTS.md` CONFLICT-035…CONFLICT-040, CONFLICT-009/010/013.

> This is the **1.7.10** port. The independent **1.10.2** port is documented separately at `mods\ic2-classic-1.10.2\`. The two are parallel, not duplicates (`staging\_audit\ic2-classic.md` framing).
