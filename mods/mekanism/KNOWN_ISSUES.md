# KNOWN_ISSUES — Mekanism

> Bugs, root causes, failed fixes, and unresolved problems. Status labels are the docs' own; verification is
> kept separate and never promoted. Contradictions are referenced, **not resolved**
> (`staging/07_DOCUMENTATION_CONFLICTS.md`). Evidence: `staging/_audit/mekanism.md`; `staging/extractions/*`.

## Existing bugs

From `PORTING_STATUS.md` → "Known bugs / issues" (verbatim rows; `staging/_audit/mekanism.md` §F):

| ID | Severity | Summary | Documented status |
|---|---|---|---|
| P0-1 | crash | client-only `IStateMapper` in `@ObjectHolder` classes | fixed |
| P0-2 | crash | client-only `ModelResourceLocation` in item classes | fixed |
| P0-3 | crash | `cofh.api.energy` missing at runtime | fixed |
| P0-4 | crash | duplicate TE id `ChemicalOxidizer`/`ChemicalInfuser` | fixed |
| P0-5 | crash (client) | non-existent `scala.actors.threadpool.Arrays` import | fixed |
| P0-6 | visual | teleporter block "missingno" (CTM texture case mismatch) | fixed |
| P0-7 | crash (client) | portable teleporter disconnect — NPE in `GuiTeleporter.updateButtons` off-thread | fixed (user-verified) |
| P0-8 | broken | Factory Installer produced an unusable machine (stale client TE) | fixed (user-verified) |
| P0-9 | change | all Dropbox/update/donator/auto-updater code removed (user request) | done |
| RISK-1 | risk | `PartSidedPipe`/`Gas`/`InfuseType` client-only members | monitoring |

> **Count contradiction (`CONFLICT-070`).** `PORTING_STATUS.md` → "Completed" says "**4 P0 crash fixes** + 3
> build fixes", while the same file's bug table lists **nine** P0 items. Both are recorded; not resolved.

### Possibly-still-latent bug

- `PORTING_LOG.md` → "Open / deferred": `PartSidedPipe`/`Gas`/`InfuseType` client-only members "have **not**
  crashed the server so far; to be verified." (RISK-1; `NET-010`) → `UNVERIFIED` (`UQ-NET-5`).

### Documentation-level defect

- `TEST_MATRIX.md` asserts the asset linter is **not written** (`CONFLICT-067`), contradicting
  `BUILD_AND_DEPLOY.md` and FIX-6 (`staging/_audit/mekanism.md` §F, §P).

### Corroborating crash evidence (not documentation)

Three crash reports under `mekanism/Mekanism-1.8.9/run/crash-reports/` (`staging/_audit/mekanism.md` §F):

- `crash-2026-11-14_11.56.18-server.txt` → `NoClassDefFoundError: net/minecraft/client/renderer/block/statemap/IStateMapper` (matches P0-1).
- `crash-2026-11-14_12.31.56-server.txt` → `NoClassDefFoundError: mekanism/common/base/IEnergyWrapper` → `ClassNotFoundException: mekanism.common.tile.TileEntityInductionPort` (matches P0-3).
- `crash-2026-11-14_12.38.45-server.txt` → `IllegalArgumentException: Duplicate id: ChemicalOxidizer` at `CommonProxy.registerSpecialTileEntities(CommonProxy.java:170)` (matches P0-4).

These reports ran `MekanismAll-1.8.9-9.0.1.homebaked.jar` — the combined dev jar that
`BUILD_AND_DEPLOY.md` says is "**not** deployed" (`CONFLICT-074`; cross-mod `C15`). Both statements are
recorded, not resolved.

## Known root causes

- **P0-1/P0-2 (client-only symbols in server-loaded classes).** `@ObjectHolder` classes are force-loaded by
  `ObjectHolderRegistry.findObjectHolders` via `Class.forName(name, true, cl)` during `Loader.preinitializeMods`;
  `IStateMapper`/`ModelResourceLocation` are `@SideOnly(CLIENT)` and stripped on the server.
  (`API_DELTA.md`; `REG-001/002/003`; `MODEL-009`)
- **P0-3 (`cofh.api.energy` missing).** The ForgeGradle `api` source set output is compile-only and not on the
  runtime classpath / not in the jar. (`BUILD-013`; `ENERGY-001`)
- **P0-4 (duplicate TE id).** Two duplicate lines in `CommonProxy.registerSpecialTileEntities()`; the duplicate
  existed upstream and was hidden on the client because `ClientProxy` overrides without `super()`.
  (`PORTING_LOG.md` FIX-3; `REG-017`/`TE-001`)
