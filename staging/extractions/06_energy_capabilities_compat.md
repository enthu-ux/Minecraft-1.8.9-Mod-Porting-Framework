# 06 — Energy / Capabilities / Mod-Integration Compatibility (extraction)

Subsystem: Energy, capabilities, and cross-mod integration compatibility for MC 1.8.9
(Forge 11.15.1.2318) mod ports.

Prefixes: `ENERGY-` for energy/capability records, `COMPAT-` for cross-mod integration records.

Paths in citations are relative to `C:\Users\wassi\Desktop\minecraft mods\` unless stated otherwise.
Each record is drawn from the named source document and heading; no cross-mod transfer is assumed.
"DESIGN/COMMITMENT" marks a documented decision that was not necessarily runtime-proven.

---

# ENERGY-001 — `cofh.api.energy` (RF) missing at runtime because the `api` source set is compile-only
## Origin
- Original mod: Mekanism (reference `Mekanism-1.7.10`; working tree `Mekanism-1.8.9`)
- Original Minecraft version: 1.7.10 (reference); working tree already 1.8.9
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism/PORTING/PORTING_LOG.md`; `mekanism/PORTING/PORTING_STATUS.md`; `mekanism/PORTING/API_DELTA.md`
- Relevant section: `PORTING_LOG.md` §"BUILD-3 — cofh API source-set / runtime packaging"; `PORTING_STATUS.md` §"Known bugs / issues" row `P0-3`; `API_DELTA.md` §"Toolchain / classpath"

## Problem
A dedicated server crashed at startup with `cofh.api.energy` classes missing at runtime. The
known-bugs table lists `P0-3 | crash | cofh.api.energy missing at runtime | fixed`
(`mekanism/PORTING/PORTING_STATUS.md`, §"Known bugs / issues").
Corroborating crash evidence cited in the audit: a crash report in
`mekanism/Mekanism-1.8.9/run/crash-reports/` shows
`NoClassDefFoundError: mekanism/common/base/IEnergyWrapper` caused by a missing
`cofh.api.energy` reference (`crash-2026-11-14_12.31.56-server.txt`, per audit `mekanism.md` §F).

## Root Cause
ForgeGradle 2.1's `api` source set output is **not on the runtime classpath and not in the jar**.
Mekanism's tile base interfaces extend `cofh.api.energy.IEnergyHandler` unconditionally, so the RF
API is required at runtime (unlike the optional BuildCraft/IC2 stubs). Two-sided failure documented
in `PORTING_LOG.md` §"BUILD-3":
- The `api` source set cannot see `src/main/java`, so `buildcraft.api.robots.EntityRobotBase`
  failed to compile (`package cofh.api.energy does not exist`).
- If `cofh` is moved into the `api` source set, its output is not shipped → dedicated-server
  `ClassNotFoundException: cofh.api.energy.IEnergyHandler`.

## Incorrect Approaches
Documented as the two sides of the `BUILD-3` problem: (a) leaving `cofh.api.energy` only in
`src/main/java` while `api` stubs needed it (compile failure), and (b) putting it in the `api`
source set (runtime `ClassNotFoundException`). The port also verified the built jar contained **0**
`cofh/*` classes before the fix (`PORTING_LOG.md` §BUILD-3 "Investigation").

## Correct Solution
Create a dedicated `cofhapi` source set (`src/cofh/java`), visible to both `api` and `main` compile
classpaths and packed into `jar` (hence reobfuscated and shipped like upstream's `src/main/java`
copy). Documented build snippet (`PORTING_LOG.md` §BUILD-3):
```
sourceSets { cofhapi { java { srcDir 'src/cofh/java' } } }
sourceSets.api.compileClasspath  += sourceSets.cofhapi.output
sourceSets.main.compileClasspath += sourceSets.cofhapi.output
sourceSets.main.runtimeClasspath += sourceSets.cofhapi.output
jar.from sourceSets.cofhapi.output
```
The optional BC/IC2/etc. stubs remain compile-only.

## Technical Explanation
`PORTING_LOG.md` §BUILD-3 read ForgeGradle 2.1.3 bytecode
(`UserBasePlugin.configureCompilation`): `api.compileClasspath = apiCompile + forgeGradleMc +
forgeGradleMcDeps + provided`; `main.compileClasspath = main.compileClasspath + api.output + …`;
run tasks use `configurations.runtime`. `API_DELTA.md` §"Toolchain / classpath" restates: "bundled
`api` source-set classes | compile-only, **not** on runtime classpath, **not** in jar | only ship
what is required at runtime (RF) via `cofhapi`".

## Applicability
- Universal: Yes — any port where a mod's own classes implement/require a third-party API at runtime must not rely on the FG `api` source set to ship it.
- Minecraft-version-specific: The `api` source-set behavior is a ForgeGradle 2.1 behavior, not strictly MC-version-bound.
- Forge-version-specific: ForgeGradle 2.1.3 (the 1.8.9 toolchain here).
- Mod-specific: Mekanism's unconditional `IEnergyHandler` extension made RF required at runtime.

## Verification
Documented as: dedicated server "loads past all `TileEntity*`/`IEnergyWrapper` loads (no
`NoClassDefFoundError`)"; `PORTING_STATUS.md` "Verification ledger" records `Done (2.200s)!`.
This is a server-boot smoke result (BUILD_VERIFIED + boot), not a gameplay RF test. The audit notes
`runServer-stdout.log` does not itself contain the `Done (` line (claimed in `run/logs/latest.log`).

## Evidence
`mekanism/PORTING/PORTING_LOG.md` §"BUILD-3"; `mekanism/PORTING/PORTING_STATUS.md` §"Known bugs /
issues" (`P0-3`); `mekanism/PORTING/API_DELTA.md` §"Toolchain / classpath"; audit `mekanism.md` §F/F.

## Limitations
- The audit records a contradiction: the crash reports that show `cofh`-related failures loaded
  `MekanismAll-1.8.9-9.0.1.homebaked.jar`, while `BUILD_AND_DEPLOY.md` §"Build" says that combined
  jar "is **not** deployed" (`mekanism.md` §P item 8).
- `ASSUMPTIONS.md` assumption 2 (that `api` output is not runtime/shipped) is described as
  "Verified from the FG bytecode and empirically", but the evidence artifact is not in the doc set.

---

# ENERGY-002 — Forge Energy (`net.minecraftforge.energy.*` / `CapabilityEnergy`) does not exist in 1.8.9
## Origin
- Original mod: Actually Additions (1.11.2 authoritative); also Refined Storage (1.11.2 and 1.9.4); Extra Utilities; Thermal Expansion
- Original Minecraft version: 1.11.2 (AA, RS-B), 1.9.4 (RS-A), 1.7.10 (EU, TE-B), 1.5.2 (TE-A)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `actually additions/PORTING/API_DELTA.md`; `refined storage porting project/PORTING/API_DELTA.md`; `actually additions/PORTING/DEPENDENCIES.md`; `refined storage porting project/PORTING/DEPENDENCIES.md`; `extrautilities-1.8.9/DEPENDENCIES.md`
- Relevant section: AA `API_DELTA.md` §"5. Energy / capabilities — the big one"; RS-B `API_DELTA.md` §"C1"/§"C2" M10; both `DEPENDENCIES.md`

## Problem
Ports migrating from 1.9–1.12.2 use `net.minecraftforge.energy.IEnergyStorage` +
`CapabilityEnergy.ENERGY`, which have no equivalent in 1.8.9. Refined Storage-B `STATE.md`
§"Top 5 risks (preliminary)" item 1 initially flagged the whole capability API as
"UNVERIFIED" for Forge 11.15.1.2318. The availability of `net.minecraftforge.energy` itself is
consistently stated as absent.

## Root Cause
Forge Energy (the `net.minecraftforge.energy` capability package) was introduced in 1.9; it is not
present in 1.8.9. AA `API_DELTA.md` §5: "`net.minecraftforge.energy.IEnergyStorage` +
`CapabilityEnergy.ENERGY` | **NO EQUIV** (Forge Energy arrived in 1.9)". RS-B `FEATURE_LEDGER.md`
L7.4: "NO CapabilityEnergy in 1.8.9 Forge (verified)". This is documented as verified, not inferred.

## Incorrect Approaches
"None documented." (The docs record the absent-API fact and prescribe substitutions directly; they
do not narrate a failed attempt to use Forge Energy.)

## Correct Solution
Substitute the vendored CoFH **RedstoneFlux 1.8** API as the energy abstraction:
- AA `API_DELTA.md` §5 / `ARCHITECTURE.md` §"Adaptation decisions (forced by 1.8.9)" item 2: "The
  vendored `cofh.api.energy.IEnergyStorage` is the storage abstraction"; `CustomEnergyStorage`
  "extends `EnergyStorage` and re-applies saved energy *after* level restoration".
- RS-B `ARCHITECTURE.md` §"3. Energy": "no `CapabilityEnergy` → `energy.EnergyStorageAdv` … + RF
  1.8 `IEnergyHandler` (tiles) / `IEnergyContainerItem` (items); Tesla/ForgeEnergy bridges deleted."
- RS-B `STATE.md` §"Decisions 2026-10-05 (plan gate)": "Energy: OPTION A (mod-local storage + RF
  API 1.8 bridge)."

## Technical Explanation
RS-B `FEATURE_LEDGER.md` L7.4 documents the alternative as options (a) RF API 1.8 bridge
(`RedstoneFlux-API-1.8-master` on disk) or (b) mod-local energy + optional RF `IEnergyHandler`
wrapper, with the requirement to "Preserve capacities/formulas either way". The port selected
mod-local storage + RF bridge. AA `API_DELTA.md` §5 also records that
`CapabilityItemHandler.ITEM_HANDLER_CAPABILITY` and `CapabilityFluidHandler` **do** exist in 1.8.9
(only Forge *Energy* is absent).

## Applicability
- Universal: Ports that backported from MC 1.9+ and used Forge Energy must substitute; RF API or a mod-local energy model are the documented options.
- Minecraft-version-specific: `net.minecraftforge.energy.*` absent in 1.8.9; introduced in 1.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: AA (CoFH storage), RS (mod-local + RF bridge).

