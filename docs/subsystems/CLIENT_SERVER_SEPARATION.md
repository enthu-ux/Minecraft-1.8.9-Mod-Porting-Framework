# CLIENT_SERVER_SEPARATION
### Subsystem: side safety and dedicated-server survival (MC 1.8.9 / Forge 2318)

- **Owns:** the recipe for keeping a mod safe on the dedicated server. **Facts** from `FORGE_1.8.9.md` §4 / `MINECRAFT_1.8.9.md`.
- **Evidence:** `REG-001`–`REG-006`, `NET-010`, `MODEL-009`, `API-015`. Status per `docs/core/VALIDATION_AND_TESTING.md`.
- **Principle:** project principle 5 (`docs/core/PORTING_PRINCIPLES.md`), rules R-D1…R-D6.

## 1. The rule

> A dedicated server loads every **common** class. FML's `SideTransformer` rejects `@SideOnly(CLIENT)` classes and strips annotated members. Therefore any client-only **type** referenced (directly or in a field signature / static initialiser) by a common class can crash the server — even if that code path is never run.

## 2. Decision tree

```
Does this class/member touch a client-only type
(IStateMapper, ModelResourceLocation, TextureAtlasSprite, client-only net.minecraft.client.*)?
  ├─ Is the class a common/@ObjectHolder class the server force-loads?
  │    └─ MOVE the client-only field/method into ClientProxy / a @SideOnly(CLIENT) class.
  ├─ Is it a method reachable from common code that resolves only on the client?
  │    └─ Route via a side-aware PROXY method (base returns a safe default; client overrides).
  └─ Is it a value needed only at runtime client-side?
       └─ Give the common field a neutral type; construct the client type lazily in a client method.
```

## 3. Recipes

### 3.1 Move client code out of common classes
- Move `IStateMapper`/`ModelResourceLocation` fields and `registerBlockRenders()` into `ClientProxy` (pattern from Mekanism FIX-1/2).
- Declare common fields eagerly only with neutral types (`Object[]`), never `new ModelResourceLocation[..]` (`REG-006`).

### 3.2 Side-aware proxy for `@SideOnly(CLIENT)` methods
- Provide a base proxy method returning 0/default; override on the client.
- Example: BuildCraft `CoreProxy.getPackedLight` (base 0) / `CoreProxyClient` override, because `IBlockAccess.getCombinedLight` is client-only (`REG-005`).

### 3.3 Side checks
- Use `FMLCommonHandler.instance().getEffectiveSide()` (thread-based), not `getSide()` (physical), where single-player correctness matters (`API-015`, `TE-008`).

### 3.4 Packet/common classes
- No client-only types in packet signatures or fields (`NET-010`).

## 4. Failure cases

| Symptom | Cause | Record |
|---|---|---|
| `RuntimeException: Attempted to load class ... for invalid side SERVER` | `@SideOnly(CLIENT)` class loaded server-side | `REG-001` |
| `NoClassDefFoundError` at server preInit | client-only member in an `@ObjectHolder` class | `REG-002` |
| `NoSuchFieldError` | removed static `@SideOnly(CLIENT)` field left a `<clinit>` `putstatic` | `REG-003` |
| `NoSuchMethodError` on server | removed `@SideOnly(CLIENT)` method called directly | `REG-005` |
| Client NPE / disconnect | GUI/world mutated from a netty handler thread | `NET-007`, `GUI-003` |

## 5. Verification

- Server-reachability is verified with a **dedicated-server smoke** (`docs/core/VALIDATION_AND_TESTING.md` §5) → `SERVER`/`BUILD`.
- These are **not** gameplay verifications; label accordingly.
- IC2's rev1 smoke crash and Mekanism FIX-1/2 server logs are the evidence (`REG-006`, `REG-002`).

## 6. Known limitations

- `AttachCapabilitiesEvent.Item` asymmetry is unresolved (`REG-012`); a capability attach may behave differently than expected.
- Several ports (Baubles, Friendly Chests, Extra Utilities, DartCraft, OpenBlocks) have **no documented dedicated-server smoke** — treat their side-safety as `UNVERIFIED`.

## 7. References

- `docs/reference/FORGE_1.8.9.md` §4, `docs/reference/MINECRAFT_1.8.9.md` §1.
- `docs/subsystems/EVENTS.md`, `NETWORKING.md`, `REGISTRIES_AND_LIFECYCLE.md`.
- `staging/extractions/04_registration_lifecycle_events.md`, `05_networking_sync.md`.
