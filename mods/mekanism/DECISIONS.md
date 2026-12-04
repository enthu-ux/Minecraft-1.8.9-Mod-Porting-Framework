# DECISIONS — Mekanism

> Format per decision: **decision | reason | alternatives considered | evidence**. Decisions are drawn from
> the port docs; alternatives that were tried and failed are labelled (from `staging/05_REJECTED_APPROACHES.md`).
> No decision is invented; `NOT STATED` where absent. Contradictions are referenced, not resolved.

## Decisions

### D-1 — Continue + repair the abandoned 1.8.9 branch (do not rewrite)
- **Decision:** Treat `Mekanism-1.8.9/` as the real source tree and continue/repair it.
- **Reason:** The port "already exists end-to-end, so most rows are `verify` … rather than `reimplement`";
  it "builds and is mostly functional, but it is buggy and has missing features."
- **Alternatives considered:** A green-field port/rewrite — explicitly rejected ("This is *not* a green-field
  port"). (Note: `docs/core/PORTING_PRINCIPLES.md` principle 1 forbids rewrites.)
- **Evidence:** `STATE.md` → "Mission"; `FEATURE_LEDGER.md` intro. (`staging/_audit/mekanism.md` §B)

### D-2 — Dedicated `cofhapi` source set for the runtime-required RF API
- **Decision:** Add a `cofhapi` source set (`src/cofh/java`), visible to `api`+`main` compile classpaths and
  `main.runtimeClasspath`, packed into the jar (BUILD-3).
- **Reason:** The `api` output is compile-only and not shipped, while `cofh.api.energy.IEnergyHandler` "is
  required at runtime."
- **Alternatives considered (FAILED):** Put the cofh API in `src/main/java` (breaks the `api` compile against
  MC-only); leave it in the `api` source set (not shipped / not on the runtime classpath → server
  `ClassNotFoundException`).
- **Evidence:** `PORTING_LOG.md` BUILD-3; `ASSUMPTIONS.md` assumption 2; `BUILD-013`; `ENERGY-001`;
  `staging/05_REJECTED_APPROACHES.md` §6.

### D-3 — Relocate client-only code into client proxies (do not annotate)
- **Decision:** Move client-only state mappers/model fields into `ClientProxy`/`GeneratorsClientProxy` instead
  of relying on `@SideOnly`.
- **Reason:** `@ObjectHolder` classes are force-loaded in preInit; `@SideOnly(CLIENT)` on a static field with
  an initializer leaves a dangling `<clinit>` `putstatic` → `NoSuchFieldError`. Annotations alone are unsafe.
- **Alternatives considered:** Keeping `IStateMapper` registration in common `@ObjectHolder` classes (P0-1) and
  `ModelResourceLocation` fields in common item classes (P0-2) — both crashed the server.
- **Evidence:** `PORTING_LOG.md` FIX-1/FIX-2; `ASSUMPTIONS.md` assumption 3; `API_DELTA.md`; `REG-001/002/003`;
  `MODEL-009`. Alternative failure in `staging/05_REJECTED_APPROACHES.md` §4 (`REG-002`/`REG-003`).

### D-4 — Server-side smoke testing only; never launch the client
- **Decision:** Use `runServer` smokes and hand in-game testing to the user.
- **Reason:** User directive: "Never use `runClient`. Server-side smoke test only; user does in-game testing."
- **Alternatives considered:** `runClient` — forbidden by the directive (and `build/libs` repack hazards,
  `BUILD-004`).
- **Evidence:** `STATE.md` → "Session notes"; `BUILD_AND_DEPLOY.md` → "Smoke test". (`staging/_audit/mekanism.md` §I)

### D-5 — Offline-first build (`file://` local repo + `--offline`)
- **Decision:** Add a `file://` Maven repository `PORTING/localrepo` (first repo) and build with `--offline`.
- **Reason:** Dependency repositories are dead or http-only; the Gradle 2.7 wrapper cannot use cache metadata
  written by a newer Gradle offline.
- **Alternatives considered (FAILED):** Relying on the existing newer-Gradle cache or the dead/modern
  repositories.
- **Evidence:** `PORTING_LOG.md` BUILD-1; `BUILD_AND_DEPLOY.md` → "Environment"; `BUILD-012`;
  `staging/05_REJECTED_APPROACHES.md` §1.

### D-6 — Delete stale external machinery (ForgeMultipart download; Dropbox/update/donator code)
- **Decision:** Delete `etc/core/dependancies.info` (FIX-4) and remove all Dropbox/update/cape/donator/updater
  code, including `/mk version|latest|news` (FIX-9).
- **Reason:** 1.8.9 uses MCMultiPart (not ForgeMultipart); the update/donator code was removed at user request.
- **Alternatives considered:** Retaining the stale auto-download / updater — rejected.
- **Evidence:** `PORTING_LOG.md` FIX-4 and FIX-9; `COMPAT-001`; `CONFLICT-068` (stale `FEATURE_LEDGER.md` A24).

### D-7 — Reobfuscation discipline (`javap` mapped-name checks; no stale artifacts)
- **Decision:** Verify reobfuscation (`func_*` present, no dev names, no `dependancies.info`, no test/probe
  classes, `mcmod.info` 1.8.9).
- **Reason:** ForgeGradle 2.1 reobf can silently no-op; inherited-call reobf cannot remap calls owned by the mod
  class; dev smokes can miss it.
- **Alternatives considered (FAILED, framework-level):** Trusting `:reobfJar` "ran"; `javap func_` presence
  alone; single byte-scan.
- **Evidence:** `BUILD_AND_DEPLOY.md` → "Reobfuscation / jar verification"; `BUILD-002`/`BUILD-005`/`BUILD-006`;
  `docs/core/PORTING_PRINCIPLES.md` `R-E1`.

### D-8 — `shouldRefresh` identity-property rule (state-only block changes)
- **Decision:** `shouldRefresh` returns true when a stored identity property changes (not only when the block
  changes); add a `TileEntityMessage` sync for the freshly created client TE.
- **Reason:** The Factory Installer produced an unusable machine because a state-only block change did not
  refresh the client TE. (FIX-8)
- **Alternatives considered:** The default `shouldRefresh` behaviour — produced the stale client TE.
- **Evidence:** `PORTING_LOG.md` FIX-8; `TE-002`; `docs/subsystems/TILE_ENTITIES_AND_DATA.md`.

### D-9 — Main-thread scheduling for network → GUI work
- **Decision:** Schedule GUI updates with `Minecraft.getMinecraft().addScheduledTask(...)`.
- **Reason:** The 1.8.9 packet handler runs off the game thread; `GuiTeleporter.updateButtons` was NPE-ing
  (`publicButton.enabled=false`) before `initGui()` had created the buttons. (FIX-7)
- **Alternatives considered:** Mutating the live `GuiTeleporter` directly from the handler and reading
  `Minecraft.currentScreen` off-thread — caused disconnect.
- **Evidence:** `PORTING_LOG.md` FIX-7; `NET-007`/`GUI-003`; `docs/subsystems/NETWORKING.md`;
  `staging/05_REJECTED_APPROACHES.md` §5.

### D-10 — Set UTF-8 source encoding
- **Decision:** `tasks.withType(JavaCompile) { options.encoding = 'UTF-8' }`.
- **Reason:** javac defaulted to Cp1252 on the Windows machine → unmappable-character errors.
- **Alternatives considered:** `None documented.`
- **Evidence:** `PORTING_LOG.md` BUILD-2; `BUILD-014`; `staging/05_REJECTED_APPROACHES.md` §1.

### D-11 — Build an asset linter for case-sensitive resource mismatches
- **Decision:** Build `PORTING/asset-lint.ps1` to flag case mismatches; run it clean.
- **Reason:** Resource lookup in jars/zips is case-sensitive; the teleporter CTM case mismatch produced
  "missingno" (FIX-6).
- **Alternatives considered (FAILED):** Spot-checking assets by eye (`MODEL-016`).
- **Evidence:** `PORTING_LOG.md` FIX-6; `BUILD_AND_DEPLOY.md` → "Asset linter": "Currently: **0 missing** (372
  JSON files)". **Caveat:** `TEST_MATRIX.md` says the linter is "not yet written" — `CONFLICT-067`, recorded
  but **not resolved** here.

### D-12 — Do not load 1.7.10 worlds (save-compat scope)
- **Decision:** `ASSUMPTIONS.md` "SAVE COMPAT": no requirement to load 1.7.10 worlds; registry names/NBT
  preserved regardless.
- **Reason:** Stated from the brief.
- **Alternatives considered:** `NOT STATED`.
- **Evidence:** `ASSUMPTIONS.md`; `staging/_audit/mekanism.md` §O (asserted, **no test cited** → `UNVERIFIED`).

### D-13 — `MekanismAll-*.jar` is a dev artifact, not a deployment artifact
- **Decision:** The combined dev jar is "**not** deployed"; the three split jars are the deployment artifacts.
- **Reason:** Stated in `BUILD_AND_DEPLOY.md` → "Build" and `ASSUMPTIONS.md` assumption 5.
- **Alternatives considered:** `NOT STATED`.
- **Evidence:** `BUILD_AND_DEPLOY.md`; `ASSUMPTIONS.md` assumption 5. **Contradicted** by the crash reports
  that load `MekanismAll-1.8.9-9.0.1.homebaked.jar` (`CONFLICT-074`; cross-mod `C15`) — recorded, not resolved.