## Verification
- RS-B: `API_DELTA.md` §"Gate" `[x] No P0/P1 API unmapped at class level (all 206 imports resolved)`; builds GREEN and Prism-deployed per `PORTING_STATUS.md` (BUILD_VERIFIED + deploy; gameplay "pending").
- AA: `API_DELTA.md` marks the energy row **NO EQUIV**; `DEPENDENCIES.md` says the RF API is "already vendored". Baseline build/server-smoke evidence exists (`evidence/build-*.log`, `evidence/smoke-server-result.txt`) but refers to `r27`.

## Evidence
AA `PORTING/API_DELTA.md` §"5. Energy / capabilities — the big one"; AA `PORTING/DEPENDENCIES.md`
§"CoFH RF API" row; RS-B `PORTING/API_DELTA.md` §"C1"/§"C2"; RS-B `PORTING/ARCHITECTURE.md` §3;
RS-B `PORTING/DEPENDENCIES.md` ("Forge Energy | NO 1.8.9 equivalent → mod-local + RF bridge").

## Limitations
- The initial "is the capability API present at all?" risk was never explicitly closed with a quoted
  runtime test in RS-B (`refined-storage.md` §O item 6 / §P item 9): `API_DELTA.md` asserts
  `forge.common.capabilities.*` present, but the risk-closure method is not quoted.
