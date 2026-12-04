# Extraction 01 — Build / Toolchain / Reobfuscation / Deployment Discipline

Subsystem scope: ForgeGradle 2.1, Gradle 2.7, JDK 8, Forge 11.15.1.2318, MCP `stable_22`,
offline builds, reobfuscation staleness and two-direction SRG `javap` verification, clean-build
discipline, deploy-before-smoke, jar hash evidence, stale/incremental/MIXED jar deployment,
toolchain pinning, failed builds and their causes.

All records below are derived from the per-mod audit reports
(`Minecraft-1.8.9-Mod-Porting-Framework\staging\_audit\*.md`), the consolidated harvest
(`_audit\_HARVEST_knowledge.md`), and the original port documents under
`C:\Users\wassi\Desktop\minecraft mods\` (quoted where the original file still exists).
Every record cites exact paths + headings. Paths are relative to `C:\Users\wassi\Desktop\minecraft mods\`
unless absolute.

---

# BUILD-001 — Toolchain pinning: Forge 11.15.1.2318 + MCP `stable_22` + ForgeGradle 2.1 + Gradle 2.7 + JDK 8

## Origin
- Original mod: ActuallyAdditions (contract repeated by Baubles, Friendly Chests, DartCraft, IC2 Classic, OpenBlocks, Offhand, Refined Storage (both trees), Thermal Expansion, BuildCraft, Mekanism, JEI)
- Original Minecraft version: 1.11.2 (ActuallyAdditions); others 1.5.2 / 1.7.10 / 1.9.4 / 1.10.2 / 1.11.2 / 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `actually additions\PORTING\PORTING_LOG.md`; `actually additions\PORTING\STATE.md`
- Relevant section: `## M0 — toolchain + baseline`; `## Environment reminders (never re-learn these)`

## Problem
The r26 fork's `build.gradle` targeted Forge `1.8.9-11.15.1.1764` with `jcenter()` +
`http://files.minecraftforge.net/maven`, and `runDir = "idea"`. That version is not present in the
local Gradle cache (a `setupDecompWorkspace` would have been required — explicitly forbidden), the
buildscript repositories are dead or http-only, and `runDir` collided with the IDE project directory.

## Root Cause
Baseline pinned to a Forge patch level absent from the machine's offline Gradle cache; using
dead/http-only repositories; a `runDir` that collides with the IDE project directory.

## Incorrect Approaches
None documented as a deliberate failed attempt; the inherited r26 configuration itself is the
incorrect baseline.

## Correct Solution
Re-pin the whole contract to: Forge `1.8.9-11.15.1.2318-1.8.9`, MCP mappings `stable_22`, https
repositories (`mavenCentral` + `maven.minecraftforge.net`), `runDir = "run"`, explicit
`source/targetCompatibility = 1.8`. "**Behavioural impact**: none. Same mod, same code, newer Forge
patch level."

## Technical Explanation
`2318` is the Forge build already present in the local Gradle cache, so `gradlew build --offline`
resolves without network or a new `setupDecompWorkspace`. `stable_22` is the MCP mapping set that
"matches the 1.8.9 modding ecosystem". https avoids the dead/http-only buildscript repositories;
`runDir="run"` avoids the IDE-directory collision.

## Applicability
- Universal: Yes — this is the recurring task-wide toolchain contract across every 1.8.9 port.
- Minecraft-version-specific: Yes — 1.8.9.
- Forge-version-specific: Yes — Forge `11.15.1.2318`.
- Mod-specific: No — repeated across all audited mods (see Evidence).

## Verification
BUILD_VERIFIED — `evidence/build-2318-baseline.log` reports `BUILD SUCCESSFUL` with `--offline`, and
`evidence/reobf-javap-sample.txt` shows the expected `func_*`/absent dev names.

## Evidence
- `actually additions\PORTING\PORTING_LOG.md` §`## M0 — toolchain + baseline`: "target version is not present in the local Gradle cache (a setupDecompWorkspace would have been required — explicitly forbidden)"; "**Change**: Forge `1.8.9-11.15.1.2318-1.8.9`, `stable_22`, https repositories …".
- `actually additions\PORTING\STATE.md` §`## Environment reminders`: `$env:JAVA_HOME='C:\Program Files\Eclipse Adoptium\jdk-8.0.492.9-hotspot'; .\gradlew.bat build --offline`.
- Same contract restated: `baubles\Baubles 1.8.9\PORTING_LOG.md` header; `Friendly-Chests-1.8.9\docs\PORT_STATUS.md` §`## Build status`; `DartCraft-1.8.9\docs\HANDOFF.md` §`## 2. Repository layout & toolchain (FIXED — do not upgrade)`; `ic2 classic\HANDOFF.md` §`## 2. Repository layout & toolchain (FIXED — do not upgrade)`; `refined storage porting project\PORTING\STATE.md` §`## Mission`; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\HANDOFF.md` §`## Constraints / ritual`; `mekanism\PORTING\BUILD_AND_DEPLOY.md` §`## Environment`; `offhand\build.gradle`; `1.8.9fix\build.gradle`.
- `_audit\_HARVEST_crosscut.md`: "Both ports target the same stack: MC 1.8.9 / Forge 11.15.1.2318 / MCP stable_22 / JDK 8 / Gradle 2.7 / ForgeGradle 2.1".
- `_audit\_HARVEST_knowledge.md` line 494: MCP `stable_22` "matches the 1.8.9 modding ecosystem".

## Limitations
Pinned to the versions cached on one machine (`jdk-8.0.492.9-hotspot`, Forge 2318). A different machine
requires matching cached artifacts or would need a workspace setup. JEI's `ASSUMPTIONS.md` item 9 states
"Repo URLs must be https" (a mirror of this rule on the 1.10.2 port).

---

# BUILD-002 — ForgeGradle 2.1 `:reobfJar` inside `gradlew build` can silently no-op (explicit reobf required)

## Origin
- Original mod: IC2 Classic (upstream 1.7.10); also Refined Storage TREE B
- Original Minecraft version: 1.7.10 (IC2 Classic) / 1.11.2 (Refined Storage TREE B)
- Target Minecraft version: 1.8.9
- Source document: `ic2 classic\KNOWN_ISSUES.md`; `refined storage porting project\PORTING\PORTING_STATUS.md`
- Relevant section: `## Build hygiene (lesson from the 2026-09-14 M04 MCP-jar incident)`; `REOBF INCIDENT #3`

## Problem
A deployed production jar was fully MCP-named (zero `func_*`/`field_*`), crashing on every production
Forge at the first vanilla call (manifested as `AudioManagerClient.<init>` `NoSuchMethodError` on the
2318 test instance) — "indistinguishable at a glance from a source bug". A re-run of `reobfJar` inside
`gradlew build` was not enough; `gradlew build` prints `:reobfJar` yet the jar stays unmapped.

## Root Cause
Established (per docs): FG 2.1 `reobfJar` inside `gradlew build` "silently no-ops (it only remapped
when run EXPLICITLY via `gradlew reobfJar`)"; "manual build/ dir deletes (no `clean`) leave stale
rangemap state." So the observable behaviour (silent unmapped jar) is established; the exact internal
ForgeGradle mechanism is inferred from the observed correlation, not proven in the docs.

## Incorrect Approaches
- Trusting `:reobfJar` "ran" alone (`ic2 classic\KNOWN_ISSUES.md`: "Never trust `:reobfJar` 'ran' alone").
- A re-run of reobf inside `gradlew build` (`refined storage`: "this time a re-run inside build wasn't enough either").
- javap `func_` presence as the success test (see BUILD-005).
- A single byte-scan (see BUILD-006).

## Correct Solution
Run `clean` + full `build`, then an **explicit** `gradlew reobfJar` before every deploy; for Refined
Storage, explicit `reobfJar` had to be run after every `runServer`/`runClient` too. Verify with a wide
two-direction `javap` and a byte-scan of MCP-named calls (see BUILD-005/BUILD-006).

## Technical Explanation
The explicit `reobfJar` task performs the SRG remap pass deterministically; relying on the implicit
task inside `build` (and on incremental `rangemap` state left by hand-deleted build dirs) leaves the
jar's constant pool MCP-named, so production Forge's SRG-named `Item`/`Block` classes do not match the
call sites.

## Applicability
- Universal: Strongly implied for all FG 2.1 + Gradle 2.7 1.8.9 projects (both IC2 Classic and Refined
  Storage TREE B suffered it); not independently reproduced in every port.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 (+ Gradle 2.7).
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED for the failure (production `NoSuchMethodError` crash reproduced), plus BUILD_VERIFIED
for the remedy (explicit-reobf jar confirmed by two-direction javap / byte-scan = 0 hits twice;
user retest pending in the Refined Storage case).

