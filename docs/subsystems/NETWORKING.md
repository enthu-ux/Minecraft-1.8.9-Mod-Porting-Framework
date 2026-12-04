# NETWORKING
### Subsystem: packets, threading, and client/server synchronisation

- **Owns:** networking recipe. **Facts** from `FORGE_1.8.9.md` §5 / `MINECRAFT_1.8.9.md` §6.
- **Evidence:** `staging/extractions/05_networking_sync.md` (`NET-*`). Status per `docs/core/VALIDATION_AND_TESTING.md`.

## 1. Decision tree

```
Send state to the server?           → IMessage + SimpleNetworkWrapper (register in preInit)
Receive a packet?                    → IMessageHandler; schedule work on the game thread
Live TE state → client?              → getDescriptionPacket (S35) + markBlockForUpdate
Large GUI value (>32767) → client?   → split into 16-bit halves, capacity first
Legacy numeric packet id?            → use as a payload field, new discriminator
```

## 2. Recipes

### 2.1 Channel & messages
- One `SimpleNetworkWrapper` per channel; `registerMessage(handler, Msg.class, discriminator, Side)` in preInit (`NET-001`).
- Discriminators are per-channel and must be unique **per message type** (encoded globally per channel), not per side; do not reuse 1.5.2 numeric ids — carry the legacy id as a payload field (`NET-008`).
- One class per legacy packet; register before use (`NET-008`).

### 2.2 Threading
- Handlers run on the **netty thread**. Schedule world/GUI work onto the game thread:
  - server: `MinecraftServer.addScheduledTask`
  - client: `Minecraft.addScheduledTask`
  chosen by `MessageContext.side` (`NET-002`, `NET-007`). BuildCraft wraps this as `CoreProxy.schedulePacketTask`.
- Never touch `Minecraft.currentScreen`/GUI buttons from the handler (`NET-007`, `GUI-003`).

### 2.3 TE sync
- `getDescriptionPacket`/`onDataPacket` → `S35PacketUpdateTileEntity` (`NET-004`).
- Persist client-visible state in the NBT the target actually syncs (chunk packets carry only `writeToNBT`); after applying S35 data, mark the range for render update (`TE-005`, `NET-009`).

### 2.4 GUI value sync
- `ICrafting.sendProgressBarUpdate` is 16-bit; split each value into low/high halves on separate bar indices, **capacity first**, and reassemble client-side (`API-012`, `NET-005`, `GUI-005`).

### 2.5 Client-only types
- No client-only types in packet signatures/fields (`NET-010`, `CLIENT_SERVER_SEPARATION.md`).

## 3. Failure cases

| Failure | Cause | Record |
|---|---|---|
| Client NPE / disconnect | GUI mutated on netty thread before `initGui()` | `NET-007`, `GUI-003` |
| `SimpleNetworkWrapper` discriminator collision | reused legacy numeric ids (0/40 duplicated) | `NET-008` |
| Energy/tank GUI shows clamped value | 32-bit value sent on one short bar | `API-012`, `NET-005` |
| Client never sees live TE change | relied on chunk NBT only / no render-range mark | `NET-009` |
| Server crash | client-only packet field | `NET-010` |

## 4. Verification

- `NET-001/002/008` → `BUILD` (`javap` call sites).
- `NET-007` → `USER` (Mekanism P0-7).
- `NET-004/005` → `[V]`/harness (`120000 RF`).
- `NET-009` → deploy-verified; client retest pending.

## 5. Missing verification / notes

- `sendUsePacket` drop (`NET-006`) is a single-mod decision the audit classified as an **unverified assumption** — do not generalise.
- 1.8.9 does **not** have the 1.7.10 limitation (`NET-003` is a 1.7.10-target fact).

## 6. References

- `docs/reference/FORGE_1.8.9.md` §5; `docs/reference/MINECRAFT_1.8.9.md` §5–§6.
- `docs/subsystems/TILE_ENTITIES_AND_DATA.md`, `GUI_AND_CONTAINERS.md`, `CLIENT_SERVER_SEPARATION.md`.
- `staging/extractions/05_networking_sync.md`.
