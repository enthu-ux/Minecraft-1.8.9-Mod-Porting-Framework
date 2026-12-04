# DECISIONS — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> From `ARCHITECTURE.md` ("Forced 1.8.9 adaptations" + Invariants), `API_DELTA.md`, `RENDERING.md`, `ASSUMPTIONS.md`. Format: decision | reason | alternatives | evidence.

1. **Block state: metadata index → `PropertyInteger("variant",0,15)` with `createBlockState`/`getStateFromMeta`/`getMetaFromState`; `getActualState` for visual state only, never identity.** | Reason: 1.8.9 state model; preserve metadata meanings. | Alternatives: unlisted properties only. | Evidence: `ARCHITECTURE.md` #1; `API_DELTA.md` §2.
2. **Rendering: ISBRH/IIcon removed → JSON models, `ISmartBlockModel`, TESR; 3a implements cables + controller as a single `AEMultiBlockModel` (no TESR).** | Reason: 1.8.9 model pipeline. | Alternatives: TESR per block (removed). | Evidence: `ARCHITECTURE.md` #2; `RENDERING.md`; `staging/07` CONFLICT-135.
3. **Networking: `@NetworkMod`/`IPacketHandler` → `SimpleNetworkWrapper`; channel `AE` kept; handlers schedule world work on the main thread.** | Reason: 1.8.9 packet system + thread safety. | Alternatives: legacy stack. | Evidence: `ARCHITECTURE.md` #3; `API_DELTA.md` §2 (records `NET-001`, `NET-002`).
4. **Lifecycle: `@PreInit`→`@Mod.EventHandler`; `TickRegistry`→`ITickable` + `ServerTickEvent`.** | Reason: 1.8.9 lifecycle. | Alternatives: legacy annotations. | Evidence: `ARCHITECTURE.md` #4.
5. **Inventory: `IInventory` gained methods; `ISidedInventory` uses `EnumFacing`; `onInventoryChanged`→`markDirty`.** | Reason: 1.8.9 API. | Alternatives: none. | Evidence: `ARCHITECTURE.md` #5; `API_DELTA.md` §1.
6. **Items/worldgen/dimension: no numeric ids; `ChestGenHooks`/`VillagerRegistry`/`WorldGenMinable` kept; `WorldProvider`/`IChunkProvider` rebuilt.** | Reason: 1.8.9 has no numeric ids; rebuild providers. | Alternatives: numeric-id config (inert). | Evidence: `ARCHITECTURE.md` #6; `API_DELTA.md` §7.
7. **Preserve invariants: `@Mod` id, resource domain, tile registry strings, NBT keys, GUI ids, packet discriminators, metadata meanings, recipe shapes, energy numbers; isolate client-only classes.** | Reason: save/identity fidelity. | Alternatives: rename; break identity. | Evidence: `ARCHITECTURE.md` Invariants.
8. **Per-block rendering decisions (decision table); keep the 1.5.2 legacy pipeline intent, expressed via 1.8.9 baked/TESR.** | Reason: preserve rendering intent. | Alternatives: arbitrary re-render. | Evidence: `RENDERING.md` Decision table; `staging/07` CONFLICT-135.
9. **`getEffectiveSide()` for single-player correctness.** | Reason: physical side reports CLIENT on the integrated server. | Alternatives: `getSide()` (documented wrong). | Evidence: `STATE.md` "Root-cause fix 3b-4"; record `TE-008`.
10. **Cross-version SAVE_COMPAT = no.** | Reason: 1.8.9 NBT item id is a registry-name String. | Alternatives: migration layer. | Evidence: `ASSUMPTIONS.md` §5; record `TE-010`.

## User-owned / unresolved
- Licence/permission: not stated (private-use until confirmed) (`ASSUMPTIONS.md` §6).
- Deferred rendering scope and integrations are planned, not decided to completion.

Framework policy references (do not restate): `docs/core/SOURCE_AUTHORITY.md` §6/§8; `docs/core/PORTING_WORKFLOW.md` §5; `staging/07` §1.19.