## Evidence
- `ic2 classic\KNOWN_ISSUES.md` §`## Build hygiene (lesson from the 2026-09-14 M04 MCP-jar incident)`: "`:reobfJar` can go stale and emit a fully MCP-named jar (zero `func_*`/`field_*`), which crashes on EVERY production Forge at the first vanilla call … (it manifested as `AudioManagerClient.<init>` NoSuchMethodError on the 2318 test instance)"; guardrail "run `clean` + full `build`, then javap a WIDE class sample … Never trust `:reobfJar` 'ran' alone."
- `refined storage porting project\PORTING\PORTING_STATUS.md` §`REOBF INCIDENT #3 2026-10-08`: "the 75F97FA5 jar I deployed was UNMAPPED … even though `gradlew build` printed `:reobfJar` … only an EXPLICIT `gradlew reobfJar` remapped".
- `_audit\_HARVEST_knowledge.md` line 2090: "ForgeGradle 2.1 `reobfJar` inside `gradlew build` can silently no-op".

## Limitations
The internal FG cause is not proven in the docs. Some ports never hit it (extrautilities, Thermal
Expansion describe successful in-build reobf), so it is not deterministic; treat explicit reobf +
verification as the safe rule.

---

# BUILD-003 — MIXED reobf jars from stale incremental build state (partial SRG / partial MCP)

## Origin
- Original mod: IC2 Classic (1.7.10 → 1.8.9)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `ic2 classic\KNOWN_ISSUES.md`; `ic2 classic\HANDOFF.md`
- Relevant section: `## Build hygiene …` (UPDATE 2026-09-15, batch-8 `C181...`); `HANDOFF.md` top blockquote

## Problem
A stale incremental state emitted a **MIXED** jar — changed classes SRG-named, old classes still
MCP-named (the polish-batch `1D90` jar; later the batch-8 `C181...` jar). Such a jar "passes a small
javap sample".

## Root Cause
Established: `gradlew runServer` **repacks `build/libs/*.jar`** as a side effect (incremental →
MIXED). The historical order build → verify → smoke → deploy verified the *pre-smoke* jar and shipped
the *post-smoke* repack; the hash changed across the smoke step twice (`EF93...`→`6E0D...`→`9D76...`,
old classes back to MCP).

## Incorrect Approaches
- A "small javap sample" as the reobf pass/fail gate.
- The order build → verify → smoke → deploy (verifies pre-smoke jar, ships post-smoke repack).

## Correct Solution
Binding corrected ritual: build → wide **two-direction** `javap` (sample must include
untouched-since-M02 classes like `AudioManagerClient`, checking BOTH `func_` presence AND
`getMinecraft`/`getTileEntity`/`getWorld` absence) → record hash → deploy with **no gradle invocation
between verify and copy** → `javap`-verify the Prism copy → smoke LAST (re-check the Prism hash; never
re-copy after smoke).

## Technical Explanation
`runServer` performs a repack of `build/libs` incrementally; if the jar was already mixed or the
reobf pass is skipped, the repack can restore MCP names for old classes. Verifying a wide sample and
deploying before any smoke avoids measuring the wrong artifact.

## Applicability
- Universal: Yes for any port that runs `runServer`/`runClient` smoke against the same `build/libs`
  output (IC2 Classic, Refined Storage, Thermal Expansion, DartCraft all note repacks).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED for the incident (batch-8 `C181...` crashed the same way as M04; hash change proven
across smoke) and BUILD_VERIFIED for the correction (deployed `EF93...` verified both sides).

## Evidence
- `ic2 classic\KNOWN_ISSUES.md` §`## Build hygiene` UPDATE 2026-09-15 (batch-8 `C181...`): "stale incremental state can emit a MIXED jar (changed classes SRG, old classes MCP — the polish-batch `1D90` jar), which passes a small javap sample … root mechanism PROVEN — `gradlew runServer` REPACKS `build/libs/*.jar` as a side effect (incremental → MIXED) … hash changed across the smoke step, twice: `EF93...`→`6E0D...`→`9D76...`".
- `ic2 classic\HANDOFF.md` top blockquote: "batch-8 REDEPLOY (first `C181...` jar was MIXED — `runServer` repack proven via hash change across smoke; `EF93...` deployed pre-smoke, verified both sides)".
- `_audit\_HARVEST_crosscut.md` line 589: recurring fix "deploy before smoke (never copy after `runServer`)".

## Limitations
Specific to the incremental repack behaviour observed on this toolchain; the exact classes that
revert to MCP depend on the changed-class set.

---

# BUILD-004 — `runServer` / `runClient` rewrite `build/libs` UNMAPPED (reobf must be the last step)

## Origin
- Original mod: Refined Storage (TREE B, 1.11.2 → 1.8.9); corroborated by Thermal Expansion, DartCraft, IC2 Classic
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project\PORTING\PORTING_STATUS.md`; `...\PORTING\STATE.md`
- Relevant section: `REOBF INCIDENT #4`; `## Session handoff` (`IRON PRE-DEPLOY GATE`)

## Problem
After a proven-mapped jar was booted with `gradlew runServer`, a byte-scan immediately showed the jar
UNMAPPED again (2 hits). `runClient` behaves like `runServer`. This explains earlier "phantom unmapped
deploys" where verification ran BEFORE the run and deployment AFTER.

## Root Cause
Established: "FG 2.1 run tasks rewrite build/libs unmapped" (the dev run tasks regenerate/repack the
jar output): "`runClient` (like `runServer`) rewrites build/libs UNMAPPED".

## Incorrect Approaches
Verifying reobf *before* the run and deploying *after* (the run silently unmapped the jar in between).

## Correct Solution
Iron gate (Refined Storage TREE B, binding): "clean + build, EXPLICIT reobfJar, boot test, EXPLICIT
reobfJar AGAIN (runServer AND runClient rewrite the jar unmapped), byte-scan twice (both 0) + javap
mapped-call-present, deploy with NO gradle task in between, scan Prism twice."

## Technical Explanation
The dev-run Gradle task overwrites `build/libs/<jar>` with dev-side (unmapped) classes; the last
operation touching the jar must therefore be an explicit `reobfJar`, followed only by copy/verify.

## Applicability
- Universal: Yes for FG 2.1 1.8.9 ports that run dev smoke before deploying.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED / BUILD_VERIFIED — proven by byte-scan (2 hits) immediately after a green boot on a
proven-mapped jar; corrected gate confirmed the redeploy at 0 hits twice.

## Evidence
- `refined storage porting project\PORTING\PORTING_STATUS.md` §`EXTERNAL STORAGE NPE FIX`: "SMOKING GUN for incident #3: byte-scan caught the PROVEN-mapped jar turning UNMAPPED (2 hits) immediately after `gradlew runServer` boot — FG 2.1 run tasks rewrite build/libs unmapped."
- `refined storage porting project\PORTING\STATE.md` §`## Session handoff` (`IRON PRE-DEPLOY GATE (4 reobf incidents)`): "(runServer AND runClient rewrite the jar unmapped)".
- `refined storage porting project\PORTING\PORTING_LOG.md` §Slice 5 failure modes: "REOBF INCIDENT #4: runClient rewrites build/libs UNMAPPED like runServer does — deploy gate caught it (2 hits); reobf-after-every-run rule holds."
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\HANDOFF.md` §`## Constraints / ritual`: "`runServer` repacks `build/libs`; after any smoke, `gradlew build --offline`, verify the jar …, then copy to Prism".

## Limitations
Observed with Gradle 2.7 / FG 2.1 dev tasks; behaviour may differ on other toolchain versions.

---

# BUILD-005 — `javap` "`func_` present" is insufficient; the correct gate is MCP-name ABSENCE

## Origin
- Original mod: Refined Storage (TREE B); corroborated by BuildCraft, extrautilities
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project\PORTING\PORTING_LOG.md`; `...\PORTING_STATUS.md`
- Relevant section: `REOBF INCIDENT #2`; `### Failure modes hit (for the record)`

## Problem
A jar was shipped UNMAPPED despite a `javap` check that "asserted `func_` PRESENCE on `BlockBase`" —
because overrides show `func_` even in unmapped jars. Result: client preInit
`NoSuchMethodError ItemBase.setCreativeTab` (`crash-2026-10-08_15.23.36`).

## Root Cause
Established: a mod class that *overrides* a vanilla method gets the SRG name in bytecode regardless of
whether the class's constant-pool references were remapped. So `func_` presence is not evidence of a
fully mapped jar.

## Incorrect Approaches
Checking `func_` presence only (done twice, once per tree/slice).

## Correct Solution
Gate on **MCP-name ABSENCE**: scan for `setCreativeTab`/`setHardness`/`setResistance`/`setLightLevel`/
`setStepSound` = 0 hits across probe classes, **plus** require the mapped call to be PRESENT
(`func_77637_a`). "a 0 without a present-mapped-call is rejected as inconclusive."

