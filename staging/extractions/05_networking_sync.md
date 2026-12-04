# 05 — Networking & Server/Client Sync (NET-)

Extraction of reusable technical knowledge for the universal Minecraft 1.8.9 mod-porting
framework. Prefix `NET-`. Sources are the per-mod audit reports under
`staging/_audit/*.md` (sections F/G/K/M/N/O/P), the consolidated
`staging/_audit/_HARVEST_knowledge.md`, and the original port documents under
`C:\Users\wassi\Desktop\minecraft mods\`. Everything below is transcribed from those
documents; nothing was re-verified against running code. Claims of "compile" success are
reported as `BUILD_VERIFIED` only. Cross-mod transfer is **not** assumed.

---

# NET-001 — `SimpleNetworkWrapper` replaces the legacy `@NetworkMod` / `IPacketHandler` / `Packet250CustomPayload` stack

## Origin
- Original mod: BuildCraft 3.7.4 (primary); also DartCraft Beta 0.1.20, Applied Energistics 1 (rv14.finale3), Thermal Expansion 2.4.6.0
- Original Minecraft version: 1.5.2 (BuildCraft, DartCraft, Thermal Expansion classic); 1.6.4 (AE1 `port-1.7.10`)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md`; `DartCraft-1.8.9\docs\M03_FEASIBILITY.md`; `archive\Applied Energistics 1\AE-1.8.9\PORTING\API_DELTA.md`; `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\API_DELTA.md`
- Relevant section: `API_DELTA.md` → `## Slice 4 Verified Mappings` and `### Slice 4 behavioral notes` (BuildCraft); `M03_FEASIBILITY.md` → `## 2. 1.8.9 API`, `## 3. Message design` (DartCraft); `API_DELTA.md` → NETWORKING rows (AE1); `API_DELTA.md` → `§General` (Thermal Expansion)

## Problem
Legacy Forge per-module networking (`@NetworkMod`, `IPacketHandler`, `PacketDispatcher`,
`Packet250CustomPayload` on a named channel) does not exist in 1.8.9, so every packet class
must be re-expressed as an `IMessage` and registered on a `SimpleNetworkWrapper`.

## Root Cause
1.8.9/Forge replaced `cpw.mods.fml` packet handling with the Forge `SimpleNetworkWrapper` /
`IMessage` / `IMessageHandler` / `MessageContext` netty codec. (Per `lp\LP_1.8.9_PORT_DELTA.md`
§1 S4 and `_HARVEST_knowledge.md` → `## K. Reusable Technical Knowledge` → "Networking".)

## Incorrect Approaches
None documented for the API replacement itself. (DartCraft documents that reusing the
1.5.2 numeric packet IDs as `SimpleNetworkWrapper` discriminators is **not** possible —
see NET-008.)

## Correct Solution
Create one `SimpleNetworkWrapper` per channel and register each message class with
`registerMessage(IMessageHandler, Class<? extends IMessage>, int discriminator, Side)`:
- BuildCraft: `BuildCraftNetwork.register()` creates **one** channel and registers **one**
  `BuildCraftMessage` type with discriminator `0` for both `Side.CLIENT` and `Side.SERVER`
  (two `registerMessage` calls). The opaque source payload (source packet-id byte first)
  rides inside the message, behind an int length prefix.
- DartCraft: 15 message classes on one wrapper, fresh discriminators `0–14`; the 1.5.2
  numeric packet id is carried **as a payload field** to keep handler tables and ID/order
  parity.
- AE1 (1.8.9): channel name kept as `AE`; 23 packet classes become `IMessage`/`IMessageHandler`.
- Thermal Expansion classic: `SimpleNetworkWrapper` on channel `"CoFH"`, CoFH packet id
  space preserved.

## Technical Explanation
`SimpleNetworkWrapper.registerMessage(handler, msgClass, discriminator, Side)` (BuildCraft
evidence: production `javap` shows two `registerMessage` calls). Discriminators must be
**unique per message type on a channel** (DartCraft cites `SimpleNetworkWrapper.java:164`,
`packetCodec.addDiscriminator`); a single discriminator can be registered for both sides.
`ByteBufUtils.read/writeUTF8String|writeItemStack|writeTag` replace manual NBT framing
(DartCraft `M03_FEASIBILITY.md` §2). `MessageContext.side` selects the side to schedule on
(see NET-002).

## Applicability
- Universal: Yes — any 1.8.9 port from a version using `@NetworkMod`/`IPacketHandler`.
- Minecraft-version-specific: The `@NetworkMod`/`Packet250CustomPayload` removal is a
  1.8.9 (Forge) fact; the exact replacement signatures are 1.8.9.
- Forge-version-specific: `SimpleNetworkWrapper` is the Forge 1.8.9 API; not the 1.7.10
  `SimpleNetworkWrapper`-less API (see NET-003).
