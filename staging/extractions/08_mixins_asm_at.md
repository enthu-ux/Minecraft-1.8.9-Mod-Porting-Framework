# Subsystem Extraction — Mixins / ASM / Access Transformers / Coremods

Scope: mixin wiring on ForgeGradle 2.1 + Gradle 2.7, MixinBooter, SRG-direct/refmap-less
mixins, `@Shadow`/`@Invoker`/`@Accessor`/extends rules, mixin apply logs; per-mod ASM
transformers and coremods (Friendly Chests, 1.8.9fix); access transformers (JEI,
Friendly Chests); `FMLCorePlugin` manifest; FML `SideTransformer`.

All paths are relative to `C:\Users\wassi\Desktop\minecraft mods\`.
`BUILD_VERIFIED` = offline build green only; `RUNTIME` = corroborated by a run log or
user test. No claim of runtime is made from a compile alone.

---

# MIXIN-001 — No Mixin annotation processor on Gradle 2.7 / MixinBooter ships no compile-time AP

## Origin
- Original mod: offhand (Offhand Backport) — enabled by vendored MixinBooter 11.17
- Original Minecraft version: 1.9 (vanilla offhand source); MixinBooter targets 1.8–1.12.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318, FG 2.1, Gradle 2.7, JDK 8, MCP stable_22)
- Source document: `offhand/PORTING_LOG.md` §M2 (item 1); `offhand/build.gradle` lines 13–21; `offhand/DEPENDENCIES.md` §Required; `offhand/MixinBooter-main/README.md` §Pseudo-Changelog / §For Developers
- Relevant section: `offhand/PORTING_LOG.md` §M2 "Mixin wiring (all verified, not guessed)" item 1

## Problem
The standard Mixin build path (annotation processor generating a refmap, plus
`modUtils.enableMixins(...)` convenience wiring) could not be used. Mixin annotations
needed a compile classpath source, and a refmap had to be produced or avoided.

## Root Cause
Documented as: the MixinBooter published jar "has runtime + annotations but NO
compile-time AP (`tools/obfuscation` absent)" (`offhand/PORTING_LOG.md` §M2 item 1),
and "No annotation processor on Gradle 2.7" (`offhand/build.gradle` lines 17–19). The
upstream MixinBooter developer instructions prescribe `annotationProcessor mixin` and
RetroFuturaGradle (`offhand/MixinBooter-main/README.md` §For Developers), neither of
which is available on the project's proven Gradle 2.7 / FG 2.1 build contract.

## Incorrect Approaches
- First attempt: hand-write `mixins.offhand.refmap.json` with entries traced 1:1 to
  `joined.srg` (1.8.9) + stable_22 methods/fields.csv (`offhand/PORTING_LOG.md` §M2 item 1).
  This was the wrong approach because the refmap was later rejected at boot (see MIXIN-002)
  and deleted entirely.
- Upstream-prescribed `annotationProcessor mixin` + RetroFuturaGradle path — documented as
  "unavailable/not used (Gradle 2.7)" (`offhand/MixinBooter-main/README.md` §For Developers
  vs `offhand/DEPENDENCIES.md`/`offhand/build.gradle`; noted as upstream docs not applicable here).

## Correct Solution
Compile against a machine-local copy of the published MixinBooter jar:
`dependencies { compile files('libs/mixinbooter-11.17.jar') }` (`offhand/build.gradle`
lines 37–39). Do **not** bundle it; FG 2.1 `jar` "packs only sourceSets output + resources"
(`offhand/build.gradle` lines 14–16). Ship SRG-direct, refmap-less mixins with
`remap=false` (see MIXIN-002/MIXIN-003). Runtime is supplied by placing MixinBooter in the
`mods` folder, enforced with a hard `required-after:mixinbooter` dependency.

## Technical Explanation
Mixin's annotation processor exists to generate a refmap that maps MCP-named members in
the mixin source to SRG names at runtime. Without an AP there is no generated refmap. The
project chose to bypass the AP entirely by writing SRG names directly into annotation
strings and setting `remap=false`, so no AP output is needed. The compile classpath need
is satisfied by the jar itself (it contains the `org.spongepowered.asm.mixin.*`
annotations). The jar is compile-only; the mod jar bundles "zero org/spongepowered"
classes (`offhand/PORTING_LOG.md` §M2 build line, final M2 jar listing).

## Applicability
- Universal: the "no AP path → compile-only jar + SRG-direct" strategy is a general
  workaround for any Gradle 2.7 / FG 2.1 Mixin project, but the exact jar coordinates and
  absence of `tools/obfuscation` are MixinBooter-version-specific.
- Minecraft-version-specific: not version-bound per se; the project target is 1.8.9.
- Forge-version-specific: tied to the FG 2.1 / Gradle 2.7 toolchain contract.
- Mod-specific: the specific `libs/mixinbooter-11.17.jar` filename and SHA256
  `7F99AC012F792A5EFFAEA0733DAF3D8DF0EBD9A2EE9F65F678E927DDC073EC88` are offhand-specific.

## Verification
- BUILD_VERIFIED: `gradlew.bat build --offline` GREEN; final M2 jar contains the mixin
  config and no `org/spongepowered` classes (`offhand/PORTING_LOG.md` §M2). This is build
  evidence only and does not by itself prove runtime behavior.
- RUNTIME: the mod was smoke-tested by the user with MixinBooter enabled in the instance
  (MANUAL verification; `offhand/PORTING_LOG.md` §M2 SUCCESS entry).

## Evidence
- `offhand/PORTING_LOG.md` §M2 item 1 and the build/jar lines.
- `offhand/build.gradle` lines 13–21 (comment), 37–39 (dependency).
- `offhand/DEPENDENCIES.md` §Required.
- `offhand/MixinBooter-main/README.md` §For Developers.

## Limitations
- The library coordinates (`zone.rong:mixinbooter:11.17`) are from upstream docs; the
  project itself used a machine-local file. The framework must not assume the maven
  coordinate resolves offline.
- The AP-less approach requires every vanilla reference to be correct SRG by hand; this
  is error-prone (see MIXIN-003, whose Limitations record the wrong-field `MixinApplyError`).

---

# MIXIN-002 — CleanMix 0.7.2 rejects classic-format refmaps (`Invalid REFMAP JSON`)

## Origin
- Original mod: offhand (MixinBooter 11.17 uses CleanMix 0.7.2)
- Original Minecraft version: 1.9 (source); MixinBooter targets 1.8–1.12.2
- Target Minecraft version: 1.8.9
- Source document: `offhand/PORTING_LOG.md` §M2 "Failure 2"; `offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand/build.gradle` comment; `offhand/MixinBooter-main/CHANGELOG.md` §[11.14]
- Relevant section: `offhand/PORTING_LOG.md` §M2 "Failure 2 (2026-09-27, crash-2026-09-27_00.40.55)"

## Problem
With a hand-written classic owner-keyed refmap, startup failed:
`@Shadow field player was not located ... No refMap loaded`, and the mixin log showed
`Invalid REFMAP JSON in mixins.offhand.refmap.json: Expected a string but was
BEGIN_OBJECT at line 4 column 57`.

## Root Cause
CleanMix 0.7.2 "does NOT accept the classic owner-keyed refmap format" — it uses a
mixin-keyed format (`mappings: {mixin/path: {member: "Lowner;srg+desc"}}`). This was
"proven from its own jar (`mixins.mixinbooter.refmap.json` extracted)"
(`offhand/PORTING_LOG.md` §M2 Failure 2).

## Incorrect Approaches
- Shipping a classic-format `mixins.offhand.refmap.json` (owner-keyed) — rejected by
  CleanMix at boot as above. This is a preserved failed approach.

## Correct Solution
Delete the refmap entirely and use SRG-direct, refmap-less mixins:
`@Inject(method="func_...")` strings, `@Accessor("field_70458_d", remap=false)` instead of
`@Shadow`, and `remap=false` everywhere (`offhand/PORTING_LOG.md` §M2 Failure 2 fix;
`offhand/ARCHITECTURE.md` §1.8.9 adaptations). Rebuild used a jar with "no refmap in jar;
all 6 SRG strings present in shipped mixin".

## Technical Explanation
SRG strings need no lookup (pass-through); reobf leaves annotation strings untouched
(proven via `javap -v`); code references are SRG via reobf (proven via `javap`). With
`remap=false`, Mixin does not try to remap the names, so no refmap is required. This makes
the refmap question moot.

## Applicability
- Universal: "if the Mixin backend rejects classic refmaps, ship SRG-direct + `remap=false`
  instead of generating a refmap" is generalizable, but only when no annotation processor is
  available and names are known in SRG.
- Minecraft-version-specific: SRG names used are 1.8.9 `joined.srg` + stable_22.
- Forge-version-specific: reobf behavior is FG 2.1-specific (reobf converts code refs to SRG).
- Mod-specific: the specific class/field SRGs are offhand's.

## Verification
- BUILD_VERIFIED: post-fix `build --offline` GREEN; no refmap in jar (`offhand/PORTING_LOG.md` §M2).
- RUNTIME: `mixinbooter.log` after the fix showed `Preparing mixins.offhand.json (1)` with
  "NO refmap error" and `APPLY mixins.offhand.json:MixinInventoryPlayer ... -> InventoryPlayer`
  (manual user smoke, `offhand/PORTING_LOG.md` §M2 SUCCESS). This is a runtime-verified fix.

## Evidence
- `offhand/PORTING_LOG.md` §M2 Failure 2 (quote above).
- `offhand/ARCHITECTURE.md` §1.8.9 adaptations "SRG-direct, refmap-less mixins".
- `offhand/build.gradle` lines 17–21.
- `offhand/MixinBooter-main/CHANGELOG.md` §[11.14] "Updated CleanMix to 0.7.2".

## Limitations
- `offhand/PORTING_LOG.md` §M2 item 2 had earlier asserted the refmap field entry was
  "load-bearing"; the audit records this as a contradiction, later rendered moot by deleting
  the refmap (`offhand-189fix.md` §P item 8). The refmap requirement is therefore backend
  version-dependent — do not assume it applies to all Mixin versions.
- Root cause is documented as a CleanMix format expectation, not independently re-derived here.

---

# MIXIN-003 — FG 2.1 reobf converts code refs to SRG but leaves annotation strings untouched

## Origin
- Original mod: offhand
- Original Minecraft version: 1.9 (source)
- Target Minecraft version: 1.8.9
- Source document: `offhand/PORTING_LOG.md` §M2 item 2; `offhand/build.gradle` comment; `offhand/PORTING_STATUS.md` §Authorities
- Relevant section: `offhand/PORTING_LOG.md` §M2 "Mixin wiring" item 2

## Problem
The project needed to know how ForgeGradle 2.1 reobfuscation treats (a) code references to
vanilla members inside the mixin and (b) the same names written inside annotation strings.

## Root Cause
Not a defect — an established behavior. Documented as: "FG 2.1 reobf converts vanilla code
refs to SRG — PROVEN via javap on the Friendly-Chests production jar AND on our own jar (all
bodies show func_/field_; `@Shadow player` declaration keeps MCP name, so the refmap field
entry is load-bearing)." Later the refmap was removed (MIXIN-002), but the underlying fact
is that annotation string literals are not remapped by reobf.

## Incorrect Approaches
None documented for this specific fact. (The incorrect conclusion drawn from it — "the
refmap field entry is load-bearing" — is covered in MIXIN-002.)

## Correct Solution
Rely on: code references become SRG after reobf (verified with `javap`), while annotation
strings survive reobf unchanged (verified with `javap -v`). Therefore write SRG names
directly in `@Inject`/`@Accessor` annotation strings, and use the interface/forwarder
pattern for cross-instance access (see MIXIN-004).

## Technical Explanation
FG's reobfuscation pass remaps bytecode references (method/field owners and descriptors) but
does not parse/replace Java string constants inside class files. Thus the names inside Mixin
annotation values must already be in the runtime namespace (SRG) at compile time. The
production jar's `javap -v` is the authoritative check for both.

## Applicability
- Universal: this is a general FG 2.1 reobf property for annotation-string-based frameworks.
- Minecraft-version-specific: SRG naming is the 1.8.9 mapping target.
- Forge-version-specific: FG 2.1.
- Mod-specific: no.

## Verification
- BUILD_VERIFIED via `javap`/`javap -v` on the Friendly-Chests production jar and on the
  offhand jar (`offhand/PORTING_LOG.md` §M2 item 2; `offhand/PORTING_STATUS.md` §Authorities).
  Bytecode inspection is stronger than a compile, but is still static; it is not a runtime claim.
- RUNTIME corroboration from the successful mixin APPLY and the wrong-field incident (the
  wrong `field_78450_g` was then found vs the correct `field_78453_b` via fields.csv; see
  MIXIN-004 note).

## Evidence
- `offhand/PORTING_LOG.md` §M2 item 2.
- `offhand/build.gradle` lines 20–21.
- `offhand/PORTING_STATUS.md` §Authorities ("javap on production jars").

## Limitations
- The claim rests on offhand's own `javap` evidence; the framework should re-verify with
  `javap -v` per build rather than assume.
- Directly writing SRG by hand is fragile; a wrong field SRG caused a startup `MixinApplyError`
  (`offhand/PORTING_LOG.md` §M5: itemToRender accessor used `field_78450_g` (equippedItemSlot,
  int); correct is `field_78453_b` (itemToRender, ItemStack); fixed in `2F3A5BCE`).

---

# MIXIN-004 — `@Invoker`/`@Accessor` only resolve members declared in the target class (not superclass)

## Origin
- Original mod: offhand
- Original Minecraft version: 1.9 (source)
- Target Minecraft version: 1.8.9
- Source document: `offhand/PORTING_LOG.md` §M4 (Failure) and §M2; `offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand-189fix.md` §K/§N
- Relevant section: `offhand/PORTING_LOG.md` §M4 "Failure (2026-09-27, crash-2026-09-27_01.44.51)"

## Problem
`@Invoker func_75146_a` was not found in `ContainerPlayer`, crashing apply. `addSlotToContainer`
(`func_75146_a`) is declared in `Container`, the superclass of the mixin target.

## Root Cause
"invokers only resolve members declared in the target class, and the method lives in
Container" (`offhand/PORTING_LOG.md` §M4 Failure). Same rule applies to `@Accessor`:
"`@Invoker`/`@Accessor` only resolve members declared in the target class" (`offhand/ARCHITECTURE.md`).

## Incorrect Approaches
- Declaring the `@Invoker` on the subclass mixin (`MixinContainerPlayer`) for a method that
  lives in the superclass — documented apply failure.

## Correct Solution
Add a second mixin on the superclass that exposes the member through an interface, then call
through that interface from the target mixin:
- `MixinContainer` (target `Container`) exposes `func_75146_a` via `OffhandContainerAccess`.
- `MixinContainerPlayer` calls through `OffhandContainerAccess`.
- "never cast to a @Mixin class — CCE" (`offhand/ARCHITECTURE.md` §1.8.9 adaptations).
The same "interface + forwarder" pattern was reused for `OffhandInventoryAccess` and
`OffhandGuiAccess` (`offhand-189fix.md` §N).

## Technical Explanation
Mixin's accessor/invoker generation only looks at the target class's own declared members. A
member inherited from a superclass is not visible to the target-class accessor. The workaround
is to target the declaring class in its own mixin and expose the member via a small interface
that the original target mixin implements/calls. Casting to the `@Mixin` class at runtime is
not valid (ClassCastException) because the runtime class is the transformed vanilla class, not
the mixin class; hence the interface indirection.

## Applicability
- Universal: applicable to any Mixin usage where the member lives in a superclass.
- Minecraft-version-specific: no.
- Forge-version-specific: no.
- Mod-specific: the interfaces are offhand-specific.

## Verification
- BUILD_VERIFIED: rebuild after fix GREEN; invoker string present in jar (`offhand/PORTING_LOG.md` §M4).
- RUNTIME: M4 GUI placement "VERIFIED by user ... 'exactly like 1.9'" (`offhand/PORTING_LOG.md` §M4),
  which exercises the `slot-list` accessor and the superclass-exposed forwarder
  (`Container.inventorySlots=field_75151_b` via `OffhandContainerAccess`).

## Evidence
- `offhand/PORTING_LOG.md` §M4 Failure and the fix line.
- `offhand/ARCHITECTURE.md` §1.8.9 adaptations "Mixin-to-superclass rule (proven by apply failure)".
- `offhand-189fix.md` §K ("General Forge / Mixin / Toolchain") and §N.

## Limitations
- Docs do not state whether a `@Mixin(targets=...)` accessor with explicit owner syntax could
  have worked; only the interface-forwarder solution is documented.
- The exact Mixin version behavior may differ on other backends; this is proven for MixinBooter
  11.17 / CleanMix 0.7.2.

---

# MIXIN-005 — A mixin must never extend its own target (but may extend the target's superclass)

## Origin
- Original mod: offhand
- Original Minecraft version: 1.9 (source)
- Target Minecraft version: 1.8.9
- Source document: `offhand/PORTING_LOG.md` §M5; `offhand/ARCHITECTURE.md` §1.8.9 adaptations; `offhand-189fix.md` §F/§M
- Relevant section: `offhand/PORTING_LOG.md` §M5 first bullet

## Problem
Two startup crashes occurred while implementing rendering; the log records: "Two startup
crashes fixed along the way (mixin must never extend its own target)."

## Root Cause
Root cause not established in the documentation. The rule is stated as proven by apply
failure ("never the target itself (startup crash, proven)"; `offhand/ARCHITECTURE.md`), but
the underlying Mixin reason is not documented.

## Incorrect Approaches
- A mixin extending its own target class — caused startup crashes (documented as recurring,
  "Two startup crashes"). Preserved as a failed approach.
- `MixinRenderPlayer` extending `RendererLivingEntity` was legal (extends the target's
  superclass, not the target) but the class was deleted for unrelated behavioral reasons
  (`offhand/PORTING_LOG.md` §M5).
- The "silent-skip suspicion" for the extends-clause was "unproven but the pattern costs
  nothing"; the project eliminated the extends clause project-wide anyway
  (`offhand/PORTING_LOG.md` §M5).

## Correct Solution
Never extend the mixin's own target. If compile-time access to inherited members is needed,
extend the target's **superclass** — e.g. `MixinGuiInventory extends GuiContainer` — used
"only to access inherited members at compile time" (`offhand/ARCHITECTURE.md`). Later the
project removed that too and read inherited members via `MixinGuiScreen + OffhandGuiAccess`
(`offhand/PORTING_LOG.md` §M5).

## Technical Explanation
Documented only as an empirical Mixin constraint: at runtime the mixin class is merged into
the target, so its superclass cannot be the target itself. Extending the target's superclass
is permissible and gives source-level visibility of inherited members.

## Applicability
- Universal: stated as a general Mixin rule.
- Minecraft-version-specific: no.
- Forge-version-specific: no.
- Mod-specific: no.

## Verification
- RUNTIME: the fix was followed by a booting client; the audit records the crashes and the
  eventual successful builds (`offhand/PORTING_LOG.md` §M5). The precise runtime confirmation
  of the rule is via "startup crashes fixed" (user/session narrative), not an isolated test.

## Evidence
- `offhand/PORTING_LOG.md` §M5 first bullet and the `MixinRenderPlayer`/`MixinGuiInventory` entries.
- `offhand/ARCHITECTURE.md` §1.8.9 adaptations "Mixin-to-superclass rule".
- `offhand-189fix.md` §F, §M, §O (silent-skip suspicion unproven).

## Limitations
- Root cause is explicitly not documented; the rule is empirical.
- The "silent-skip suspicion unproven" means the exact failure mechanism for the extends
  clause is unknown.

---

# MIXIN-006 — Mixin config `package` must be a dedicated subpackage, not the whole mod package

## Origin
- Original mod: offhand
- Original Minecraft version: 1.9 (source)
- Target Minecraft version: 1.8.9
- Source document: `offhand/PORTING_LOG.md` §M2 "Failure (2026-09-27, crash-2026-09-27_00.38.50)"
- Relevant section: `offhand/PORTING_LOG.md` §M2 first Failure

## Problem
Startup crash: `IllegalClassLoadError: OffhandMod is in a defined mixin package
com.wassi.offhand.* owned by mixins.offhand.json`.

## Root Cause
The mixin config `package` covered the whole mod package, "so Mixin blocked FML from loading
any of our classes" (`offhand/PORTING_LOG.md` §M2). The mod's own classes (`OffhandMod`, etc.)
were inside the declared mixin package.

## Incorrect Approaches
- Setting `package` to the entire mod package `com.wassi.offhand` — caused the crash. Failed
  approach preserved.

## Correct Solution
Move mixins into a dedicated subpackage `com.wassi.offhand.mixin` and narrow the config
`package` to it (`offhand/src/main/resources/mixins.offhand.json` line 2:
`"package": "com.wassi.offhand.mixin"`). The fix is described as MECHANICAL.

## Technical Explanation
Mixin claims ownership of the classes in the declared config `package`; ordinary mod classes
placed in that package are then rejected/blocked by the Mixin class-loading gate. Isolating
mixin classes into their own subpackage avoids the ownership conflict. The same failure also
"proves MixinBooter discovered our jar via the manifest `MixinConfigs` entry"
(`offhand/PORTING_LOG.md` §M2).

## Applicability
- Universal: general Mixin-config hygiene (keep mixins in a dedicated package).
- Minecraft-version-specific: no.
- Forge-version-specific: no.
- Mod-specific: package name is offhand-specific.

## Verification
- BUILD_VERIFIED: rebuild GREEN with mixin at `com/wassi/offhand/mixin/`.
- RUNTIME: subsequent boot showed the mixin APPLY line (`offhand/PORTING_LOG.md` §M2).

## Evidence
- `offhand/PORTING_LOG.md` §M2 first Failure and its fix.
- `offhand/src/main/resources/mixins.offhand.json` line 2.

## Limitations
- None documented beyond the error message wording.

---

# MIXIN-007 — MixinBooter wiring: manifest `MixinConfigs`, hard dependency, `"client"` section, apply logs

## Origin
- Original mod: offhand
- Original Minecraft version: 1.9 (source)
- Target Minecraft version: 1.8.9
- Source document: `offhand/build.gradle` lines 53–60; `offhand/PORTING_LOG.md` §M2/§M3/§M4/§M5; `offhand/ARCHITECTURE.md`; `offhand/MixinBooter-main/README.md`; `offhand/MixinBooter-main/CHANGELOG.md`
- Relevant section: `offhand/build.gradle` `jar { manifest { attributes('MixinConfigs': ...) } }`

## Problem
The mod's mixin config had to be discovered by MixinBooter without a loader class, and the
project needed a way to gate client-only mixins plus verify that mixins applied.

## Root Cause
Not a defect. MixinBooter discovers a jar via the manifest `MixinConfigs` entry
("no loader class needed"; `offhand/build.gradle` line 56). Client-only mixins must not load
on the dedicated server.

## Incorrect Approaches
- A `MixinConfigs` value pointing to a package that covered mod classes — see MIXIN-006.
- Running without MixinBooter: `ClassCastException: InventoryPlayer cannot be cast to
  OffhandInventoryAccess`, because the mixin never applied so the interface is absent
  (`offhand/PORTING_LOG.md` §M2 crash-2026-09-27_00.51.22). Failed approach/condition preserved.

## Correct Solution
- Set the jar manifest: `'MixinConfigs': 'mixins.offhand.json'` (`offhand/build.gradle` lines 53–60).
- Declare a hard dependency `required-after:mixinbooter` in `@Mod` so Forge blocks launch with
  a clean missing-dependency screen (`offhand/DEPENDENCIES.md`; `offhand/PORTING_LOG.md` §M2).
- Put client-only mixins in the config `"client"` array (`mixins.offhand.json` lines 11–17);
  the `"client"` key is verified first-class (`@SerializedName("client")` in decompiled
  MixinConfig; `offhand/ARCHITECTURE.md`).
- Read the apply evidence from `mixinbooter.log` (`Preparing mixins.offhand.json (N)` and
  `APPLY ... -> <target>` lines).

## Technical Explanation
MixinBooter 11.17 (built on CleanMix 0.7.2) reads the `MixinConfigs` manifest attribute and
registers the listed configs; as of 11.0 the early/late divide was removed
(`MixinBooter-main/README.md` §Pseudo-Changelog). A config's `"client"` list is side-gated.
The runtime dependency must also be present for the mixins to apply; the hard dep converts a
would-be crash into a clear FML dependency screen (user-verified dep-gate).

## Applicability
- Universal: manifest-based config registration and dedicated client sections are general.
- Minecraft-version-specific: MixinBooter serves 1.8–1.12.2 on one build.
- Forge-version-specific: manifest attributes are read by MixinBooter, not vanilla Forge.
- Mod-specific: config filename and dep string are offhand-specific.

## Verification
- BUILD_VERIFIED: manifest `MixinConfigs` in the shipped jar (`offhand/PORTING_LOG.md` §M2).
- RUNTIME: user-verified — mixin APPLY clean, dep-gate missing-dependency screen naming
  `mixinbooter` with no crash, and "all 6 mixins apply" (`offhand/PORTING_LOG.md` §M2, §M5;
  `offhand-189fix.md` §J/§K).

## Evidence
- `offhand/build.gradle` lines 53–60.
- `offhand/src/main/resources/mixins.offhand.json`.
- `offhand/PORTING_LOG.md` §M2 (SUCCESS, dep-gate), §M5 (all 6 apply).
- `offhand/MixinBooter-main/README.md` §Pseudo-Changelog/§For Developers.
- `offhand/MixinBooter-main/CHANGELOG.md` §[11.17], §[11.0].

## Limitations
- `offhand/PORTING_STATUS.md` §Known open items says "No mixin code yet", which the audit
  records as stale/contradictory (`offhand-189fix.md` §P item 2). The log is the newer source.
- The dep-gate screen naming `mixinbooter` was verified for the specific modid; other
  MixinBooter builds/versions are not assumed.

---

# MIXIN-008 — Avoid `@Inject` into constructors; cross-instance access via interface, not class-cast

## Origin
- Original mod: offhand
- Original Minecraft version: 1.9 (source)
- Target Minecraft version: 1.8.9
- Source document: `offhand/PORTING_LOG.md` §M2 item 4; `offhand/ARCHITECTURE.md`
- Relevant section: `offhand/PORTING_LOG.md` §M2 "Mixin wiring" item 4

## Problem
The offhand storage is an added field on `InventoryPlayer`. Accessing it from outside
required a strategy that would work before the field is initialized and without casting to the
mixin class.

## Root Cause
Documented design constraint: `@Inject` into `<init>` was avoided, and class-casting to a
`@Mixin` class would cause a `ClassCastException` (`offhand/PORTING_LOG.md` §M2 item 4;
`offhand/ARCHITECTURE.md`).

## Incorrect Approaches
- Casting to the `@Mixin` class to reach the added field/interface — "class-cast to a @Mixin
  class would CCE" (`offhand/PORTING_LOG.md` §M2 item 4). Failed approach preserved.

## Correct Solution
- Inject into methods other than the constructor and use a lazy null-guard in `offhand$all()`.
- Access across instances through an interface (`OffhandInventoryAccess`) implemented by the
  mixin, never by casting to the mixin class.

## Technical Explanation
At runtime the mixin body is merged into the transformed vanilla class; the mixin class itself
is not the runtime type. Therefore casting a vanilla instance to the mixin type fails. An
interface added by the mixin (which the transformed class implements) is the safe access path.
Avoiding `<init>` injection sidesteps ordering/initialization hazards for the added array.

## Applicability
- Universal: general Mixin pattern for adding state to vanilla classes.
- Minecraft-version-specific: no.
- Forge-version-specific: no.
- Mod-specific: interface/field names are offhand-specific.

## Verification
- BUILD_VERIFIED: jar includes `OffhandInventoryAccess` and `MixinInventoryPlayer`.
- RUNTIME: NBT round-trip through real playerdata and death-drop were user-verified
  (`offhand/PORTING_LOG.md` §M2).

## Evidence
- `offhand/PORTING_LOG.md` §M2 item 4.
- `offhand/ARCHITECTURE.md` §1.8.9 adaptations.

## Limitations
- None documented.

---

# MIXIN-009 — Friendly Chests per-mod ASM transformer targets do not exist on 1.8.9

## Origin
- Original mod: Friendly Chests (1.12.2)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §1/§5; `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` item 3; `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 1"; `baubles-friendlychests.md` §K
- Relevant section: `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` items 2–3