## Technical Explanation
Reobf maps *references* to MC members in the constant pool. Overridden declarations already carry
`func_` names by javac+reobf interaction, so they mask an otherwise unremapped jar. Only scanning for
unmapped reference names (e.g. `setCreativeTab`) exposes the failure.

## Applicability
- Universal: Yes — general reobf-verification principle for FG 2.1 1.8.9 mods.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1.
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED (crash) + BUILD_VERIFIED (corrected gate: `ItemBase` calls `func_77637_a`, 0 hits on
5 probe classes).

## Evidence
- `refined storage porting project\PORTING\PORTING_LOG.md` §`### Failure modes hit` (Slices 3+4a+4b): "My javap check was wrong: I asserted func_ PRESENCE on BlockBase, but overrides show func_ even in unmapped jars. Correct gate is MCP-name ABSENCE (setCreativeTab/setHardness/setResistance/setLightLevel/setStepSound = 0 hits)."
- `refined storage porting project\PORTING\PORTING_STATUS.md` §`## Completed` (`REOBF INCIDENT 2026-10-08`): "first-deployed jar (SHA 48A930D4) was NOT reobfuscated (32 unmapped setup calls incl. ItemBase/BlockBase.setCreativeTab → client preInit NoSuchMethodError, crash-2026-10-08_13.29.07)".
- Cross-mod corroboration: `extrautilities-1.8.9\PORTING_LOG.md` §M9: "Reobf `javap`: block/item vanilla overrides `func_*` (Forge-added methods keep dev names)"; `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md` §`## Reobfuscation Constraint` similarly flags Forge-added methods keeping dev names.

## Limitations
Defining the exact probe-class set matters; scanning a single class can still be inconclusive.

---

# BUILD-006 — False-clean verification: single byte-scan transient reads / `javap` failures score 0

## Origin
- Original mod: Refined Storage (TREE B)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project\PORTING\PORTING_STATUS.md`
- Relevant section: `REOBF INCIDENT #3`; `## In progress`

## Problem
Verification returned a false "clean": "a single byte-scan returned 0 on a file that provably contained
hits seconds later (transient read), and javap-failure/empty output also scores 0 hits via
Measure-Object." This masked an unmapped deploy.

## Root Cause
Established for the two mechanisms: (a) a transient/racy file read yields a spurious 0; (b) PowerShell
`Measure-Object` on empty/failed `javap` output counts 0 matches, which is indistinguishable from a
true-clean scan.

## Incorrect Approaches
- Trusting a single byte-scan.
- Treating a `javap` count of 0 (from failure/empty output) as "clean".

## Correct Solution
Scan TWICE (both must be 0) **plus** a `javap` that must show the mapped call PRESENT (`func_77637_a`);
"a 0 without a present-mapped-call is rejected as inconclusive."

## Technical Explanation
Combining an independent positive check (mapped call present) with a repeated negative check (MCP-name
absence twice) removes both the transient-read and the empty-output false-clean failure modes.

## Applicability
- Universal: The principle (never trust one scan; pair negative + positive evidence) is general. The
  specific PowerShell pitfall is Windows-specific.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1.
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED (masked unmapped deploy; subsequent two-scan gate confirmed 0 hits twice).

## Evidence
- `refined storage porting project\PORTING\PORTING_STATUS.md` §`REOBF INCIDENT #3`: "My verification gave FALSE CLEAN twice: a single byte-scan returned 0 on a file that provably contained hits seconds later (transient read), and javap-failure/empty output also scores 0 hits via Measure-Object."
- `_audit\_HARVEST_knowledge.md` line 2131: "False-clean verification repeated … 'a single byte-scan returned 0 on a file that provably contained hits seconds later (transient read), and javap-failure/empty output also scores 0 hits'".

## Limitations
No root cause is given in the docs for *why* the read was transient; only the symptom and the remedy.

---

# BUILD-007 — FG 2.1 does not reliably re-sync `src` → `build/sources`; delete stale build dirs first

## Origin
- Original mod: Refined Storage (TREE B)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project\PORTING\PORTING_LOG.md`
- Relevant section: `### Failure modes hit (for the record)` (Slices 1 and 2)

## Problem
Stale classes persisted across builds (`build/sources` not re-synced from `src`), producing builds that
did not reflect the current source.

## Root Cause
Established as toolchain behaviour: "FG 2.1 does not reliably re-sync src→build/sources".

## Incorrect Approaches
Relying on incremental `compileJava` after source edits.

## Correct Solution
"always delete `build/sources`+`build/classes` before `compileJava` (`build/tmp` preserved)." (Note:
delete the specific build subdirectories, not `gradlew clean` — see BUILD-008.)

## Technical Explanation
Deleting the compiled source mirror and classes forces a fresh compile from `src`; keeping `build/tmp`
preserves the expensive decompiled MC sources.

## Applicability
- Universal: Yes for FG 2.1 1.8.9 ports.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: No.

## Verification
BUILD_VERIFIED — repeated in PORTING_LOG failure-mode lists for Slice 1 and Slice 2 (and mirrored by
DartCraft's stale-packaging rule, BUILD-009).

## Evidence
- `refined storage porting project\PORTING\PORTING_LOG.md` §`### Failure modes hit (for the record)` (Slice 1): "FG 2.1 does not reliably re-sync src→build/sources: always delete build/sources+build/classes before compileJava (build/tmp preserved)."
- Same text repeated at §Slice 2 failure modes: "Always delete `build/sources`+`build/classes` before `compileJava` (FG 2.1 staleness)."
- `_audit\_HARVEST_knowledge.md` line 2092: "FG 2.1 does not reliably re-sync `src` → `build/sources`".

## Limitations
Specific to FG 2.1 incremental behaviour; deleting the wrong dirs (e.g. via `clean`) destroys MC sources.

---

# BUILD-008 — Clean-build discipline: never bare `gradlew clean` (it destroys reusable decompiled MC sources)

## Origin
- Original mod: ActuallyAdditions (contract shared by Thermal Expansion, BuildCraft, IC2 Classic, Friendly Chests, AE1)
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `actually additions\PORTING\STATE.md`; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\STATE.md`; `Friendly-Chests-1.8.9\docs\PORT_STATUS.md`
- Relevant section: `## Environment reminders (never re-learn these)`; `## Constraints / ritual`; `## Build status` (house rule)

## Problem
A bare `gradlew clean` (and `setupDecompWorkspace`) destroys the reusable decompiled Minecraft sources
under `build/tmp/recompileMc`, forcing an expensive re-decompile and requiring network/setup.

## Root Cause
Established: `clean` wipes the generated/decompiled MC workspace; offline builds depend on those
sources already being present.

## Incorrect Approaches
Running `gradlew clean` to force a rebuild (many ports forbid it).

## Correct Solution
Never `gradlew clean`. Instead delete only the stale output subdirectories (`build/classes`,
`build/libs`, `build/resources`, or `build/sources`+`build/classes`) before rebuilding. Friendly
Chests states the house rule: "never run bare `clean` (would nuke `build/tmp/recompileMc` decompiled
sources); build with `$env:JAVA_HOME = "<jdk8>"; .\gradlew.bat build --offline`."

## Technical Explanation
Rebuilding only the mod's class/resource outputs is sufficient to defeat FG 2.1 staleness while keeping
`build/tmp/recompileMc` (and the asset cache) intact for offline operation.

## Applicability
- Universal: Yes — the rule is stated independently by many ports.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: No.

## Verification
VERIFIED (as an environment rule) — repeated documented rule; the alternative (deleting specific build
subdirs) is what the reobf-fix workflows actually use.

## Evidence
- `actually additions\PORTING\STATE.md` §`## Environment reminders`: "**Never** `gradlew clean` (destroys reusable Mc sources). Delete `build/classes|libs|resources` only."
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\STATE.md` §`## Constraints` table: "Never run | `runClient`, `setupDecompWorkspace`, `gradlew clean`"; `...\PORTING\HANDOFF.md` §`## Constraints / ritual`: "Never `runClient`, `setupDecompWorkspace`, or `gradlew clean`."
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\PORT_PLAN.md`: "No `gradlew clean`; generated sources are preserved."
- `Friendly-Chests-1.8.9\docs\PORT_STATUS.md` §`## Next action`: "never run bare `clean` (would nuke `build/tmp/recompileMc` decompiled sources)".
- `_audit\ae1-189.md` §Tools quote: "never `gradlew clean`, `runClient`, `setupDecompWorkspace`."

## Limitations
Ports that need a full re-decompile (fresh machine) may accept an online `setupDecompWorkspace` once
(Friendly Chests ran `setupDecompWorkspace --offline` successfully, BUILD_VERIFIED).

---

# BUILD-009 — Stale incremental packaging ships a jar missing assets; `clean build` + `jar tf` verification