- AA gameplay with RF is recorded as not client-verified at the audited baseline ("client visual
  check pending", r31 artifact vs r27 smoke).

---

# ENERGY-003 — Cross-mod RF-API classpath clash removes `EnergyStorage.setCapacity(int)`
## Origin
- Original mod: Refined Storage (Tree B, source 1.11.2 → 1.8.9); interacting mod: Actually Additions (1.8.9)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `refined storage porting project/PORTING/PORTING_STATUS.md`; `archive/thermal series/ThermalExpansion-1.8.9/FIX_SUMMARY.md`; `archive/thermal series/PORTING_STATUS.md`
- Relevant section: RS-B `PORTING_STATUS.md` §"In progress" `RF SKEW FIX 2026-10-09`; TE-B `FIX_SUMMARY.md` §"Issue"/§"Root Cause"

## Problem
With Actually Additions installed, Refined Storage logged a repeated fatal:
"`repeated FATAL NoSuchMethodError EnergyStorageAdv.setCapacity(I)V from TileController.readUpdate;
creative controller renders unlit with AA, lit without`" (RS-B `PORTING_STATUS.md` §"RF SKEW FIX
2026-10-09"). Thermal Expansion (Copy B) recorded the same class of error: "`java.lang.NoSuchMethodError:
cofh.api.energy.EnergyStorage.setCapacity(I)V`" causing the client energy GUI to show 0 RF/t until
world reload (`archive/thermal series/ThermalExpansion-1.8.9/FIX_SUMMARY.md` §"Issue").

## Root Cause
"In 1.8.9 ActuallyAdditions ships NEWER cofh RF API (1.8.9R1.2.0B1, wins classpath alphabetically)
which REMOVED setCapacity(int) that our embedded RF (1.7.10R1.0.2) has" (RS-B `PORTING_STATUS.md`
§"RF SKEW FIX"). Because all mods load through one classloader, an FQN resolves to a single class
object — the first copy on the classpath wins. The older embedded RF copy expected a method the
winning newer copy does not have.

## Incorrect Approaches
- RS-B embedded RF `1.7.10R1.0.2` while relying on `EnergyStorage.setCapacity(int)` (the method the
  newer winner removed). Recorded as the trigger.
- TE-B `FIX_SUMMARY.md` describes a **reflection fallback** approach (see ENERGY-005); the audit
  flagged that `PORTING_STATUS.md` §6 describes a *different* fix (own `EnergyStorageAdv` subclass)
  for the same symptom, and left the two unreconciled (`thermal-expansion.md` §P item 13).

## Correct Solution
Decouple the mod's storage class from the cofh base entirely:
- RS-B: "EnergyStorageAdv no longer extends cofh EnergyStorage at all — own fields, same CoFH math,
  zero cofh references (no RF version can break it); RF interop stays via the stable
  IEnergyHandler/IEnergyContainerItem interfaces" (`PORTING_STATUS.md` §"RF SKEW FIX").
- TE-B: "own `EnergyStorageAdv` subclass binds mutators locally — immune to whichever api copy wins"
  (`archive/thermal series/PORTING_STATUS.md` §"6. Resolved bugs").

## Technical Explanation
The RF API's *interfaces* (`IEnergyHandler`, `IEnergyContainerItem`) were stable across the two RF
versions; only the concrete base-class mutator set differed. By re-implementing storage locally and
interfacing only through the interfaces, the port is insulated from whichever RF jar wins the
classpath. RS-B `DEPENDENCIES.md` still embeds RF 1.8 for cross-mod charge/discharge ("RF interop
stays via the stable IEnergyHandler/IEnergyContainerItem interfaces").

## Applicability
- Universal: Yes — when two mods embed different versions of the same API package and classpath order decides the winner, a mod must not subclass or call version-specific concrete methods of that API.
- Minecraft-version-specific: Not strictly; the single-classloader FQN-resolution behavior is general.
- Forge-version-specific: Not established as Forge-version-specific in the docs.
- Mod-specific: Triggered by Actually Additions' newer RF copy co-installed; observed in both RS-B and TE-B (independent ports of different upstreams).

## Verification
- RS-B: builds GREEN, RF-skew jar SHA256
  `4166EF534DF2CD102C03C54661C53FA5B423D0302648965BE8A93BF31F5AFC14` hash-verified, "Prism jar 0
  hits twice"; "Awaiting user retest" (BUILD_VERIFIED + deploy; gameplay not confirmed in the doc).
- TE-B: `node_modules` n/a; `FIX_SUMMARY.md` §"Verification": "`gradlew build` — BUILD SUCCESSFUL
  (31.4 secs)"; "User confirmed: 'it worked'".

## Evidence
RS-B `PORTING_STATUS.md` §"In progress" `RF SKEW FIX 2026-10-09`; TE-B
`ThermalExpansion-1.8.9/FIX_SUMMARY.md` §"Issue"/§"Root Cause"/§"Fix Applied"/§"Verification";
TE-B `archive/thermal series/PORTING_STATUS.md` §"6. Resolved bugs".

## Limitations
- The exact fix for the same symptom is **contradictory across TE-B docs** (own subclass vs
  reflection fallback), left unresolved (`thermal-expansion.md` §P item 13).
- RS-B RF-skew fix is documented as "Awaiting user retest"; the doc explicitly warns reports may be
  from a stale jar.
- The classpath winner is stated as "wins classpath alphabetically" (AA's copy); this ordering claim
  is asserted, not demonstrated with a classpath dump in the cited text.

---

# ENERGY-004 — RF interface hierarchy inversion makes `instanceof IEnergyReceiver` false
## Origin
- Original mod: Refined Storage (Tree B)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `refined storage porting project/PORTING/PORTING_STATUS.md`
- Relevant section: §"In progress" `RF SINK FIX 2026-10-09`

## Problem
"user: controller takes no RF from ActuallyAdditions" — AA cables never saw the RS controller/portable
grid as a receiver/sink even though the tile implemented the energy interface.

## Root Cause
"hierarchy inversion between embedded RF 1.7.10R1.0.2 (`IEnergyHandler extends Provider+Receiver`)
and AA's 1.8.9R1.2.0B1 which wins the classpath (Handler extends only Connection;
Receiver/Provider extend Handler). Our tiles declared only `IEnergyHandler`, so against AA's classes
`instanceof IEnergyReceiver` is FALSE" (`PORTING_STATUS.md` §"RF SINK FIX 2026-10-09").

## Incorrect Approaches
Declaring only `IEnergyHandler` and assuming it is a supertype of both `IEnergyReceiver` and
`IEnergyProvider` (true in the embedded 1.7.10R1.0.2 copy, false in the winning 1.8.9R1.2.0B1 copy).

## Correct Solution
"TileController + TilePortableGrid now declare `IEnergyHandler`, `IEnergyReceiver` AND
`IEnergyProvider` (all 5 methods already present; compiles against old, links against new)"
(`PORTING_STATUS.md` §"RF SINK FIX"). `IEnergyContainerItem` was found identical in both versions,
so item behavior was unaffected.

## Technical Explanation
Which interfaces a device satisfies must not depend on the RF jar version that wins the classpath.
By declaring all three interfaces explicitly, the device satisfies `instanceof IEnergyReceiver`
under either hierarchy. Confirmed "via javap on both jars" (per the doc).

## Applicability
- Universal: When an API's type hierarchy differs between versions and another mod may supply a
  different version at runtime, implement every interface the counterparty tests for.
- Minecraft-version-specific: Not established.
- Forge-version-specific: Not established.
- Mod-specific: RS controller/portable grid interop with AA cables/generators.

## Verification
Build GREEN; jar SHA256 `055D4833B6F2F417EDEDA0E5B20CB318FDC5DE34ED25D81CEAB125663511D815`,
hash-verified; "Awaiting user retest (AA generator/cable into controller)" — i.e. interoperability
itself not confirmed in-game in the document (BUILD_VERIFIED + deploy).

## Evidence
RS-B `PORTING_STATUS.md` §"In progress" `RF SINK FIX 2026-10-09`.

## Limitations
- Retest pending; the document records the fix as compile/link evidence (`javap`), not a gameplay pass.
- Same classpath-winner dependency as ENERGY-003.

---

# ENERGY-005 — Reflection fallback for energy fields silently fails with `getField()` on protected fields (WORKAROUND)
## Origin
- Original mod: Thermal Expansion (Copy B, archive; source 1.7.10R4.1.5)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `archive/thermal series/ThermalExpansion-1.8.9/FIX_SUMMARY.md`
- Relevant section: §"Issue"/§"Root Cause"/§"Fix Applied"

## Problem
Machine GUIs showed 0 RF/t and an empty bar until the player quit and rejoined.
Error: `java.util.concurrent.ExecutionException: java.lang.NoSuchMethodError:
cofh.api.energy.EnergyStorage.setCapacity(I)V` (`FIX_SUMMARY.md` §"Issue").

## Root Cause
Two problems in `TileMachineBase.applyClientEnergy()` (`FIX_SUMMARY.md` §"Root Cause"):
1. The CoFH API version in use did not include `setCapacity(int)` → `NoSuchMethodError`.
2. The reflection fallback used `getField()`, "which only finds **public** fields, but
   `EnergyStorage.capacity` and `energy` are `protected` fields — causing the reflection fallback
   to silently fail."

## Incorrect Approaches
The `getField()`-based reflection fallback (silently fails on protected fields). This is a
documented failed approach and is **labelled a workaround** because it is a reflective bypass of the
API rather than a decoupling (contrast with ENERGY-003's `EnergyStorageAdv` decoupling, which the
same project's `PORTING_STATUS.md` §6 describes instead).

## Correct Solution
Per `FIX_SUMMARY.md` §"Fix Applied" (workaround):
- Add try-catch for `NoSuchMethodError` on `energyStorage.setCapacity(capacity)`.
- Add reflection fallback `reflectSetField(energyStorage, "capacity", capacity)`.
- Same for `energyStorage.setEnergyStored(energy)`.
- Change `reflectSetField()` to use `getDeclaredField()` + `setAccessible(true)` instead of
  `getField()`; same for `reflectGetField()`.
File changed: `ThermalExpansion-1.8.9/src/main/java/cofh/thermalexpansion/block/machine/TileMachineBase.java`.

## Technical Explanation
Java reflection `Class.getField()` returns only public members; `getDeclaredField()` returns
members declared on the class regardless of access modifier, and `setAccessible(true)` allows
writing them under the port's environment. Because the fields were protected, the fallback never
wrote, so client energy stayed 0.

## Applicability
- Universal: The `getField()` vs `getDeclaredField()` distinction is general Java reflection behavior.
- Minecraft-version-specific: No.
- Forge-version-specific: No.
- Mod-specific: Fallback path for a cofh `EnergyStorage` version mismatch. The docs describe this as
  a *workaround* in one document while the same port's `PORTING_STATUS.md` §6 credits an
  `EnergyStorageAdv` subclass; the contradiction is unresolved.

## Verification
`FIX_SUMMARY.md` §"Verification": "`gradlew build` — BUILD SUCCESSFUL (31.4 secs)"; "Jar deployed to
PrismLauncher instance"; "User confirmed: 'it worked' — GUI energy display now shows correct RF/t
without world reload". (User-reported gameplay result, per the document.)

## Evidence
`archive/thermal series/ThermalExpansion-1.8.9/FIX_SUMMARY.md` §"Issue"/§"Root Cause"/§"Fix
Applied"/§"Files Changed"/§"Verification".

## Limitations
- The audit records that `FIX_SUMMARY.md` (reflection) and `PORTING_STATUS.md` §6 (subclass)
  describe "Two different stated fixes for the same classpath symptom (not resolved here)"
  (`thermal-expansion.md` §P item 13).
- `FIX_SUMMARY.md` itself "does not state the mod version or date" (`thermal-expansion.md` §Q).
- Reflective access is fragile against future field renames (not stated in this doc, but implied by
  the general reflection-drift risk recorded elsewhere).

---

# ENERGY-006 — Energy NBT restored before capacity → clamp-on-load data loss
## Origin
- Original mod: Actually Additions (1.11.2); also Thermal Expansion (Copy B)
- Original Minecraft version: 1.11.2 (AA); 1.7.10 (TE-B)
- Target Minecraft version: 1.8.9
- Source document: `actually additions/PORTING/ARCHITECTURE.md`; `archive/thermal series/PORTING_STATUS.md`
- Relevant section: AA `ARCHITECTURE.md` §"Adaptation decisions (forced by 1.8.9)" item 2; TE-B `PORTING_STATUS.md` §"6. Resolved bugs"

## Problem
Saved energy can be lost (clamped) when a storage tile's NBT is loaded, especially after a tier
upgrade changes capacity. TE-B records this as "Energy NBT load-clamp (up-tier data loss)"
(`archive/thermal series/PORTING_STATUS.md` §"6. Resolved bugs"). AA documents the general
prevention.

## Root Cause
If stored energy is applied before the storage's capacity/max level is restored, the value is
clamped to a smaller (e.g. default) capacity. AA `ARCHITECTURE.md` item 2 states the required
ordering: `CustomEnergyStorage` "re-applies saved energy *after* level restoration (guard against
the classic clamp-on-load bug)". TE-B's exact specifics are not detailed in the cited heading
beyond "Energy NBT load-clamp (up-tier data loss)" being resolved.

## Incorrect Approaches
"None documented." (The docs state the correct ordering/guard; no specific failed code path is
quoted.)

## Correct Solution
Re-apply saved energy after the capacity/level is restored:
- AA `ARCHITECTURE.md` item 2 (as above).
- TE-B `PORTING_STATUS.md` §"6. Resolved bugs" lists it as resolved.

## Technical Explanation
Energy is bounded by `[0, capacity]`. If `capacity` is read from NBT after `energy`, or if `energy`
is written while capacity is still the constructor default, a higher stored value is truncated and
cannot be recovered. Restoring level/capacity first avoids the clamp.

## Applicability
- Universal: Any energy storage persisted to NBT should restore capacity before energy to avoid clamp-on-load loss.
- Minecraft-version-specific: Not established.
- Forge-version-specific: Not established.
- Mod-specific: Documented in AA and TE-B.

## Verification
- AA: documented as adaptation decision (design commitment), not shown runtime-tested.
- TE-B: listed resolved in `PORTING_STATUS.md` §6 (no dedicated test quoted under that heading).

## Evidence
AA `PORTING/ARCHITECTURE.md` item 2; TE-B `archive/thermal series/PORTING_STATUS.md` §"6. Resolved
bugs".

## Limitations
- The TE-B heading provides only the symptom name; the code path and test are not detailed there.
- AA treatment is a design commitment; no runtime evidence is cited in `ARCHITECTURE.md`.

---

# ENERGY-007 — Capability API: present but item-handler capability is not attached to players
## Origin
- Original mod: Refined Storage (Tree B); cross-reference Baubles (1.8.9)
- Original Minecraft version: 1.11.2 (RS-B)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `refined storage porting project/PORTING/PORTING_STATUS.md`; `refined storage porting project/PORTING/API_DELTA.md`; `refined storage porting project/PORTING/STATE.md`; audit `baubles-friendlychests.md`
- Relevant section: RS-B `PORTING_STATUS.md` §"GRID SHIFT-PULL FIX 2026-10-08"; RS-B `API_DELTA.md` §"C1"; RS-B `STATE.md` §"Top 5 risks (preliminary)" item 1; Baubles `PORTING_LOG.md` §"Pre-verified for M2"

## Problem
Two distinct facts:
1. RS-B `STATE.md` §"Top 5 risks (preliminary)" item 1: "Whether Forge 11.15.1.2318 has the
   capability API is UNVERIFIED" (an initial risk; later documents assert it exists).
2. RS-B shift-click OUT of the grid silently did nothing: `player.getCapability(ITEM_HANDLER_CAPABILITY)`
   was always null.

## Root Cause
The capability API **is** present in 1.8.9 (RS-B `API_DELTA.md` §"C1":
"forge.common.capabilities.* | same | CapabilityManager/@CapabilityInject/ICapabilityProvider all
present"; Baubles `PORTING_LOG.md` §"Pre-verified for M2": "`CapabilityManager.register(Class,
IStorage, Callable)` exists; lambda works"). The shift-pull failure's root cause: "1.8.9 Forge only
REGISTERS that capability, never attaches it to players (verified in Forge sources), so it is always
null, and `ItemHandlerHelper.insertItem` null-guards into a silent no-op (verified in Forge
sources)" (`PORTING_STATUS.md` §"GRID SHIFT-PULL FIX 2026-10-08").

## Incorrect Approaches
Reading the player inventory through `player.getCapability(ITEM_HANDLER_CAPABILITY)` and assuming it
returns a handler (as in 1.11+). Also, the initial blanket label of the capability API as
"UNVERIFIED" (RS-B `STATE.md`) — the audit notes it "was never explicitly closed with a quoted test"
(`refined-storage.md` §O item 6).

## Correct Solution
Wrap the player inventory explicitly: "Fixed in ItemGridHandler + ItemGridHandlerPortable by
wrapping explicitly: `new PlayerMainInvWrapper(player.inventory)`"
(`PORTING_STATUS.md` §"GRID SHIFT-PULL FIX 2026-10-08"). The push path never used capabilities and
was unaffected.

## Technical Explanation
`CapabilityItemHandler.ITEM_HANDLER_CAPABILITY` is registered in 1.8.9 but not attached to
`EntityPlayer`. `PlayerMainInvWrapper` adapts an `IInventory` to `IItemHandler` without relying on
the capability. Baubles confirms the capability system itself works (register + `@CapabilityInject`
+ `ICapabilityProvider`), supporting that the issue is player attachment, not API absence.

## Applicability
- Universal: Do not assume a registered capability is attached to a given object; verify per-object.
- Minecraft-version-specific: In 1.8.9 Forge, the player item-handler capability is registered but
  not attached; `PlayerMainInvWrapper` is the documented substitute.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: RS-B grid shift-pull.

## Verification
RS-B: build GREEN, jar SHA256 `361E7325C0A0ACAB1F23CDDDD4179C67CFFE1746E1EE3FDF5F721B8D2BF7B710`,
hash-verified; "Awaiting user retest (grid shift-click both directions)" (BUILD_VERIFIED + deploy;
not confirmed in-game).

## Evidence
RS-B `PORTING_STATUS.md` §"GRID SHIFT-PULL FIX 2026-10-08"; RS-B `API_DELTA.md` §"C1"; RS-B
`STATE.md` §"Top 5 risks (preliminary)"; audit `baubles-friendlychests.md` §K (CapabilityManager
register).

## Limitations
- The initial capability-API "UNVERIFIED" risk is not explicitly closed with a quoted runtime test.
- RS-B later confirms `forge.common.capabilities.*` present (class-level mapping), which is distinct
  from the player-attachment gap.

---

# ENERGY-008 — RF API 1.8 embedded/vendored under LGPLv3 (attribution kept)
## Origin
- Original mod: Refined Storage (both trees); Extra Utilities; Mekanism; Thermal Expansion (Copy B)
- Original Minecraft version: varied (1.9.4/1.11.2/1.7.10)
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project/PORTING/DEPENDENCIES.md`; `refined storage/refined storage 1.8.9/DEPENDENCIES.md`; `extrautilities-1.8.9/DEPENDENCIES.md`; `mekanism/PORTING/BUILD_AND_DEPLOY.md`
- Relevant section: RS-B/DEPENDENCIES §"RedstoneFlux API 1.8" row; RS-A/DEPENDENCIES §"Runtime"; EU/DEPENDENCIES §"Embedded"; Mekanism `BUILD_AND_DEPLOY.md` §"Reobfuscation / jar verification"

## Problem
Which third-party API classes may be bundled into the port jars, and under what license/attribution.

## Root Cause
Vendoring was chosen deliberately as the documented dependency strategy for the RF API, because it
is required at runtime for cross-mod energy interop and no 1.8.9 RF dependency was guaranteed
present. This is a design choice, not a defect; root cause of the *vendoring* is the requirement,
recorded in the Dependencies docs.

## Incorrect Approaches
"None documented." (Docs record the vendoring decision and license; they do not narrate a failed
alternative.)

## Correct Solution
Embed the `cofh.api.energy` 1.8 package and keep LGPLv3 attribution:
- RS-B `DEPENDENCIES.md`: "RedstoneFlux API 1.8 (`cofh.api.energy`, 12 files) | EMBEDDED (api package
  only). License: LGPLv3 … attribution kept."