## Problem
The original mod shipped per-mod ASM transformers (Atum ×5, Quark ×3, Lootr, CarryOn). On
1.8.9 the target classes of those transformers do not exist.

## Root Cause
Documented: "Quark / Lootr / CarryOn transformers from 1.12.2 have no 1.8.9 targets (those
mods postdate 1.8.9)" (`KNOWN_ISSUES.md` item 3). The per-mod ASM was written against
post-1.8.9 mods.

## Incorrect Approaches
None documented as attempted — the port explicitly did not port those transformers
("No Quark/Lootr/CarryOn transformers (post-1.8.9 mods)"; `ARCHITECTURE.md` §5).

## Correct Solution
Keep only the vanilla transformation surface: 3 vanilla classes + AT. Generic `BlockChest`
subclasses inherit support automatically via the default `Block.isEqualTo` matcher
(`ARCHITECTURE.md` §1). Atum-on-1.8.9 support was declared possible but not planned.

## Technical Explanation
Per-mod ASM must target concrete class/method names in the dependent mod. If the mod does not
exist on the target Minecraft version, there is no class to transform. The generic
`BlockChest`-subclass path covers a class of chest mods without per-mod work.

## Applicability
- Universal: any original mod that ships per-mod integration transformers must have those
  targets re-checked against the target Minecraft version.