## Origin
- Original mod: DartCraft (1.5.2 → 1.8.9)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `DartCraft-1.8.9\docs\HANDOFF.md`; `DartCraft-1.8.9\docs\PORTING_STATUS.md`
- Relevant section: `## 3. Rules for the next agent` item 7; `## Known problems` (stale jar bullet)

## Problem
Assets existed in `src` and `build/resources` but were missing from `build/libs` — "**Incremental
gradle packaging can ship a STALE jar** (processResources UP-TO-DATE + reobf repack)". This produced
missingno items/blocks that looked like a model binding bug.

## Root Cause
Established: `processResources` reports UP-TO-DATE while the reobf step repacks the jar, so new
resources never land in the shipped jar.

## Incorrect Approaches
Blaming model bindings for missing assets without inspecting the jar contents; trusting incremental
packaging.

## Correct Solution
"ALWAYS `clean build` … and confirm with `jar tf build\libs\*.jar | Select-String <asset>` before
deploying or blaming bindings." (Workaround for the reobf-side variant: an explicit reobf pass, BUILD-002.)

## Technical Explanation
Forcing `clean build` regenerates resources from source; the `jar tf` grep confirms the assets are
actually in the artifact before debugging rendering.

## Applicability
- Universal: Yes — same class as the extrautilities "stale incremental jar shipping missing assets".
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED (missingno in client) + BUILD_VERIFIED (clean build; assets verified in jar by `jar tf` grep).

## Evidence
- `DartCraft-1.8.9\docs\HANDOFF.md` §`## 3. Rules for the next agent` item 7: "Asset changes: ALWAYS `clean build` (incremental `processResources`/reobf can ship a stale jar) and confirm with `jar tf build\libs\*.jar | Select-String <asset>`".
- `DartCraft-1.8.9\docs\PORTING_STATUS.md`: "Incremental gradle packaging can ship a STALE jar (processResources UP-TO-DATE + reobf repack): assets existed in `src` and `build/resources` but were missing from `build/libs`."
- `DartCraft-1.8.9\docs\PORTING_LOG.md` §M08 machine render fix: "forceInfuser block/item models + infuserModel.png exist in src AND build/resources but were ABSENT from build/libs jar … Fix: clean build."
- `_audit\_HARVEST_knowledge.md` line 918 (DartCraft): "Stale incremental jar shipping missing assets".

## Limitations
No root cause beyond "processResources UP-TO-DATE + reobf repack"; the exact Gradle task graph is not
detailed.

---

# BUILD-010 — Reobfuscation does not remap inherited MC calls whose `invokevirtual` owner is the mod class

## Origin
- Original mod: BuildCraft (3.7.4, 1.5.2 → 1.8.9); same class of bug in AE1 (`getWorld` → `func_145831_w` `AbstractMethodError`)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md`
- Relevant section: `## Reobfuscation Constraint (found in slice 1 client test)`

## Problem
`ItemBuildCraft.setCreativeTab` call caused `NoSuchMethodError` at load: code inside a mod class that
`extends net.minecraft...` calling an inherited MC method directly produced an `invokevirtual` whose
owner is the mod class; reobf leaves that method name MCP, while runtime `Item` uses the SRG name.

## Root Cause
Established: "ForgeGradle's reobfuscation does not remap that call because the owner is not a
Minecraft class."

## Incorrect Approaches
Calling inherited MC methods directly on `this` inside mod subclasses; assuming `reobfJar` success means
all inherited calls were remapped.

## Correct Solution
"call inherited Minecraft methods through `super` or a Minecraft-typed reference, and verify every
production jar with `javap`." Workaround note: AE1's interface re-declaring a vanilla-inherited method
(`getWorld` → `func_145831_w`) threw `AbstractMethodError` in production while dev-jar smokes could not
catch it — the fix was to avoid the re-declaration / route through the correct owner.

## Technical Explanation
Reobf remaps references whose owner is an MC class. `invokevirtual` emitted with the mod class as owner
is out of scope for the remapper, so the name stays MCP and mismatches the SRG runtime.

## Applicability
- Universal: Yes — general ForgeGradle 2.1 reobf limitation.
- Minecraft-version-specific: 1.8.9 (SRG naming).
- Forge-version-specific: ForgeGradle 2.1.
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED (client crash `NoSuchMethodError ItemBuildCraft.setCreativeTab`; AE1 `AbstractMethodError`) + BUILD_VERIFIED (fixed jar `javap` shows `super.setCreativeTab` → `Item.func_77637_a(CreativeTabs)`).

## Evidence
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md` §`## Reobfuscation Constraint (found in slice 1 client test)`: "javac may emit an `invokevirtual` whose owner is the mod class `Foo`. ForgeGradle's reobfuscation does not remap that call because the owner is not a Minecraft class. The method name remains MCP … causing `NoSuchMethodError` at load"; verified table `super.setCreativeTab(tab)` → `Item.func_77637_a(CreativeTabs)Item`.
- `_audit\_HARVEST_knowledge.md` line 152 (AE1): "**Reobf trap**: an interface re-declaring a vanilla-inherited method (`getWorld` → `func_145831_w`) throws `AbstractMethodError` in the production jar; dev-jar smokes cannot catch it."
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\OTHER?`/`evidence/client_crash_analysis.txt` cited in `_audit\buildcraft.md` §F.2.

## Limitations
Forge-added methods (absent from the MCP CSV) legitimately keep dev names — not a defect (BuildCraft
notes `onItemUseFirst`/`doesSneakBypassUse` unchanged by design).

---

# BUILD-011 — Deploy-before-smoke ordering + hash-match + no Gradle between verify and copy

## Origin
- Original mod: Baubles / Refined Storage / Thermal Expansion / IC2 Classic / DartCraft / ActuallyAdditions (shared ritual)
- Original Minecraft version: 1.12.2 / 1.11.2 / 1.10.2 / 1.5.2 / 1.7.10 / 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `baubles\Baubles 1.8.9\PORTING_LOG.md`; `refined storage porting project\PORTING\STATE.md`; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\HANDOFF.md`; `ic2 classic\HANDOFF.md`
- Relevant section: `## M1/M2 deployment notes`; `## Session handoff`; `## Constraints / ritual`; top blockquote (`DEPLOY RITUAL`)

## Problem
Because Gradle run tasks repack/rewrite `build/libs` (BUILD-003/004), copying to Prism after a smoke can
ship a different (stale/MIXED/unmapped) jar than the one verified.

## Root Cause
Established: `runServer`/`runClient` repack the output jar; the verify and the copy must act on the same
artifact.

## Incorrect Approaches
Copy-after-smoke; running any Gradle task between verifying the hash and copying to Prism; deploying
without recording/verifying the hash on both sides.

## Correct Solution (the recurring ritual)
Build → verify artifact (size/hash/`javap`/contents) → record hash → **copy to Prism with NO Gradle
task in between** → verify the Prism copy hash equals the source hash → smoke LAST (never re-copy after
smoke). Baubles: "SHA256 computed before and after copy to Prism, with 'no Gradle op between verification
and deployment', repeated every deploy." IC2: "build → wide two-direction javap → record hash → DEPLOY
with NO gradle between verify and copy → verify Prism copy → smoke LAST."

## Technical Explanation
Treating the verified jar as immutable between verify and copy guarantees the deployed artifact is the
one that passed reobf and asset checks; smoke (a Gradle run) is moved to last so any repack happens
after the authoritative copy.

## Applicability
- Universal: Yes — the single most repeated deployment discipline across the audit set.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: No.

## Verification
VERIFIED / RUNTIME_VERIFIED — applied every deploy; hashes recorded and Prism copies confirmed; the
ordering itself is a proven response to the repack incidents.

## Evidence
- `baubles\Baubles 1.8.9\PORTING_LOG.md` §`M1 deployment` / `M2 deployment`: "Prism copy hash identical. No Gradle op between verification and deployment."
- `refined storage porting project\PORTING\STATE.md` §`## Session handoff`: "deploy with NO gradle task in between, scan Prism twice."
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\HANDOFF.md` §`## Constraints / ritual`: "No Gradle run between verification and deployment."
- `ic2 classic\HANDOFF.md` top blockquote: "DEPLOY with NO gradle between verify and copy → verify Prism copy → smoke LAST".
- `DartCraft-1.8.9\docs\HANDOFF.md` §`## 3` item 5: "NEVER copy `build/libs` to Prism after `runServer` … build → hash → copy with no gradle between → verify → smoke LAST".
- `_audit\_HARVEST_knowledge.md` lines 282–283 (Baubles): two-direction javap + SHA256 before/after copy.

## Limitations
Requires the run tasks and the deploy to share the same `build/libs` output; ports that forbid smoke
entirely (per-milestone budgets) still follow the no-Gradle-between rule.

---