- RS-A `DEPENDENCIES.md`: "Runtime: RF API vendored from source (`cofh/api/energy`, whitespace-identical
  to RF 1.8 master) — core energy, KEPT."
- EU `DEPENDENCIES.md`: "Embedded: `cofh.api.energy` 1.8 interfaces … plus verbatim `IEnergyStorage` /
  `EnergyStorage`"; "RF API is embedded, not a required mod".
- Mekanism `BUILD_AND_DEPLOY.md` §"Reobfuscation / jar verification" requires the jar to contain no
  `dependancies.info` (and BUILD-3 ships RF in `jar`).

## Technical Explanation
Bundling the API package means a single FQN class is shared via the mod classloader (first copy
wins). The sources note the RF 1.8 embedded copy is "whitespace-only diff vs `RedstoneFlux-API-1.8-master`"
(RS-A) / "embedded api package" (RS-B), and that attribution/LGPLv3 is preserved. Mekanism's variant
packages the API via the dedicated `cofhapi` source set (see ENERGY-001) and reobfuscates it.

## Applicability
- Universal: Yes — when an API must be shipped, vendor a license-compatible copy and preserve
  attribution; be aware of classpath-winner effects when multiple mods vendor it (see ENERGY-003/004).
- Minecraft-version-specific: Not established.
- Forge-version-specific: Not established.
- Mod-specific: Each port independently chose to embed RF 1.8.

## Verification
Documentation-level dependency/license record; no license-scan test is quoted. Builds are
BUILD_VERIFIED in the respective trees; Mekanism's jar verification is an explicit gate.

## Evidence
RS-B `PORTING/DEPENDENCIES.md` RF row; RS-A `refined storage 1.8.9/DEPENDENCIES.md` §"Runtime";
EU `DEPENDENCIES.md` §"Embedded"; Mekanism `PORTING/BUILD_AND_DEPLOY.md`.

## Limitations
- No automated license-compliance check is cited; the LGPLv3 file presence is the stated basis.
- Whether the embedded RF copy is byte-identical is asserted ("whitespace-only"/"whitespace-identical")
  but not checksum-tabulated in the cited text.
- No cross-mod test confirms the shared FQN resolves to the intended copy; the classpath-winner
  behavior is demonstrated only by the failure mode in ENERGY-003/004.

---

# ENERGY-009 — Shaded BuildCraft API namespace preserved for cross-mod interface identity
## Origin
- Original mod: Thermal Expansion (Copy A, "thermal expansion classic"; source 1.5.2 + CoFH Core 1.5.2.5)
- Original Minecraft version: 1.5.2 (Forge 7.8.1.738 era)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/API_DELTA.md`; `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/ARCHITECTURE.md`; `archive/thermal series/PORTING_STATUS.md`
- Relevant section: TE-A `API_DELTA.md` §"Energy (shaded BuildCraft API)"; TE-A `ARCHITECTURE.md` §"Energy"; TE-B `PORTING_STATUS.md` §"8. Dependency status"

## Problem
A 1.5.2-energy mod (MJ/BuildCraft power) must interoperate with a 1.8.9 BuildCraft port, and a
previously feared classpath collision must be handled.

## Root Cause
The 1.5.2 energy API was a shaded BuildCraft API subset (`buildcraft.api.power.*`). To keep MJ
interface identity with the 1.8.9 BuildCraft port, the types must resolve to the same class objects
in all mods.

## Incorrect Approaches
The earlier worry that shipping a second copy would "collide" was documented and then recorded as
**unfounded**. TE-A `PORTING_LOG.md` `S1-D1` kept a local namespace "instead of preserving the
shaded `buildcraft.api.power` package. Reason: … would collide on the classpath", and `S2-D7`
reversed it: "the collision fear was unfounded … The shaded `buildcraft.api.power` types are back."
Both texts remain in the log (`thermal-expansion.md` §P item 4).

## Correct Solution
Ship the subset under the **real** `buildcraft.api` namespace, copied verbatim from the 1.8.9
BuildCraft port: `buildcraft.api.power.{IPowerReceptor,IPowerProvider,PowerProvider}` +
`buildcraft.api.core.SafeTimeTracker` + `buildcraft.api.transport.IPipeConnection`. TE-A
`API_DELTA.md` §"Energy": "so TE and BuildCraft share one interface identity and pipes/engines
interoperate." `thermalexpansion.util.energy` holds only `IPowerProviderAdv`/`PowerProviderAdv`
(the 1.5.2 layout). Note: TE-B (archive, 1.7.10 source) instead embeds the **RF 1.8 API** and adds
`EnergyStorageAdv` (a different upstream port) — the two copies differ (`thermal-expansion.md` §L).

## Technical Explanation
TE-A `API_DELTA.md` §"Energy": "all mods load through one `ModClassLoader`, so an FQN resolves to a
single class object — the first copy on the class path wins. The only requirement is shape
compatibility, and these copies are byte-compatible with the BuildCraft port's own sources.
**Maintenance rule:** re-copy them if that port changes a signature."

## Applicability
- Universal: To interoperate at the interface level with another mod's API, use that API's real FQN
  (not a private namespace); keep the shipped copy shape-compatible.
- Minecraft-version-specific: Not established.
- Forge-version-specific: `ModClassLoader` shared-loading behavior applies (Forge).
- Mod-specific: TE-A (1.5.2→1.8.9, BuildCraft/MJ energy); differs from TE-B (1.7.10→1.8.9, RF energy).

## Verification
TE-A `evidence/mj_compat_smoke_summary.txt` `MJ_COMPAT_PASS=True` (server-side smoke assertion);
`PORTING_STATUS.md` §Completed notes the MJ interop evidence. TE-A `TEST_MATRIX.md` `S3.16`
BuildCraft interop "NOT ASSERTED this slice" (a separate BC-interop check). The MJ interop smoke is
server-side, not a gameplay run.

## Evidence
TE-A `PORTING/API_DELTA.md` §"Energy (shaded BuildCraft API)"; TE-A `PORTING/ARCHITECTURE.md`
§"Energy"; TE-A `PORTING_STATUS.md` §Completed; `evidence/mj_compat_smoke_summary.txt`.

## Limitations
- TE-A `ASSUMPTIONS.md` §Other assumptions: "the earlier 'classpath collision' worry was unfounded"
  (#2) is recorded as an assumption revision.
- The MJ interop evidence is a server smoke assertion (`MJ_COMPAT_PASS=True`), not a client gameplay test.
- TE-A and TE-B (two independent Thermal ports) chose different energy APIs; results do not transfer between them.

---

# ENERGY-010 — `EnergyStorageAdv`: a decoupled local energy-storage subclass
## Origin
- Original mod: Refined Storage (Tree B); Actually Additions (pattern); Thermal Expansion (Copy B)
- Original Minecraft version: 1.11.2 (RS-B / AA); 1.7.10 (TE-B)
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project/PORTING/ARCHITECTURE.md`; `actually additions/PORTING/ARCHITECTURE.md`; `archive/thermal series/PORTING_STATUS.md`
- Relevant section: RS-B `ARCHITECTURE.md` §"3. Energy"; AA `ARCHITECTURE.md` item 2; TE-B `PORTING_STATUS.md` §6

## Problem
A mod needs an energy-storage base class equivalent to 1.9+ `EnergyStorage`/`CustomEnergyStorage`,
but Forge Energy is absent and the cofh `EnergyStorage` base is version-fragile (ENERGY-003).

## Root Cause
No Forge Energy in 1.8.9 (ENERGY-002), and the cofh `EnergyStorage` concrete class varies across RF
API versions (ENERGY-003). A stable local storage base is therefore required.

## Incorrect Approaches
Subclassing the cofh `EnergyStorage` base directly (broke under the newer RF copy; see ENERGY-003).
The AE/TE reflection workaround (ENERGY-005) is a documented alternative that was used in one
document.

## Correct Solution
Define a local `EnergyStorageAdv` that does not extend cofh `EnergyStorage`:
- RS-B `ARCHITECTURE.md` §3 / `PORTING_STATUS.md` §"RF SKEW FIX": "`energy.EnergyStorageAdv` (same
  capacity/transfer math, same "Energy" NBT)"; "no longer extends cofh EnergyStorage at all — own
  fields, same CoFH math, zero cofh references".
- AA `ARCHITECTURE.md` item 2: `CustomEnergyStorage` "extends `EnergyStorage` and re-applies saved
  energy *after* level restoration". (AA's `API_DELTA.md` §5 says `CustomEnergyStorage` "adapts to
  CoFH `EnergyStorage` base + the fork's `EnergyStorageAdv` pattern" — so AA uses both a CoFH base and
  the `EnergyStorageAdv` pattern.)
- TE-B `PORTING_STATUS.md` §6: "own `EnergyStorageAdv` subclass binds mutators locally — immune to
  whichever api copy wins".

## Technical Explanation
Keeping the same capacity/transfer math and the same `"Energy"` NBT key preserves save/behavior
parity, while eliminating compile-time coupling to a concrete cofh base class. RF interop is retained
through the stable interfaces `IEnergyHandler` (tiles) / `IEnergyContainerItem` (items).