- Minecraft-version-specific: this instance is 1.12.2 → 1.8.9.
- Forge-version-specific: no.
- Mod-specific: the specific mods (Atum/Quark/Lootr/CarryOn) are Friendly Chests-specific.

## Verification
- Not a runtime behavior; this is a scope decision recorded in docs.
- BUILD_VERIFIED: the port builds with only the vanilla transformers (`PORT_STATUS.md`
  §Build status).

## Evidence
- `Friendly-Chests-1.8.9/docs/KNOWN_ISSUES.md` item 3.
- `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §1 "Compat" and §5.
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 1".
- `baubles-friendlychests.md` §K "Mod-Specific".

## Limitations
- The audit notes a contradiction: `ARCHITECTURE.md` §1 still lists "Compat: per-mod ASM
  (Atum/Quark/Lootr/CarryOn)" while §5/KNOWN_ISSUES say they are not ported
  (`baubles-friendlychests.md` §P item 6). Do not treat the §1 list as implemented.

---

# MIXIN-010 — `EventBus.register(Class)` silently registers nothing in 1.8.9 (migration never ran)

## Origin
- Original mod: Friendly Chests (1.12.2 coremod → 1.8.9 coremod)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 9"; `baubles-friendlychests.md` §G/§K; `offhand-189fix.md` (related note in baubles)
- Relevant section: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 9" (ROOT CAUSE FOUND)

## Problem
The world-migration fixer's load/save handlers "never executed once"; no "Migrated" log line
ever appeared. Pre-mod doubles persisted as garbage-decoded singles.

## Root Cause
"`register(Class)` inspects `java.lang.Class`'s methods, finds no `@SubscribeEvent`, and
registers NOTHING — silently. The 1.12.2 static-handler pattern does not exist in 1.8.9, so
the migration (Load AND Save handlers) never executed once"
(`Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 9"). The 1.12.2 code registered a
handler class, which is valid there but not in 1.8.9.