# BUILD-012 — Offline dependency resolution: `file://` local Maven mirror + `--offline` (dead/http hosts; Gradle 2.7 cache metadata)

## Origin
- Original mod: Mekanism (1.7.10 → 1.8.9); reused by LP/BC/AE1 forks via `local-maven/`
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `mekanism\PORTING\PORTING_LOG.md`; `mekanism\PORTING\BUILD_AND_DEPLOY.md`
- Relevant section: `## BUILD-1 — offline dependency mirror`

## Problem
`deobfCompile` dependencies resolved from live hosts (`maven.amadornes.com`, `dvs1.progwml6.com`);
"those hosts are dead/http-only; Gradle 2.7 offline couldn't use the existing cache metadata (written
by a newer Gradle)."

## Root Cause
Established: the dependency repositories are dead or http-only; the local Gradle cache metadata was
written by a newer Gradle and is not usable by the Gradle 2.7 wrapper in `--offline` mode.

## Incorrect Approaches
Attempting to use the existing (newer-Gradle) cache directly; relying on the dead/modern repositories.

## Correct Solution
Add a `file://` Maven repository `PORTING/localrepo` (containing MCMultiPart 1.0.9_47 and JEI
2.28.18.186, pom+jar) as the FIRST repository in `build.gradle`, and build with `--offline`. Reused
concept `local-maven/` mirror in the LP/AE1 ports.

## Technical Explanation
A local `file://` Maven repo satisfies `deobfCompile` resolution from disk, bypassing the dead network
hosts and the incompatible cache metadata; keeps the build reproducible offline.

## Applicability
- Universal: Yes — offline 1.8.9 builds on this machine.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1 / Gradle 2.7.
- Mod-specific: Partly — the specific artifacts (MCMultiPart, JEI) are Mekanism's dependencies.

## Verification
BUILD_VERIFIED — "`gradlew compileJava --offline` resolves and compiles"; BUILD_AND_DEPLOY confirms
"`--offline` against the local Gradle cache + `..\PORTING\localrepo`".

## Evidence
- `mekanism\PORTING\PORTING_LOG.md` §`## BUILD-1 — offline dependency mirror`: "added a `file://` maven repo `PORTING/localrepo` containing MCMultiPart 1.0.9_47 and JEI 2.28.18.186 (pom+jar), added as the first repository"; "Test: `gradlew compileJava --offline` resolves and compiles."
- `mekanism\PORTING\BUILD_AND_DEPLOY.md` §`## Environment`: "Builds run `--offline` against the local Gradle cache + `..\PORTING\localrepo`."
- `_audit\_HARVEST_knowledge.md` line 1549: "Reuse `local-maven/` mirror for offline builds".

## Limitations
Artifact-specific; a different project needs its own mirror entries. `deobfCompile` offline resolution
was flagged as a residual risk for M12 in DartCraft (`_audit\_HARVEST_knowledge.md` line 947).

---

# BUILD-013 — ForgeGradle 2.1 `api` source set isolation (cannot see `src/main/java`; output not runtime/shipped)

## Origin
- Original mod: Mekanism
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `mekanism\PORTING\PORTING_LOG.md`
- Relevant section: `## BUILD-3 — cofh API source-set / runtime packaging`

## Problem
Two-sided: (1) FG 2.1's `api` source set compiles against MC only and cannot see `src/main/java`, so
`buildcraft.api.robots.EntityRobotBase` failed to compile (`package cofh.api.energy does not exist`);
(2) if the cofh API is moved into `api`, its output is not on the runtime classpath and not in the jar →
dedicated server `ClassNotFoundException: cofh.api.energy.IEnergyHandler` (the base tile interfaces
extend it unconditionally).

## Root Cause
Established from FG bytecode: `api.compileClasspath = apiCompile + forgeGradleMc + forgeGradleMcDeps +
provided`; `main.compileClasspath = main.compileClasspath + api.output`; run tasks use
`configurations.runtime`. So `api` output (a) cannot resolve `main` classes and (b) is not
runtime/shipped. Verified the built jar contained 0 `cofh/*` classes.

## Incorrect Approaches
Putting the cofh API in `src/main/java` (breaks the `api` compile against MC-only) or moving it into the
`api` source set (not shipped / not on runtime classpath).

## Correct Solution
New dedicated source set `cofhapi` (`src/cofh/java`) visible to both `api` and `main` compile
classpaths and added to `main.runtimeClasspath`, packed into `jar`:
```
sourceSets { cofhapi { java { srcDir 'src/cofh/java' } } }
sourceSets.api.compileClasspath  += sourceSets.cofhapi.output
sourceSets.main.compileClasspath += sourceSets.cofhapi.output
sourceSets.main.runtimeClasspath += sourceSets.cofhapi.output
jar.from sourceSets.cofhapi.output
```
(Workaround nature: this reproduces upstream's `src/main/java` copy without breaking the `api` set.)

## Technical Explanation
Placing the API in an independent source set lets both consumers see it at compile time while
`main.runtimeClasspath` + `jar.from` ensure it is present at runtime and reobfuscated/shipped like
upstream code.

## Applicability
- Universal: Yes for FG 2.1 mods that shade a shared API (`cofh.api.*`) required at runtime.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: ForgeGradle 2.1.
- Mod-specific: The exact `cofh.api.energy` dependency is Mekanism's; the technique is general.

## Verification
BUILD_VERIFIED + RUNTIME_VERIFIED — dedicated server "loads past all `TileEntity*`/`IEnergyWrapper`
loads (no `NoClassDefFoundError`)".

## Evidence
- `mekanism\PORTING\PORTING_LOG.md` §`## BUILD-3 — cofh API source-set / runtime packaging`: full problem/root-cause/implementation as above; "Verified the built jar contained **0** `cofh/*` classes."
- `_audit\_HARVEST_knowledge.md` line 1626: "ForgeGradle 2.1 `api` source set cannot see `src/main/java` and its output is not on runtime classpath / not in jar."

## Limitations
The exact classpath variable names reflect FG 2.1.3; other FG versions differ. Refined Storage TREE A
instead embedded RF via `cofh/api` in `src/main/java` and reported a classpath collision worry later
judged unfounded (see Open Questions).

---

# BUILD-014 — UTF-8 source encoding (javac defaulted to Cp1252 → unmappable-character errors)

## Origin
- Original mod: Mekanism
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9
- Source document: `mekanism\PORTING\PORTING_LOG.md`
- Relevant section: `## BUILD-2 — UTF-8 source encoding`

## Problem
`CTM.java` contains UTF-8 box-drawing characters; javac defaulted to Cp1252 and emitted
`error: unmappable character for encoding Cp1252` (95×), making the log noisy.

## Root Cause
Established: javac's platform-default charset on this Windows machine is Cp1252.

## Incorrect Approaches
None documented.

## Correct Solution
Set `tasks.withType(JavaCompile) { options.encoding = 'UTF-8' }`.

## Technical Explanation
Explicit `-encoding UTF-8` makes javac read the source bytes as UTF-8 regardless of the platform
default.

## Applicability
- Universal: Yes on Windows/other non-UTF-8 default locales.
- Minecraft-version-specific: No.
- Forge-version-specific: No.
- Mod-specific: No (any source with non-ASCII literals).

## Verification
BUILD_VERIFIED — "build log clean; `CTM.class` produced."

## Evidence
- `mekanism\PORTING\PORTING_LOG.md` §`## BUILD-2 — UTF-8 source encoding`: "**Problem**: `error: unmappable character for encoding Cp1252` (95×) … **Implementation**: `tasks.withType(JavaCompile) { options.encoding = 'UTF-8' }`."
- `_audit\_HARVEST_knowledge.md`: "BUILD-2 'UTF-8 source encoding': `options.encoding = 'UTF-8'`."

## Limitations
None noted.

---

# BUILD-015 — No annotation processor on Gradle 2.7; CleanMix rejects classic refmaps → SRG-direct refmap-less mixins

## Origin
- Original mod: Offhand backport (1.9 mechanic → 1.8.9 via Mixin)
- Original Minecraft version: 1.9 (feature source)
- Target Minecraft version: 1.8.9
- Source document: `offhand\build.gradle`; `offhand\PORTING_LOG.md`; `offhand\DEPENDENCIES.md`
- Relevant section: `build.gradle` comment lines 14–21; `## M2 — Offhand slot + persistence` (Failure 2)

## Problem
The Mixin refmap route failed: (1) the MixinBooter jar has runtime + annotations but no compile-time
annotation processor (`tools/obfuscation` absent), so no refmap was generated; (2) the hand-written
classic owner-keyed refmap was rejected by CleanMix 0.7.2 at boot: `Invalid REFMAP JSON in
mixins.offhand.refmap.json: Expected a string but was BEGIN_OBJECT`.

## Root Cause
Established: "No annotation processor on Gradle 2.7, and CleanMix 0.7.2 rejects classic-format
refmaps"; CleanMix uses a mixin-keyed refmap format (`mappings: {mixin/path: {...}}`), proven by
extracting its own jar's refmap.

## Incorrect Approaches
- Hand-writing a `mixins.offhand.refmap.json` in the classic owner-keyed format.
- `@Shadow` declarations expecting a refmap entry (without a working refmap, `@Shadow` fails).

## Correct Solution
"refmap deleted entirely; mixin is now SRG-direct + refmap-less — `@Inject method="func_..."` strings,
`@Accessor("field_70458_d", remap=false)` instead of `@Shadow`, `remap=false` everywhere." (Workaround,
documented as such, driven by the CleanMix format mismatch.)