## Applicability
- Universal: Where a required API base class is version-unstable, prefer an own base with identical
  math/NBT and interface-only interop.
- Minecraft-version-specific: Absence of Forge Energy in 1.8.9 forces a substitute; the decoupling
  pattern itself is version-agnostic.
- Forge-version-specific: Not established.
- Mod-specific: RS-B, AA, TE-B each independently developed an `EnergyStorageAdv`-style class.

## Verification
- RS-B: build GREEN + deploy hash; retest pending.
- AA: design commitment; baseline build/server-smoke evidence (r27).
- TE-B: `FIX_SUMMARY.md` BUILD SUCCESSFUL + user "it worked" (that document describes the reflection
  variant; `PORTING_STATUS.md` §6 credits the subclass).

## Evidence
RS-B `PORTING/ARCHITECTURE.md` §3; RS-B `PORTING_STATUS.md` §"RF SKEW FIX 2026-10-09"; AA
`PORTING/ARCHITECTURE.md` item 2; AA `PORTING/API_DELTA.md` §5; TE-B
`archive/thermal series/PORTING_STATUS.md` §6.

## Limitations
- Cross-mod transfer must not be assumed: the three `EnergyStorageAdv` classes are independent
  implementations from different ports; only the *pattern* recurs.
- AA's relationship to `EnergyStorageAdv` is described in two slightly different ways across its
  `ARCHITECTURE.md` and `API_DELTA.md`.
- TE-B's fix description conflicts with its own `FIX_SUMMARY.md` (ENERGY-005).

---

# COMPAT-001 — ForgeMultipart → MCMultiPart migration leaves a stale auto-download
## Origin
- Original mod: Mekanism (working tree `Mekanism-1.8.9`)
- Original Minecraft version: 1.7.10 (reference); working tree 1.8.9
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism/PORTING/PORTING_LOG.md`; `mekanism/PORTING/FEATURE_LEDGER.md`
- Relevant section: `PORTING_LOG.md` §"FIX-4 — obsolete ForgeMultipart auto-download"; `FEATURE_LEDGER.md` intro

## Problem
The core jar shipped a `dependancies.info` that instructed CodeChicken's DepLoader to auto-download
**ForgeMultipart** from a URL containing an unresolved `[:]` token, causing a startup fetch that
would fail and abort launch, plus an unrequested outbound call.

## Root Cause
1.8.9 Mekanism uses **MCMultiPart**, not ForgeMultipart; the stale ForgeMultipart descriptor was a
1.7.10 leftover. "`FEATURE_LEDGER.md` intro: 'with a partially-migrated multipart layer
(ForgeMultipart → MCMultiPart).'" The `[:]` came from an undefined `fmp_version` in
`build.properties` (per `PORTING_LOG.md` FIX-4).

## Incorrect Approaches
Leaving `etc/core/dependancies.info` in the core jar so DepLoader attempts the stale download.

## Correct Solution
"deleted `etc/core/dependancies.info` so `DepLoader.load()` finds no deps"; verified "jar contains
no `dependancies.info`; server boots" (`PORTING_LOG.md` §FIX-4).

## Technical Explanation
DepLoader reads descriptor files from the mod jar at startup and fetches declared dependencies. Removing
the descriptor removes the dead dependency and the startup network call, with "no mod feature
affected".

## Applicability
- Universal: Remove/repair stale dependency descriptors after a library migration; an unresolved
  version token in a download URL is a latent startup failure.
- Minecraft-version-specific: The multipart library changed between MC versions (ForgeMultipart for
  older, MCMultiPart for 1.8.9), so the migration is version-specific.
- Forge-version-specific: CodeChicken DepLoader `dependancies.info` mechanism.
- Mod-specific: Mekanism.

## Verification
"jar contains no `dependancies.info`; server boots" (`PORTING_LOG.md` §FIX-4); BUILD_VERIFIED +
server boot. The audit flags a documentation-level defect about the asset linter elsewhere (unrelated).

## Evidence
`mekanism/PORTING/PORTING_LOG.md` §"FIX-4"; `mekanism/PORTING/FEATURE_LEDGER.md` intro; audit
`mekanism.md` §G/K.

## Limitations
- The BUILD-1 offline mirror added MCMultiPart `1.0.9_47` via a `file://` local repo
  (`PORTING_LOG.md` §BUILD-1); the full multipart subsystem was still in the port's "Not started"
  audit list ("Multipart/transmitter subsystem audit…").
- The change is documented as removing a dead dependency; no multicast-part runtime test is quoted.

---

# COMPAT-002 — StorageDrawers API vendored (and a DROP→restore reversal)
## Origin
- Original mod: Refined Storage (Tree A source 0.7.19; Tree B source 1.11.2)
- Original Minecraft version: 1.9.4 (Tree A); 1.11.2 (Tree B)
- Target Minecraft version: 1.8.9
- Source document: `refined storage/refined storage 1.8.9/PORTING_LOG.md`; `refined storage/refined storage 1.8.9/DEPENDENCIES.md`; `refined storage porting project/PORTING/DEPENDENCIES.md`; `refined storage porting project/PORTING/FEATURE_LEDGER.md`; `refined storage porting project/PORTING/PORTING_STATUS.md`
- Relevant section: RS-A `PORTING_LOG.md` §"M09 — Storage Drawers compat"; RS-A `DEPENDENCIES.md` §"Optional (M09)"; RS-B `DEPENDENCIES.md`; RS-B `FEATURE_LEDGER.md` L7.6; RS-B `PORTING_STATUS.md` §"Known bugs / deferred" item 8

## Problem
StorageDrawers integration was initially dropped by user decision, later restored (Tree A) — requiring
the StorageDrawers API to be available at compile time without a hard runtime dependency.

## Root Cause
The integration source (`DrawerStorage` + drawer branches) depends on the third-party `com.jaquadro`
StorageDrawers API. The initial plan dropped integrations; a later user reversal restored it.

## Incorrect Approaches
- Tree B documented dropping: "StorageDrawers bundled API (42) | com/jaquadro/** | — | drop |
  Third-party API bundle; jar manifest must exclude. License check: folder has no LICENSE seen —
  dropping avoids redistribution question" (`FEATURE_LEDGER.md` L7.6). Tree B's `PORTING_STATUS.md`
  §"Known bugs / deferred" item 8: "StorageDrawers drawer specialization dropped (generic IItemHandler
  path covers drawers) — by design."
- Tree A `ARCHITECTURE.md` initially said "DROPPED per user: StorageDrawers `DrawerStorage`…",
  which the audit flags as stale versus the later M09 restoration (`refined-storage.md` §P item 2).

## Correct Solution
Vendor the API from source and restore the drawer branches (Tree A M09):
- RS-A `PORTING_LOG.md` §M09: "Ported: full vendored `com.jaquadro` API tree (51/51 files, zero
  1.9-only imports …), `DrawerStorage` verbatim, drawer/group branches restored in
  `TileExternalStorage.provide` verbatim."
- RS-A `DEPENDENCIES.md` §"Optional (M09)": "Storage Drawers — API vendored from source tree
  (`com.jaquadro`, 51 files, same practice as source); runtime requires Storage Drawers 1.8.9
  installed for drawer visibility (generic handler path works without it)."

## Technical Explanation
"at runtime with real StorageDrawers 1.8.9 installed, FQN-identical interfaces link by
first-loaded-wins" (RS-A M09). The generic `IItemHandler` path remains as the fallback when
StorageDrawers is absent, so the drop is safe.

## Applicability
- Universal: Vendoring a third-party API enables compile-time integration while keeping a generic
  runtime fallback; the FQN-first-wins behavior requires shape compatibility.
- Minecraft-version-specific: Not established.
- Forge-version-specific: ModClassLoader FQN resolution.
- Mod-specific: Refined Storage; the two trees made opposite decisions at different times.

## Verification
Tree A M09: build GREEN offline, jar SHA256 `D5B71F58EA258D0CC8A0687C8FF32EEEC202226A448582800B677A8BEC5B9D53`,
Prism copy hash matches; "Gameplay test with the real mod is the final proof" (BUILD_VERIFIED +
deploy; gameplay sign-off explicitly outstanding). Tree A `PORTING_STATUS.md` M09 line records
"gameplay test pending" (`refined-storage.md` §P item 2).

## Evidence
RS-A `PORTING_LOG.md` §"M09"; RS-A `DEPENDENCIES.md` §"Optional (M09)"; RS-B `FEATURE_LEDGER.md`
L7.6; RS-B `PORTING_STATUS.md` §"Known bugs / deferred" item 8; audit `refined-storage.md` §P item 2.

## Limitations
- Contradiction: Tree A `ARCHITECTURE.md` still says StorageDrawers was "DROPPED", while
  `PORTING_LOG.md` M09 says restored (`refined-storage.md` §P item 2 / §Q item 6).
- Tree B and Tree A disagree (Tree B dropped; Tree A restored). No cross-tree transfer.
- The vendored API's license status is explicitly unresolved ("folder has no LICENSE seen",
  RS-B FEATURE_LEDGER L7.6).

---

# COMPAT-003 — MFR DeepStorageUnit integration excluded (user decision)
## Origin
- Original mod: Refined Storage (both trees)
- Original Minecraft version: 1.9.4 (Tree A); 1.11.2 (Tree B)
- Target Minecraft version: 1.8.9
- Source document: `refined storage/refined storage 1.8.9/PORTING_STATUS.md`; `refined storage/refined storage 1.8.9/DEPENDENCIES.md`; `refined storage/refined storage 1.8.9/PORTING_LOG.md`; `refined storage porting project/PORTING/DEPENDENCIES.md`
- Relevant section: RS-A `PORTING_STATUS.md` §"Port complete"; RS-A `DEPENDENCIES.md` §"EXCLUDED"; RS-A `PORTING_LOG.md` §"M08"; RS-B `DEPENDENCIES.md`

## Problem
MFR (MineFactory Reloaded) DeepStorageUnit integration (`DeepStorageUnitStorage`) was not ported.