## Incorrect Approaches
- Session 8 rewrote the fixer's pairing logic ("tryPair tries all 4 directions") to fix
  observed splits — this was debugging layered on a false premise, because the fixer had in
  fact never run (`PORTING_LOG.md` §"Session 8" / §"Session 9": "the fixer had in fact never
  executed at all due to the registration bug"). Failed approach preserved.
- Session 10 investigated a "contaminated fixture"; verdict "no code change" and the design
  was actually sound, but the earlier confusion came after the registration bug.

## Correct Solution
1.8.9-idiomatic event registration: public constructor + instance `@SubscribeEvent` methods +
`register(new ChestMigrationHandler())` (`PORTING_LOG.md` §"Session 9"; `baubles-friendlychests.md`
§K "General Forge"). The general 1.8.9 rule: "`EventBus.register(Class)` inspects
`java.lang.Class` methods, finds no `@SubscribeEvent`, and silently registers nothing — use
instance `@SubscribeEvent` methods" (`baubles-friendlychests.md` §K).

## Technical Explanation
Forge's event bus supports registering either handler instances or handler classes. In 1.8.9,
`register(Class)` inspects the `Class` object's methods for `@SubscribeEvent` (the class-level
form), not the instance methods of the handler; a class whose handler methods are instance
methods yields no subscriptions and no error. The fix is to register an instance.

