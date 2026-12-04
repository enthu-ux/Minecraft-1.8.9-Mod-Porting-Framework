# TESTING — DartCraft

> Transcribed from `DartCraft-1.8.9/docs/TESTING.md`, `MILESTONES.md`, `HANDOFF.md`,
> `PORTING_STATUS.md`, and `PORTING_LOG.md`, as reported in `staging/_audit/dartcraft.md` §J.
> Verification labels follow `docs/core/VALIDATION_AND_TESTING.md`. Status and verification are kept
> separate (`STATUS.md`).

## Binding procedure

- Protocol (binding): "Survival unless stated. One checklist per milestone. Never mark VERIFIED without evidence (log lines, screenshots, or user verdict quoted)." (`TESTING.md` §"TESTING.md — DartCraft 1.8.9 port").
- Workflow: "E-user test → F-polish. Smoke `runServer` max TWICE per milestone. No advance, no `milestone` commit without explicit user approval." (`MILESTONES.md`).
- Deploy rules: "NEVER copy `build/libs` to Prism after `runServer`"; "ALWAYS `clean build` … confirm with `jar tf`" (`HANDOFF.md` §3 items 5/7).
- Render/texture diagnosis: read the INSTANCE's `logs/fml-client-latest.log`; search `TEXTURE ERRORS`, `Model definition for location`, `broken aspect ratio` (`HANDOFF.md` §2).

## Build results

- Test jar name: `DartCraft-1.8.9-0.1.20-1.8.9.jar` (`HANDOFF.md` §2).
- Builds/hashes recorded for deploy (all `BUILD_VERIFIED` unless noted):
  - M08 machine-render cycle jars: `28D3CF27` → `DBF76D15` → `B559D672` → `0AAC9E5D` (2026-11-30).
  - M08+M09+M10 batch jar `94A19B6E` (hash-matched).
  - GUI side-tabs rewrite 2026-12-03: clean build GREEN (`F935907D`), jar verified, deployed hash-matched.
  - M12 Phase B BuildCraft (2026-12-03): jar `BB4E0515`; MJ power landed same day jar `60B635D7`.
- Stale-packaging failure class: incremental packaging once shipped a jar missing assets (`BUILD-009`; `HANDOFF.md` §3 item 7) — hence the `clean build` + `jar tf` rule.

## Runtime testing (client/server)

Per `TESTING.md` (labels: `USER_ATTESTED` unless a smoke log is cited, then `SERVER_VERIFIED`):

| Slice | Documented result |
|---|---|
| M01 | PASS (user: "it fixed now", "perfect") — `TESTING.md` §"M01 … / ### B2 …" |
| M02 | PASS (jar `7F4FFBBD`) |
| M03 | All 15 discriminator binds registered without collision (bootstrap smoke, 34 s, BUILD SUCCESSFUL); full client handshake "AWAITING user retest" (jar `BD111461`); shimmer PASS noted |
| M04 | PASS (jar `33E2FF64`; user "everything behave as before") |
| M05 | AWAITING retest; prior build (jar `93821AF9`) — **FAIL** with notes |
| M06 | AWAITING user test; hand-pose + crash fix marked `[x]` |
| M07 | AWAITING user test; "Server smoke 1 of 2 (M07) PASS" |
| M08+M09+M10 | batch (jar `94A19B6E`) — AWAITING user test; server smoke PASS |
| M08 render cycle | jar `28D3CF27` → `DBF76D15` → `B559D672` → `0AAC9E5D` (2026-11-30) — AWAITING user verdict |
| M12 Phase A/B | smokes PASS (BC-present 10 mods and no-BC 4 mods) — `PORTING_LOG.md` §§"2026-12-03 - M12 Phase B (first slice)" / "BuildCraft MJ power" |
| GUI side-tabs | 2026-12-03 rewrite (jar `F935907D`), smoke PASS (preInit clean, EULA stop); awaiting verdict |

Smoke budget (`PORTING_STATUS.md` §"What has been tested"): "M01 1/2, M03 1/2, M06-fix 1 (crash),
M07 1/2, batch 1, 2026-10-04 machine-fix cycle 6 (one per round)."

## Dedicated server testing

- `runServer` smokes are recorded as PASS for M07 (1 of 2), the M08+M09+M10 batch, M12 Phase B
  (BC-present 10 mods; no-BC 4 mods), and the GUI rewrite preInit (`SERVER_VERIFIED`; `Done (…)` /
  preInit clean).
- **Conflicting claim (not resolved):** `staging/00_DOCUMENTATION_INVENTORY.md` §3/§6.1 #4 lists
  "No dedicated-server test … for … DartCraft …". Both the DartCraft smoke entries above and the
  inventory's "absent" statement remain on record (⊳ conflict below).

## Regression tests

- **No automated regression suite is documented.** The M12 "regression sweep" and "parity audit" are listed as **remaining** work, not performed (`SOURCE_MAP.md` §M12; `M12_FEASIBILITY.md` §8/§11).
- **No test artifact (log file, screenshot, console dump) is stored in the repo**; results are prose/quote-level only (`staging/_audit/dartcraft.md` §J note).

## Known testing gaps

- **No agent-run client test exists in the corpus** — client status is `USER_ATTESTED` at best (`staging/extractions/00_INDEX.md` §5; `docs/core/VALIDATION_AND_TESTING.md` §2).
- **Pending verdicts:** M05, M06, M07, M08+M09+M10, and M08 render/GUI tabs on `0AAC9E5D` AND `F935907D` (`HANDOFF.md` §1; `TESTING.md`).
- **M06 full matrix untested** — "bugs expected, fix on report" (`PORTING_STATUS.md`).
- **M12 parity audit** — "Emit a row-per-item PASS/DEVIATION table" planned, not performed (`M12_FEASIBILITY.md` §8).
- **Consistency of "M01–M07 DONE"** — four milestones remain "AWAITING" in `TESTING.md` (⊳ `staging/07` CONFLICT-026).
- **Unproven claims (audit §O):** user verdicts quoted are qualitative with no stored logs/screenshots; "byte-identical" texture/PNG claims lack a checksum table; `deobfCompile` offline resolution and reflection-based compat are risks, not verified.

**Conflict cross-references (not resolved):** `staging/07_DOCUMENTATION_CONFLICTS.md`
CONFLICT-026 (DONE vs AWAITING), CONFLICT-033 (stale header date); dedicated-server "absent" claim
in `staging/00_DOCUMENTATION_INVENTORY.md` §3/§6.1 #4 vs the smoke entries above.
