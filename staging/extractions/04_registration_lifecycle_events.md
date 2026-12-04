# 04 — Registration, Lifecycle & Event-Bus Extractions (Minecraft 1.8.9 / Forge 11.15.1.2318)

Scope: `@ObjectHolder` force-loading and the static-field `<clinit>` hazard, FML `SideTransformer`
client-only leakage, event-bus registration semantics (FML vs Forge bus, instance vs Class), `@Mod`
lifecycle/proxy, capability attach events, `FMLMissingMappingsEvent`/`MissingMapping.remap`,
registry-name migration, `IForgeRegistryEntry`, and item/block registry naming.

Each record is derived only from the cited documents. A passing compile is recorded as
`BUILD_VERIFIED`; no record claims runtime/gameplay proof unless the source explicitly logged a
runtime test.

---

# REG-001 — `@SideOnly(CLIENT)` class loaded on the server throws via FML `SideTransformer`
## Origin
- Original mod: Mekanism
- Original Minecraft version: 1.7.10 (PORTING_LOG entries are prefixed "Original (1.7.10)"; `PORTING/API_DELTA.md` line 3 describes the tree itself as "already 1.8.9 code")
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318, MCP stable_22)
- Source document: `mekanism/PORTING/API_DELTA.md`
- Relevant section: `## Side-safety (the dominant bug class in this tree)` → `### FML `SideTransformer` rules (verified in source)`
## Problem
A class annotated `@SideOnly(Side.CLIENT)` that is loaded on the dedicated server causes FML to
abort the load.
## Root Cause
FML's `SideTransformer` rewrites mod classes at load time. A class annotated `@SideOnly(CLIENT)` is
rejected on the server with `RuntimeException` ("Attempted to load class … for invalid side
SERVER"). The same transformer *removes* fields and methods annotated `@SideOnly(CLIENT)` on the
server. Documented as "verified in source" (`API_DELTA.md`).
## Incorrect Approaches
None documented for the class-level case.
## Correct Solution
Ensure `@SideOnly(Side.CLIENT)` classes are reached only from client-only code paths (client proxy
/ client-only classes), never from a class that the dedicated server loads.
## Technical Explanation
Because the transform is applied when the class is loaded, any server-side load — direct reference,
verified class registration, or reflective `Class.forName` — is enough to trigger the failure.
Mekanism's dominant bug class is described as client-only types appearing in server-loaded classes
(`API_DELTA.md`: "the dominant bug class in this tree").
## Applicability
- Universal: Yes — the FML `SideTransformer` mechanism applies to every 1.8.9 mod.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: FML as shipped with Forge `11.15.1.2318`; the rule is stated for that exact jar.
- Mod-specific: No.
## Verification
Server-side load/reachability is what is verified, not gameplay: `mekanism/PORTING/PORTING_LOG.md`
FIX-1 test line "`net.minecraft.client` and invalid-side patterns gone from the server log"; caveat
documented at `ASSUMPTIONS.md` assumption 3 ("`@SideOnly` is not safe on static fields with
initializers"). `BUILD_VERIFIED`; the dedicated-server boot is log-verified, not user-gameplay-verified for this record.
## Evidence
- `mekanism/PORTING/API_DELTA.md` → `## Side-safety (the dominant bug class in this tree)` → `### FML `SideTransformer` rules (verified in source)`.
- `staging/_audit/mekanism.md` → line 229 (same quote, with the corroborating crash report `crash-2026-11-14_11.56.18-server.txt`).
- `mekanism/PORTING/ASSUMPTIONS.md` → `Assumptions made (logged, reversible)` item 3.
## Limitations
The source does not enumerate a complete list of `@SideOnly(CLIENT)` vanilla/Forge types; the table
in `API_DELTA.md` is described as the set relevant to this port. Method/field-level behaviour is
covered separately (REG-003, REG-005).

---

# REG-002 — `@ObjectHolder` classes are force-loaded in preInit, so any client-only member crashes the server
## Origin
- Original mod: Mekanism
- Original Minecraft version: 1.7.10 (per PORTING_LOG "Original (1.7.10)" entries)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `mekanism/PORTING/API_DELTA.md`; `mekanism/PORTING/PORTING_LOG.md`
- Relevant section: `API_DELTA.md` → `### Server path that force-loads mod classes`; `PORTING_LOG.md` → `## FIX-1 — client-only state mappers in common `@ObjectHolder` classes`
## Problem
Common (non-side-specific) `@ObjectHolder` classes that contain client-only members crash the
dedicated server even though no client code calls them, because Forge loads the whole class.
## Root Cause
`ObjectHolderRegistry.findObjectHolders` (reached via `ObjectHolderRegistry.scanTarget` /
`Loader.preinitializeMods`) calls `Class.forName(name, true, cl)` for every `@ObjectHolder` class.
`true` runs static initialisers. Any client-only member — a field type, the class initialiser
`<clinit>`, or a non-removed method that touches a client type — then triggers the
`SideTransformer` failure from REG-001. In the observed case the class declared
`private static final IStateMapper …` and called `ModelLoader.setCustomStateMapper(...)` inside
`register()`; `IStateMapper`/`StateMapperBase` are `@SideOnly(CLIENT)`.
## Incorrect Approaches
Keeping the client-only state-mapper field/method inside the common `@ObjectHolder` class (the
original shape) — it crashes the dedicated server.
## Correct Solution
Remove client-only imports/fields/`ModelLoader` calls from the common `@ObjectHolder` classes and
move the client-only registration into the client proxy (`ClientProxy.registerBlockRenders()` and
`GeneratorsClientProxy.registerBlockRenders()` in Mekanism).
## Technical Explanation
`@ObjectHolder` discovery is a pre-init, class-loading pass, so "the field is never read on the
server" does not help: loading the class is the trigger. Relocating the code to a class that is only
loaded on the client avoids the class-load entirely.
## Applicability
- Universal: Yes for any mod whose `@ObjectHolder` classes mix client-only members.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge/FML 11.15.1.2318 (`ObjectHolderRegistry` behaviour).
- Mod-specific: The specific `IStateMapper`/`ModelLoader` symbols are Mekanism's, but the pattern generalises.
## Verification
Mekanism FIX-1 test: "`net.minecraft.client` and invalid-side patterns gone from the server log";
server reaches the end of preInit. `BUILD_VERIFIED` (server log), not a gameplay test.
## Evidence
- `mekanism/PORTING/API_DELTA.md` → `### Server path that force-loads mod classes`.
- `mekanism/PORTING/PORTING_LOG.md` → `## FIX-1 — client-only state mappers in common `@ObjectHolder` classes` (`@ObjectHolder` classes force-loaded during `preinitializeMods`).
- `staging/_audit/mekanism.md` → line 228 (with crash report `crash-2026-11-14_11.56.18-server.txt`), line 161 (FIX-1), line 128 (P0-1).
## Limitations
The exact Forge internal line numbers are not quoted in the docs beyond `ObjectHolderRegistry` /
`Loader.preinitializeMods`. The class-load order relative to other mods is not documented.

---

# REG-003 — `@SideOnly(CLIENT)` on a static field with an initializer leaves a dangling `<clinit>` `putstatic`
## Origin
- Original mod: Mekanism
- Original Minecraft version: 1.7.10 (per PORTING_LOG "Original (1.7.10)" entries)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `mekanism/PORTING/API_DELTA.md`; `mekanism/PORTING/PORTING_LOG.md`
- Relevant section: `API_DELTA.md` → `### FML `SideTransformer` rules`; `PORTING_LOG.md` → `## FIX-2 — client-only model fields in common item classes`
## Problem
Marking a static client-only field `@SideOnly(CLIENT)` appears to remove it from the server class,
but the class initialiser still runs and fails with `NoSuchFieldError`.
## Root Cause
`SideTransformer` removes a `@SideOnly(CLIENT)` static field on the server, but it does **not** clean
the `<clinit>` code that initialises it. The initialiser therefore still executes a dangling
`putstatic` to the removed field → `NoSuchFieldError`. Observed with
`ItemWalkieTalkie.OFF_MODEL`/`CHANNEL_MODELS` and `ItemCraftingFormula.MODEL`/`INVALID_MODEL`/
`ENCODED_MODEL`, which were `public static ModelResourceLocation` fields with initialisers; items are
registered in preInit, so the classes load on the server.
## Incorrect Approaches
Using `@SideOnly(CLIENT)` on the static field — "is *not* a fix: `SideTransformer` removes the field
but leaves the `<clinit>` `putstatic`, giving `NoSuchFieldError`."
## Correct Solution
Move the model locations (and the method that uses them, e.g. `getWalkieTalkieModel(int)`) into a
client-only class (`ClientProxy`) and update the client references.
## Technical Explanation
Field removal and initialiser rewriting are separate transformer steps; only *method* removal also
removes the body and its client references (`API_DELTA.md`: "Method removal *is* safe (the body, and
its client references, disappear)"). A static initialiser is not a removable method in this sense.
## Applicability
- Universal: Yes (any 1.8.9 mod with client-only static fields with initialisers).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: FML 11.15.1.2318.
- Mod-specific: No.
## Verification
Mekanism FIX-2 test: "server boots past item registration." `BUILD_VERIFIED` (server boot), not gameplay.
## Evidence
- `mekanism/PORTING/API_DELTA.md` → `### FML `SideTransformer` rules (verified in source)`.
- `mekanism/PORTING/PORTING_LOG.md` → `## FIX-2 — client-only model fields in common item classes`.
- `mekanism/PORTING/ASSUMPTIONS.md` → item 3 ("`@SideOnly` is not safe on static fields with initializers").
## Limitations
Whether instance fields behave the same is not stated; the documented case is static fields.

---

# REG-004 — `@ObjectHolder` public-field injection happens AFTER preInit (fields are null during preInit)
## Origin
- Original mod: Baubles (source tree "1.12.2 (1.5.2)")
- Original Minecraft version: 1.12.2 / Baubles 1.5.2 (source target 1.8.9)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `## M3a - Item visuals (ring name + model + held size)` → "Model registration" bullet; also `baubles/Baubles 1.8.9/RENDERING.md` → `## Item model`
## Problem
A `@ObjectHolder`-annotated field is `null` when read during `preInit`.
## Root Cause
`@ObjectHolder` injection runs **after** preInit (documented as verified "in `Loader`"). Code in
preInit that reads the holder field (e.g. the item model-bound path via `ItemRing.RING`) sees `null`.
## Incorrect Approaches
Reading the `@ObjectHolder`-annotated field during preInit (the source pattern relied on it being
populated).
## Correct Solution
Inside preInit, look the object up with `GameRegistry.findItem(MODID, name)` instead of the holder
field; the model bind uses `ModelLoader.setCustomModelResourceLocation` at the end of preInit.
## Technical Explanation
The holder field is only valid once Forge has performed injection after the preInit phase; preInit
code must resolve objects through the registry directly.
## Applicability
- Universal: Yes for 1.8.9 `@ObjectHolder` users.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge/FML 11.15.1.2318.
- Mod-specific: No.
## Verification
Documented as a "LIFECYCLE hazard, documented" in the M3a section; the build was green
(`BUILD_VERIFIED`), client visual test was "AWAITING USER TEST" at that entry. Not runtime-proven in the log text quoted.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M3a - Item visuals…` ("`GameRegistry.findItem(MODID, name)` is used instead of the ObjectHolder field: injection happens AFTER preInit").
- `staging/_audit/baubles-friendlychests.md` → K section (same statement).
## Limitations
The exact `Loader` injection call site is not quoted; only the ordering claim is.

---

# REG-005 — A `@SideOnly(CLIENT)`-stripped method is absent on the server → `NoSuchMethodError`
## Origin
- Original mod: BuildCraft
- Original Minecraft version: 1.5.2 (BuildCraft 3.7.4)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md`
- Relevant section: `## Slice 7 behavioral notes` item 32
## Problem
A direct call to `World.getCombinedLight` / `IBlockAccess.getCombinedLight` compiles but throws at
runtime on the dedicated server.
## Root Cause
`IBlockAccess` declares `getCombinedLight` `@SideOnly(CLIENT)`, and Forge strips it from the dedicated-server `World`. A direct call therefore compiles but throws `NoSuchMethodError` in `runServer`.
## Incorrect Approaches
Calling `World.getCombinedLight` directly (compiles, then `NoSuchMethodError` on server).
## Correct Solution
Route the call through a side-aware proxy: a base proxy method that returns 0, overridden on the
client (`CoreProxy.getPackedLight` / `CoreProxyClient` override, in BuildCraft).
## Technical Explanation
This is the method-level counterpart to the field-level hazard in REG-003: `SideTransformer` removes
the annotated member from the server class, so a caller that survived compilation links against a
member that no longer exists.
## Applicability
- Universal: Yes (any direct server call to a `@SideOnly(CLIENT)` method).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318 (server-stripped `World.getCombinedLight`).
- Mod-specific: The example symbol is BuildCraft's light-sampling code.
## Verification
Documented as the reason for the proxy ("a direct call compiles but throws `NoSuchMethodError` in
`runServer`"). `BUILD_VERIFIED`; server smokes referenced in the same doc.
## Evidence
- `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md` → `## Slice 7 behavioral notes` item 32.
- `staging/_audit/buildcraft.md` → line 439 ("`IBlockAccess.getCombinedLight` is `@SideOnly(CLIENT)` and stripped from the…").
## Limitations
The exact exception stack is not reproduced; the doc states compile-passes/runtime-throws.

---

# REG-006 — Eager server-side allocation of client-only `ModelResourceLocation` → `NoClassDefFoundError`
## Origin
- Original mod: IC2 Classic
- Original Minecraft version: 1.10.2 (source `IC2Classic-1.7.10…` history also present; the delta is written 1.10.2 → 1.8.9)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`
- Relevant section: `### 1.31 Electric items / batteries (L-063a) deltas verified during Slice L-063a`
## Problem
An item that constructs a `ModelResourceLocation` array eagerly crashes the dedicated server, even
though the array is only used for client models.
## Root Cause
`ModelResourceLocation` is client-only; eagerly constructing `new ModelResourceLocation[5]` runs the
client-only type during server class loading and Forge `SideTransformer` produces
`NoClassDefFoundError` on the dedicated server.
## Incorrect Approaches
Declaring the field with an eager array allocation (`new ModelResourceLocation[5]`) — crashes the server.
## Correct Solution
Keep the array as `Object[]` and allocate/construct the `ModelResourceLocation`s lazily inside the
`@SideOnly(CLIENT)` model methods.
## Technical Explanation
Same root mechanism as REG-001/REG-003: the client-only type is touched during class load. Deferring
construction into a client-only method keeps the type out of the server-loaded code path.
## Applicability
- Universal: Yes (any eager construction of a client-only type in server-loaded code).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: FML 11.15.1.2318 (`SideTransformer`).
- Mod-specific: The `Object[]` workaround pattern is IC2's.
## Verification
"rev1 smoke crash" is cited as the evidence; the fix is recorded with the `[J]` (javap/build) tag.
`BUILD_VERIFIED`; the crash is a runtime server event but is described in the delta table, not reproduced here.
## Evidence
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.31 …` (`ModelResourceLocation` (client-only) held in an item field).
- `staging/_audit/ic2-classic.md` → line 304.
## Limitations
The exact crash log text is not quoted in the delta (only "rev1 smoke crash" is cited).

---

# REG-007 — `EventBus.register(Class)` silently registers nothing on 1.8.9
## Origin
- Original mod: Friendly Chests
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md`
- Relevant section: `## 2026-09-13 — Session 9: fix loop #5 (migration never ran — ROOT CAUSE FOUND)`
## Problem
Handlers were never invoked; no error was logged. A migration `ChunkDataEvent.Load`/`Save` handler
"never executed once" across several sessions and fix loops.
## Root Cause
`EventBus.register(Class)` inspects `java.lang.Class`'s methods, finds no `@SubscribeEvent` (the 1.12.2
static-handler pattern does not exist in 1.8.9), and registers **NOTHING** — silently. Registration
failure produced no message, so the migration appeared to run while doing nothing.
## Incorrect Approaches
Porting the 1.12.2 static-handler registration idiom (`register(SomeHandler.class)` with `static`
`@SubscribeEvent` methods) — silently no-op on 1.8.9.
## Correct Solution
1.8.9-idiomatic registration: a public constructor, instance `@SubscribeEvent` methods, and
`register(new ChestMigrationHandler())`.
## Technical Explanation
Registration is reflective over the passed `Class` object. A `Class` literal does not carry per-method
event-subscriber metadata the way an instance scan does in this bus implementation, so nothing is
matched; the empty registration is not diagnosed.
## Applicability
- Universal: Yes (any 1.8.9 mod that registers a `Class` instead of an instance).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge/FML 11.15.1.2318 event bus.
- Mod-specific: No.
## Verification
Friendly Chests Session 9 evidence: "NO 'Migrated' line ever appeared"; the registration fix made the
"Migrated" lines appear (Sessions 9–11). Runtime behaviour was user-tested on a clean fixture
(Session 11: `Migrated 2+6+3+7+1+1+1+1 = 22`). This is one of the few records with logged runtime evidence.
## Evidence
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 9` and `## Session 11`.
- Corroboration (config listener): `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M2` Config bullet ("static Class registration silently fails on 1.8.9 per env rule").
- Corroboration (rule): `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.11` ("use an **instance**, never `register(Class)`"); `actually additions/PORTING/API_DELTA.md` → project-rule reference; `staging/_audit/refined-storage.md` → `C3` ("static-Class registration FORBIDDEN").
## Limitations
The documents do not explain the precise internal reason the `Class` path matches nothing beyond the
method-inspection description.

---

# REG-008 — Two distinct buses: FML lifecycle bus vs `MinecraftForge.EVENT_BUS`
## Origin
- Original mod: Applied Energistics 1 (and cross-cutting)
- Original Minecraft version: 1.5.2 → 1.8.9
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `archive/Applied Energistics 1/AE-1.8.9/PORTING/API_DELTA.md`
- Relevant section: `## 3` (event bus), summarised in `staging/_audit/_HARVEST_knowledge.md` §K ("Two event buses: FML lifecycle vs `MinecraftForge.EVENT_BUS`")
## Problem
Registering a handler on the wrong bus means it never fires.
## Root Cause
1.8.9 has two separate event systems: FML lifecycle events (`FMLPreInitializationEvent`,
`FMLInitializationEvent`, `FMLPostInitializationEvent`, `FMLServerStartingEvent`, etc.) delivered to
`@Mod.EventHandler` methods, and Forge gameplay events posted on `MinecraftForge.EVENT_BUS` and
handled by `@SubscribeEvent` subscribers.
## Incorrect Approaches
Treating all events as one bus (e.g. subscribing to a lifecycle event with `@SubscribeEvent`, or
trying to receive a gameplay event through `@Mod.EventHandler`).
## Correct Solution
Route lifecycle events through `@Mod.EventHandler` methods on the `@Mod` class; register gameplay
event handlers on `MinecraftForge.EVENT_BUS` (see REG-007 for instance registration).
## Technical Explanation
The two buses are populated at different times and dispatched by different infrastructure; a handler
registered on the wrong one is simply never called.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: No.
## Verification
Documented as a project rule; not independently runtime-tested in the audit. `BUILD_VERIFIED` at best.
## Evidence
- `archive/Applied Energistics 1/AE-1.8.9/PORTING/API_DELTA.md` → `## 3` (cited via `staging/_audit/_HARVEST_knowledge.md` §K "Two event buses").
- `staging/_audit/ae1-189.md` → line 154.
## Limitations
The audit's harvested line points to `API_DELTA.md` §3 without quoting the full section; details beyond the two-bus split are not reproduced here.

---

# REG-009 — `@PreInit`/`@Init`/`@PostInit`/`@ServerStarting` are gone → `@Mod.EventHandler`
## Origin
- Original mod: BuildCraft (also Thermal Expansion, Applied Energistics)
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md`
- Relevant section: `## Slice 1 Verified Mappings` (row `@PreInit, @Init, @PostInit, @ServerStarting`)
## Problem
Old lifecycle annotations no longer work; mod initialisers are never called.
## Root Cause
The 1.5.2 annotation model (`@PreInit`, `@Init`, `@PostInit`, `@ServerStarting` on arbitrary methods)
was replaced. `FMLModContainer.gatherAnnotations` scans only `@Mod.EventHandler`.
## Incorrect Approaches
Keeping the 1.5.2 annotation set.
## Correct Solution
Annotate each lifecycle/unloading method with `@Mod.EventHandler` and take the matching
`FML*Event` parameter (e.g. `FMLPreInitializationEvent`, `FMLInitializationEvent`,
`FMLPostInitializationEvent`, `FMLServerStartingEvent`).
## Technical Explanation
Only `@Mod.EventHandler`-annotated methods are discovered by the mod container.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: 1.8.9 (model change from 1.5.2/1.6.4).
- Forge-version-specific: Forge 11.15.1.2318 (`FMLModContainer.gatherAnnotations`).
- Mod-specific: No.
## Verification
Row is in the "Verified Mappings" table (verified against `Mod.java` / `FMLModContainer`). `BUILD_VERIFIED`.
## Evidence
- `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md` → `## Slice 1 Verified Mappings`.
- `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/API_DELTA.md` → `## General (all slices)` (same mapping).
- `staging/_audit/_HARVEST_knowledge.md` → §K ("`@PreInit/@Init/@PostInit` → `@Mod.EventHandler` + FML events").
## Limitations
None documented.

---

# REG-010 — FML requires a public `@Mod` constructor
## Origin
- Original mod: Friendly Chests
- Original Minecraft version: 1.12.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `Friendly-Chests-1.8.9/docs/PORTING_LOG.md`
- Relevant section: `## 2026-09-13 — Session 4: fix loop #1 (mod-construction crash)`
## Problem
First launch crashed during mod loading when the `@Mod` class constructor was `private`.
## Root Cause
FML's `JavaAdapter` "requires a public `@Mod` constructor"; the ported class had a `private` one.
## Incorrect Approaches
`private` (or otherwise non-public) `@Mod` class constructor.
## Correct Solution
Make the `@Mod` class constructor public.
## Technical Explanation
FML instantiates the mod container adapter reflectively, which needs an accessible constructor.
## Applicability
- Universal: Yes.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: FML `JavaAdapter` in Forge 11.15.1.2318.
- Mod-specific: No. The log calls it "self-inflicted, not a port issue".
## Verification
Runtime: first-launch crash, then fixed and redeployed ("Rebuilt, redeployed to `1.8.9(9)`, awaiting retest"). Crash observed at runtime; the fix's runtime success was pending retest at the log entry.
## Evidence
- `Friendly-Chests-1.8.9/docs/PORTING_LOG.md` → `## Session 4`.
- `staging/_audit/baubles-friendlychests.md` → line 331 (`FML `JavaAdapter` requires a public `@Mod` constructor`).
## Limitations
The exact exception name is not quoted (described as "crash during mod loading"; `JavaAdapter` is named as the cause).

---

# REG-011 — No `RegistryEvent.Register<Block/Item>` in 1.8.9 → register during preInit
## Origin
- Original mod: Baubles (also Actually Additions)
- Original Minecraft version: 1.12.2 / 1.11.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `## M2 - Server core` → `### Mod class / proxies / config`
## Problem
Registry events used by the newer source do not exist, so registration code has no event to hook.
## Root Cause
`RegistryEvent.Register<Block/Item>` "does not exist in 1.8.9 (verified absent)"; the registry event
system is a 1.9+ feature. `actually additions/PORTING/ASSUMPTIONS.md` likewise lists `RegistryEvent` under "Absent APIs in 1.8.9".
## Incorrect Approaches
Waiting for a `RegistryEvent.Register` to register items/blocks.
## Correct Solution
Register during preInit via `GameRegistry`/`BlockBase#register()` (see REG-015), with item-model
binding at the end of preInit (see API-003).
## Technical Explanation
Without the event, the preInit phase is the registration window.
## Applicability
- Universal: Yes for ports from 1.9+ that rely on `RegistryEvent`.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: No.
## Verification
"verified absent"; the port moved `ItemRing` registration to preInit. `BUILD_VERIFIED`.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `## M2` → `### Mod class / proxies / config`.
- `actually additions/PORTING/ASSUMPTIONS.md` → `## Cross-version API facts` (Absent APIs list).
- `staging/_audit/actually-additions.md` → line 199.
## Limitations
None documented.

---

# REG-012 — Nested `AttachCapabilitiesEvent.Item` subscriptions never fire; subscribe to the parent event
## Origin
- Original mod: Baubles
- Original Minecraft version: 1.12.2 (Baubles 1.5.2)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `### M2 fix 2: ring right-click silently did nothing (runtime diagnosis via probes)`
## Problem
An item capability was never attached; right-clicking the ring "consumed nothing, equipped nothing,
no crash." Probe 2 showed the item attach handler "NEVER ran for any stack."
## Root Cause
Documented as **not fully resolved**: "Root mechanism not fully explained (registration is silent
either way; the EventBus/EventSubscriptionTransformer path was inspected but the exact Item-vs-Entity
asymmetry is unresolved)". At the observable level: a subscription to the *nested* `AttachCapabilitiesEvent.Item`
never fired, while the parent `AttachCapabilitiesEvent` subscription received all attach events
(including 21 ring-Item events), and the nested-Entity subscription demonstrably worked (player caps
attached). Note: `ARCHITECTURE.md` §adaptations item 3 calls the nested-Item subscription "provably
never fires", which the log itself marks unresolved — a documentation contradiction.
## Incorrect Approaches
Subscribing to the nested `AttachCapabilitiesEvent.Item` type — never fires in this port's experience.
## Correct Solution
Subscribe to the **parent** `AttachCapabilitiesEvent` and filter `instanceof Item`, keeping priority
`LOWEST`, the guard logic, and `getItemStack()` usage. (Behaviour identical to the source intent.)
## Technical Explanation
`AttachCapabilitiesEvent` is **not generic** in 1.8.9; it has `TileEntity`/`Entity`/`Item`
subclasses. For the Item subtype, `getObject()` returns the `Item` (not the stack); use
`getItemStack()`. Root cause of the nested-subscription asymmetry is explicitly unresolved.
## Applicability
- Universal: The parent-subscription workaround is a 1.8.9-side finding; the docs do not assert it generalises to all mods.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318 `EventBus`/`EventSubscriptionTransformer`.
- Mod-specific: The capability is Baubles' `CAPABILITY_ITEM_BAUBLE`; the mechanism is event-level.
## Verification
Probe-driven runtime diagnosis: Probe 3 "receives ALL attach events, including 21 ring-Item events".
All probes reverted ("source scan + javap confirm zero probe code in jar"). Rebuilt GREEN; user re-test pending at the entry. Runtime probes observed, but the root mechanism is unresolved.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### M2 fix 2 …`; `### M1b`/`### Pre-verified for M2` (event not generic; `getObject()` returns `Item`, use `getItemStack()`).
- `baubles/Baubles 1.8.9/ARCHITECTURE.md` → `§adaptations item 3` (the contradictory "provably never fires" claim).
- `staging/_audit/baubles-friendlychests.md` → lines 126–127, 422.
## Limitations
Root cause **not established**. The contradicting `ARCHITECTURE.md` wording is unresolved; `PORTING_LOG.md` §"M2 fix 2" says the mechanism is "unresolved".

---

# REG-013 — `Capability` has no `cast()` in 1.8.9
## Origin
- Original mod: Baubles
- Original Minecraft version: 1.12.2 (Baubles 1.5.2)
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `baubles/Baubles 1.8.9/PORTING_LOG.md`
- Relevant section: `### Pre-verified for M2` and `### Events`
## Problem
`Capability.cast(x)` does not compile in 1.8.9.
## Root Cause
`Capability` has no `cast()` method in 1.8.9 (verified absent).
## Incorrect Approaches
Using `Capability.cast(x)` (the newer-source idiom).
## Correct Solution
Use an unchecked `(T)` cast (`@SuppressWarnings("unchecked")` as needed).
## Technical Explanation
The helper was added after 1.8.9, so the capability lookup result must be cast manually.
## Applicability
- Universal: Yes for ports using `Capability.cast`.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: No.
## Verification
"verified absent"; port compiled green. `BUILD_VERIFIED`.
## Evidence
- `baubles/Baubles 1.8.9/PORTING_LOG.md` → `### Pre-verified for M2` and `### Events` (EventHandlerItem bullet).
- `staging/_audit/baubles-friendlychests.md` → line 125.
## Limitations
None documented.

---

# REG-014 — Registry-name migration via `FMLMissingMappingsEvent` / `MissingMapping.remap` (camelCase ↔ snake_case)
## Origin
- Original mod: Actually Additions
- Original Minecraft version: 1.11.2 (target port); the on-disk 1.8.9 baseline is the r26 fork
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `actually additions/PORTING/API_DELTA.md`; `actually additions/PORTING/ASSUMPTIONS.md`; `actually additions/PORTING/FEATURE_LEDGER.md`
- Relevant section: `API_DELTA.md` → `## 8. Registries / lifecycle`; `ASSUMPTIONS.md` → `## Naming decision (REVOKED — user curates)` and `## Mission parameters` (SAVE COMPAT)
## Problem
1.11.2 uses snake_case registry names (`block_coal_generator`) while the r26 1.8.9 baseline uses
camelCase; changing registry names would orphan saved worlds unless remapped.
## Root Cause
The upstream naming convention differs between versions. `FMLMissingMappingsEvent` is the mechanism
for remapping old registry names to new ones on world load.
## Incorrect Approaches
- A mass rename without a remap table (would break saved worlds).
- Conversely, assuming a remap table is needed when names are *not* changed: `ASSUMPTIONS.md`'s later
  `## Naming decision (REVOKED…)` states "No mass rename, no save-format change, no
  `FMLMissingMappings` table needed" — the decision to keep r26 camelCase was later revoked in favour
  of user curation, leaving `FEATURE_LEDGER.md` row B1 still requiring the remap. The audit flags this
  as a documentation contradiction (see the crosscut audit's §P).
## Correct Solution
Keep existing r26 content under its current names unless the user curates a rename; if renaming to
snake_case is chosen, add an `FMLMissingMappingsEvent` table using `MissingMapping.remap(Item/Block)`
to preserve r26 worlds (SAVE COMPAT for r26 1.8.9 worlds: yes).
## Technical Explanation
`FMLMissingMappingsEvent` + `MissingMapping.remap` are documented as present and identical in 1.8.9
("to be extended for the camelCase→snake_case remap").
## Applicability
- Universal: `FMLMissingMappingsEvent` is a standard Forge 1.8.9 facility.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: The camelCase/snake_case pair is Actually Additions-specific.
## Verification
Present/identical is marked **V** (verified by reading/extracting the real 1.8.9 sources / `javap`).
The actual remap implementation is listed as "todo" in `FEATURE_LEDGER.md` row B1 — not yet implemented. `BUILD_VERIFIED` at most.
## Evidence
- `actually additions/PORTING/API_DELTA.md` → `## 8. Registries / lifecycle`.
- `actually additions/PORTING/ASSUMPTIONS.md` → `## Naming decision (REVOKED — user curates)`; `## Mission parameters`.
- `actually additions/PORTING/FEATURE_LEDGER.md` → row B1.
- `staging/_audit/actually-additions.md` → lines 288–300 (documents the contradiction).
## Limitations
The remap table was never implemented in the documented state; whether the remap works was not verified.

---

# REG-015 — Item/block registration API: `GameRegistry.registerBlock/registerItem` + `setRegistryName`, lowercase names, `GameData` mod-id prefixing
## Origin
- Original mod: Actually Additions / BuildCraft / Applied Energistics / Thermal Expansion (all 1.8.9 ports)
- Original Minecraft version: 1.11.2 / 1.5.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `actually additions/PORTING/API_DELTA.md`; `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md`; `archive/Applied Energistics 1/AE-1.8.9/PORTING/API_DELTA.md`; `thermal expansion classic/ThermalExpansion-1.8.9/PORTING/API_DELTA.md`
- Relevant section: `actually additions/PORTING/API_DELTA.md` → `## 8. Registries / lifecycle`; `BuildCraft…/API_DELTA.md` → `## Slice 1` and Slice 7 note 14; `AE-1.8.9/PORTING/API_DELTA.md` → `§7`
## Problem
Registry entries registered by the newer `(modid, name)` `ResourceLocation` API do not appear /
resolve on 1.8.9; and mixed-case registry names break asset lookup.
## Root Cause
1.8.9 has no `RegistryEvent.Register` (REG-011). Registration is `GameRegistry.registerBlock` /
`registerItem`, and the name is set with `block.setRegistryName(name)` / `item.setRegistryName(name)`.
Forge prefixes a block's registry name with the **active mod id** (`GameData.addPrefix`), and lowercases
the active mod id for the registry domain. Registry names must be lowercase.
## Incorrect Approaches
- `new ResourceLocation(modid, name)` registration (newer source idiom).
- Mixed-case registry names (e.g. camelCase) — "Registry names MUST be lowercase in 1.8.9
  (blockstates lookup fails otherwise)." (Thermal Expansion `SESSION_HANDOFF.md` §6.)
- Assuming the registry name equals the asset domain: the registry id may be module-prefixed
  (`buildcraft|core:wrenchItem`, `buildcraft|factory:tank`) while assets live in the clean `buildcraft`
  domain; a client `IStateMapper` bridges them (`BuildCraft…/API_DELTA.md` notes 2, 14, 27, 34).
## Correct Solution
Use `GameRegistry.registerBlock`/`registerItem` + `setRegistryName` during preInit, using lowercase
names; where the registry domain is module-prefixed, add a client state mapper from the registered
block to the asset-domain model. `GameRegistry.findBlock`/`findItem` / `Block.getBlockFromName` replace
`GameRegistry.findRegistry` (see REG-016).
## Technical Explanation
`GameData.addPrefix` lowercases the active mod id, so `appliedenergistics:<name>` and assets under
`assets/appliedenergistics/` (`AE` `ASSUMPTIONS.md` §3 / `API_DELTA.md` §7). In BuildCraft the mod id
`BuildCraft|Core` yields registry ids like `buildcraft|core:wrenchItem` but the asset domain is
`buildcraft`.
## Applicability
- Universal: Yes (the `GameRegistry`/`setRegistryName` model and lowercase rule).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318 (`GameData`).
- Mod-specific: The module-prefix/state-mapper workaround is BuildCraft-specific.
## Verification
`GameRegistry.registerBlock/registerItem` + `setRegistryName` marked **V** (verified); `findBlock/findItem`
and `Block.getBlockFromName` marked **I** (inferred, to re-confirm). BuildCraft registrations are
`javap`-verified; smoke tests referenced. `BUILD_VERIFIED`.
## Evidence
- `actually additions/PORTING/API_DELTA.md` → `## 8. Registries / lifecycle`.
- `BuildCraft porting/BuildCraft-1.8.9/PORTING/API_DELTA.md` → `## Slice 1`; Slice 7 behavioral notes 2, 14, 27, 34.
- `archive/Applied Energistics 1/AE-1.8.9/PORTING/ARCHITECTURE.md` → `## Invariants` (resource domain); `ASSUMPTIONS.md` §3.
- `archive/thermal series/SESSION_HANDOFF.md` → `## 6. Important discoveries` ("Registry names MUST be lowercase").
## Limitations
The docs do not state whether `GameData` lowercases the *name* as well as the mod id; the table
describes the domain. Exact behaviour of `GameRegistry.findBlock` on module-prefixed ids is not quoted.

---

# REG-016 — `IForgeRegistryEntry` / `IForgeRegistry` do not exist in 1.8.9
## Origin
- Original mod: IC2 Classic / Actually Additions
- Original Minecraft version: 1.10.2 / 1.11.2
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md`; `actually additions/PORTING/API_DELTA.md`
- Relevant section: `porting ic2c…/API_DELTA.md` → `### 1.26 Network layer deltas`; `actually additions/PORTING/API_DELTA.md` → `## 8` and `## 9`
## Problem
Code that serialises registry entries via `IForgeRegistry`/`IForgeRegistryEntry`, or looks up
registries through `GameRegistry.findRegistry(...)`, does not compile/run on 1.8.9.
## Root Cause
`IForgeRegistry`/`IForgeRegistryEntry` are 1.9+ APIs; 1.8.9 uses `RegistryNamespaced` and the
per-object `getRegistryName()` (which returns a String — see API-009).
## Incorrect Approaches
`OutputBuffer.writeForgeRegistryEntry` / `GameRegistry.findRegistry(...)` / `IForgeRegistryEntry`
(the 1.9+ idiom).
## Correct Solution
Resolve by String registry name: `GameRegistry.findBlock`/`findItem` / `Block.getBlockFromName`
(marked **I**, to re-confirm); for serialisation, `OutputBuffer.writeForgeEntry(Object)` resolves the
1.8.9 String `getRegistryName()` (Item/Block) or `GameData.getPotionRegistry()`, and
`InputBuffer.readForgeRegistryEntry(RegistryNamespaced)` reads it; for enchantments, encode the
`effectId` and decode with `Enchantment.getEnchantmentById(short)` (no enchantment registry name).
## Technical Explanation
1.8.9 predates the Forge registry-entry interfaces; identity is carried by registry names and the
legacy `RegistryNamespaced` maps.
## Applicability
- Universal: Yes for ports that introduce `IForgeRegistry*` via serialisation/registries.
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318.
- Mod-specific: The IC2 `OutputBuffer`/`InputBuffer` shapes are mod-specific.
## Verification
Marked `[V]` (verified against 1.8.9 sources) in the IC2 delta; AA lists `IForgeRegistryEntry` →
`GameRegistry` names in `## 9`. `BUILD_VERIFIED`.
## Evidence
- `porting ic2c to 1.8.9 project/PORTING/API_DELTA.md` → `### 1.26 Network layer deltas` (Forge `IForgeRegistry`/`IForgeRegistryEntry` (1.9+)).
- `actually additions/PORTING/API_DELTA.md` → `## 8. Registries / lifecycle` (`GameRegistry.findRegistry(...)`, `IForgeRegistry` → `GameRegistry.findBlock/findItem`) and `## 9` (`IForgeRegistryEntry` → `GameRegistry` names).
## Limitations
`GameRegistry.findBlock/findItem` and `Block.getBlockFromName` are marked **I** (inferred) in AA, i.e. not yet independently confirmed.

---

# REG-017 — Duplicate TileEntity id → `IllegalArgumentException: Duplicate id` at `GameRegistry.registerTileEntity`
## Origin
- Original mod: Mekanism
- Original Minecraft version: 1.7.10 (bug "present upstream")
- Target Minecraft version: 1.8.9 (Forge 11.15.1.2318)
- Source document: `mekanism/PORTING/PORTING_LOG.md`
- Relevant section: `## FIX-3 — duplicate TileEntity id (BUG-FIX; present upstream)`
## Problem
Dedicated-server crash: `IllegalArgumentException: Duplicate id: ChemicalOxidizer` at
`GameRegistry.registerTileEntity`.
## Root Cause
The same tile-entity ids were registered twice: `TileEntityChemicalOxidizer` → `"ChemicalOxidizer"`
and `TileEntityChemicalInfuser` → `"ChemicalInfuser"` were registered in **both**
`Mekanism.addEntities()` and `CommonProxy.registerSpecialTileEntities()`. The client never hit it
because `ClientProxy` overrides `registerSpecialTileEntities()` without calling `super()` and omits
those two (they have no TESR).
## Incorrect Approaches
Registering the same tile-entity class/id from two code paths (the upstream shape).
## Correct Solution
Remove the two duplicate lines from `CommonProxy.registerSpecialTileEntities()`, leaving the
registration in `Mekanism.addEntities()` (with a `// FIX:` comment).
## Technical Explanation
`GameRegistry.registerTileEntity` rejects a duplicate id. Because a client-only proxy happened to
skip the duplicate, the defect was server-only and could pass client testing.
## Applicability
- Universal: Yes (duplicate registration is a general registration hazard).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: Forge 11.15.1.2318 (`GameRegistry.registerTileEntity`).
- Mod-specific: The class names/ids are Mekanism's.
## Verification
FIX-3 test: "server reaches `Done (…)`; no duplicate-id error." Runtime server boot verified; not a gameplay test. `BUILD_VERIFIED`.
## Evidence
- `mekanism/PORTING/PORTING_LOG.md` → `## FIX-3 — duplicate TileEntity id`.
- `staging/_audit/mekanism.md` → around the FIX table (P0-1 area).
## Limitations
The exact `GameRegistry` line is not quoted. Cross-reference: tile-entity lifecycle topics may also be
owned by a separate TileEntity subsystem file; this record is retained here only for its *registration*
aspect (duplicate id at registration time).

---

## Open Questions
- REG-002: aside from `IStateMapper`/`ModelLoader`, which `@ObjectHolder` class members are provably
  safe vs unsafe on the server? The docs give one worked example.
- REG-006: the IC2 delta cites only "rev1 smoke crash"; the exact server exception text and the
  `Object[]` lazy-allocation code are not reproduced.
- REG-007: what precisely distinguishes an instance registration from a `Class` registration inside
  the 1.8.9 `EventBus` (beyond "inspects `java.lang.Class`'s methods")?
- REG-012: the root mechanism of the nested-`AttachCapabilitiesEvent.Item` vs `Entity` asymmetry is
  explicitly unresolved; `ARCHITECTURE.md` and `PORTING_LOG.md` disagree.
- REG-014: whether the camelCase→snake_case `FMLMissingMappings` remap was ever implemented/verified
  is left as a ledger "todo"; the naming decision was later "REVOKED — user curates".
- REG-015: whether `GameData` lowercases the registry *name* (not just the mod-id domain) is not
  stated; `GameRegistry.findBlock` on module-prefixed ids is not quoted.
- REG-008: the harvested citation points to `AE-1.8.9/PORTING/API_DELTA.md` §3 without the full text;
  additional bus-specific details were not available in the sources read.