## Applicability
- Universal: general 1.8.9 Forge event-bus behavior; applies to any port from a version where
  class registration was valid.
- Minecraft-version-specific: 1.8.9 (the target here).
- Forge-version-specific: 1.8.9 Forge EventBus.
- Mod-specific: handler class is Friendly Chests-specific.

## Verification
- RUNTIME: after the fix, "Migrated lines FINALLY appear (registration fix works)"
  (`PORTING_LOG.md` §"Session 10"), and the migration was later verified on a clean fixture:
  `Migrated 2+6+3+7+1+1+1+1 = 22` chests across 8 chunks (`PORTING_LOG.md` §"Session 11").

## Evidence
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 9".
- `baubles-friendlychests.md` §G (Session 9) and §K ("1.8.9 `EventBus.register(Class)`...").

## Limitations
- The failure is silent, which makes it easy to misdiagnose; the docs show it produced a long
  chain of false fixes (Sessions 8–10).
- This is documented for 1.8.9 specifically; do not assume identical behavior on other versions.

---

# MIXIN-011 — Friendly Chests client metadata bug fixed via access transformer (`TileEntity.field_145847_g`)

## Origin
- Original mod: Friendly Chests (1.12.2)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 6"; `Friendly-Chests-1.8.9/docs/PORTING_STATUS.md` (called PORT_STATUS.md) §Build status; `Friendly-Chests-1.8.9/src/main/resources/friendly_chests_at.cfg`
- Relevant section: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 6" (ROOT CAUSE FOUND)

## Problem
Doubles opened as 54-slot doubles on the server (logic correct) but rendered as two singles on
the client. The client TE adjacency check always decoded SINGLE.

## Root Cause
The `isChestAt` port read `tile.getBlockMetadata()` — the hooked method — which on the client
(`isRemote`) returns the render-stripped meta with the TYPE bits removed, so the client always
decoded SINGLE. The original reads the raw `tile.blockMetadata` field after refreshing it via
`getBlockMetadata()` (`PORTING_LOG.md` §"Session 6").

## Incorrect Approaches
- Reading `tile.getBlockMetadata()` on the client — the render-stripped value drops TYPE bits.
  Failed approach preserved.

## Correct Solution
Widen the raw field with an access transformer and read it directly: add
`public net.minecraft.tileentity.TileEntity field_145847_g # blockMetadata` to
`friendly_chests_at.cfg`, then use `tile.blockMetadata` verbatim, mirroring the original
(`PORTING_LOG.md` §"Session 6"). The AT file also widens `BlockChest.isBlocked`
(`func_176457_m`) and `TileEntityChest.setNeighbor` (`func_174910_a`)
(`friendly_chests_at.cfg` lines 4–6; `PORT_STATUS.md` §Implementation status).

## Technical Explanation
1.8.9's `getBlockMetadata()` on a remote client applies render-stripping (removes TYPE bits),
so any logic that needs the full metadata must read the raw `blockMetadata` field instead. The
field is not public, so an AT is required. The port's AT file has 3 rules and the run log was
expected to read "Loaded 3 rules" (`PORTING_LOG.md` §"Session 6"/§"Session 7").

## Applicability
- Universal: general technique — widen a private vanilla field with an AT rather than calling
  a semantically-different accessor.
- Minecraft-version-specific: 1.8.9's client `getBlockMetadata()` render-stripping is the trigger.
- Forge-version-specific: AT mechanism.
- Mod-specific: the field/class are vanilla; the rule set is Friendly Chests-specific.