- Mod-specific: The one-channel/one-message wrapper (BuildCraft) and the 15/23-class
  layouts (DartCraft/AE1) are mod-specific designs; the discriminator uniqueness rule is
  general.

## Verification
BUILD_VERIFIED for BuildCraft (`javap` on production bytecode shows both `registerMessage`
calls; `TEST_MATRIX.md` S4-J2 PASS). DartCraft: 15 discriminator binds registered without
collision in a bootstrap smoke (doc claim, `PORTING_LOG.md` line 87). AE1/Thermal Expansion:
mapping-table/delta entries only (documentation-level; not a runtime proof).

## Evidence
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md` → `## Slice 4 Verified Mappings`,
  `### Slice 4 behavioral notes` items 1–3; `TEST_MATRIX.md` S4-J2 (line 143); `FEATURE_LEDGER.md`
  line 128; `STATE.md` lines 1174–1180.
- `DartCraft-1.8.9\docs\M03_FEASIBILITY.md` → `## 2`, `## 3`; `docs\PORTING_LOG.md` line 58–59; `MILESTONES.md` line 26.
- `archive\Applied Energistics 1\AE-1.8.9\PORTING\API_DELTA.md` → NETWORKING rows (lines 69/227);
  `PORTING_LOG.md` line 538.
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\API_DELTA.md` → `§General`; `S1-D3`.

## Limitations
Documentation-level for most mods; only BuildCraft's production-bytecode check is explicit.
Wire-format compatibility with the original mods was not a goal (the AE1 1.7.10 port
preserved the `AE` channel name but not the transport; Thermal Expansion preserved CoFH
packet ids). No claim is made that any of these layouts is the only correct one.

---

# NET-002 — Network handlers run off the game thread; schedule with `addScheduledTask`

## Origin
- Original mod: BuildCraft 3.7.4; also DartCraft, Applied Energistics 1, Thermal Expansion, offhand
- Original Minecraft version: 1.5.2 / 1.6.4
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md`; `DartCraft-1.8.9\docs\M03_FEASIBILITY.md`;`archive\Applied Energistics 1\AE-1.8.9\PORTING\API_DELTA.md`; `offhand\PORTING_LOG.md`
- Relevant section: `API_DELTA.md` → `## Slice 4 Verified Mappings` ("Netty thread invoked the source handler directly") and `### Slice 4 behavioral notes` item 6; `M03_FEASIBILITY.md` → `## 2. 1.8.9 API`; `API_DELTA.md` NETWORKING; `offhand\PORTING_LOG.md` → `## M3`

## Problem
In 1.8.9 the `SimpleNetworkWrapper` handler (`IMessageHandler.onMessage`) is invoked on the
netty thread, not the game thread. Doing world/GUI work directly from the handler is unsafe
(and is the cause of at least one crash, NET-007).

## Root Cause
Forge 1.8.9 delivers `IMessage`s on the netty I/O thread; the old `@NetworkMod` handler was
also netty-side but the code often assumed otherwise. (`API_DELTA.md` BuildCraft: "1.8.9
simple-channel handlers run off the game thread"; DartCraft `M03_FEASIBILITY.md` §2:
"Handlers run on the Netty thread".)

## Incorrect Approaches
Running world/GUI mutations directly inside the handler (the source 1.5.2/1.7.10 behaviour).
This is the documented cause of the Mekanism portable-teleporter disconnect (NET-007).

## Correct Solution
Schedule the work on the owning thread using `MessageContext.side` to choose the scheduler:
- BuildCraft: `CoreProxy.schedulePacketTask` calls `MinecraftServer.addScheduledTask` for
  `Side.SERVER` and `Minecraft.addScheduledTask` for `Side.CLIENT`.
- AE1 (1.8.9): `EntityPlayerMP.mcServer.addScheduledTask(...)`.
- offhand: server-side rotate runs via `addScheduledTask`; classification records
  "addScheduledTask scheduling".
- DartCraft: "`addScheduledTask` blanket rule for every network handler".

## Technical Explanation
`MinecraftServer`/`Minecraft` implement `IThreadListener`, so `addScheduledTask(Runnable)`
posts the work to the server/client tick thread. `MessageContext.side` is the **logical
receiving** side, so a server-bound payload runs on the server thread even in an integrated
server (BuildCraft `### Slice 4 behavioral notes` item 6). BuildCraft's base scheduler runs
immediately only when no server instance exists; the client override uses `Minecraft.addScheduledTask`.

## Applicability
- Universal: Yes — any 1.8.9 `IMessageHandler` that touches world/GUI state.
- Minecraft-version-specific: 1.8.9 netty delivery; not applicable to the 1.7.10 stack in NET-003.
- Forge-version-specific: `IThreadListener.addScheduledTask` is the 1.8.9 Forge idiom.
- Mod-specific: The side-selecting proxy (`CoreProxy.schedulePacketTask`) is a BuildCraft design; the rule is general.