## Technical Explanation
SRG strings need no lookup (pass-through); reobf leaves annotation strings untouched (`javap -v`
proven); code references are SRG via reobf (`javap` proven). So remap=false + explicit SRG ids removes
the refmap requirement.

## Applicability
- Universal: Yes for Mixin-on-FG-2.1/Gradle-2.7 1.8.9 projects (no annotation processor).
- Minecraft-version-specific: 1.8.9 (SRG namespace).
- Forge-version-specific: ForgeGradle 2.1 + Gradle 2.7 + MixinBooter/CleanMix 0.7.2.
- Mod-specific: The exact SRG target names are Offhand/framework-specific.

## Verification
RUNTIME_VERIFIED — rebuilt jar with no refmap in jar, all 6 SRG strings present; boot log
`Preparing mixins.offhand.json (1)` with NO refmap error and `APPLY ... -> InventoryPlayer`.

## Evidence
- `offhand\build.gradle` lines 14–21: "Mixin annotations come from libs/mixinbooter-11.17.jar … No annotation processor on Gradle 2.7, and CleanMix 0.7.2 rejects classic-format refmaps (proven at boot: 'Invalid REFMAP JSON ... Expected a string but was BEGIN_OBJECT'), so mixins are SRG-direct and refmap-less with remap=false: reobf converts vanilla code refs to SRG (verified via javap), annotation strings survive reobf untouched (verified via javap -v)."
- `offhand\PORTING_LOG.md` §`## M2` Failure 2: "CleanMix 0.7.2 does NOT accept the classic owner-keyed refmap format … STRUCTURAL fix: refmap deleted entirely; mixin is now SRG-direct + refmap-less".
- `offhand\DEPENDENCIES.md` lines 5–9 (MixinBooter 11.17 runtime-only; JDK8/Gradle2.7/FG2.1/stable_22 offline).

## Limitations
Tied to CleanMix 0.7.2's refmap format; a newer Mixin/CleanMix may accept classic refmaps or supply an
annotation processor. Mixin itself is not part of the vanilla Forge build recipe.

---

# BUILD-016 — Jar SHA256 evidence and deploy receipts (both-sides hash match)

## Origin
- Original mod: Mekanism / Refined Storage / baubles / Thermal Expansion / extrautilities (all)
- Original Minecraft version: varied
- Target Minecraft version: 1.8.9
- Source document: `mekanism\PORTING\BUILD_AND_DEPLOY.md`; `refined storage porting project\PORTING\STATE.md`; `baubles\Baubles 1.8.9\PORTING_LOG.md`
- Relevant section: `### Deploy receipt (latest)`; `## Slices 3+4a+4b evidence`; `## M1 deployment`

## Problem
Without a recorded artifact hash, a "still broken" report may be about a stale jar, and a deployed
artifact cannot be tied to a verified build (the Refined Storage drive-disk investigation stalled on
exactly this).

## Root Cause
Established (workflow): Gradle run tasks repack the jar and multiple builds supersede each other, so
jar identity must be pinned by hash at both ends.

## Incorrect Approaches
Recording only a truncated build hash; listing superseded hashes without marking the current one
(Refined Storage headers, Mekanism "Deploy receipt" previous-pass hashes); treating a user report as
current without confirming the deployed size/hash.

## Correct Solution
Record the full SHA-256 of the built jar and the Prism copy, assert equality, and (for doubtful reports)
confirm the deployed size/hash before diagnosing. Mekanism lists a table of SHA-256 per shippable jar
and keeps the superseded list explicit; Refined Storage records full SHA-256 per slice and flags
"treat 'still broken' reports as possibly stale-jar until the 1,572,134 size is confirmed".

## Technical Explanation
A cryptographic hash uniquely identifies the deployed bytes, so a stale/mixed/unmapped jar can be
detected and reports can be falsified/confirmed against a known artifact.

## Applicability
- Universal: Yes.
- Minecraft-version-specific: No.
- Forge-version-specific: No.
- Mod-specific: No.

## Verification
VERIFIED — hashes recorded and Prism copies confirmed across every audited port (e.g. baubles
`SHA256 … Prism copy hash identical`; Mekanism deploy-receipt table).

## Evidence
- `mekanism\PORTING\BUILD_AND_DEPLOY.md` §`### Deploy receipt (latest)`: SHA-256 table for the three jars; "(Previous passes, superseded: `C35DDA2B…` → …)".
- `refined storage porting project\PORTING\STATE.md` §`## Slices 3+4a+4b evidence`: "Jar SHA256: 91A7EC4E… (1,572,134 bytes; evidence …/slice3-4ab-jar.sha256)".
- `refined storage porting project\PORTING\PORTING_STATUS.md` §`DRIVE DISKS STILL UNCONFIRMED`: "treat 'still broken' reports as possibly stale-jar until the 1,572,134 size is confirmed".
- `baubles\Baubles 1.8.9\PORTING_LOG.md` §`### M1 deployment`: "Verified jar SHA256 … Copied to Prism … Prism copy hash identical."

## Limitations
Hash evidence proves artifact identity, not correctness; it does not substitute for runtime testing.

---

# BUILD-017 — Dev-environment log noise is expected and must be classified, not treated as build failures

## Origin
- Original mod: JEI (1.10.2 → 1.8.9); corroborated by IC2 Classic, BuildCraft, ActuallyAdditions, Thermal Expansion
- Original Minecraft version: 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `JEI\PORTING\PORTING_LOG.md`; `JEI\PORTING\STATE.md`; `ic2 classic\HANDOFF.md`; `BuildCraft porting\BuildCraft-1.8.9\PORTING\FINAL_REPORT.md`
- Relevant section: `## Known bugs` item 10/11; `## 2` (smoke notes); `## 8. Known issues`

## Problem
1.8.9 ForgeGradle dev runs emit recurring noise: `The binary patch set is missing…`, `FML appears to be
missing any signature data…`, `Error processing element TerminalConsole: CLASS_NOT_FOUND`, `Unable to
locate appender Console…`, an AWT-EventQueue exception on shutdown, and the Forge offline version-check
`JsonSyntaxException`. These recur in all 1.8.9 dev runs and are not mod defects.

## Root Cause
Established (by observation): FML dev-environment binary-patch/signature and console-appender setup, plus
the offline Forge version check, produce these logs in every 1.8.9 FG dev run.

## Incorrect Approaches
Treating these lines as failures in smoke/log audits (early smoke FAILs were traced to exit-code/log
checks; harness noise had to be excluded by prefix).

## Correct Solution
Whitelist/exclude the known dev-env noise in the smoke harness ("whitelists dev-env noise"); audit only
for unexplained errors. IC2: "dev-env lines (binary patches/signature) are noise". BuildCraft:
"FML binary-patch ERROR lines in the dev log are 'harmless and unrelated to the mod'".

## Technical Explanation
The signatures/patch set and the terminal console-appender are environment-only; the offline version
check fails because there is no network. None reflect the mod's code.

## Applicability
- Universal: Yes for the 1.8.9 Offline ForgeGradle dev environment.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318 / early Forge 1.8.9.
- Mod-specific: No.

## Verification
VERIFIED (as classified noise) — "These recur in all 1.8.9 ForgeGradle dev runs (also present in Phase 0
`runServer.log`/`runClient.log`)". Smoke harnesses explicitly whitelist them.

## Evidence
- `JEI\PORTING\PORTING_LOG.md` §`## Known bugs` items 10–11: the exact noise lines; "These recur in all 1.8.9 ForgeGradle dev runs".
- `ic2 classic\HANDOFF.md` §`## 2`: "dev-env lines (binary patches/signature) are noise."
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\FINAL_REPORT.md` §`## 8. Known issues`: "FML binary-patch ERROR lines in the dev log are 'harmless and unrelated to the mod'."
- `_audit\_HARVEST_knowledge.md` line 151 (AE1): "Offline Forge version-check `JsonSyntaxException` is expected noise, excluded from log audits."

## Limitations
Exact noise strings may vary by Forge build; only whitelist the specific known lines, not all errors.

---

# BUILD-018 — Access-transformer re-derivation when MCP mappings change (snapshot → `stable_22`)

