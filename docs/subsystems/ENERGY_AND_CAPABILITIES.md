# ENERGY_AND_CAPABILITIES
### Subsystem: energy abstraction, RF interop, and capabilities

- **Owns:** energy/capability implementation recipe. **Facts** from `FORGE_1.8.9.md` §6–§7.
- **Evidence:** `staging/extractions/06_energy_capabilities_compat.md` (`ENERGY-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.
- **Rule:** do not assume Forge Energy exists on 1.8.9 (`ENERGY-002`).

## 1. Decision tree

```
Need energy interop?
  ├─ Forge Energy API?  → DOES NOT EXIST on 1.8.9. Substitute RF or mod-local.
  └─ Use cofh RF?       → vendor the 1.8 RF API; keep LGPLv3 attribution.
Storage class?
  └─ Do NOT subclass the cofh EnergyStorage base directly (version-unstable).
     Use a decoupled local base (EnergyStorageAdv) + implement the RF interfaces.
Expose energy?
  └─ Declare IEnergyHandler + IEnergyReceiver + IEnergyProvider (all three).
Player inventory capability?
  └─ Not attached on players → wrap PlayerMainInvWrapper.
Item capability attach?
  └─ AttachCapabilitiesEvent parent + instanceof filter.
```

## 2. Recipes

### 2.1 Substitute the energy model
- Forge Energy (`net.minecraftforge.energy.*`, `CapabilityEnergy`) arrived in 1.9; it is **absent** on 1.8.9 (`ENERGY-002`).
- Options: vendored CoFH RedstoneFlux (`cofh.api.energy`, 1.8) or a mod-local energy model.

### 2.2 Vendor RF correctly
- The ForgeGradle `api` source set is **compile-only and not shipped**; a runtime-required API needs its own source set packed into the jar (`ENERGY-001`, `BUILD-013`).
- Keep license attribution (RF API 1.8 is LGPLv3) (`ENERGY-008`).

### 2.3 Decouple the storage
- All mods share one classloader; the first `cofh.api.energy` copy wins. Different RF versions removed `setCapacity(int)` and inverted the interface hierarchy (`ENERGY-003`, `ENERGY-004`).
- Fix: define a local `EnergyStorageAdv` (same math, same NBT key, **zero** cofh references) for the math, and declare the **full** interface set (`IEnergyHandler` + `IEnergyReceiver` + `IEnergyProvider`) so it links against old and new copies (`ENERGY-010`, `ENERGY-003/004`).

### 2.4 NBT ordering
- Restore capacity/level before energy, or the stored value clamps to the default (`ENERGY-006`).

### 2.5 Capabilities
- No `Capability.cast()` → unchecked `(T)` cast (`REG-013`).
- Player item handler not attached → `new PlayerMainInvWrapper(player.inventory)` (`ENERGY-007`).
- Item capability attach: subscribe to the parent `AttachCapabilitiesEvent` + `instanceof Item` (`REG-012`; mechanism `UNRESOLVED`).

## 3. Failure cases

| Failure | Cause | Record |
|---|---|---|
| Server crash: `cofh.api.energy` missing at runtime | FG `api` source set not shipped | `ENERGY-001`, `BUILD-013` |
| `NoSuchMethodError: EnergyStorage.setCapacity(int)` | newer RF copy won the classpath | `ENERGY-003` |
| `instanceof IEnergyReceiver` false | interface hierarchy inverted in the winning copy | `ENERGY-004` |
| Energy lost on load | energy restored before capacity | `ENERGY-006` |
| Player inventory handler null | capability not attached to players | `ENERGY-007` |
| Reflection fallback silently no-ops | `getField()` finds only public fields (WORKAROUND) | `ENERGY-005` |

## 4. Verification

- `ENERGY-001` → `SERVER` (boot).
- `ENERGY-003/004/010` → `BUILD` + hash-verified deploy; interop retests **pending**.
- `ENERGY-005` → `BUILD` + `USER` ("it worked") but labelled a **WORKAROUND**.
- `ENERGY-009` (shaded BuildCraft namespace) → `MJ_COMPAT_PASS=True` server smoke.

## 5. Rejected / unresolved

- The Thermal Copy B energy fix is documented **two ways** (reflection fallback `ENERGY-005` vs `ENERGY_Adv` subclass `ENERGY-010`) for the same symptom (`staging/07`). **Do not pick.**
- Whether the decoupling/interface-set fix restores full interop is **unverified** (retest pending).

## 6. References

- `docs/reference/FORGE_1.8.9.md` §6–§7.
- `docs/subsystems/COMPATIBILITY.md`, `TILE_ENTITIES_AND_DATA.md`.
- `staging/extractions/06_energy_capabilities_compat.md`.
- `staging/07_DOCUMENTATION_CONFLICTS.md`.