## Verification
BUILD_VERIFIED: BuildCraft production `javap` shows `MinecraftServer.func_152344_a` and
`Minecraft.func_152344_a` call sites (`evidence\build_artifact_slice4.txt` lines 48/56);
`TEST_MATRIX.md` S4-J2 PASS. AE1/Thermal Expansion/offhand: mapping/design entries and
doc claims (offhand "Swap VERIFIED by user" proves the packet+server path end-to-end).

## Evidence
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md` → `## Slice 4 Verified Mappings`,
  `### Slice 4 behavioral notes` item 6; `FEATURE_LEDGER.md` line 130.
- `DartCraft-1.8.9\docs\M03_FEASIBILITY.md` → `## 2`; `docs\PORTING_LOG.md` line 58.
- `archive\Applied Energistics 1\AE-1.8.9\PORTING\API_DELTA.md` line 228; `PORTING_LOG.md` lines 538–542.
- `offhand\PORTING_LOG.md` → `## M3` (lines 140–149, 169–170).

## Limitations
Not demonstrated for every mod here. BuildCraft's scheduling side-selection detail
(integrated server) is BuildCraft-specific in wording. Whether a given `IMessage` truly
needs scheduling if it touches nothing off-thread is per-case; the reviewed ports applied
the blanket rule.

---

# NET-003 — 1.7.10 has no server `addScheduledTask`; use a tick-drained network queue

## Origin
- Original mod: Applied Energistics 1 (AE1, 1.6.4 → 1.7.10 port)
- Original Minecraft version: 1.6.4
- Target Minecraft version: 1.7.10 / Forge 10.13.4.1614
- Source document: `ae1\port-1.7.10\PORTING\ARCHITECTURE.md`; `API_DELTA.md`; `PORTING_LOG.md`; audit `staging\_audit\lp-tinkers-ae1.md`
- Relevant section: `ARCHITECTURE.md` lines 71–84 ("Networking"); `API_DELTA.md` §E (lines 78–85); `PORTING_LOG.md` D002 (line 54)

## Problem
On 1.7.10 there is **no** `MinecraftServer.addScheduledTask` equivalent for the server side,
so a `SimpleNetworkWrapper` handler cannot post work to the server thread the 1.8.9 way.