## Verification
- BUILD_VERIFIED: build GREEN; manifest/classes/AT verified (`PORT_STATUS.md` §Build status).
- RUNTIME: user confirmed "doubles RENDER correctly ... FML log shows 'Loaded 3 rules' for our
  AT" (`PORTING_LOG.md` §"Session 7"). This is user-verified runtime behavior.

## Evidence
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` §"Session 6"/§"Session 7".
- `Friendly-Chests-1.8.9/src/main/resources/friendly_chests_at.cfg` lines 4–6.
- `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §Implementation status / §Build status.
- `baubles-friendlychests.md` §K "Version-Specific (SRG / mapping deltas)".

## Limitations
- The audit notes `PORT_STATUS.md` status claims are inspection-based, not runtime-validated
  ("The `PORT_STATUS.md` §Build status statements ... are inspection claims, not
  runtime-validated"; `baubles-friendlychests.md` §O). The runtime line above is the user
  visual confirmation.
- The initial expectation of "Loaded 3 rules" is a watch item; confirm per build.

---

# MIXIN-012 — 1.8.9fix coremod: transformers run before FML runtime deobfuscation (silent no-op in production)

## Origin
- Original mod: 1.8.9fix / Legacy Fixer (held-item render coremod; a fix project, not a port)
- Original Minecraft version: NOT STATED (upstream reference mezz/NoPotionShift 1.9+; held-item work referenced Forge 1.12.x)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318, stable_22, Java 8)
- Source document: `1.8.9fix/docs/CHANGELOG.md` (held-item coremod history); `1.8.9fix/docs/CHECKPOINTS.md` (2026-09-18 entries)
- Relevant section: `1.8.9fix/docs/CHANGELOG.md` §1.0.0 bullet "Coremod production fix"

## Problem
The coremod built and passed an offline harness, but in production it silently skipped all
transformations ("the first build silently skipped everything in production").

## Root Cause
Documented: "transformers run before FML's runtime deobfuscation, so the first build silently
skipped everything in production (MCP/SRG matching on Notch-mapped bytes)"
(`1.8.9fix/docs/CHANGELOG.md`). The transformer matched on MCP/SRG names, but at the time the
coremod ran, the bytes were still Notch (obfuscated) names, so no match occurred.

## Incorrect Approaches
- Matching on MCP/SRG names only, assuming the transformed class would already be deobfuscated —
  silently produced no transformations in production. Failed approach preserved.
