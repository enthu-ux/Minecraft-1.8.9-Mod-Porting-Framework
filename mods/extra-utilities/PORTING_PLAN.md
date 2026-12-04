# PORTING_PLAN — Extra Utilities

> Plan as documented in `extrautilities-1.8.9/PORTING_LOG.md` + `PORTING_STATUS.md` + `FEATURES.md`. Recorded as evidence; **not** a completion claim. Process/status per `docs/core/PORTING_WORKFLOW.md`/`VALIDATION_AND_TESTING.md`. Evidence: `staging/_audit/extrautilities.md` §D/§E/§I/§J.

## Porting milestones
Milestone model (one feature, or a user-ordered bundle, per milestone — `PORTING_STATUS.md` lines 10–12). Status column is the doc's, quoted; do not treat "user-verified" as independently verified.
| M | Scope | Commit (per docs) | Doc status |
|---|---|---|---|
| M1 | Scaffold + XU creative tab + Magnum Torch | `5318420` | user-verified |
| M2 | Filing Cabinet | `0097f65` | user-verified |
| M3 | Spikes family (+ fixes 3b–3l) | `d06560c` | user-verified |
| M4 | Trash Can item/fluid/energy | `a7e270f` | user-verified |
| M5 | Angel Block | `37a8245` | user-verified |
| M6 | Chandelier | `21a5f94` | user-verified |
| M7 | Bedrockium block + ingot | `e23709d` | user-verified |
| M8 | Redstone Clock (timer) | `c73ae11` | user-verified |
| M9 | Sound Muffler + Compressed Cobblestone | `2a360cd` | user-verified |
| M10 | Peaceful Table + Ender Lily + Trading Post + Conveyor (quad) | `ef8cf2b` (git) | user-verified |
| M11 | Survivalist Generator 1x | `97e342a` (git) | user-verified |
| M12 | Sigil + Cursed Earth + Ritual + Unstable Ingots + Tools | `e7bba42` (git) | committed, unverified / user-verified — **CONTESTED** |
| M13 | Watering Can family | `e7bba42` (git, same commit) | committed, unverified / user-verified — **CONTESTED** |
| M14 | Angel Ring family | `2110e44` (git) | user-verified |
| M15 | Drum (iron + bedrockum) | `41a1d34` (git) | user-verified |
- Source: `PORTING_STATUS.md` §Porting Status lines 3, 5–31; git contexts for M10–M15 (`PORTING_STATUS.md` prints no hashes for them) — `staging/_audit/extrautilities.md` §D.
- M12+M13 are "committed unverified per user order"; grouping must be recorded — `PORTING_STATUS.md` lines 26–27; `docs/core/PORTING_WORKFLOW.md` §3.

## Dependencies between milestones
- M1 core scaffold (proxies, Forge-bus handler, XU tab, item-model registration) precedes all others.
- M3 (spikes) drives the rendering stack reused later (`ModelBakeEvent` install handler, TE sync via `getDescriptionPacket`); M3l precedent reused in M15 (`TE-004`/`N` patterns).
- M10c Trading Post introduces the first `SimpleNetworkWrapper` use; M14 extends it (`MessageAngelWings`) — `ARCHITECTURE.md` lines 22–26; `CONFLICT-065`.
- M15 Drum depends on the embedded RF/fluid handling and the M3 spike rendering precedents — `staging/_audit/extrautilities.md` §N.

## Required investigations (unresolved API/behaviour questions)
- **M12/M13 verification** — three-way conflict ("All user-verified" vs "committed, unverified" vs "In-game verification PENDING"; `PORTING_LOG.md` M12 line 1242, M13 line 1288); git `e7bba42` says "committed unverified per user order" with no later verified commit — `CONFLICT-060`; `staging/06_UNRESOLVED_QUESTIONS.md` C11.
- **M01 enderman teleport denial + spawner/cursed-earth exemption** — "need live verification" (source excludes spawners/cursed earth; the port's `CheckSpawn` DENY matches the vanilla-spawn path only) — `PORTING_LOG.md` §Remaining issues (M01) lines 108–110, later claimed verified at line 111 — `staging/_audit/extrautilities.md` §H/§O.
- **Tunnel shading** — "CLOSED as environmental" then user rejected the verdict and ordered an XU2 backport; a residual code-bug branch reserved — `PORTING_LOG.md` M3f/M3g; `CONFLICT-062`.
- **Per-frame brightness** (M3e) — "code-proven uniform, now the only unverified-at-runtime link" — `PORTING_LOG.md` line 366.
- **M16 scope undecided** — "User picks before work starts." — `PORTING_STATUS.md` line 31.
- **Remaining-work breadth** only estimated (430/~450/484 vs 527 measured) — `CONFLICT-061`.
- **Standalone RF behaviour** asserted, not tested ("voids standing alone", "interoperates when RF mods are present") — `DEPENDENCIES.md` lines 5–10; `staging/_audit/extrautilities.md` §H/§O.
- **Deployment/verification** relies on a jar SHA + "Prism copy hash matches"; no dedicated-server test documented — `staging/_audit/extrautilities.md` §H.

## Implementation scope (in / out of scope; exclusions)
- **In scope and ported (documented):** M1–M15 features listed in `STATUS.md`/`SOURCE_ARCHITECTURE.md`.
- **Not started:** "rest of the 484-file source tree (~450 files)" — `PORTING_STATUS.md` line 32; `FEATURES.md` line 46 ("~430 files").
- **Explicitly deferred / omitted (per docs):**
  - ForgeMultipart chandelier/magnum-torch parts — `DEPENDENCIES.md` lines 11–12 ("not ported in this milestone").
  - Spike **sword** item — `FEATURES.md` line 17 ("not ported by design"). *(Classification boundary with "not started" is asserted inconsistently — `CONFLICT-066`.)*
  - Other 11 generator types + x8/x64 tiers — `PORTING_LOG.md` M11 lines 939–940.
  - XU2 stone/creative spike types and XU2 mechanics — `PORTING_LOG.md` M3g line 388.
  - Numerous integration hooks (Baubles/EE3/TCon/Thaumcraft/ThermalFoundation) — throughout.
- **Unresolved PENDING verification inside scope:** M12 fix retest (line 1242), M13 smoke list (line 1288), M01 live checks — `staging/_audit/extrautilities.md` §E.