- **P0-5 (client crash).** A 1.7.10 leftover import `scala.actors.threadpool.Arrays`. (`PORTING_LOG.md` FIX-5)
- **P0-6 ("missingno").** Resource lookup in jars/zips is case-sensitive; the CTM texture case did not match
  the lowercased reference. (`PORTING_LOG.md` FIX-6; `MODEL-010`)
- **P0-7 (disconnect).** `DATA_RESPONSE` handled on the netty thread while `initGui()` had not created the
  buttons → NPE `publicButton.enabled=false`. (`PORTING_LOG.md` FIX-7; `NET-007`/`GUI-003`)
- **P0-8 (unusable machine).** Stale client TE: the state-only block change did not force a client refresh.
  (`PORTING_LOG.md` FIX-8; `TE-002`)
- **P0-9.** Deliberate removal (user request); not a defect. (`PORTING_LOG.md` FIX-9)
- **RISK-1.** Client-only members retained in `PartSidedPipe`/`Gas`/`InfuseType`; **root cause of non-crash
  is not established** — flagged "to be verified." (`PORTING_LOG.md` → "Open / deferred"; `NET-010`)

## Failed fixes

- **Putting the cofh API in `src/main/java` or in the `api` source set (FAILED).** `src/main/java` breaks the
  `api` compile against MC-only; the `api` source set output is not shipped / not on the runtime classpath.
  Replaced by the dedicated `cofhapi` source set. (`BUILD-013`; `ENERGY-001`; `staging/05_REJECTED_APPROACHES.md` §6)
- **`@SideOnly` on static fields with initializers (FAILED).** Removing the field via `SideTransformer` leaves
  a dangling `<clinit>` `putstatic` → `NoSuchFieldError`; hence FIX-2 relocates the fields into a client class
  rather than annotating. (`REG-003`; `ASSUMPTIONS.md` assumption 3; `API_DELTA.md`)
- **Stale ForgeMultipart auto-download (FAILED/CLEANED).** `etc/core/dependancies.info` deleted (FIX-4); 1.8.9
  uses MCMultiPart. (`COMPAT-001`)
- **1.7.10 `scala.actors.threadpool.Arrays` (FAILED/CLEANED).** Import replaced with `java.util.Arrays` (FIX-5).
- **Dropbox/update/donator code (REMOVED).** Deleted per user request (FIX-9). (Not a technical failure.)
- No other explicitly-failed fixes are documented for Mekanism (`staging/_audit/mekanism.md` §G; `NOT STATED`
  beyond the above).

## Unresolved problems

- **RISK-1 (client-only leakage) — `UNVERIFIED`.** `PartSidedPipe`/`Gas`/`InfuseType` not exercised enough;
  "to be verified as more of the server path is exercised." (`PORTING_LOG.md` → "Open / deferred"; `NET-010`)
- **Multipart subsystem audit — NOT STARTED.** Partially-migrated ForgeMultipart → MCMultiPart layer
  (`FEATURE_LEDGER.md`; `PORTING_STATUS.md` → "Not started").
- **Client rendering/asset parity audit — NOT STARTED.** (`PORTING_STATUS.md` → "Not started")
- **Per-feature gameplay parity — NOT STARTED (user-driven bug list).** (`PORTING_STATUS.md` → "Not started")
- **World gen / multiblock / networking verification — NOT STARTED.** (`PORTING_STATUS.md` → "Not started")
- **Release-artifact test in a real non-dev Prism install — NOT STARTED (after deploy).** (`PORTING_STATUS.md`)
- **A6 (energy network), A9 (gas), A10 (infuse), A11–A31 — status "unknown".** (`FEATURE_LEDGER.md`)
- **`shouldRefresh` full property set** — only `facing`/`active`/`recipe` exclusion is documented (`TE-002`;
  `UQ-TE-1`).
- **Deployed-artifact identity** — `MekanismAll` loaded in crash reports vs "not deployed" (`CONFLICT-074`;
  `C15`); also the "first user-visible deployment" vs "deployed" conflict (`CONFLICT-069`).
- **Asset-linter existence** (`CONFLICT-067`) and **`/mk version` presence** (`CONFLICT-068`) — unresolved.

> For the cross-mod conflict catalogue and the investigation each item requires, see
> `staging/06_UNRESOLVED_QUESTIONS.md` and `staging/07_DOCUMENTATION_CONFLICTS.md` §1.10. This file does not
> resolve them (`docs/core/PORTING_PRINCIPLES.md` `R-A6`).