## Root Cause
User decision to exclude it. RS-A `PORTING_STATUS.md`: "Excluded: MFR DeepStorageUnit only (user)."
RS-A `DEPENDENCIES.md`: "EXCLUDED per user decision: MFR DeepStorageUnit API (`DeepStorageUnitStorage`).
Features compile/run without those mods; no detection needed." RS-A `PORTING_LOG.md` §M08 parity audit:
"every source file ported EXCEPT `DrawerStorage`, `DeepStorageUnitStorage` (user-excluded) and
`ContainerDummy` (dead code …)".

## Incorrect Approaches
"None documented." (A deliberate exclusion, not a failed attempt.)

## Correct Solution
Exclude the deep-storage adapter; rely on the generic storage path. "Features compile/run without
those mods; no detection needed" (RS-A `DEPENDENCIES.md`).

## Technical Explanation
MFR's DSU stores ~2 billion of one item (RS-A `PORTING_LOG.md` §M09 note); the source adapter
`DeepStorageUnitStorage` is not required for the mod's own storage to function.

## Applicability
- Universal: Deliberate integration exclusions should be documented with a compile/run-without path.
- Minecraft-version-specific: Not established.
- Forge-version-specific: Not established.
- Mod-specific: Refined Storage; user-directed.

## Verification
RS-A parity audit documents the exclusion; build GREEN + Prism hash (per PORTING_LOG milestones).
No runtime test with MFR is quoted (it is excluded).

## Evidence
RS-A `PORTING_STATUS.md` §"Port complete"; RS-A `DEPENDENCIES.md` §"EXCLUDED"; RS-A `PORTING_LOG.md`
§"M08"; RS-B `DEPENDENCIES.md`.

## Limitations
- Exclusion is a product decision; it is not a technical verification of MFR compatibility.
- The audit notes Tree A docs mislabel earlier drops as "per user" while later reversing others
  (StorageDrawers), so integration status is doc-time-sensitive.

---

# COMPAT-004 — JEI soft-dependency integration (plugin/categories; DROP then restored)
## Origin
- Original mod: Refined Storage (both trees); Also Actually Additions, Thermal Expansion, JEI itself
- Original Minecraft version: 1.9.4/1.11.2 (RS); 1.11.2 (AA); 1.10.2 (JEI); 1.7.10 (TE-B)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `refined storage/refined storage 1.8.9/PORTING_LOG.md`; `refined storage porting project/PORTING/PORTING_STATUS.md`; `JEI/PORTING/*`; `actually additions/PORTING/DEPENDENCIES.md`; `DartCraft-1.8.9/docs/M12_FEASIBILITY.md`
- Relevant section: RS-A `PORTING_LOG.md` §"M07 — JEI support"; RS-B `PORTING_STATUS.md` §"JEI SUPPORT (NEW SCOPE)"; `JEI/PORTING/PORTING_LOG.md`; AA `DEPENDENCIES.md` JEI row; DartCraft `M12_FEASIBILITY.md` §4

## Problem
Integrating JEI as a soft dependency for 1.8.9, with the JEI 2.28 API differing from the 3.x/4.x APIs
the sources targeted; and reconciling an initial DROP decision with a later restoration.

## Root Cause
JEI 1.8.9 is plugin-based (`@JEIPlugin`, `IModPlugin`, `IItemBlacklist` — DartCraft `M12_FEASIBILITY.md`
§1) and its 2.28 API shape differs from later JEI. Documented deltas:
- RS-A `PORTING_LOG.md` §M07: "dropped `IRecipeHandler.getRecipeCategoryUid(recipe)` overload (JEI 3.x
  addition; 2.28 lacks it; same ID anyway); added 3 empty deprecated lifecycle overrides
  (onJeiHelpers/ItemRegistry/RecipeRegistryAvailable — abstract in 2.x)"; "`addRecipeCategoryCraftingItem`
  has no 2.28 equivalent".
- RS-B `PORTING_STATUS.md` §"JEI SUPPORT (NEW SCOPE)": "2.x deltas vs 4.x source: categories+handlers
  on `IModRegistry` (no `IRecipeCategoryRegistration` event); NEW `RecipeHandlerSolderer` …; no
  `addRecipeCatalyst` (skipped); transfer handlers carry their own uid …; pattern uses
  `getAllIngredients().get(0)`; … `getItemListOverlay` (2.x name); modid `JEI` (1.8.9 uppercase);
  `after:JEI` load order."

## Incorrect Approaches
- The initial DROP decision: RS-A `PORTING_LOG.md` header "DROP JEI/StorageDrawers/MFR integrations
  for initial port"; RS-B `STATE.md` §"User decisions (2026-10-05)": "Integrations
  (JEI/Tesla/MCMultiPart/OC): DROP all." RS-B `FEATURE_LEDGER.md` L7.1 "JEI … drop". These were later
  reversed (`DEPENDENCIES.md`: "JEI RESTORED 2026-10-09 as soft-dep"). The audit flags the stale
  drop rows (`refined-storage.md` §Q item 6).
- Note the JEI port's own contradictory `getRecipes()` finding (`JEI/PORTING/FEATURE_LEDGER.md`
  F15 "NO getRecipes()" vs `PORTING_LOG.md` S5 "1.8.9 registry HAS getRecipes, contrary to Phase 2
  grep") — left unresolved in `jei.md` §P item 1.

## Correct Solution
Soft-dependency with lazy guards, pinned JEI 2.28, never bundled:
- AA `DEPENDENCIES.md` JEI row: "**soft**, `deobfCompile`; plugin class is only referenced from
  `ClientProxy`/`JEIPlugin` behind `Loader.isModLoaded("JEI")`"; "without JEI the mod loads and plays".
- RS-A `DEPENDENCIES.md`: "`deobfCompile mezz.jei:jei_1.8.9:2.28.18.186` (provided scope, never
  bundled)"; "Mod runs without JEI (lazy guards, same as source)."
- RS-B `DEPENDENCIES.md`: "JEI 1.8.9 2.28.18.186, `deobfProvided` compile-only, `after:JEI` load
  order, modid `JEI`. Never packaged; safe without JEI via @Optional + isLoaded guards."
- DartCraft `M12_FEASIBILITY.md` §4: "Ship as a **soft/client-optional** dep — JEI absent must not
  break boot (guard with `Loader.isModLoaded("JEI")`; the plugin class is only loaded by JEI's
  annotation scan)."

## Technical Explanation
JEI discovers plugins by ASM annotation scan (`@JEIPlugin`); a mod can ship JEI-facing classes without
loading them when JEI is absent, provided the classes are only touched after a `Loader.isModLoaded`
check (and, in some ports, `@Optional.Method`). `deobfProvided`/`deobfCompile` keeps JEI out of the
shipped jar.

## Applicability
- Universal: For soft integrations, guard class loading behind `Loader.isModLoaded` and keep the
  dependency compile-only; the plugin class is safe if never referenced when absent.
- Minecraft-version-specific: JEI 2.28 API shape is specific to JEI-for-1.8.9.
- Forge-version-specific: `Loader.isModLoaded`, `@Optional` (Forge 11.15.1.2318).
- Mod-specific: Each port's JEI plugin/categories.

## Verification
- RS-A: M07 build GREEN offline, jar SHA256 `11DF3A0227BFC2BDF9CF2D1C4A88F380CBEF8BD0DF906843D0CC21D86B156F8E`,
  Prism copy hash matches; "awaiting gameplay test". Jar "contains only refinedstorage/jei" (JEI classes not bundled).
- RS-B: build GREEN, jar SHA256 `CCDBF4FD231165619ED848D30D95DC19282242DBE88F87CE0C923EECB60AB0D4`,
  hash-verified; "Awaiting user retest: (1) WITHOUT JEI … (2) WITH JEI …" (BUILD_VERIFIED + deploy).
- JEI itself: build GREEN, reobf `jei_1.8.9-3.14.8.jar` 467 KB; server lifecycle load; client
  "user-tested" per `PORTING_LOG.md`; but `TEST_MATRIX.md` rows are all `untested` (`jei.md` §P item 3).

## Evidence
RS-A `PORTING_LOG.md` §"M07"; RS-A `DEPENDENCIES.md`; RS-B `PORTING_STATUS.md` §"JEI SUPPORT (NEW
SCOPE)"; RS-B `DEPENDENCIES.md`; `JEI/PORTING/PORTING_LOG.md`/`API_DELTA.md`; AA `DEPENDENCIES.md`;
DartCraft `M12_FEASIBILITY.md` §4.

## Limitations
- `JEI/PORTING/TEST_MATRIX.md` has no passed rows; feature-level client behavior is not evidenced by
  any log (`jei.md` §J.3/O).
- RS-B JEI restore is described as awaiting user retest with two explicit scenarios.
- Contradictions in the JEI port's own docs (`getRecipes()`, "zero javac warnings", "untested" vs
  "client-verified") remain unresolved (`jei.md` §P).

---