## Origin
- Original mod: JEI (1.10.2 → 1.8.9)
- Original Minecraft version: 1.10.2
- Target Minecraft version: 1.8.9
- Source document: `JEI\PORTING\STATE.md`
- Relevant section: `## Gates passed` Phase 2; `API_DELTA.md` section B

## Problem
The source AT (access transformer) was written against `snapshot_20161111`; the target uses `stable_22`.
MCP mapping changes move SRG ids, so the AT entries must be re-derived or `@ObjectHolder`/AT access
fails.

## Root Cause
Established: AT entries reference SRG names that changed between mapping sets; `RenderItem.renderModel`
also moved packages (`renderer` → `renderer.entity`).

## Incorrect Approaches
Reusing the source AT verbatim (would reference stale SRG ids / wrong class).

## Correct Solution
Re-derive the AT mechanically: "AT re-derived (4 entries verbatim, 2 RenderItem entries repathed to
renderer/entity, SRG confirmed via joined.srg)". Key facts recorded: only 2 of 6 documented AT method
entries change class; 4 field entries verbatim.

## Technical Explanation
`joined.srg` maps the stable_22 names; re-checking each AT member against it produces correct SRG
targets for the target mapping set.

## Applicability
- Universal: Yes whenever a source AT is ported to a different MCP mapping set.
- Minecraft-version-specific: 1.8.9 (`stable_22`).
- Forge-version-specific: No (mapping-set-specific).
- Mod-specific: The specific entries are JEI's.

## Verification
BUILD_VERIFIED — AT re-derived and "SRG confirmed via joined.srg" before the compile gate.

## Evidence
- `JEI\PORTING\STATE.md` §`## Gates passed` Phase 2: "AT re-derived (4 entries verbatim, 2 RenderItem entries repathed to renderer/entity, SRG confirmed via joined.srg)".
- `JEI\PORTING\STATE.md` §`## Remaining / not done` / `API_DELTA.md` §B: "Only 2 of 6 documented AT method entries change class (`renderer/entity`); 4 field entries verbatim".
- `JEI\PORTING\ASSUMPTIONS.md` item 7: "Target mappings stable_22 … SRG re-derivation of the AT is required."

## Limitations
Applies to mods shipping an AT; mods without an AT do not need this step.

---

# BUILD-019 — Deploy-target path/instance discipline (wrong folder / wrong Prism instance)

## Origin
- Original mod: ActuallyAdditions (wrong `modsmods` folder); DartCraft (wrong Prism instance)
- Original Minecraft version: 1.11.2 / 1.5.2
- Target Minecraft version: 1.8.9
- Source document: `actually additions\PORTING\PORTING_LOG.md`; `DartCraft-1.8.9\docs\HANDOFF.md`; `actually additions\PORTING\STATE.md`
- Relevant section: `## SLICE 1`; `## 2. Repository layout & toolchain`; `## Environment reminders`

## Problem
AA deployed into a literal `modsmods` folder that Prism never loads: "the `modsmods` copy was my error —
that folder came from the literal path in the first brief and Prism never loads it; deleted in 1b."
DartCraft warns some Prism instances are different and must not be used for deploys.

## Root Cause
Established: a literal folder name from a brief was used without checking Prism's actual mods path; and
multiple same-name Prism instances exist (DartCraft `1.8.9`, `1.8.9(1)`, `1.8.9(2)`, `1.8.9(3)`).

## Incorrect Approaches
Trusting a brief's literal path; assuming any similarly-named instance is the test instance.