- The held-item saga itself churned v1→v9 ("each seal bought a new artifact"), and was
  ultimately removed (see MIXIN-013); the depth-clamp theory, v3 sign error, and wrong seal
  size are all recorded as mistakes (`1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18).

## Correct Solution
Rewrite namespace handling to cover all three namespaces (MCP/SRG/obfuscated) "via harvested
Mojang-stable names, detected structurally to dodge LocalVariableTable false hits" with
always-on outcome logging; the offline harness was extended to cover all three namespaces
(`1.8.9fix/docs/CHANGELOG.md`; `CHECKPOINTS.md` §2026-09-18 "triple-namespace verification").

## Technical Explanation
FML's coremod transformers (`IClassTransformer`) execute during launch, before Forge's runtime
deobfuscation pass converts Notch names to SRG/MCP. A transformer that only recognizes SRG/MCP
names therefore finds nothing on a production (obfuscated) client. It must either match all
namespaces or run at a stage where names are already remapped. A dev-environment run may look
different from production because FG dev uses MCP names at runtime.

## Applicability
- Universal: general coremod hazard — never assume FML runtime deobfuscation has happened when
  your `IClassTransformer` runs.
- Minecraft-version-specific: the FML launch pipeline; target is 1.8.9.
- Forge-version-specific: 1.8.9 Forge / FG 2.1. The same principle recurs across generations.
  Cross-reference: the same hazard is why ports prefer events over coremods where possible
  (`1.8.9fix/docs/ARCHITECTURE.md` §Why no ASM).
- Mod-specific: the held-item transformer is 1.8.9fix-specific and was later removed.

## Verification
- BUILD_VERIFIED + harness: offline BakeTest / TxTest triple-namespace harness passes
  (`CHECKPOINTS.md` §2026-09-18).
- RUNTIME: production log then showed both "patched ItemLayerModel..." lines after the fix
  (`CHECKPOINTS.md` §2026-09-18 "bow-lines" entry: "log shows both 'patched ItemLayerModel...'
  lines in production"). This is runtime-log evidence, though the feature was subsequently removed.

## Evidence
- `1.8.9fix/docs/CHANGELOG.md` §1.0.0 "Coremod production fix".
- `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-18 "bow-lines" and "v7-minimal"/"v8" entries.
- `offhand-189fix.md` §G ("Coremod production deobf issue"), §K ("Coremod transformers run
  before FML runtime deobfuscation ... relevant if coremods are ever reintroduced").

## Limitations
- Root cause is documented; no independent re-derivation. The feature was removed, so the final
  shipped mod has no coremod (see MIXIN-013).
- The exact "harvested Mojang-stable names" mechanism is only summarized, not reproduced.

---

# MIXIN-013 — Coremod later removed; "no ASM, no coremod" preferred when an event reaches the interception point

## Origin
- Original mod: 1.8.9fix / Legacy Fixer
- Original Minecraft version: NOT STATED (fix project)
- Target Minecraft version: 1.8.9
- Source document: `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 "REMOVED held-item coremod"; `1.8.9fix/docs/CHANGELOG.md` §1.0.0; `1.8.9fix/docs/ARCHITECTURE.md` §Basics/§Why no ASM
- Relevant section: `1.8.9fix/docs/CHECKPOINTS.md` first entry "REMOVED held-item coremod per user"

## Problem
The held-item render coremod's dark-seam-vs-gap trade "proved unresolvable inside baked quads
to the user's eye" (`1.8.9fix/docs/CHANGELOG.md`), and the user decided to remove the coremod.

## Root Cause
The visual defect could not be resolved within the baked-quad approach; the residual gaps were
also present without the mod ("mod-removed baseline ... shows the same flickering gaps —
pre-existing pipeline look, not our regression"; `CHECKPOINTS.md` §2026-09-19 CLOSED). This is
a design/scope outcome rather than an ASM bug.

## Incorrect Approaches
- Continued geometry sealing v1→v9; each fix "bought a new artifact" (`CHECKPOINTS.md`
  §2026-09-18 v7-minimal). Preserved as a failed approach. Also the depth-clamp theory caused
  coplanar z-fight flicker and was reverted.

## Correct Solution
Remove the coremod entirely: delete `src/.../coremod/` (BakePort, Transformer, Coremod),
remove the `FMLCorePlugin` manifest entry and launchwrapper/ASM deps from `build.gradle`, and
clean docs; the mod reverts to event-only fixes (`CHECKPOINTS.md` §2026-09-19). The resulting
jar "holds exactly JoinGuard/JoinHoldScreen/LegacyFixerMod/PotionShiftGuard, manifest has no
FMLCorePlugin" (`CHECKPOINTS.md` §2026-09-19).

## Technical Explanation
The project's stated rule: "fix with events wherever an event reaches the interception point"
(`ARCHITECTURE.md` §Why no ASM). The world-join fix uses one cancellable `GuiOpenEvent`; the
potion-shift backport uses `InitGuiEvent.Post` + `ClientTickEvent END` with
`ObfuscationReflectionHelper` — "no bytecode or access-transformer changes needed". A coremod
is justified only as "the documented exception — no event reaches those points"
(`CHANGELOG.md` §1.0.0), and the exception was ultimately removed.

## Applicability
- Universal: prefer Forge events + reflection over coremods/ASM when the interception point is
  reachable; remove dead coremods rather than shipping unreachable transformation code.
- Minecraft-version-specific: the events/fields cited are 1.8.9-specific.
- Forge-version-specific: 1.8.9 Forge events.
- Mod-specific: Legacy Fixer-specific.

## Verification
- BUILD_VERIFIED: `gradlew build --offline` success after removal; jar contents verified
  (exactly the four classes, no `FMLCorePlugin`) (`CHECKPOINTS.md` §2026-09-19).
- RUNTIME: deployed to Prism `1.8.9(6)/mods` (`CHECKPOINTS.md` §2026-09-19 REMOVED).

## Evidence
- `1.8.9fix/docs/CHECKPOINTS.md` §2026-09-19 REMOVED / §CLOSED.
- `1.8.9fix/docs/CHANGELOG.md` §1.0.0.
- `1.8.9fix/docs/ARCHITECTURE.md` §Basics / §Why no ASM.
- `offhand-189fix.md` §C, §I, §P item 1.

## Limitations
- Contradiction recorded in the audit: `ARCHITECTURE.md` still says "No ASM, no coremod" while
  the changelog retains the coremod history (`offhand-189fix.md` §P item 1). The authoritative
  current state is the removal checkpoint.
- The held-item feature was removed, so no shipped coremod remains to study.

---

# MIXIN-014 — JEI access-transformer re-derivation: entry count 6 vs 7, private `renderModel`, `META-INF/*_at.cfg`

## Origin
- Original mod: JustEnoughItems (JEI) 3.14.8
- Original Minecraft version: 1.10.2 (Forge 12.18.3.2254, MCP snapshot_20161111)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318, MCP stable_22)
- Source document: `JEI/JEI-1.8.9/src/main/resources/jei_at.cfg`; `JEI/PORTING/API_DELTA.md` §B; `JEI/PORTING/STATE.md` §Gates passed (Phase 2); `JEI/PORTING/PORTING_LOG.md` (S1); `jei.md` §P item 4
- Relevant section: `JEI/PORTING/API_DELTA.md` §B ("Member-level P0/P1 resolutions")

## Problem
The 1.10.2 access transformer had to be re-derived for 1.8.9 stable_22 SRG. Documentation
records inconsistent entry counts, and `RenderItem.renderModel` turned out to be private in
1.8.9 (making the AT load-bearing).

## Root Cause
Mapping change `snapshot_20161111` → `stable_22` requires SRG re-derivation
(`JEI/PORTING/ASSUMPTIONS.md` item 7). In 1.8.9, `RenderItem.renderModel(IBakedModel,int)` and
`(IBakedModel,ItemStack)` are **private** ("the AT is load-bearing, not cosmetic",
`API_DELTA.md` §B). The count discrepancy (6 documented vs 7 actual rules) is recorded in the
audit as a contradiction and not resolved (`jei.md` §P item 4).

## Incorrect Approaches
- Assuming field SRGs needed changing: "AT field entries need NO SRG change (fields.csv:
  `field_146999_f`=xSize, `field_147000_g`=ySize, `field_147003_i`=guiLeft, `field_147009_r`=guiTop,
  `field_146226_p`=isEnabled — identical; GuiContainer/GuiTextField packages unchanged)"
  (`API_DELTA.md` §B). The only repathing needed was for the two `RenderItem` method entries.
- Documentation counts of "6 entries" (STATE Phase 2; FEATURE_LEDGER F20; TEST_MATRIX) vs the
  actual file's 7 rules — the docs were not corrected (`jei.md` §P item 4).

## Correct Solution
Re-derive the AT against stable_22: keep the 4 field entries verbatim; repath the two
`RenderItem` method entries to `client/renderer/entity/RenderItem` with SRG
`func_175035_a`/`func_175036_a` (confirmed in `joined.srg` with identical descriptors; MCP name
`renderModel` in stable_22 methods.csv). Actual file content (`jei_at.cfg`):
4 × `GuiContainer` fields, 1 × `GuiTextField` field (`field_146226_p isEnabled`), 2 ×
`RenderItem.renderModel` methods = 7 transform rules. Wire it via FG `accessTransformer` and
the `FMLAT` manifest entry, renaming the cfg into `META-INF/` at processResources.

## Technical Explanation
ATs reference SRG names and descriptors; when the target mapping changes, every entry must be
re-verified. Fields that did not move keep their SRG; classes that moved (RenderItem from
`renderer` to `renderer.entity`) need repathing. Because `renderModel` is private in 1.8.9, the
AT is required for the port to call it. FML loads ATs from `META-INF` (FMLAT manifest entry).
The runtime log confirms 7 rules loaded.

## Applicability
- Universal: AT re-derivation is mandatory whenever the MCP mapping changes; verify SRG
  per-entry and re-check entry counts against the docs.
- Minecraft-version-specific: 1.10.2 → 1.8.9 mapping/package moves.
- Forge-version-specific: FG 2.1 `accessTransformer` + FMLAT.
- Mod-specific: the exact AT entries are JEI-specific.

## Verification
- BUILD_VERIFIED: `compileJava`/`build --offline` GREEN; reobf jar 467 KB (`PORTING_LOG.md` §Tests).
- RUNTIME: server log `Found 7 rules from AccessTransformer mod jar file ... jei_at.cfg`
  (`jei.md` §C/§P; `JEI/JEI-1.8.9/run/logs/fml-server-latest.log`). This is runtime-log evidence
  that the AT loaded with 7 rules.

## Evidence
- `JEI/JEI-1.8.9/src/main/resources/jei_at.cfg` lines 1–15.
- `JEI/PORTING/API_DELTA.md` §B.
- `JEI/PORTING/STATE.md` §Gates passed Phase 2.
- `JEI/PORTING/PORTING_LOG.md` S1.
- `jei.md` §P item 4 (count contradiction).

## Limitations
- The 6-vs-7 count discrepancy remains unresolved in the documentation; the actual file (7
  rules) and the runtime log (7 rules) are the observable truth.
- `jei.md` records the port as uncommitted and with all TEST_MATRIX rows `untested`; the AT
  loading is evidenced but feature behavior is not exhaustively verified.

---

# MIXIN-015 — FML coremod manifest: `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` + `FMLAT`

## Origin
- Original mod: Friendly Chests (1.12.2 coremod → 1.8.9 coremod)
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9
- Source document: `Friendly-Chests-1.8.9/build.gradle` lines 44–55; `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §Build status; `baubles-friendlychests.md` §K
- Relevant section: `Friendly-Chests-1.8.9/build.gradle` `jar { manifest { attributes(...) } }`

## Problem
A coremod must be discovered by FML and its access transformer must be loaded; the AT file must
also be visible at compile time (to widen private members for the transformer code).

## Root Cause
Not a defect — a wiring requirement. FML discovers a coremod via the `FMLCorePlugin` manifest
entry; a mod that contains both a coremod and an `@Mod` must declare
`FMLCorePluginContainsFMLMod`; ATs are loaded via the `FMLAT` manifest entry from `META-INF`.

## Incorrect Approaches
None documented.

## Correct Solution
In `build.gradle`:
- `minecraft { accessTransformer 'src/main/resources/friendly_chests_at.cfg' }` so the AT applies
  at deobf time (compile access) (`build.gradle` line 28).
- `processResources { rename '(.+_at.cfg)', 'META-INF/$1' }` so FML loads it from `META-INF`
  (`build.gradle` lines 44–45).
- `jar { manifest { attributes('FMLCorePlugin': 'com.wassi.friendlychests.asm.ASMHandler',
  'FMLCorePluginContainsFMLMod': 'true', 'FMLAT': 'friendly_chests_at.cfg') } }`
  (`build.gradle` lines 48–55).
The built jar's manifest was verified to carry `FMLCorePlugin/ContainsFMLMod/FMLAT`
(`PORT_STATUS.md` §Build status).

## Technical Explanation
`FMLCorePlugin` names the `IFMLLoadingPlugin` implementation to load early. The
`...ContainsFMLMod` flag tells FML the jar also carries a normal `@Mod`. `FMLAT` names the
access transformer file (expected under `META-INF`), which FML applies to vanilla classes. The
FG `accessTransformer` declaration is a separate compile-time convenience so the coremod code
can reference the widened members.

## Applicability
- Universal: applying to any 1.8.9 Forge coremod + AT jar.
- Minecraft-version-specific: 1.8.9 FML manifest conventions.
- Forge-version-specific: 1.8.9 Forge / FG 2.1.
- Mod-specific: the plugin class and cfg name are Friendly Chests-specific.

## Verification
- BUILD_VERIFIED: `build --offline` SUCCESSFUL; "Manifest verified (FMLCorePlugin/
  ContainsFMLMod/FMLAT), classes + META-INF AT verified" (`PORT_STATUS.md` §Build status).
- RUNTIME: the AT was confirmed loaded in-game ("Loaded 3 rules"; `PORTING_LOG.md` §"Session 7").
  The coremod's transformations were exercised by the passing feature tests (`PORT_STATUS.md`
  §Latest test result), though the audit notes the manifest verification itself is inspection-based.

## Evidence
- `Friendly-Chests-1.8.9/build.gradle` lines 28, 44–55.
- `Friendly-Chests-1.8.9/docs/PORT_STATUS.md` §Build status.
- `baubles-friendlychests.md` §K (coremod/AT description), §O (inspection caveat).

## Limitations
- `PORT_STATUS.md` §Build status verification is inspection (not runtime) for the manifest
  itself (`baubles-friendlychests.md` §O).
- The audit notes `Friendly-Chests-1.8.9/docs/ARCHITECTURE.md` §5 is stale ("Planned 1.8.9 hook
  set (NOT yet implemented)") vs the implemented state; do not cite §5 for wiring.

---

# MIXIN-016 — FML `SideTransformer` rules (cross-reference)

## Origin
- Original mod: this knowledge is about FML's own side-stripping transformer; in-scope sources
  are mekanism and ic2-classic ports
- Original Minecraft version: 1.7.10 / 1.10.2 (sources)
- Target Minecraft version: 1.8.9
- Source document: `mekanism/PORTING/API_DELTA.md` "FML `SideTransformer` rules (verified in source)"; `mekanism.md` §K; `ic2-classic.md` §K; `Minecraft-1.8.9-Mod-Porting-Framework/staging/_audit/_HARVEST_knowledge.md` line 1625
- Relevant section: `mekanism.md` §K "General Forge"

## Problem
Client-only classes/fields/methods annotated with `@SideOnly(CLIENT)` behave badly when loaded
on a dedicated server, because FML's `SideTransformer` strips them.

## Root Cause
Documented (verified in source per the citing doc): a class annotated `@SideOnly(CLIENT)` that
is loaded on the SERVER throws `RuntimeException`; a field/method annotated `@SideOnly(CLIENT)`
is removed on the server. Removing a static field does not clean `<clinit>`, leaving a dangling
`putstatic` → `NoSuchFieldError` (`mekanism.md` §K; `_HARVEST_knowledge.md` line 1625).
Also cited: `ModelResourceLocation` is client-only; eagerly constructing it server-side throws
`NoClassDefFoundError` via Forge `SideTransformer` (`ic2-classic.md` §K; harvest line 1155).

## Incorrect Approaches
- Relocating client-only code only partially / relying on annotations alone — mekanism instead
  "relocated client-only code to client proxy classes rather than annotated"
  (`mekanism.md` §I, citing `PORTING_LOG.md` FIX-1/FIX-2).

## Correct Solution
Cross-reference: this is FML's own transformer, owned by the FML coremod registration rather
than by a user mod. The recommended mitigation in the cited port was to move client-only code
into client proxy classes rather than annotate it. The subsystem extraction file that owns FML
transformer registration should carry the full record; this entry is the cross-reference from
the Mixins/ASM/AT subsystem.

## Technical Explanation
`SideTransformer` is FML's coremod transformer that enforces side separation at class load:
it removes members or rejects classes mismatched to the current side. Because it happens at
load time, static initializers that reference removed members fail.

## Applicability
- Universal: any mod with server/client split code must not rely on annotations that the
  transformer strips in ways that break `<clinit>`.
- Minecraft-version-specific: FML 1.8.9 behavior (the mechanism generalizes across FML versions).
- Forge-version-specific: FML.
- Mod-specific: the mekanism/ic2 examples are cited as evidence, but this is FML behavior.

## Verification
- Documented as "verified in source" by the citing doc (`mekanism/PORTING/API_DELTA.md`).
- Corroborated by a mekanism server crash report cited in `mekanism.md` §K.
- No independent re-derivation performed for this extraction.

## Evidence
- `mekanism/PORTING/API_DELTA.md` "FML `SideTransformer` rules (verified in source)".
- `mekanism.md` §I, §K.
- `ic2-classic.md` §K (`ModelResourceLocation` / `NoClassDefFoundError`).
- `_HARVEST_knowledge.md` lines 1155, 1625.

## Limitations
- This record is a cross-reference; it is **not** an independently verified re-derivation. The
  extraction file that owns FML transformer registration should hold the authoritative entry.
- The exact FML source lines are not cited here beyond the doc heading.

---

## Open Questions

1. **MIXIN-005** root cause for "a mixin must never extend its own target" is not documented;
   only the empirical rule and the resulting startup crash are recorded.
2. **MIXIN-002 / MIXIN-003** conflict: CleanMix 0.7.2 rejects classic refmaps, yet 1.10.2-era
   Mixin setups use them. Which Mixin/CleanMix versions accept which format is not established
   here. The docs also retain a contradictory "refmap field entry is load-bearing" note.
3. **MIXIN-014** entry count: docs say 6 AT entries, the file and runtime log say 7. The
   discrepancy is recorded but unresolved.
4. **MIXIN-012** the exact "harvested Mojang-stable names, detected structurally" implementation
   is summarized only; the code was later deleted.
5. **MIXIN-016** is a cross-reference; whether another extraction file owns FML `SideTransformer`
   registration is unconfirmed (no extraction files were present at write time).
6. Whether the AP-less SRG-direct technique (MIXIN-001/002) is required on other FG/Gradle
   combinations is not stated; only the FG 2.1 / Gradle 2.7 contract is evidenced.
7. No source document establishes the mixin package-ownership mechanism beyond the observed
   `IllegalClassLoadError` (MIXIN-006); the Mixin-specific cause is inferred by the original
   author and not independently verified.
