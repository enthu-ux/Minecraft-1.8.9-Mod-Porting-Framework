# MIXINS_AND_ACCESS_TRANSFORMERS
### Subsystem: mixins, ASM, access transformers, and coremods on Forge 2318 / Gradle 2.7

- **Owns:** bytecode-level technique. **Facts** from `FORGE_1.8.9.md` §8.
- **Evidence:** `staging/extractions/08_mixins_asm_at.md` (`MIXIN-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.
- **Scope note:** prefer Forge events/reflection over ASM where the interception point allows it (`MIXIN-013`).

## 1. Decision tree

```
Need to change vanilla behaviour at a point with a Forge event?
  └─ Use the event (+ reflection). No ASM.                                    [MIXIN-013]
Need a private vanilla member?
  ├─ Field/method access → access transformer (re-derive SRG for stable_22)   [MIXIN-014/015]
  └─ Behaviour injection → mixin (SRG-direct, refmap-less)
Need to modify bytecode before deobf?
  └─ Coremod (transformers run before FML runtime deobf — handle all 3 namespaces)
```

## 2. Access transformers (ATs)

- Wire via `minecraft { accessTransformer 'src/main/resources/<mod>_at.cfg' }` (deobf-time) and `processResources { rename '(.+_at.cfg)', 'META-INF/$1' }` so FML loads it via the `FMLAT` manifest entry (`MIXIN-015`).
- **Re-derive against `stable_22`** when the source used a different mapping set: keep unchanged field entries; repath/renumber changed method entries; confirm SRG in `joined.srg` (`BUILD-018`, `MIXIN-014`).
- JEI case: 4 field entries verbatim; 2 `RenderItem` entries repathed `renderer` → `renderer.entity`; docs said "6 entries" but the file/log had **7** — count from the file (`MIXIN-014`).
- Use private `RenderItem.renderModel` via AT: "load-bearing, not cosmetic" (`MIXIN-014`).

## 3. Mixins (no annotation processor on Gradle 2.7)

- MixinBooter's published jar has runtime + annotations but **no compile-time AP**; compile against a local copy of the jar and do not bundle it (`MIXIN-001`).
- CleanMix 0.7.2 rejects classic owner-keyed refmaps → use **SRG-direct, refmap-less** mixins: `@Inject(method="func_...")`, `@Accessor("field_...", remap=false)`, `remap=false` everywhere; delete the refmap (`MIXIN-002`, `BUILD-015`).
- FG 2.1 reobf converts **code** references to SRG but leaves **annotation strings** untouched (verified via `javap -v`) → write SRG names in annotations (`MIXIN-003`).
- Wiring: manifest `MixinConfigs`; a hard `required-after:mixinbooter` dependency; a `"client"` section for client-only mixins; verify the APPLY line in the log (`MIXIN-007`).
- Config `package` must be a **dedicated subpackage**, not the whole mod package (otherwise Mixin blocks FML from loading mod classes) (`MIXIN-006`).

## 4. Mixin correctness rules

| Rule | Reason | Record |
|---|---|---|
| `@Invoker`/`@Accessor` resolve only members declared in the **target** class | superclass members need a second mixin on the superclass + an interface forwarder | `MIXIN-004` |
| A mixin must never extend its own target (may extend the target's superclass) | startup crash | `MIXIN-005` |
| Avoid `@Inject` into `<init>`; cross-instance access via an interface, not a class-cast | a cast to a `@Mixin` class `ClassCastException`s | `MIXIN-008` |
| Use `@Shadow`/`@Accessor` carefully without a working refmap | `@Shadow` fails without an entry | `MIXIN-002` |

## 5. Coremods

- Manifest `FMLCorePlugin` + `FMLCorePluginContainsFMLMod` (when the jar also has an `@Mod`) (`MIXIN-015`).
- Transformers run **before** FML runtime deobfuscation; matching on MCP/SRG names silently no-ops in production unless all three namespaces (MCP/SRG/obfuscated) are covered (`MIXIN-012`).
- Prefer removal when an event reaches the interception point: the 1.8.9fix held-item coremod was removed in favour of event fixes after v1–v9 "each bought a new artifact" (`MIXIN-013`).

## 6. Verification

- Mixin applied: runtime `mixinbooter.log` APPLY line + `javap` (`MIXIN-002/003`) → `USER`/`BUILD`.
- AT loaded: runtime "Loaded N rules" (`MIXIN-014`) → `USER`.
- Coremod: triple-namespace harness + production log (`MIXIN-012`) → `BUILD`/runtime.

## 7. Missing verification

- MixinBooter internals beyond the documented wiring.
- Underlying reason a mixin must not extend its target (`MIXIN-005`) — not documented.

## 8. References

- `docs/reference/FORGE_1.8.9.md` §8; `docs/reference/MAPPINGS_AND_API_DISCOVERY.md` §5.
- `docs/subsystems/CLIENT_SERVER_SEPARATION.md`.
- `staging/extractions/08_mixins_asm_at.md`.