## Correct Solution
Use the single, verified deploy target per port (e.g. AA: `...\PrismLauncher\instances\1.8.9(1)\minecraft\mods
-- the ONLY deploy target`; DartCraft: `...\instances\1.8.9(2)\minecraft\mods`, and "Do NOT use
`1.8.9`, `1.8.9(1)`, or `1.8.9(3)`"). Verify the Prism copy hash after deployment.

## Technical Explanation
Prism loads mods only from the instance's `minecraft/mods` directory; a misnamed sibling folder is
never scanned, so the mod appears absent with no error.

## Applicability
- Universal: Yes (deployment hygiene).
- Minecraft-version-specific: No.
- Forge-version-specific: No.
- Mod-specific: The exact instance names are per-port.

## Verification
RUNTIME_VERIFIED (mod appeared absent because Prism never loaded `modsmods`) and corrected by using the
verified target.

## Evidence
- `actually additions\PORTING\PORTING_LOG.md` §`## SLICE 1 …`: "the `modsmods` copy was my error — that folder came from the literal path in the first brief and Prism never loads it; deleted in 1b".
- `DartCraft-1.8.9\docs\HANDOFF.md` §`## 2`: "the `(2)` is part of the folder name … Earlier instances (`1.8.9`, `1.8.9(1)`, `1.8.9(3)`) are DIFFERENT instances — never deploy there."
- `actually additions\PORTING\STATE.md` §`## Environment reminders`: "Deploy target: … instances\1.8.9(1)\minecraft\mods -- the ONLY deploy target."

## Limitations
Instance names are environment-specific; the general rule is "verify the exact mods path".

---

# BUILD-020 — Stale deployed jar / deployed-artifact identity uncertainty

## Origin
- Original mod: Thermal Expansion (1.5.2 → 1.8.9); Refined Storage TREE B
- Original Minecraft version: 1.5.2 / 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\PORTING_LOG.md`; `refined storage porting project\PORTING\PORTING_STATUS.md`
- Relevant section: Thermal Exp `## Copy B` repeated mistakes ("Stale deploy recurred"); RS `## In progress`

## Problem
A stale jar was deployed ("the deployed jar was stale (my fault)"; "stale incremental build shipped old
diag (my fault)"), and in Refined Storage the user "never confirmed testing the deployed jar — no
RS-DIAG lines ever received, so treat 'still broken' reports as possibly stale-jar".

## Root Cause
Established (workflow): a build/deploy mismatch (repack or missed re-copy) ships a jar that is not the
one just verified; without hash/size confirmation a subsequent report cannot be trusted.

## Incorrect Approaches
Diagnosing a "still broken" report as a code bug without first confirming the deployed jar identity
(this wasted a diagnostic round in Refined Storage).

## Correct Solution
Re-deploy the freshly verified jar; require the user to confirm the deployed size/hash (RS: confirm the
`1,572,134` size) before treating a report as current. Prevent it via the deploy-before-smoke ritual
(BUILD-011) and hash receipts (BUILD-016).

## Technical Explanation
Because run tasks repack output and multiple builds supersede each other, deployed bytes cannot be
assumed to match the last verified build; confirmation collapses the ambiguity.

## Applicability
- Universal: Yes.
- Minecraft-version-specific: No.
- Forge-version-specific: ForgeGradle 2.1 (repack behaviour aggravates it).
- Mod-specific: No.

## Verification
RUNTIME_VERIFIED (a user "still broken" report traced to a stale deploy) / UNVERIFIED for the specific
RS drive-disk visibility question (never confirmed).

## Evidence
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\PORTING_LOG.md` §`## Copy B` repeated mistakes: "Stale deploy recurred: 'the deployed jar was stale (my fault)' (Session 14 round 4) and 'stale incremental build shipped old diag (my fault)' (Session 10 round 13)."
- `refined storage porting project\PORTING\PORTING_STATUS.md` §`DRIVE DISKS STILL UNCONFIRMED`: "(a) user never confirmed testing the deployed jar — no RS-DIAG lines ever received, so treat 'still broken' reports as possibly stale-jar until the 1,572,134 size is confirmed".
- `_audit\_HARVEST_knowledge.md` lines 2159, 2373.

## Limitations
Cannot be fully closed without user confirmation; the docs leave the RS drive-disk question open.

---

# BUILD-021 — Windows/PowerShell toolchain-scripting pitfalls (case-insensitive compares, substring replaces, Copy-Item, dead interpreters)

## Origin
- Original mod: Refined Storage (TREE A + B); corroborated by Thermal Expansion, DartCraft, ActuallyAdditions
- Original Minecraft version: 1.9.4 / 1.11.2
- Target Minecraft version: 1.8.9
- Source document: `refined storage porting project\PORTING\PORTING_LOG.md`; `refined storage\refined storage 1.8.9\PORTING_LOG.md`; Thermal Expansion PORTING_LOG
- Relevant section: `### Failure modes hit (for the record)` (Slice 1/Slice 5); `## M05 fix — missing gui textures`

## Problem
Several build/asset operations failed because of shell semantics:
- PowerShell `-eq` is case-insensitive (missed case-only edits; use `-cne`).
- `String.Replace` substring collisions (e.g. `Items.QUARTZ` inside `RSItems.QUARTZ_ENRICHED_IRON`).
- Broad `world.`→`worldObj.` sweep broke `net.minecraft.world.World` imports (28 files).
- `Select-String -LiteralPath` rejects wildcards.
- Multi-source `Copy-Item` to a non-existent directory silently misplaces files ("the first PNG landed
  AS a file named `gui`").
- PowerShell `$dst=\"...\"` quoting broke `Copy-Item`.
- `python3` on this box is a dead Store shim (no output) — verify with `javap`/`jar` + PowerShell
  `Get-FileHash` instead.
- Windows FS is case-insensitive, so lang renames are invisible to `git status` (stage via `git rm
  --cached <old>` + `git add -A`).

## Root Cause
Established: Windows/PowerShell default semantics (case-insensitive `-eq`; greedy literal `String.Replace`;
backslash/quote handling; wildcard rejection; case-insensitive filesystem) and a broken interpreter shim.

## Incorrect Approaches
Using `-eq` for case detection; global `String.Replace` without token boundaries; `Copy-Item` into a
missing directory; relying on `python3`; expecting `git status` to show case-only renames.

## Correct Solution (workarounds/tooling discipline)
Use `-cne`; explicit token maps instead of scriptblock `[regex]::Replace`; verify splices with a scan;
`Get-ChildItem` loop instead of `Select-String -LiteralPath` with wildcards; `Join-Path` + no embedded
quotes for `Copy-Item`; use `javap`/`jar` + `Get-FileHash`; explicit `git rm --cached` + `git add -A`.

## Technical Explanation
These are shell/filesystem behaviours, not mod bugs; encoding the correct primitive (case-sensitive
compare, bounded replace, dir creation, hash tool) removes them.

## Applicability
- Universal: The categories are general; exact commands are Windows/PowerShell-specific.
- Minecraft-version-specific: No.
- Forge-version-specific: No.
- Mod-specific: No.

## Verification
VERIFIED (workflow) — each pitfall caused a documented failure that was repaired; the corrected
commands are recorded in the logs.

## Evidence
- `refined storage porting project\PORTING\PORTING_LOG.md` §`### Failure modes hit (for the record)` (Slice 1): "PowerShell `-eq` is case-insensitive: use `-cne` for case-only edit detection … `String.Replace` substring collisions (Items.QUARTZ inside RSItems.QUARTZ_ENRICHED_IRON) … Broad `world.`→`worldObj.` sweep broke `net.minecraft.world.World` imports: repaired (28 files) … `Select-String -LiteralPath` rejects wildcards."
- `refined storage\refined storage 1.8.9\PORTING_LOG.md` §`## M05 fix — missing gui textures`: "multi-source `Copy-Item` to non-existent `textures/gui/` silently misplaced files".
- `refined storage porting project\PORTING\PORTING_LOG.md` §Slice 5 failure modes: "`python3` on this box is a dead Store shim (no output) — used javap/jar + PowerShell Get-FileHash instead"; "PowerShell `$dst=\"...\"` quoting broke Copy-Item".
- `refined storage porting project\PORTING\PORTING_LOG.md` §Slice 2 failure modes: "Windows FS is case-insensitive: lang renames invisible to `git status`".

## Limitations
Specific to Windows/PowerShell; other shells have different primitives.

---

# BUILD-022 — Mapping choice and decompile pipeline (`stable_22`; `joined.srg` + CSVs → SpecialSource → Vineflower)

## Origin
- Original mod: brainstorming (vanilla 1.8.9 reconstruction framework); AppliedEnergistics uses the same mapping facts
- Original Minecraft version: 1.8.9 (target itself)
- Target Minecraft version: 1.8.9
- Source document: `brainstorming\plan.md`; `_audit\_HARVEST_knowledge.md` §K.4
- Relevant section: `plan.md` §13/§15; `_audit\brainstorming.md` §K.4

## Problem
Choosing the mapping set and reconstructing a deobfuscated 1.8.9 source tree so that ports and tooling
agree on names.

## Root Cause
Not a defect; a design choice. The docs state: MCP `stable_22` "matches the 1.8.9 modding ecosystem",
and the decompile pipeline is `joined.srg` + `stable_22` CSVs → `joined-mcp.srg` → SpecialSource remap →
Vineflower decompile.

## Incorrect Approaches
None documented as a failed attempt (the danger noted is the secondary Forge-patched source tree:
"partially mapped (376 `func_`, 292 `field_`), not buildable" — a reusable warning, not a tried-and-failed
path).

## Correct Solution
Use `stable_22` mappings (consistent with every other port) and the documented pipeline for building
deobfuscated sources.

## Technical Explanation
`joined.srg` (SRG names) plus the `stable_22` method/field CSVs yield `joined-mcp.srg`, which
SpecialSource applies before decompilation, producing MCP-named 1.8.9 sources.

## Applicability
- Universal: Yes for 1.8.9 tooling.
- Minecraft-version-specific: 1.8.9 (`mcp_stable/22`).
- Forge-version-specific: No.
- Mod-specific: No.

## Verification
UNVERIFIED (as stated for the pipeline detail) — the audit notes the second source tree is Forge-patched
and not buildable; the pipeline is described, not independently reproduced here. `stable_22`'s use is
independently corroborated by every port's build config.

## Evidence
- `_audit\brainstorming.md` §K.4 and `_audit\_HARVEST_knowledge.md` lines 494–499: MCP `stable_22` "matches the 1.8.9 modding ecosystem"; "`joined.srg` + `stable_22` CSVs → `joined-mcp.srg` → SpecialSource remap → Vineflower decompile"; secondary tree "Forge-patched … not buildable".
- `DartCraft-1.8.9\docs\HANDOFF.md` §`## 2`: SRG names in `...\mcp_stable\22\fields.csv`.
- `_audit\_HARVEST_knowledge.md` line 896: "1.8.9 'stable_22' mappings live in gradle cache (`de/oceanlabs/mcp/mcp_stable/22/fields.csv`)".

## Limitations
The exact pipeline is documented in one project (brainstorming) and not reproduced across the port
set; treat the decompile-pipeline detail as a single-source claim.

---

## Open Questions

1. **Is `:reobfJar`-inside-`build` no-op deterministic?** IC2 Classic and Refined Storage TREE B both
   hit silent no-op/unmapped output, yet extrautilities and Thermal Expansion describe successful
   in-build reobf. The trigger (incremental `rangemap` staleness vs. task ordering vs. Gradle daemon
   state) is not established. Open.
2. **Exact mechanism of the `runServer`/`runClient` repack.** Docs prove the *effect* (hash/byte-scan
   changes, classes revert to MCP) but not which Gradle task performs it or why it unmaps. Open.
3. **`clean` semantics contradiction.** IC2 Classic `KNOWN_ISSUES.md` §Build hygiene says "run `clean` +
   full `build`" before every deploy, while Refined Storage's fix says "`gradlew clean` + `build` +
   EXPLICIT `reobfJar`"; but ActuallyAdditions, Thermal Expansion, BuildCraft, Friendly Chests forbid
   bare `gradlew clean` (it destroys `build/tmp/recompileMc`). It is not resolved whether IC2's "clean"
   is `gradlew clean` (safe there?) or manual build-dir deletion. **Contradiction — unresolved.**
4. **`setupDecompWorkspace` policy.** Forbidden in most ports, yet Friendly Chests ran
   `setupDecompWorkspace --offline: BUILD SUCCESSFUL (8m53s)` and JEI ran it offline with "zero
   downloads". Whether it is safe when the MC sources are already present, or only when absent, is not
   reconciled. Open.
5. **Refined Storage message/packet count 17 vs 19** (`FEATURES.md` vs `PORTING_STATUS.md`) — build
   artifact inventory contradiction, unresolved (`_audit\refined-storage.md` §P.1).
6. **RF/cofh classpath collision.** Refined Storage TREE B proved AA's newer cofh RF
   (`1.8.9R1.2.0B1`) wins the classpath alphabetically and removed `setCapacity(int)`; TREE A's
   `ASSUMPTIONS.md` says "the earlier 'classpath collision' worry was unfounded". Two trees reach
   opposite conclusions about the same mechanism — unresolved.
7. **ForgeGradle version string drift.** Refined Storage build-proof says "ForgeGradle 2.1.3"; JEI/
   other docs say "ForgeGradle 2.1"/"2.1-SNAPSHOT". Whether `-SNAPSHOT` vs `2.1.3` changes reobf
   behaviour is not established. Open.
8. **AE1 `tools\build_verify.ps1` / `smoke_server.ps1` / `deploy_to_prism.ps1`** are cited by
   `_audit\ae1-189.md` but the `AE-1.8.9\PORTING\` tree is not present in the audited workspace; their
   contents/pass criteria could not be verified. Open.
9. **"zero javac warnings" claim (JEI)** is contradicted by `PORTING_LOG.md`/compile logs per the audit —
   unresolved (`_audit\jei.md` §O/§P).
