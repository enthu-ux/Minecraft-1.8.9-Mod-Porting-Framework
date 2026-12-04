# EVENTS
### Subsystem: event bus usage and side-safe handlers (MC 1.8.9 / Forge 2318)

- **Owns:** choosing and registering handlers correctly. **Facts** from `FORGE_1.8.9.md` §1–4; this file owns the recipe.
- **Evidence:** `staging/extractions/04_registration_lifecycle_events.md` (`REG-*`).
- **Rule:** consequently, the single most expensive silent failure in the corpus (`register(Class)`) is called out first.

## 1. Decision tree

```
Lifecycle event (preInit/init/postInit/serverStarting)?
  └─ @Mod.EventHandler method on the @Mod class, param = FML*Event
Gameplay event (world/tick/player/etc.)?
  └─ MinecraftForge.EVENT_BUS.register(instance)   ← instance, never Class
Capability attach?
  └─ AttachCapabilitiesEvent (subscribe to PARENT, filter instanceof)  ← see FORGE_1.8.9 §3
Cross-side event?
  └─ ensure common class has no client-only members
```

## 2. Recipe

1. **Lifecycle**: annotate `@Mod.EventHandler` methods; the old `@PreInit`/`@Init`/`@PostInit`/`@ServerStarting` annotations are gone (`REG-009`).
2. **Gameplay**: create a handler instance with instance `@SubscribeEvent` methods; `MinecraftForge.EVENT_BUS.register(handler)`.
3. **Never** port the 1.12.2 `register(Handler.class)` idiom — it silently registers nothing on 1.8.9 (`REG-007`, `MIXIN-010`).
4. Read event data from **public fields**, not getters (`API-010`).
5. Keep client-only types out of any handler reachable on the server (`REG-002`).

## 3. Known failure cases

| Failure | Cause | Record |
|---|---|---|
| Migration handler never ran for a whole session | `EventBus.register(Class)` no-op, no error | `REG-007`, `MIXIN-010` |
| Handler received no events after porting 1.12.2 static `@SubscribeEvent` | static methods on a `Class` are not scanned | `MIXIN-010` |
| Capability never attached | subscribed to nested `AttachCapabilitiesEvent.Item` (did not fire) | `REG-012`, `ITEM-009` |
| Server crash from a common handler | client-only member reachable from `@ObjectHolder` class | `REG-002` |

## 4. Verification

- Instance registration works: runtime "Migrated" lines appeared after the fix (`MIXIN-010`) → `USER`.
- Field-vs-getter: verified with `javap` (`API-010`) → `[V]`.
- Capability attach: probe-driven, mechanism `UNRESOLVED` (`REG-012`) → `PARTIALLY_VERIFIED`.

## 5. Missing verification

- Why the nested `AttachCapabilitiesEvent.Item` subscription did not fire — `UNRESOLVED`.
- No agent-run runtime test of handler registration beyond the "Migrated" log.

## 6. References

- `docs/reference/FORGE_1.8.9.md` §1, §3.
- `docs/subsystems/REGISTRIES_AND_LIFECYCLE.md`, `CLIENT_SERVER_SEPARATION.md`.
- `staging/extractions/04_registration_lifecycle_events.md`.
