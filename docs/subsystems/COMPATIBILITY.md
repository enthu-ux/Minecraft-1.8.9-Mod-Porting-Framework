# COMPATIBILITY
### Subsystem: cross-mod integration, vendoring, and classpath safety

- **Owns:** integration recipe/policy. **Facts** from `FORGE_1.8.9.md` §7–§10 and `ENERGY_AND_CAPABILITIES.md` for RF.
- **Evidence:** `staging/extractions/06_energy_capabilities_compat.md` (`COMPAT-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.

## 1. Decision tree

```
Required dependency at runtime?
  ├─ API shipped by the other mod?   → hard/soft depend (see below)
  └─ API unavailable offline?        → vendor/embed the API (record license)
Optional integration?
  └─ Loader.isModLoaded(...) AND config flag; isolate in compat classes; try-catch
Library migration (multipart)?
  └─ Use the target library (MCMultiPart, not ForgeMultipart); remove stale descriptors
```

## 2. Recipes

### 2.1 Soft dependencies
- Guard with `Loader.isModLoaded(<id>)` **and** a per-module config flag; keep the integration in a dedicated compat class; bodies reflective/no-op and try-caught; never bundle (`COMPAT-006`).
- Example: JEI plugin referenced only behind `Loader.isModLoaded` from `ClientProxy` (`COMPAT-004`).

### 2.2 Vendoring / embedding
- When an API is required at runtime and unavailable offline, vendor it and record the license:
  - RF API 1.8 (`cofh.api.energy`) — LGPLv3 (`ENERGY-008`).
  - Mantle embedded as source (Tinkers) (`COMPAT-007`).
  - `baubles.api`, IC2 API, CraftGuide API bundled (IC2) (`COMPAT-007`).
  - StorageDrawers API vendored (Refined Storage) (`COMPAT-002`).
- Keep the API's **real** namespace when interface identity matters (shaded `buildcraft.api` for MJ) (`ENERGY-009`).

### 2.3 Classpath safety
- All mods share one classloader; the first copy of an API package wins. Do not subclass/call version-specific concrete members; decouple storage; declare the full interface set (`COMPAT-008`, `ENERGY-003/004/010`).

### 2.4 Library migrations
- 1.8.9 uses MCMultiPart, not ForgeMultipart; after migration, delete stale descriptors (`etc/core/dependancies.info`) so no download is attempted (`COMPAT-001`).

### 2.5 Drop decisions
- Confirm API availability before planning an integration; if absent, drop the bridge/hook and document it (Tesla / MCMultiPart / OpenComputers / CommonCapabilities; MFR DSU exclusion) (`COMPAT-005`, `COMPAT-003`).
- Record intentional multipart/hook omissions and keep the dependency surface minimal (`COMPAT-009`).

## 3. Failure cases

| Failure | Cause | Record |
|---|---|---|
| `NoClassDefFoundError` when a compat mod is absent | direct references to the other mod's types | `COMPAT-006` (DartCraft `TileForceEngineBC`) |
| Stale API download attempt | leftover ForgeMultipart descriptor | `COMPAT-001` |
| RF break under another mod | classpath clash / hierarchy inversion | `COMPAT-008`, `ENERGY-003/004` |
| Integration loaded when not desired | no config gate | `COMPAT-004/006` |

## 4. Verification

- Vendoring/embedding → `BUILD` + license records.
- RF fixes → `BUILD` + hash; interop retests pending.
- Reflection compat → `BUILD`; "reflection drift" acknowledged as a risk, not verified (`COMPAT-006`).

## 5. Missing verification / conflicts

- Tinkers Mantle Maven-vs-embedded contradiction (`staging/07`).
- Extra Utilities M12/M13 verification status (`staging/07`).
- RF interop retests pending.

## 6. References

- `docs/reference/FORGE_1.8.9.md` §7–§10.
- `docs/subsystems/ENERGY_AND_CAPABILITIES.md`.
- `staging/extractions/06_energy_capabilities_compat.md`.
- `staging/07_DOCUMENTATION_CONFLICTS.md`.