# COMPAT-005 — Tesla / MCMultiPart / OpenComputers / CommonCapabilities drop decisions
## Origin
- Original mod: Refined Storage (Tree B); Actually Additions; DartCraft
- Original Minecraft version: 1.11.2 (RS-B, AA); 1.5.2 (DartCraft)
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project/PORTING/DEPENDENCIES.md`; `refined storage porting project/PORTING/FEATURE_LEDGER.md`; `refined storage porting project/PORTING/ASSUMPTIONS.md`; `actually additions/PORTING/DEPENDENCIES.md`; `actually additions/PORTING/API_DELTA.md`; `DartCraft-1.8.9/docs/M12_FEASIBILITY.md`
- Relevant section: RS-B `DEPENDENCIES.md`; RS-B `FEATURE_LEDGER.md` L7.2/L7.3; RS-B `ASSUMPTIONS.md` §"Open blocking questions" item 7; AA `DEPENDENCIES.md`; AA `API_DELTA.md` §5; DartCraft `M12_FEASIBILITY.md`

## Problem
Several 1.9–1.11 integration APIs have no 1.8.9 equivalent/build, so bridges must be dropped or
stubbed.

## Root Cause
Documented availability facts:
- RS-B `DEPENDENCIES.md`: "Tesla 1.3.0 | deobfCompile | DROPPED (user decision)"; "MCMultiPart 2.0 |
  deobfCompile | DROPPED (user decision)"; "OpenComputers 1.7 | api | DROPPED (user decision)";
  "CraftingTweaks | hook only | DROPPED (user decision)".
- AA `DEPENDENCIES.md`: "Tesla API (`net.darkhax.tesla`) | 1.11.2 energy interop | **does not exist
  for 1.8.9** | **dropped** — RF is 1:1 with Tesla units"; "CommonCapabilities … **does not exist
  for 1.8.9** | **dropped**".
- AA `API_DELTA.md` §5: "Tesla `ITeslaConsumer/Producer/Holder` + `CommonCapabilities` | **NO EQUIV**
  on 1.8.9 | **dropped**".

## Incorrect Approaches
RS-B `ASSUMPTIONS.md` §"Open blocking questions" item 7 kept this open rather than resolved: "7.
Integrations for 1.8.9: JEI / Tesla / MCMultiPart / OpenComputers — keep as soft-deps where 1.8.9
builds exist, else stub?" — the audit notes this "was defaulted, not confirmed"
(`refined-storage.md` §O item 12). Initially all were dropped, then JEI alone was restored
(COMPAT-004).

## Correct Solution
Drop the unavailable integrations and remove bridges/hooks:
- RS-B `FEATURE_LEDGER.md` L7.2: "Tesla (4) … Remove bridges + TileController/item hooks"; L7.3:
  "MCMP (4) + OC (5) … Remove addon/driver/cable part". RS-B `PORTING_STATUS.md` §"Completed" confirms
  the "1.11-ism sweep" removed them.
- AA: drop Tesla/CommonCapabilities; use CoFH RF storage (COMPAT-ENERGY-002/010).
- DartCraft: for 1.5.2 compat mods absent on 1.8.9, ship "guarded reflection/no-op stubs" (see
  COMPAT-006).

## Technical Explanation
Where an integration API does not exist for 1.8.9, a bridge cannot compile or link; dropping is the
documented resolution. AA notes RF/Tesla are 1:1 units, so Tesla gameplay behavior is covered by the
RF API (AA `DEPENDENCIES.md`).

## Applicability
- Universal: Confirm API availability for the target version before planning an integration; drop or
  stub unavailable ones.
- Minecraft-version-specific: These APIs' 1.8.9 availability is version-specific.
- Forge-version-specific: Not established beyond the target Forge.
- Mod-specific: RS-B (all four), AA (Tesla + CommonCapabilities), DartCraft (guarded stubs).

## Verification
RS-B: builds GREEN, "1.11-ism sweep: 0 live hits (NonNullList→RSUtils shim, ClickType/ICL/Tesla→DEVIATION
comments)" (`STATE.md` §Slices 3+4a+4b evidence). AA: baseline build green (r27 smoke). No runtime
proof that a dropped integration is harmless; it is absent by construction.

## Evidence
RS-B `PORTING/DEPENDENCIES.md`; RS-B `PORTING/FEATURE_LEDGER.md` L7.2/L7.3/§"Dependency audit"; RS-B
`PORTING/ASSUMPTIONS.md` §"Open blocking questions" item 7; AA `PORTING/DEPENDENCIES.md`; AA
`PORTING/API_DELTA.md` §5; DartCraft `M12_FEASIBILITY.md`.

## Limitations
- The keep-soft-dep-vs-stub default was never explicitly confirmed by the user (RS-B audit §O item 12).
- No cross-mod transfer: each port independently decided its drop list; AA kept JEI, RS-B restored
  JEI later.
- Dropping is a "feature-loss by design"; no test can show the dropped path works.

---

# COMPAT-006 — `isModLoaded` + guarded integration stubs (reflection / no-op)
## Origin
- Original mod: Actually Additions; DartCraft; lp-tinkers-ae1 (integrations); Thermal Expansion (Copy B)
- Original Minecraft version: 1.11.2 (AA); 1.5.2 (DartCraft); varied
- Target Minecraft version: 1.8.9
- Source document: `actually additions/PORTING/DEPENDENCIES.md`; `DartCraft-1.8.9/docs/M12_FEASIBILITY.md`; `DartCraft-1.8.9/docs/PORTING_LOG.md`; audit `lp-tinkers-ae1.md`; `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/ASSUMPTIONS.md`
- Relevant section: AA `DEPENDENCIES.md` §"Integration surfaces … detection, not dependency"; DartCraft `M12_FEASIBILITY.md` §1/§2/§4; lp-tinkers-ae1 audit §K/§O; TE-A `ASSUMPTIONS.md`

## Problem
Optional integrations for mods not present at compile time or in the test instance must not break boot
and must not create hard dependencies.

## Root Cause
"most 1.5.2 compat mods are **not present for 1.8.9 at compile time or in the test instance**, so most
of `integration/*` can only ship as guarded reflection/no-op stubs" (DartCraft `M12_FEASIBILITY.md`
top matter). lp-tinkers-ae1 records: "Coremod/optional integrations: prefer local stubs +
`Loader.isModLoaded`; ASM 'retained only if a verified 1.7.10 `IClassTransformer` path is required'"
(`ARCHITECTURE.md` lines 94–102).

## Incorrect Approaches
DartCraft's BC integration initially registered tile classes that referenced BuildCraft types
directly, causing `NoClassDefFoundError: TileForceEngineBC` when BC was absent. Fixed by "moving every
BC tile reference into `BCCompatTiles`" (`DartCraft-1.8.9/docs/PORTING_LOG.md` §"2026-12-03 - M12
Phase B: BuildCraft MJ power"). Also, reflection drift is a documented risk: "class names … may differ
across the compat mods' 1.8.9 versions; every site is already try/caught in 1.5.2 and must stay so"
(`M12_FEASIBILITY.md` §"LOW — reflection drift").

## Correct Solution
Guard every optional integration with `Loader.isModLoaded(...)` (ANDed with a per-module config flag)
and keep bodies reflective/no-op and try-caught:
- DartCraft `M12_FEASIBILITY.md`: a `bluedart.compat` package, "one class per 1.5.2 `integration/*`
  file … each with a static `load()` that is **no-op/reflection by default** and only does real work
  behind `Loader.isModLoaded` + `Config.modules`"; "No hard compat imports in core."
- AA `DEPENDENCIES.md` §"Integration surfaces … detection, not dependency": e.g. `IGoggles` (IMC/`instanceof`),
  `IFarmerBehavior`, `IEnergyTile`, `IEnergyStorage` (CoFH); Extra Utilities guarded by
  `Loader.isModLoaded("ExtraUtils2")` + reflection-free class checks.
- lp-tinkers-ae1: local stubs + `isModLoaded`.

## Technical Explanation
Referencing a third-party class in a core-registered class forces JVM resolution at load time (hence
`NoClassDefFoundError` when absent). Moving references behind `isModLoaded` and into dedicated compat
classes, or using reflection/`GameRegistry.findItemStack`, defers/avoids resolution. `OreDictionary.getOres`
returning empty when absent makes unconditional ore-dictionary hooks safe in one port (DartCraft
`M12_FEASIBILITY.md` §4 item 5, per audit).

## Applicability
- Universal: Optional integrations should be detected at runtime and isolated in compat classes; never
  reference optional mod classes from core-registered classes.
- Minecraft-version-specific: `Loader.isModLoaded` exists in Forge for 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318; `@Optional` also documented (RS-B DEPENDENCIES).
- Mod-specific: AA (ExtraUtils2/JEI), DartCraft (`bluedart.compat` + `BCCompatTiles`), lp-tinkers-ae1.

## Verification
Reflection-based compat bodies are documented as "assumed to keep working across compat-mod
versions" — a risk, not verified (DartCraft `M12_FEASIBILITY.md` §10 "reflection drift").
AA/DartCraft builds are BUILD_VERIFIED. lp-tinkers-ae1 records optional integrations as
stubbed/deferred.

## Evidence
AA `PORTING/DEPENDENCIES.md`; DartCraft `M12_FEASIBILITY.md` §1/§2/§4/§10; DartCraft
`PORTING_LOG.md` §"2026-12-03 - M12 Phase B"; audit `lp-tinkers-ae1.md` §K/§O item 8; TE-A
`ASSUMPTIONS.md` (integrations reflective, no-op).

## Limitations
- Reflection drift across compat-mod versions is explicitly an unverified risk.
- The lp-tinkers-ae1 audit notes a terminology collision: 50 ledger rows use strategy `stub`, but no
  row status is `STUBBED` (only `SERVER-VERIFIED`/`NOT-STARTED`), while prose calls integrations "stubbed".
- No runtime test with the optional mods present is documented in the cited sections.

---

# COMPAT-007 — Bundled/embedded third-party APIs (Mantle, `baubles.api`, IC2 API, InvTweaks, RF)
## Origin
- Original mod: Tinkers Construct (Mantle); IC2 Classic (`baubles.api`, CraftGuide API); Actually Additions (InvTweaks, RF); Extra Utilities (RF); Mekanism (RF, IC2, OpenComputers, Galacticraft API holder files)
- Original Minecraft version: varied (1.7.10, 1.11.2, 1.5.2)
- Target Minecraft version: 1.8.9
- Source document: `lp-tinkers-ae1.md` audit; `ic2 classic/PROVENANCE.md`; `actually additions/PORTING/DEPENDENCIES.md`; `extrautilities-1.8.9/DEPENDENCIES.md`; `mekanism/PORTING/PORTING_LOG.md`
- Relevant section: lp-tinkers-ae1 audit §K (Mantle embedding); `ic2 classic/PROVENANCE.md` §"External surface"; AA `DEPENDENCIES.md`; EU `DEPENDENCIES.md` §"Embedded"; Mekanism `PORTING_LOG.md` §FIX-4/BUILD-3

## Problem
When a port needs an API that is not reliably available as a 1.8.9 Maven artifact, it may bundle the
API source/classes into the port jar.

## Root Cause
Documented examples:
- Tinkers Construct: Mantle source embedded (63 `.java`) because "Local Maven (required wiring …)"
  and the standalone build needed it; `BACKPORT_STATUS.md` §"Mantle embedding".
- IC2 Classic: "`baubles.api` and CraftGuide API bundled inside the JAR" (`PROVENANCE.md`
  §"External surface", per audit `ic2-classic.md` §K).
- AA: `InvTweaks API` vendored r26, "keep as-is (vendored, no runtime dep)"; `OpenBlocks XP` credit.
- Extra Utilities / Mekanism / RS: RF API embedded (ENERGY-008).
- Mekanism also holds `ic2/api`, `li/cil/oc/api`, `galacticraft/api` holder files (per audit
  `mekanism.md` §A — these are Java-API doc files in the source tree, not necessarily shipped).

## Incorrect Approaches
"None documented." (Vendoring is a documented deliberate choice; Tinkers' earlier Maven-dependency
wiring is described as "SUPERSEDED" by the embedding.)

## Correct Solution
Embed the API source/classes and build standalone:
- Tinkers/Mantle: "Mantle embedding completed; standalone build; GitHub publish"; "Mantle embedded as
  source (no Maven dependency), single `@Mod`-per-class load from one jar" (lp-tinkers-ae1 §K).
- AA: vendored InvTweaks "no runtime dep" → sorting integration inert if absent.
- RF: embed as in ENERGY-008.

## Technical Explanation
Embedding avoids dependence on unavailable remote artifacts (offline-first builds are a recurring
constraint, e.g. Mekanism `BUILD-1` `file://` localrepo). The trade-off is that a second copy of a
shared API can affect classpath resolution (see ENERGY-003/004) and may raise licensing questions.

## Applicability
- Universal: Embedding is a valid offline/standalone strategy when an API is unavailable as a
  dependency; track licensing and classpath interactions.
- Minecraft-version-specific: Not established.
- Forge-version-specific: Not established.
- Mod-specific: Mantle (Tinkers), `baubles.api`/CraftGuide (IC2 Classic), InvTweaks (AA), RF (EU/Mekanism/RS).

## Verification
- Tinkers: "Mantle embedding completed; standalone build; GitHub publish" (lp-tinkers-ae1 §K). The
  audit notes an unresolved contradiction: `BACKPORT_STATUS.md` §Investigation says Maven is
  required, while §Mantle embedding says the Maven dependency is "SUPERSEDED" (`lp-tinkers-ae1.md`
  §P item 2).
- Others: build GREEN per their PORTING docs; license/attribution recorded (RF LGPLv3).

## Evidence
Audit `lp-tinkers-ae1.md` §K/§P; `ic2 classic/PROVENANCE.md` §"External surface" (via audit
`ic2-classic.md` §K); AA `PORTING/DEPENDENCIES.md` InvTweaks/OpenBlocks rows; EU `DEPENDENCIES.md`
§"Embedded"; Mekanism `PORTING_LOG.md`.

## Limitations
- Tinkers' Mantle story self-contradicts (Maven required vs superseded) and is left unresolved.
- IC2 Classic bundled-API details come via the audit summary, not a full read of `PROVENANCE.md`.
- Embedding a second copy of an API is exactly the condition that produced ENERGY-003/004 clashes; the
  docs do not always reconcile the licensed copy with runtime resolution.

---

# COMPAT-008 — Cross-mod RF-API classpath clash as an integration hazard
## Origin
- Original mod: Refined Storage (Tree B) vs Actually Additions (integration-level view)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project/PORTING/PORTING_STATUS.md`; `refined storage porting project/PORTING/DEPENDENCIES.md`
- Relevant section: §"In progress" `RF SKEW FIX` / `RF SINK FIX`; §"RedstoneFlux API 1.8" row

## Problem
Two independently-ported mods each embed the RF API; whichever copy wins the classpath changes the
available concrete API surface and type hierarchy, breaking the other mod's assumptions. See
ENERGY-003 and ENERGY-004 for the mechanics.

## Root Cause
"all mods load through one `ModClassLoader`, so an FQN resolves to a single class object — the first
copy on the class path wins" (TE-A `API_DELTA.md` §"Energy", corroborated by RS-B observations).
Because the two embedded RF copies are different versions (`1.7.10R1.0.2` vs `1.8.9R1.2.0B1`), the
winning copy's API differs.

## Incorrect Approaches
Embedding RF and then subclassing/calling version-specific concrete members
(`EnergyStorage.setCapacity(int)`) or relying on a version-specific interface hierarchy
(`IEnergyHandler extends IEnergyReceiver`).

## Correct Solution (integration-level)
Two documented mitigations used together:
1. Decouple local storage from cofh concrete classes (`EnergyStorageAdv`; ENERGY-010).
2. Implement all counterparty-tested interfaces (`IEnergyHandler`, `IEnergyReceiver`,
   `IEnergyProvider`; ENERGY-004).
3. Keep interop through the stable interfaces only (RS-B `DEPENDENCIES.md`: "RF interop stays via the
   stable `IEnergyHandler`/`IEnergyContainerItem` interfaces").
4. Maintenance rule for shipped API copies: "re-copy them if that port changes a signature"
   (TE-A `API_DELTA.md` §"Energy").

## Technical Explanation
Cross-mod compatibility under a single shared classloader (Forge `ModClassLoader`) is decided by FQN
resolution order; a mod cannot control which embedded API copy loads. Therefore integration must rely
only on API members that are invariant across the plausible copies, and must not assume which copy is
present.

## Applicability
- Universal: Yes — whenever multiple mods embed different versions of the same API package.
- Minecraft-version-specific: Not established.
- Forge-version-specific: Forge `ModClassLoader` shared loading.
- Mod-specific: Documented between Refined Storage (1.11.2→1.8.9) and Actually Additions (1.11.2→1.8.9);
  the pattern also appears in Thermal (Copy A ⊕ BuildCraft).

## Verification
- RS-B: RF skew jar and RF sink jar both hash-verified/deployed; retests documented as pending.
- TE-A: `MJ_COMPAT_PASS=True` server smoke for the BuildCraft/MJ analog.
These are build/deploy/server-smoke results, not confirmed cross-mod gameplay for RF.

## Evidence
RS-B `PORTING_STATUS.md` §"RF SKEW FIX"/`RF SINK FIX`; RS-B `DEPENDENCIES.md` RF row; TE-A
`API_DELTA.md` §"Energy"; audit `refined-storage.md` §K items 24–26.

## Limitations
- The "alphabetically wins" classpath-order claim is asserted, not shown with a classpath dump.
- Only RF interop is directly evidenced; generalization to other APIs is not demonstrated in these docs.
- Retests pending; the docs warn reported failures may come from a stale jar.

---

# COMPAT-009 — Multipart parts and integration hooks intentionally omitted (Extra Utilities)
## Origin
- Original mod: Extra Utilities (1.7.10 decompiled → `extrautilities-1.8.9`)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `extrautilities-1.8.9/DEPENDENCIES.md`; audit `extrautilities.md`
- Relevant section: `DEPENDENCIES.md` §"Dependencies"; audit `extrautilities.md` §A/§O

## Problem
The 1.7.10 Extra Utilities included ForgeMultipart-based parts and several integration hooks that
were not carried into the 1.8.9 port.

## Root Cause
Per `DEPENDENCIES.md`: "All source `after:`/`before:` entries (ForgeMultipart, Baubles,
ThermalFoundation, EE3, TConstruct) intentionally excluded — isolated scope per user decision
(M4 RF embedding is the single user-ordered exception)." The multipart parts are described as not
ported: "Multipart chandelier/magnum-torch parts (`ItemBlockMultiPartMagnumTorch`, `MagnumTorchPart`,
`RegisterBlockPart`) are not ported in this milestone." The RF embedding exception was later added
(M4/M11).

## Incorrect Approaches
"None documented." (Deliberate scope exclusion.)

## Correct Solution
Isolate scope: `required-after:Forge@[11.15.1.2318,)` only, plus the embedded RF API (not a required
mod). Omit the ForgeMultipart parts and the Baubles/EE3/TCon/Thaumcraft shims.

## Technical Explanation
The audit notes the manifest is "partly stale": `DEPENDENCIES.md` lines 21–22 duplicate asset lines
and line 30 ("No Baubles/EE3/TCon/Thaumcraft shims") "predate later additions (RF API embed M4/M11)"
(`extrautilities.md` §L/§Q).

## Applicability
- Universal: Document intentional exclusions and keep the dependency surface minimal; keep the
  manifest in sync as exceptions are added.
- Minecraft-version-specific: ForgeMultipart-to-MCMultiPart migration (also COMPAT-001).
- Forge-version-specific: Not established.
- Mod-specific: Extra Utilities.

## Verification
No dedicated test for the omitted parts (they are absent). Build/deploy status per
`PORTING_LOG.md`/`PORTING_STATUS.md`; the audit records a three-way verification contradiction for
M12/M13 (`extrautilities.md` §P item P1), so status claims are documentation-asserted.

## Evidence
`extrautilities-1.8.9/DEPENDENCIES.md` §"Dependencies"; audit `extrautilities.md` §A/§L/§O/§Q.

## Limitations
- Manifest is partly stale (RF embed added after the "no shims" line).
- "committed, unverified" vs "All user-verified" conflict for later milestones is left unresolved.

---

## Open Questions
- Is the RS-B cross-mod RF classpath hierarchy inversion (ENERGY-004) resolved at runtime with
  Actually Additions installed, or only compile/link-verified? Docs say "Awaiting user retest".
- Which fix actually resolved TE-B's `EnergyStorage.setCapacity` error — the reflection workaround
  (ENERGY-005) or the `EnergyStorageAdv` subclass (ENERGY-010)? The two documents contradict each other.
- Does the "alphabetically wins the classpath" claim (ENERGY-003) hold generally, and is there a
  deterministic way to force a specific RF copy?
- Is the 1.8.9 capability API (`forge.common.capabilities.*`) runtime-verified anywhere with a quoted
  test, or only asserted at class level (RS-B `API_DELTA.md`)? The initial "UNVERIFIED" risk was never
  explicitly closed.
- Does `PlayerMainInvWrapper` (ENERGY-007) fully cover player item-handler interop, or are there other
  registered-but-unattached capabilities in 1.8.9 Forge that similarly return null?
- Are the embedded RF/StorageDrawers/InvTweaks APIs license-clear for redistribution in every port,
  and is there any automated license check (none is cited)?
- Did any port run a gameplay test WITH the optional mods (JEI, StorageDrawers, Actually Additions)
  present, as opposed to compile/deploy + "pending retest"?
- Is the Extra Utilities manifest (COMPAT-009) corrected after the M4/M11 RF embed, and are the
  omitted ForgeMultipart parts permanently out of scope?
- For the JEI port, are the `getRecipes()` and javac-warning contradictions (COMPAT-004 limitations)
  resolved, and do any `TEST_MATRIX.md` rows outside startup ever get marked passed?
