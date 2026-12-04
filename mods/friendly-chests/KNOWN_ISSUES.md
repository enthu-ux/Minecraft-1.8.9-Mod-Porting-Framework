# KNOWN_ISSUES — Friendly Chests
## Existing bugs
- `docs/PORT_STATUS.md` §Known problems: "None confirmed. Untested areas tracked in `KNOWN_ISSUES.md`." (This sits against the open uncertain behaviours below — CONFLICT-020; not resolved.)
- Split-second pairing delay before two placed chests render connected — analyzed as vanilla-parity, "no change made" (`PORTING_LOG.md` §Session 7).
- Earlier bugs documented as resolved: client-render singles (Session 6), migration splits (Session 8), migration never ran (Session 9), contamination false alarm (Session 10).

## Known root causes
- Client renders singles / server pairs (Session 6): root cause is that `isChestAt` read `tile.getBlockMetadata()`, render-stripped on the client (TYPE bits removed); fixed by AT on `TileEntity.field_145847_g` (`MIXIN-011`; `TE-013`).
- Migration never ran (Session 9): "`register(Class)` inspects `java.lang.Class`'s methods, finds no `@SubscribeEvent`, and registers NOTHING — silently" (`REG-007`; `MIXIN-010`).
- Migration split pre-mod doubles (Session 8): fixer rewritten to "tryPair tries all 4 directions"; predecessor tried only two sides (superseded by Session 9 — the fixer had never run).
- Mod-construction crash (Session 4): FML `JavaAdapter` requires a public `@Mod` constructor; ours was private (`REG-010`).
- 43 compile errors (Session 3): all in predicted 1.8.9 API-gap spots (`TE-006`; `PORTING_LOG.md` §Session 3).

## Failed fixes
- Session 8 pairing rewrite — debugging layered on a false premise (the fixer had never executed) (`MIXIN-010`; `staging/05_REJECTED_APPROACHES.md`).
- Reading `tile.getBlockMetadata()` on the client when exact metadata is required (`TE-013`).
- Private `@Mod` constructor (self-inflicted, not a port issue) — `REG-010`.

## Unresolved problems
- `correctFacing` TYPE-aware variant question (`docs/KNOWN_ISSUES.md` item 4; `docs/ARCHITECTURE.md` §5).
- `shouldRefresh` for modded `BlockChest` subclasses (item 5; `TE-002`).
- Client state-mapper ignore for the added blockstate property (item 6).
- Migration residual risks (a)(b)(c) (item 7).
- `docs/ARCHITECTURE.md` §4 "Why ASM is still required — INFERRED (strong)" — explicitly inferred, not verified.
- Distribution permission blocker (Mod Permissions License v1) — unresolved.
- `docs/ARCHITECTURE.md` §5 "Planned 1.8.9 hook set (NOT yet implemented)" is stale vs `PORT_STATUS.md` (CONFLICT-018).
- Upstream version `NOT STATED`.

> Contradictions (CONFLICT-016…021) are catalogued in `staging/07_DOCUMENTATION_CONFLICTS.md` §1.3 and not resolved here.
