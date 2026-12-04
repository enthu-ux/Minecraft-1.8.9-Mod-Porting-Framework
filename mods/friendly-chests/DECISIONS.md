# DECISIONS — Friendly Chests
Format: decision | reason | alternatives considered | evidence.

- Type: coremod (`IFMLLoadingPlugin`, SortingIndex 1001) + `@Mod` + AT (no mixins) | the 1.12.2 original is a coremod; 1.8.9 mixins are a separate stack | mixins | `docs/ARCHITECTURE.md` §1; `PORTING_LOG.md` §Session 1.
- Replace implicit neighbour-scan merging with an explicit `ChestType` blockstate (`UNDEFINED/SINGLE/LEFT/RIGHT`, meta `facing | type<<2`) | deterministic type tracking | keep implicit neighbour scan | `docs/ARCHITECTURE.md` §1; `PORTING_LOG.md` §Session 1.
- Bypass/delete the vanilla `canPlaceBlockAt` gate | required for the merge behaviour | not stated | `docs/ARCHITECTURE.md` §2.
- Minimal ASM scope: 3 vanilla classes + AT | smallest correct change | port per-mod transformers | `docs/ARCHITECTURE.md` §4; `MIXIN-009`.
- Drop per-mod ASM (Atum/Quark/Lootr/CarryOn) | those mods have no 1.8.9 targets | port them anyway | `MIXIN-009`; CONFLICT-021.
- Migration via `ChunkEvent.Load` scan (no capabilities/DataFixers) | 1.8.9 has no capabilities/DataFixers | capabilities/DataFixers | `docs/ARCHITECTURE.md` §5.
- Register migration handler as instance `@SubscribeEvent` + `register(new ChestMigrationHandler())` | `register(Class)` registers nothing on 1.8.9 | static class registration (failed silently) | `REG-007`; `MIXIN-010`.
- Widen raw `TileEntity.field_145847_g` via AT and read `tile.blockMetadata` | client `getBlockMetadata()` is render-stripped | read `getBlockMetadata()` on client (failed) | `MIXIN-011`; `TE-013`.
- Do NOT add client-side pairing prediction (keep the split-second delay) | vanilla-parity fidelity / minimal change | add client prediction | `PORTING_LOG.md` §Session 7.
- Public `@Mod` constructor | FML `JavaAdapter` requires it | private constructor (crashed) | `REG-010`.
- Keep the project strictly private | upstream Mod Permissions License v1; no distribution permission from jbRedwards | public repo/JAR | `docs/KNOWN_ISSUES.md` §Blockers.

> Contradictions are reported, not resolved (`staging/07_DOCUMENTATION_CONFLICTS.md` §1.3).
