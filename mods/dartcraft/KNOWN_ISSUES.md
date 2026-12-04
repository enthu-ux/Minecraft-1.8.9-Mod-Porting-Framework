# KNOWN_ISSUES — DartCraft

> Transcribed from `DartCraft-1.8.9/docs/KNOWN_ISSUES.md` (Open / Closed; `(?/!/VERIFIED)` markers),
> `DartCraft-1.8.9/docs/PORTING_STATUS.md` §"Known problems / blockers", and
> `DartCraft-1.8.9/docs/TESTING.md`, as reported in `staging/_audit/dartcraft.md` §F/§G/§H/§P.
> No bug-ID scheme beyond `KNOWN_ISSUES` `C#`/`#n` and `DEVIATIONS` `#n` is used. Root causes are
> stated only where the docs state them.

## Existing bugs

From `KNOWN_ISSUES.md` §"## Open" (transcribed verbatim; numbering is the doc's own):

- **#3 `(VERIFIED)` Chest-box render chain** — user PASS "everything now look good" 2026-09-20. Listed under "Open" yet marked VERIFIED (⊳ conflict below).
- **#4 `(?)` NEI overlays** — "have no 1.8.9 target yet — JEI vs drop decision. Owner: M12."
- **#5 `(!)` Force pipe backend** — "DECIDED 2026-09-28 (`M11_FEASIBILITY.md`): DEFER, no code." "M12 prerequisite: a BC7 1.8.9 API jar, then port-behind-BC."
- **#6 `(PARTIAL)` Power APIs** — "**BuildCraft MJ DONE 2026-12-03 (jar `60B635D7`)**". Still open under #6: IC2 EU (a rewrite, since `ic2.api.item.Items` is gone in 1.8.9 IC2 — `jar tf` shows only `IC2Items`); `IVisRepairable`/`IToolGrafter`/Thaum `doRepair` (Thaumcraft/Forestry absent). Owner: M12.
- **#7 `(?)` Shimmer ~95%** — user verdict "not exact 100% like 1.5.2, but good enough". Suspected residual: lighting/normalization (port divides gold by 255; 1.5.2 fed raw 0–255 floats into GL clamping). "Documented, may chase later, may not. Owner: M09".
- **#8 `(?)` Machine render fidelity** (U1 polish 2026-10-04; engine reworked 2026-11-30) — engine now uses a TESR; infuser/frame remain static baked multi-element models. Infuser missing: floating tome (`ModelBook`), translucent glass, FACING-side orientation. Owner: M08 polish / M12 audit.
- **#9 `(VERIFIED, not a 1.5.2 bug — re-opened 2026-11-30, QoL deviation applied)` Infuser "small push"** when standing next to it — FIX: full-cell footprint. (Footprint quoted inconsistently in the doc: "`0.1/0.0/0.1 → 0.9/0.7/0.9`" vs fix line "`0,0,0 → 1,0.7,1`".) Verdict on jar `DBF76D15` PENDING.

From `PORTING_STATUS.md` §"## Known problems / blockers":

- "KNOWN_ISSUES #7 (shimmer ~95%, user-accepted), #4 (NEI→M12), #6 (power APIs→M12) still open."
- Inert stubs: engine power output (M11/M12), drill/saw EU (M12), charge I/O (M12), forestry/IC2/Thaum branches (M12), full Config (M12 interim defaults live) (`PORTING_STATUS.md` §"Where we are").

## Known root causes

- **#7 shimmer residual:** *suspected*, not proven — "lighting/normalization" (`KNOWN_ISSUES.md` #7). `staging/00_DOCUMENTATION_INVENTORY.md` §O lists this as an unproven claim.
- **#9 infuser push:** re-opened; fixed by a full-cell collision footprint (QoL deviation), not a 1.5.2 bug (`KNOWN_ISSUES.md` #9).
- **#6 IC2 EU:** root cause stated — `ic2.api.item.Items` is gone in 1.8.9 IC2; only `IC2Items` exists (`M12_FEASIBILITY.md` §1; `KNOWN_ISSUES.md` #6).
- **#8 infuser render:** known omissions listed (floating tome / translucent glass / FACING orientation); mechanism of a faithful fix not stated (`KNOWN_ISSUES.md` #8).

## Failed fixes

- **Infuser push (CONFLICT-027):** `PORTING_LOG.md` §"2026-10-04 - M08 infuser leg/z-fight fix" records "Push report (no bug found, all parity-verified) … no pusher exists anywhere in the port." The item was later re-opened and fixed (`KNOWN_ISSUES.md` #9). Both statements remain in the files; not reconciled (⊳ `staging/07` CONFLICT-027).
- **GUI side-tabs (CONFLICT/C13):** two earlier approaches failed — (1) always-on `drawString` overlays that covered tanks/inventory; (2) a self-contained `gui/GuiTab.java`, user-rejected ("i want a rewrite, just take the tab code from thermal expansion, COPY IT"). Replaced by the real TE CoFH tab framework copy (`GUI-004`; `KNOWN_ISSUES.md` C13).
- **BuildCraft compat tile registration:** direct registration of BC tile classes caused `NoClassDefFoundError: TileForceEngineBC` in a no-BC boot; fixed by `BCCompatTiles` (`COMPAT-006`; `PORTING_LOG.md` §"2026-12-03 - M12 Phase B").
- **Stale incremental jar:** assets present in `src` and `build/resources` but absent from `build/libs` (mistaken for a model-binding bug); fixed by `clean build` + `jar tf` asset check (`BUILD-009`; `HANDOFF.md` §3 item 7).

## Unresolved problems

- **M11 pipe deferral vs "unblocked":** `KNOWN_ISSUES.md` #5 still reads "DEFER, no code" with a BC7 prerequisite, while `SOURCE_MAP.md` §M11 reads "UNBLOCKED 2026-12-03: BC 1.8.9 port exists; no code yet" (⊳ `staging/07`/§Q).
- **#4 NEI/JEI overlays:** JEI-vs-drop decision still under M12 (`KNOWN_ISSUES.md` #4).
- **#6 residual power APIs:** IC2 EU rewrite, `IVisRepairable`/`IToolGrafter`, Thaum `doRepair` (`KNOWN_ISSUES.md` #6).
- **#8 infuser omissions** (floating tome / translucent glass / FACING orientation) (`KNOWN_ISSUES.md` #8).
- **#9 verdict pending** on jar `DBF76D15` (`KNOWN_ISSUES.md` §"Open" #9; `HANDOFF.md` §1).
- **M08 machine render / GUI-tab verdicts pending** on `0AAC9E5D` AND `F935907D` (`HANDOFF.md` §1; `TESTING.md` §"### M08 machine render cycle").
- **M05 open verdicts:** unchecked "Night (time 18000): SINGLE set of dots…" and "Join clean: creative tab shows no brick/slab/stair/double entries" (`TESTING.md` §"M05").
- **M06 full matrix untested** — "bugs expected, fix on report" (`PORTING_STATUS.md` §"What has been tested").
- **Unproven items (audit §O):** "M01–M07 DONE" not backed by per-milestone verdicts; shimmer root cause suspected; "byte-identical" texture claims asserted without a checksum table; M12 parity audit planned, not performed; BC-provided-tiles "no-BC boot verified" rests on one smoke.

Conflict cross-references (not resolved): `staging/07_DOCUMENTATION_CONFLICTS.md` **CONFLICT-027**
(infuser push), **CONFLICT-028/029** (BC availability), **CONFLICT-032** (Open section vs VERIFIED
labels), **CONFLICT-031** (machine animation static vs TESR); `staging/06_UNRESOLVED_QUESTIONS.md`
**UQ-GUI-2**.

### Closed items (for reference)

`KNOWN_ISSUES.md` §"## Closed" C1–C15: C1 TileBox round-trip (ghost-purge); C2 wrong-face-until-rejoin;
C3 instant-inventory at close range (tuned to 10 ticks); C4 item models missing; C5 magic sound silent;
C6 wrenched chests triple/row; C7 chest-box third-person; C8 ender-chest dismantle missingno; C9 stairs
dark tops; C10 old-world slab/stairs orphaned (accepted, test world only); C11 engine GUI
"Null fluid supplied to fluidstack" spam; C12 engine/infuser held huge+rotated; C13 GUI "out of place
writings" (rewritten with real TE tab framework, 2026-12-03); C14 engine always sideways after
placement; C15 wrenching engine/infuser dropped a missingno box. Evidence: `staging/_audit/dartcraft.md` §G.
