# DECISIONS — OpenBlocks
Format: decision | reason | alternatives considered | evidence.

- Per-feature local equivalents; **no** OpenModsLib port | smallest correct change; faithful port from 1.12.2 (§9) | (a) port OpenModsLib as a separate project, (b) compatibility shim | `ARCHITECTURE.md` §Hang Glider/§Decided; `KNOWN_ISSUES.md` #1; CONFLICT-092.
- New separate Gradle project `OpenBlocks-1.8.9/` (ForgeGradle 2.1, MC 1.8.9, Java 8) | needed a 1.8.9 build | reuse source tree | `ARCHITECTURE.md` §Hang Glider.
- Mappings = `stable_22` (user instruction 2026-09-11) | matches framework baseline | other mapping sets | `ARCHITECTURE.md` §Hang Glider; `BUILD-001`.
- Build against Forge 1722 while using 2318 as runtime ground truth | documented deviation (reason not fully reconciled) | build against 2318 | `ARCHITECTURE.md` §Hang Glider; CONFLICT-101; `TARGET_ENVIRONMENT.md` §6.
- Copy pure-Java lib pieces VERBATIM where possible (`DisplayListWrapper`, `Vario`/`IVarioController`, `openmods.utils.Diagonal`) | reduce adaptation risk | reimplement | `ARCHITECTURE.md` §Hang Glider/§Tank.
- Use native 1.8.9 mechanisms (`ISmartBlockModel`/`getExtendedState`, `S35` sync, `IFluidHandler`+`FluidContainerRegistry`) | prefer engine mechanisms over custom hacks | custom hacks | `ARCHITECTURE.md` Tank/AutoEnchant/Hopper.
- 1.8.9 model/JSON rules (`builtin/generated`, `builtin/entity`, blockstates cannot serve item models, `block/block` absent) | proven by fix loops | 1.9+ parent names | `ARCHITECTURE.md` §Hang Glider/§Auto Anvil; `MODEL-002`/`MODEL-003`.
- Sound via string ids + `sounds.json` (no `SoundEvent` registry pre-1.9) | 1.8.9 has no `SoundEvent` | `SoundEvent` | `ARCHITECTURE.md` §Anvil/Elevator/Slimalyzer.
- Enchantment model: numeric-ID ctor, no `Rarity`/slots; UNCOMMON→weight 5; Last Stand ID 180 | 1.8.9 enchantment API | 1.9+ enchantment model | `ARCHITECTURE.md` §Last Stand.
- Formula engine: JDK8 Nashorn with inline fallback | `info.openmods.calc` unavailable | ship the lib calc | `ARCHITECTURE.md` §Last Stand.
- Fan rendering taken from OpenBlocks 1.8.X (user-authorized, fan-only exception) | first 1.8.9 render path's root cause never isolated | keep the failed baked+GL-yaw path | `ARCHITECTURE.md` §Fan; CONFLICT-099; `RENDER-007`.
- JEI compat is a 1.8.9-targeted addition (optional local jar), not a 1.12.2 port | JEI tab overlap is a 1.8.9 UX issue | port JEI integration | `ARCHITECTURE.md` §JEI.

> Contradictions are reported, not resolved (`staging/07_DOCUMENTATION_CONFLICTS.md` §1.13).