## Root Cause
The 1.7.10 Forge API lacks the `IThreadListener`/`addScheduledTask` mechanism present in
1.8.9 (explicitly stated in `lp-tinkers-ae1.md` line 448: "no server `addScheduledTask` →
tick-drained queue").

## Incorrect Approaches
None documented.

## Correct Solution
Keep a **tick-drained server queue**: the netty handler enqueues the payload, and a single
central queued dispatcher drains it on the server tick (`ARCHITECTURE.md` lines 71–84;
"N. Repeated Solutions" in the AE1 1.7.10 audit: "One central queued network dispatcher
instead of per-packet ad-hoc scheduling").

## Technical Explanation
`SimpleNetworkWrapper` with a tick-drained server queue; `cpw.mods.fml`→`net.minecraftforge.fml`
and the handler contract change are the same class of delta as NET-001, but the scheduling
half is version-specific because 1.7.10 lacks `addScheduledTask`.

## Applicability
- Universal: No — this is a target-version fact.
- Minecraft-version-specific: **1.7.10 only** (contrast with 1.8.9 NET-002).
- Forge-version-specific: Absence of server-side `addScheduledTask`.
- Mod-specific: The single central dispatcher is an AE1 design choice.

## Verification
Documentation/architecture-level only (`ARCHITECTURE.md`, `API_DELTA.md` §E, `PORTING_LOG.md`
D002); no runtime re-test is cited in the audit.

## Evidence
- `staging\_audit\lp-tinkers-ae1.md` lines 424 and 448 ("no `MinecraftServer.addScheduledTask`
  exists in 1.7.10"); `N. Repeated Solutions` line 476.
- `_HARVEST_knowledge.md` → `## K` (line 1528).

## Limitations
This is a **different target version** (1.7.10) than the rest of this file; it is preserved
as a version difference per the rules and must not be conflated with the 1.8.9 scheduling
rule in NET-002.

---

# NET-004 — TE description packets: `getDescriptionPacket` → `S35PacketUpdateTileEntity`

## Origin
- Original mod: Extra Utilities 1.2.12; also Applied Energistics 1 (1.8.9), Thermal Expansion, Refined Storage, BuildCraft
- Original Minecraft version: 1.7.10 (XU); 1.5.2 (TE) / 1.6.4 (AE1)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `extrautilities-1.8.9\PORTING_LOG.md`; `archive\Applied Energistics 1\AE-1.8.9\PORTING\API_DELTA.md`; `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md`; `thermal expansion classic\...\ARCHITECTURE.md`
- Relevant section: XU `## Milestone 3l` (enchanted pick) and `## Milestone 15` item 5; AE1 `API_DELTA.md` line 195; BuildCraft `API_DELTA.md` `## Slice 4 Verified Mappings` (getDescriptionPacket row); TE `ARCHITECTURE.md` → `## Tile entities`

## Problem
Client tiles do not receive server tile state automatically. The 1.7.10 `Packet132TileEntityData`
path is gone; without a description packet the client TE stays default (e.g. an enchanted
spike pick-block returned a plain spike; a freshly created client factory showed default GUI values).

## Root Cause
1.8.9 does not have `getUpdateTag`/`handleUpdateTag` (added 1.9+); the fork's tile-description
sync is `TileEntity.getDescriptionPacket()` → `S35PacketUpdateTileEntity` and
`onDataPacket(...)` → `readFromNBT`. (`_HARVEST_knowledge.md` line 77; AE1 `API_DELTA.md` line 195.)

## Incorrect Approaches
Relying on chunk-load NBT alone (covers initial placement/reload but not live changes);
assuming no packet is needed because the source had none. XU documents that "neither source
nor port had sync packets" for the enchanted-spike enchant NBT, so the client `getEnchantmentTagList()`
returned null.

## Correct Solution
Override `getDescriptionPacket`/`onDataPacket` to ship `writeToNBT`/`readFromNBT`, and call
`markBlockForUpdate(pos)` (XU also `markDirty()`) when live state changes:
- XU: `getDescriptionPacket`/`onDataPacket` sync full `writeToNBT` (reobf
  `func_145844_m`/`func_145839_a`/`func_145841_b` verified); `onBlockPlacedBy` calls
  `markDirty()` + `markBlockForUpdate(pos)` after storing enchants. Old pre-fix spikes need
  re-place or one relog.
- BuildCraft: returns `new PacketTileUpdate(this).getPacket()` (an `FMLProxyPacket` from
  `SimpleNetworkWrapper.getPacketFrom`), which `PlayerManager` sends to chunk watchers.

## Technical Explanation
`TileEntity.getDescriptionPacket()` is invoked by vanilla when the tile is marked for update
or on chunk send, producing an `S35PacketUpdateTileEntity` that the client applies via
`onDataPacket`. BuildCraft reuses the `getPacketFrom` `FMLProxyPacket` (`ASSERTIONS.md` A21 /
`API_DELTA.md` behavioral note 3: safe for tile descriptions and multi-player sends).

## Applicability
- Universal: Yes — the `getDescriptionPacket`→`S35` mechanism is the 1.8.9 tile-sync path.
- Minecraft-version-specific: 1.8.9 (no `getUpdateTag`).
- Forge-version-specific: `SimpleNetworkWrapper.getPacketFrom` reuse is a Forge behaviour.
- Mod-specific: The NBT payload shape is per-TE; the XU `markBlockForUpdate` call is the key.

## Verification
XU: `javap` reobf checks that the methods resolve (`func_145844_m`/`func_145839_a`/`func_145841_b`);
"User-verified fixed." AE1/BuildCraft: `javap`-level evidence; BuildCraft `TEST_MATRIX.md` S4-J2
shows `func_145844_m` returns the transport packet. XU enchanted-spike pick-block was
user-verified.

## Evidence
- `extrautilities-1.8.9\PORTING_LOG.md` line 418 (`## Milestone 3l`); `## Milestone 15` item 5 (line 1412).
- `archive\Applied Energistics 1\AE-1.8.9\PORTING\API_DELTA.md` line 195; `STATE.md` lines 146/378; `PORTING_LOG.md` line 297.
- `BuildCraft porting\BuildCraft-1.8.9\PORTING\API_DELTA.md` `## Slice 4 Verified Mappings`; `ASSERTIONS.md` A21.
- `thermal expansion classic\...\PORTING\ARCHITECTURE.md` → `## Tile entities`; `archive\thermal series\ARCHITECTURE.md` → `### 13.3`.
- `_HARVEST_knowledge.md` lines 77, 140, 1412.

## Limitations
The state is documentation/javap-level except XU's user-verified spike fix. Chunk packets
alone were insufficient for live changes; the exact `markBlockForUpdate` call-site differs
per mod.

---

# NET-005 — GUI energy/tank sync via vanilla `ICrafting.sendProgressBarUpdate` shorts (16-bit truncation)

## Origin
- Original mod: Thermal Expansion classic (2.4.6.0 + CoFH Core 1.5.2.5); also archive TE (1.7.10 source)
- Original Minecraft version: 1.5.2 (classic); 1.7.10 (archive)
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\PORTING_LOG.md`; `archive\thermal series\ARCHITECTURE.md`; `archive\thermal series\SESSION_HANDOFF.md`; `archive\thermal series\PORTING_STATUS.md`
- Relevant section: classic `PORTING_LOG.md` → `## Slice 6` `S6-D3` line 981; archive `ARCHITECTURE.md` → `### 13.3 Networking`; archive `SESSION_HANDOFF.md` → `## 6`; archive `PORTING_STATUS.md` lines 79/134

## Problem
Large GUI values (RF capacity/energy, tank amounts) cannot be sent over the vanilla
container progress-bar channel without loss: the channel carries **16-bit shorts**.

## Root Cause
`ICrafting.sendProgressBarUpdate`/`updateProgressBar` transmit `int` data but the network
layer (`S31PacketWindowProperty`/S30 in 1.5.2) truncates values to **16-bit** on the wire.
So a value ≥ 65536 is corrupted. (archive `SESSION_HANDOFF.md` §6: "S31 progress bars
truncate to short"; `_HARVEST_knowledge.md` line 2328.)

## Incorrect Approaches
Sending a full capacity/energy value on a single bar (the source 1.5.2 behaviour) —
documented as the truncation defect. (archive `SESSION_HANDOFF.md` §6 "S31".)

## Correct Solution
Split each large value into **low/high 16-bit halves across separate bar indices, capacity
first** (so the client never briefly displays a clamped intermediate), and mask/reassemble
on the client:
- `TileMachineBase.sendGuiNetworkData`: `1=capacity & 0xFFFF`, `2=(capacity>>16)&0xFFFF`,
  `3=energy & 0xFFFF`, `4=(energy>>16)&0xFFFF`, `5=processMax`, `6=processRem`, `7=isActive`.
- `TileDeviceBase`: same capacity/energy lo/hi at indices 1–4.
- Fluid machines send a small fluid index (1.8.9 has no compact int fluid id) plus amount
  lo/hi (e.g. `17=fluid index`, `18=amount & 0xFFFF`, `19=(amount>>16)&0xFFFF`).
- Full "live map" is 16 bars: `0=access, 1–4=cap/energy, 5–7=process/active, 8–15=facing/sides/rsMode`.

## Technical Explanation
`ICrafting.sendProgressBarUpdate(container, id, data)` / `updateProgressBar(id, data)` keeps
the original `int` ad-hoc indices; the wire truncates to short, so the port encodes each
32-bit value as two masking bars. XU/TE classic instead reuse the same container
progress-bar channels with a small fluid-render index (because 1.8.9 has no compact int
fluid id; `S6-D3`). The classic Crucible/Transposer GUI fluid bar had a follow-on bug: the
bar was empty during the first unit because the client tank was nulled at amount 0; fixed by
falling back to `renderLiquid` (the in-progress fluid) and keeping amount 0.

## Applicability
- Universal: The 16-bit truncation of the progress-bar channel is a 1.8.9/vanilla fact.
- Minecraft-version-specific: Applies wherever vanilla progress bars are used for large values.
- Forge-version-specific: None beyond the vanilla channel.
- Mod-specific: The index map (0..15) is a Thermal Expansion design; each mod chose its own
  split. The classic port additionally keys the fluid by a small render index instead of a
  fluid id.

## Verification
- Archive: "Harness-verified at 120000 RF" (`ARCHITECTURE.md` `### 13.3`).
- Classic: `S6-F3-2` fixed and server-smoke re-run PASS (`asserts_matched=7`, `exceptions=0`);
  slice 6 GUI client-verified 2026-11-30. BUILD_VERIFIED + user-verified for the classic GUI.
- `_HARVEST_crosscut.md` lines 970/972 record the classic GUI-sync claim.

## Evidence
- `thermal expansion classic\ThermalExpansion-1.8.9\PORTING\PORTING_LOG.md` → `S6-D3` (line 981),
  `## Slice 6 client fix pass 3` (lines 1101–1129).
- `archive\thermal series\ARCHITECTURE.md` → `### 13.3 Networking` (lines 48–60).
- `archive\thermal series\SESSION_HANDOFF.md` → `## 6` (lines 158–160).
- `archive\thermal series\PORTING_STATUS.md` lines 79, 134.

## Limitations
The exact bar indices are mod-specific and the two Thermal Expansion trees use different
maps (classic's `S6-D3` fluid-index scheme vs archive's 16-bar map). Truncation is a vanilla
wire property asserted in the docs; the audit did not re-run the harness.

---

# NET-006 — "`sendUsePacket` dropped" (server runs the same path)

## Origin
- Original mod: Extra Utilities 1.2.12
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `extrautilities-1.8.9\PORTING_LOG.md`
- Relevant section: `## Milestone 10` → `### M10b -- Ender Lily` (line 861); also audit `staging\_audit\extrautilities.md` §K line 300

## Problem
The XU source had a `sendUsePacket` path. The port needed to decide whether the use action
must be re-sent to the server.

## Root Cause
Root cause not established in the documentation. (It is recorded as a documented decision,
not as a diagnosed defect.)

## Incorrect Approaches
None documented.

## Correct Solution
Drop `sendUsePacket` entirely: "the server runs the same path" — the use action already
executes on the server, so no packet is sent. The port documents this as a deliberate
deletion, classified as an unverified assumption in the audit ("sendUsePacket dropped
(server runs the same path; documented)").

## Technical Explanation
The Ender Lily placement/use logic runs server-side under the normal item-use path, so a
client→server use packet would be redundant. (The source `sendUsePacket` anticipated the
old network model.)

## Applicability
- Universal: No — this is specific to how XU's use path is invoked.
- Minecraft-version-specific: 1.8.9 item-use path.
- Forge-version-specific: Not stated.
- Mod-specific: Yes — XU Ender Lily. The audit lists this under "Unverified Assumptions",
  i.e. it is a documented judgement, not a proven fact.

## Verification
Not verified independently; the audit classifies it as an unverified assumption
(`extrautilities.md` §O line 300). No test result is cited.

## Evidence
- `extrautilities-1.8.9\PORTING_LOG.md` line 861 (`### M10b`).
- `staging\_audit\extrautilities.md` §K (line 300) and §O (line 300).

## Limitations
The "server runs the same path" rationale is asserted, not demonstrated in the docs. No
runtime evidence. Residual risk: an item whose client and server paths differ would lose the
use action.

---

# NET-007 — Off-thread GUI update inside a packet handler → client NPE / disconnect (Mekanism portable teleporter)

## Origin
- Original mod: Mekanism (abandoned 1.8.9 branch; source 1.7.10)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism\PORTING\PORTING_LOG.md`; `mekanism\PORTING\PORTING_STATUS.md`
- Relevant section: `PORTING_LOG.md` → `## FIX-7 — portable teleporter disconnect (client NPE in packet handler)`; `PORTING_STATUS.md` → `## Known bugs / issues` (P0-7)

## Problem
Opening/updating the portable-teleporter GUI could disconnect the player in single-player:
an NPE in `GuiTeleporter.updateButtons()` at `publicButton.enabled = false`.

## Root Cause
`PacketPortableTeleporter` handles `DATA_RESPONSE` on the **netty thread**. If the reply is
processed while the client is inside `displayGuiScreen()` (i.e. `currentScreen` is set but
`initGui()` has not yet created the buttons), `GuiTeleporter.updateButtons()` dereferences a
null button. FML then drops the connection.

## Incorrect Approaches
The source (and the initial port) mutated the live `GuiTeleporter` directly from the network
handler and read `Minecraft.currentScreen` there — off the main thread.

## Correct Solution
Schedule the GUI update onto the client thread with
`Minecraft.getMinecraft().addScheduledTask(...)` in `ClientProxy.handleTeleporterUpdate`
(reobfuscated to `Minecraft.func_152344_a`). This removes the race and follows the 1.8.9
rule that no world/GUI work happens off the main thread.

## Technical Explanation
`Minecraft` implements `IThreadListener`; `addScheduledTask` posts the runnable to the client
tick loop, by which point `initGui()` has run. FIX-8 additionally adds a
`TileEntityMessage` sync so a freshly created client TE gets data immediately (lifecycle,
not networking per se).

## Applicability
- Universal: Yes — the "GUI/world work must be on the main thread" rule (same rule as NET-002).
- Minecraft-version-specific: 1.8.9.
- Forge-version-specific: `Minecraft.addScheduledTask` is the 1.8.9 client scheduler.
- Mod-specific: The specific `GuiTeleporter.updateButtons` bug is Mekanism's; the pattern is general.

## Verification
`PORTING_STATUS.md` P0-7 status "fixed (user-verified)"; `javap` shows the scheduled task in
the reobf jar; user re-tested in-game (Mekanism evidence is doc-level, not an evidence file).

## Evidence
- `mekanism\PORTING\PORTING_LOG.md` lines 134–147 (`## FIX-7`).
- `mekanism\PORTING\PORTING_STATUS.md` → `## Known bugs / issues` P0-7; `STATE.md` "Blockers".
- `staging\_audit\mekanism.md` lines 134, 167, 223.

## Limitations
User-verified per the docs, but no stored evidence file in the audited doc set. This is a
sub-case of NET-002; kept separate because it names a concrete crash and its exact fix.

---

# NET-008 — Packet registration order / fresh discriminators (do not reuse legacy numeric ids)

## Origin
- Original mod: DartCraft Beta 0.1.20
- Original Minecraft version: 1.5.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `DartCraft-1.8.9\docs\M03_FEASIBILITY.md`; `docs\PORTING_LOG.md`; `docs\MILESTONES.md`
- Relevant section: `M03_FEASIBILITY.md` → `## 2. 1.8.9 API`, `## 3. Message design`; `PORTING_LOG.md` `## Standing rules` / M03 entries; `MILESTONES.md` M03

## Problem
The 1.5.2 numeric packet IDs are not usable as `SimpleNetworkWrapper` discriminators, and
`registerMessage` must run before any send.

## Root Cause
Discriminators are encoded **globally per channel** (`SimpleNetworkWrapper.java:164`,
`packetCodec.addDiscriminator`), and must be unique per message **type**, not per side. The
1.5.2 IDs are not unique per class (ID 0 used twice, ID 40 defined twice).

## Incorrect Approaches
Reusing the 1.5.2 numeric IDs as discriminators (documented as impossible in DartCraft
`M03_FEASIBILITY.md` §3).

## Correct Solution
- One class per 1.5.2 packet class, each carrying its 1.5.2 numeric `id` as a **payload
  field** (keeps handler tables and FX numbers verbatim).
- Fresh discriminators `0–14` for the 15 classes, all registered in `NetworkHandler.init`
  (**preInit**, before any use).
- Register for both sides where needed.

## Technical Explanation
The codec maps discriminator→type globally per channel; collisions drop messages. Building
the payload with `ByteBufUtils` (see NET-001) avoids hand-rolled framing. DartCraft verified
the signatures against `forgeSrc` (`SimpleNetworkWrapper.java:137-162/164`, full send set
`:201-270`, `ByteBufUtils`, client/server `addScheduledTask`) — "no guesswork".

## Applicability
- Universal: Yes — discriminators must be unique per channel/type; register before use.
- Minecraft-version-specific: 1.8.9 `SimpleNetworkWrapper`.
- Forge-version-specific: 1.8.9.
- Mod-specific: The "legacy ids as payload" trick is DartCraft-specific; the ordering rule is general.

## Verification
Bootstrap smoke: "all 15 discriminator binds registered without collision" (`PORTING_LOG.md`
line 87), 34 s, BUILD SUCCESSFUL. Doc claim; the collision bind is logged. The full client
handshake test (`TESTING.md` M03) was "AWAITING user retest" at the time of the audit.

## Evidence
- `DartCraft-1.8.9\docs\M03_FEASIBILITY.md` → `## 2`, `## 3`; `docs\PORTING_LOG.md` line 58–59, 87;
  `MILESTONES.md` line 26; `staging\_audit\dartcraft.md` lines 90, 217, 275–277, 342.

## Limitations
Compile/bootstrap only; full gameplay retest outstanding. The unique-descriminator rule is
asserted from source inspection (`forgeSrc`), not from a runtime collision test.

---

# NET-009 — Server→client tile sync: chunk packets carry only `writeToNBT`; `S35` does not re-render

## Origin
- Original mod: Refined Storage (1.11.2 → 1.8.9, "TREE B")
- Original Minecraft version: 1.11.2
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `refined storage porting project\PORTING\PORTING_STATUS.md`; `PORTING_LOG.md`
- Relevant section: `PORTING_STATUS.md` → `DISK-NBT SYNC FIX 2026-10-09` and `DRIVE RENDER FIX 2026-10-09`

## Problem
Disk-state (and controller energy) changes computed on the server never reached the client:
the client kept stale data until an unrelated block update. Also, even when `S35` tile data
arrived, the block did not visually refresh.

## Root Cause
- 1.8.9 chunk packets carry only `writeToNBT` and there is no update-tag mechanism
  (`getUpdateTag`/`handleUpdateTag` are 1.9+), so the client learns the data only on chunk load.
- The S35 handler (`NetHandlerPlayClient.handleUpdateTileEntity`) applies the tile data but
  **never marks the block for re-render**.

## Incorrect Approaches
Assuming the server-side `getNetworkedData`/`writeToNBT` stream reaches the client live; the
source's 1.11.2 `DataSerializers`/update-tag path does not exist in 1.8.9.

## Correct Solution
- `TileDiskDrive`/`TileDiskManipulator` persist freshly-computed disk state in `writeToNBT`
  and read it back in `readFromNBT`, so the chunk packet carries current data.
- `TileBase.onDataPacket` calls `markBlockRangeForRenderUpdate` so the S35-applied data
  actually re-renders (this "covers drive disks AND controller energy level").

## Technical Explanation
In 1.8.9 a tile's live sync is either a description packet (`S35PacketUpdateTileEntity`,
NET-004) or a full chunk resend; the client does not re-render merely because tile NBT was
applied. Adding `markBlockRangeForRenderUpdate` from `onDataPacket` is the generic re-render
trigger.

## Applicability
- Universal: Yes — "chunk packets carry only NBT; S35 does not re-render" is a 1.8.9 fact.
- Minecraft-version-specific: 1.8.9 (no update-tag).
- Forge-version-specific: `markBlockRangeForRenderUpdate` on the client world.
- Mod-specific: The RS disk/energy cases are the worked examples.

## Verification
Each sub-fix is "deployed/hash-verified" with user retest pending (`PORTING_STATUS.md`); the
docs do not record a final user pass for the drive disks ("DRIVE DISKS STILL UNCONFIRMED").
BUILD_VERIFIED + deployed-hash only.

## Evidence
- `refined storage porting project\PORTING\PORTING_STATUS.md` → `DISK-NBT SYNC FIX 2026-10-09`,
  `DRIVE RENDER FIX 2026-10-09`.
- `_HARVEST_knowledge.md` lines 333–336; `staging\_audit\refined-storage.md` §G lines 225–228, §K lines 333–336.

## Limitations
User confirmation outstanding ("still invisible in daylight"); fixes are static/deploy-verified.
The exact NBT keys are mod-specific.

---

# NET-010 — Client-only types must not appear in common/packet class signatures or fields

## Origin
- Original mod: Mekanism (1.8.9 branch)
- Original Minecraft version: 1.7.10
- Target Minecraft version: 1.8.9 / Forge 11.15.1.2318
- Source document: `mekanism\PORTING\API_DELTA.md`; `PORTING_STATUS.md`; `PORTING_LOG.md`
- Relevant section: `API_DELTA.md` → `## Server path that force-loads mod classes`, `## FML SideTransformer rules`; `PORTING_STATUS.md` → `Known bugs / issues` (P0-1/P0-2/RISK-1); `PORTING_LOG.md` → `Open / deferred`

## Problem
Client-only types in common class members crash the dedicated server. Message/TE classes
that carry such types (or whose field types are client-only) force-load client classes on
the server.

## Root Cause
`@ObjectHolder` classes are force-loaded by `ObjectHolderRegistry.findObjectHolders` via
`Class.forName(name, true, cl)` during `Loader.preinitializeMods`; any client-only member
(field type, `<clinit>`, non-removed method) then throws `NoClassDefFoundError`. FML
`SideTransformer` removes `@SideOnly(CLIENT)` fields/methods on the server, but removing a
static field does not clean `<clinit>`, leaving a dangling `putstatic` → `NoSuchFieldError`.

## Incorrect Approaches
Leaving `IStateMapper`/`ModelResourceLocation` fields (and `TextureAtlasSprite`/`OBJProperty`
types in `PartSidedPipe`/`Gas`/`InfuseType` signatures) in common classes. Lazy resolution
means these "have not crashed the server so far" but are unverified (RISK-1, "monitoring").

## Correct Solution
Move client-only code (state mappers, model fields, client model helpers) into the client
proxy (`ClientProxy.registerBlockRenders`, `getWalkieTalkieModel`), leaving the common
classes free of client-only member types.

## Technical Explanation
For networking, this means an `IMessage` class and any class force-loaded at startup must
not declare client-only field/signature types. The fix pattern (relocate to a client class)
is the same one recommended for `@ObjectHolder` classes. The audit notes the exact
Item-vs-Entity asymmetry is a related but distinct baubles case.

## Applicability
- Universal: Yes — side-safety of common/packet classes on a dedicated server.
- Minecraft-version-specific: 1.8.9 class-loading/`SideTransformer` behaviour.
- Forge-version-specific: `ObjectHolderRegistry` force-load + FML `SideTransformer`.
- Mod-specific: The `PartSidedPipe`/`Gas`/`InfuseType` members are Mekanism's remaining risk.

## Verification
BUILD_VERIFIED: `0` classes in the jar reference the stale `scala/actors` import after FIX-5;
crash reports corroborate P0-1/P0-3/P0-4. FIX-1/FIX-2 are documented fixes; RISK-1 remains
explicitly unverified ("to be verified as more of the server path is exercised").

## Evidence
- `mekanism\PORTING\API_DELTA.md` → `## Server path that force-loads mod classes`,
  `## FML SideTransformer rules`; `PORTING_STATUS.md` `Known bugs / issues` P0-1/P0-2/RISK-1;
  `PORTING_LOG.md` `## Open / deferred`; `staging\_audit\mekanism.md` lines 117–118, 149, 228–229.

## Limitations
The `PartSidedPipe`/`Gas`/`InfuseType` cases are still unverified (documented risk). The rule
is asserted from Forge source inspection and crash reports, not from a clean full-server path.

---

## Open Questions
- Is "`sendUsePacket` dropped" (NET-006) truly safe for every item, or only for the XU Ender
  Lily? The docs give a rationale, no test.
- For NET-005, which bar-index map is authoritative (classic `S6-D3` fluid-index scheme vs
  archive 16-bar map), and does any 1.8.9 path avoid the 16-bit truncation entirely?
- For NET-009, was the drive-disk render ever user-confirmed after the `markBlockRangeForRenderUpdate`
  fix? The docs leave it unconfirmed.
- For NET-003 versus NET-002, is there any shared abstraction the framework should expose
  (side-selecting scheduler with a 1.7.10 tick-drain fallback)?
- For NET-010, which packet/TE classes in the reviewed mods still carry client-only member
  types (RISK-1 lists candidates but no exhaustive list)?
- Are the "blanket `addScheduledTask`" and the off-thread GUI NPE (NET-007) the same root
  cause for all mods, or only coincidentally similar per-mod? (Do not assume cross-mod
  transfer.)
