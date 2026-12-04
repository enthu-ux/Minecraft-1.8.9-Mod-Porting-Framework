# DECISIONS — Baubles
Format: decision | reason | alternatives considered | evidence.

- Store baubles in a Forge player capability (`BaublesContainer`, `ItemStackHandler` with change flags), persisted as `Items`/`Size` NBT and synced per slot | mirrors the 1.12.2 source design and enables death/dimension clone | not stated | `ARCHITECTURE.md` §Key design points.
- Ship 8 bauble slots reusing the dropped shield-slot position (96,62) | user-directed; 1.8.9 has no offhand/shield slot | 7 slots (upstream) | `ARCHITECTURE.md` §adaptations item 2; `ITEM-008`; CONFLICT-013.
- Subscribe to the parent `AttachCapabilitiesEvent` and filter `instanceof Item` | the nested `.Item` subscription never fired in this port | subscribing to the nested `AttachCapabilitiesEvent.Item` (failed) | `PORTING_LOG.md` §M2 fix 2; `REG-012`; CONFLICT-011.
- Use an unchecked `(T)` cast for capabilities | 1.8.9 `Capability` has no `cast()` | `Capability.cast(x)` (does not compile) | `REG-013`/`ITEM-010`.
- Bind item models at end of preInit via `ModelLoader.setCustomModelResourceLocation`; look items up with `GameRegistry.findItem` in preInit | no `ModelRegistryEvent`; `@ObjectHolder` injection runs after preInit | wait for `ModelRegistryEvent`; use holder field in preInit | `API-003`; `REG-004`.
- Rename all 23 `.lang` files to uppercase region codes | 1.8.9 keys lang by exact case-sensitive filename | keep lowercase `en_us.lang` (rejected) | `API-004`; `MODEL-017`.
- Keep version at `1.5.2` (no version fork) | faithful port, user decision | version fork | `PORTING_LOG.md` header.
- Keep equip/unequip silent; drop curse lock and offhand/shield slot | no 1.8.9 equivalents | not stated | `FEATURES.md`.
- No coremod/AT/FMLAT; default ForgeGradle manifest | not required for this port | coremod/AT | `DEPENDENCIES.md` §Not required.

> Contradictions are reported, not resolved (`staging/07_DOCUMENTATION_CONFLICTS.md` §1.2).
