# PORTING_PLAN — DartCraft

> Milestones transcribed from `DartCraft-1.8.9/docs/MILESTONES.md` (12 milestones, dependency-ordered)
> and `SOURCE_MAP.md`, as reported by `staging/_audit/dartcraft.md` §C/§D/§E. Universal process is in
> `docs/core/PORTING_WORKFLOW.md`; do not duplicate it here.

## Porting milestones

Binding workflow (`MILESTONES.md`; audit §J): "E-user test → F-polish. Smoke `runServer` max TWICE
per milestone. No advance, no `milestone` commit without explicit user approval."

| # | Milestone | Documented state |
|---|---|---|
| M01 | Bootstrap & wrench slice | `[DONE, milestone 01 committed]` (`MILESTONES.md`) |
| M02 | Item models, TileBox renderer, sounds baseline | `[DONE, milestone 02 committed]`; user PASS (`TESTING.md`) |
| M03 | Networking | `[DONE, milestone 03 committed]`; `TESTING.md` "AWAITING user retest" |
| M04 | Upgrade core & shared utils | no marker in `MILESTONES.md`; `TESTING.md` PASS (jar `33E2FF64`) |
| M05 | Blocks & worldgen | `[RESCOPED … user test pending]`; `TESTING.md` "AWAITING retest"; prior build FAIL |
| M06 | Tools, rods & transmutations | no marker; `TESTING.md` "AWAITING user test"; crash-fix smoke PASS |
| M07 | Armor, flight & movement | no marker; `TESTING.md` "AWAITING user test"; server smoke PASS |
| M08 | Tiles, machines & GUIs | batch committed with M09+M10 (no `milestone` marker); `TESTING.md` "AWAITING user test"; render cycle `28D3CF27 → DBF76D15 → B559D672 → 0AAC9E5D`, verdict PENDING |
| M09 | Storage, entities & FX | batch committed (no marker); awaiting user test |
| M10 | Handlers, commands & triggers | batch committed (no marker); awaiting user test |
| M11 | Transport pipes | verdict only: **DEFER, no code** (`M11_FEASIBILITY.md` §3); `SOURCE_MAP.md` later marks it "UNBLOCKED 2026-12-03 … no code yet"; DECISION SUPERSEDED note in-file |
| M12 | Compat + hardening + audit | Phase A DONE 2026-12-03; Phase B in progress (BuildCraft MJ DONE 2026-12-03, jar `60B635D7`); **partial** (`M12_FEASIBILITY.md`; `SOURCE_MAP.md` §M12) |

Commit anchors (audit §D): `milestone 01/02/03`; `milestone 05` (`2c0c3af`), `milestone 06`
(`dec5d7d`, provisional — bugs deferred); M08+M09+M10 `port:` (`a5c51a3`, jar `94A19B6E`) + `docs:`
(`d70a844`), no `milestone` markers; M12 Phase A `[2026-12-03]`.

## Dependencies between milestones

- **M01 (bootstrap/proxies/DartAPI) → everything.** `DartAPI` boundary and wrench/creative-tab setup precede later slices (`SOURCE_MAP.md` §M01).
- **M04 (upgrade core / `api/*`, `utils/*`) → M06/M07/M08.** Tome/upgrade math and shared utils underpin tools, armor and machines (`SOURCE_MAP.md` §M04–§M08; `M04_FEASIBILITY.md` §2).
- **M03 (networking) → M08/M09/M10.** 15 message classes/discriminators must exist before tile/GUI/storage sync (`SOURCE_MAP.md` §M03; `NET-008`).
- **M08 (tiles/machines/GUIs) → M09/M10.** Machine/TE infrastructure precedes storage/entities/FX and handlers/commands (`SOURCE_MAP.md`).
- **M12 depends on M05–M11.** Compat/hardening/audit is last; BuildCraft compat required the BC 3.7.4 1.8.9 API jar (`M12_FEASIBILITY.md` §1/§5).
- **M11 (pipes)** was blocked on a BC7 1.8.9 API jar; the verdict was DEFER, later marked SUPERSEDED once BC became available (`KNOWN_ISSUES.md` #5; `SOURCE_MAP.md` §M11) — no code either way.

## Required investigations (unresolved API/behaviour questions)

Port-specific unknowns, quoted from the feasibility set (audit §H). None is marked closed in-file.

- **M01 §3** — Unknowns U1–U6 ("must close in Phase B"); not marked closed in `M01_FEASIBILITY.md` (closure only implied by later `PORTING_LOG.md` entries).
- **M02 §3/§4** — Unknowns U1–U4; Risks R1 (TESR-block recursion), R2 (missingno during transition).
- **M07 §4** — Risk MEDIUM: flight-feel parity, "feel needs user airtime"; §3 deferred: PUNISH timer vs vanilla-enderman fallback.
- **M09 §3** — Deferred: U1 endertot stare-aggro/pumpkin check; U2 sheep `raw/cookedLambchop` drops.
- **M10 §1** — Risk: `CreeperReflector` reaches creeper fuse/radius via `getDeclaredFields()[1]/[3]` (index-fragile across versions); fallback "skip call + TODO".
- **M12 §7/§10** — custom JEI recipe categories "deferred sub-scope (decide in B)"; Risks: MEDIUM scope creep; MEDIUM `deobfCompile` offline resolution ("confirm an actual `build` resolves it before relying on it"); LOW reflection drift across compat-mod 1.8.9 versions.
- **M11 §MILESTONES** — Risk HIGHEST: 1.5.2 code extends BC `Pipe/TileGenericPipe` directly; 1.8.9 BC7 API differs (`MILESTONES.md` §M11).

Cross-cutting unresolved items that include DartCraft: `staging/06_UNRESOLVED_QUESTIONS.md`
**UQ-GUI-2** (final user verdict on `F935907D`). The multi-mod UQs (reflection drift, RF classpath,
etc.) are listed there; do not assume they transfer.

## Implementation scope (in / out of scope; exclusions)

**In scope (documented as implemented):** M01–M10 subsystem slices as above; M12 BuildCraft compat +
MJ power (`BCCompatTiles`, `utils/MyPowerProvider`); Thermal-Expansion-style GUI side-tabs copied
under `bluedart.*`.

**Out of scope / removed / deferred:**
- **M11 transport pipes** — no code; verdict only, later SUPERSEDED (`M11_FEASIBILITY.md`; `SOURCE_MAP.md` §M11).
- **Bricks/slabs/stairs removed outright** (`DEVIATIONS.md` #17); slab/stairs re-implemented as 17 vanilla TE-less blocks (#14); same-colour slabs merge into double slabs (#16).
- **Full Config** — interim defaults live; rest of keys TODO (B1) (`SOURCE_MAP.md` §M12).
- **Remaining 12 `integration/*` compat modules** — guarded stubs only ("TODO as ports arrive"); most 1.5.2 compat mods absent at compile/test time (`M12_FEASIBILITY.md`; `COMPAT-006`).
- **JEI plugin** — TODO (Phase B3) (`SOURCE_MAP.md` §M12).
- **Inert stubs (documented):** engine power output (M11/M12), drill/saw EU (M12), charge I/O (M12), forestry/IC2/Thaum branches (M12) (`PORTING_STATUS.md` §"Where we are").
- **Custom JEI recipe categories** — recommended deferred out of M12 (`M12_FEASIBILITY.md` §7).
- **Railcraft holders** and **parity/regression audits** — remaining (`SOURCE_MAP.md` §M12).

Verification labels below `USER_ATTESTED` are per `docs/core/VALIDATION_AND_TESTING.md`; the corpus
contains **no agent-run client test** (`staging/extractions/00_INDEX.md` §5).
