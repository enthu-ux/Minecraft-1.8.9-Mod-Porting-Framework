# SOURCE_ARCHITECTURE — IC2 Classic (1.7.10 line)

Source of record: `ic2 classic\ARCHITECTURE.md` (VERIFIED from decompiled source per audit §A.1), `ic2 classic\PORTING_STATUS.md` §Key discoveries, `ic2 classic\reference\decompiled-1.7.10\PROVENANCE.md`, and audit `staging\_audit\ic2-classic.md` §B.1/§C.1/§K.4.

## Original mod architecture
- **Mod:** "IndustrialCraft 2 Classic", shown as version `2.2.999` with 13 authors (`ic2 classic\TESTING.md` §M01). Entry/lifecycle records `VERSION="2.0.395-experimental"` (`ARCHITECTURE.md` §Entry & lifecycle).
- **Scale (1.7.10 source):** 84 TileEntities / 34 block classes / 55 Guis / 40 Containers / 625 `Ic2Items` stacks (`PORTING_STATUS.md` §Key discoveries).
- **Systems:** a fully custom energy net; a custom raw-Netty network stack; a sprite-sheet/`SubIcon` rendering atlas pipeline; hand-authored (non-vanilla-JSON) model handling (`ARCHITECTURE.md` §Networking/§Energy; `staging\04_MOD_SPECIFIC_KNOWLEDGE.md` §7).

## Important classes and systems
- **Energy net** — fully custom implementation (not Forge Energy); BFS discovery with loss limit + min-loss relaxation (`ARCHITECTURE.md` §Energy; extraction `GUI-009` context).
- **Networking** — custom `FMLIndexedMessageToMessageCodec` stack on raw Netty; **no** `SimpleNetworkWrapper` (`ARCHITECTURE.md` §Networking; `KNOWN_ISSUES.md` #1/#14).
- **Rendering** — sprite-sheet atlas kept byte-identical + sub-icon stitch into the single 1.8.9 atlas; custom `IBakedModel` pipeline. Cables use TESR (baked cable prototype rejected — see below).
- **Blocks/TEs** — `BlockMachine` / `BlockMachine2` TE↔block assignment (ledger item #2 in `KNOWN_ISSUES.md` §Investigation-phase); machine/crop/reactor families.
- **Items** — IC2 armour (nano/quantum), jetpacks, tools/vehicles, crops (`Ic2Items`).

## Dependencies (required/optional/embedded; licenses)
- `baubles.api` and **CraftGuide API are bundled inside the JAR** (`ic2 classic\PROVENANCE.md` §External surface; extraction `COMPAT-007`; audit §K.4). Licence: NOT STATED in the audited docs.
- No RF/cofh dependency documented for this port. Forge Energy is absent on 1.8.9 regardless (`ENERGY-002`).
- Full dependency/licence statement: NOT STATED beyond the above.

## Mechanics and data flow
- **Client/server:** TE state synchronised via `getDescriptionPacket` → `S35PacketUpdateTileEntity` (`markBlockForUpdate` queues it) (`TE-004`/`NET-004`; `docs\subsystems\TILE_ENTITIES_AND_DATA.md`).
- **Machine state:** machines drive from block metadata; facing/active resolved through `getActualState` (target pattern; see `docs\subsystems\BLOCKS_AND_ITEMS.md`).
- **Rendering flow:** server-authoritative state → baked/TESR geometry; TESR pass runs with entity GL lighting ON, so BLOCK quads require lighting OFF + alpha cutout (`RENDER-006`; `ic2 classic\RENDERING_NOTES.md` #2).
- **Energy flow:** custom energy-net BFS over connected sinks/sources with per-tick loss; not the Forge capability system.

## Important source locations
- Live docs: `ic2 classic\{PORTING_STATUS,HANDOFF,ARCHITECTURE,API_CHANGES,SOURCE_MAP,KNOWN_ISSUES,MILESTONES,PORTING_LOG,TESTING,RENDERING_NOTES,RENDERING_MIGRATION}.md`.
- Feasibility records: `ic2 classic\M01..M13_FEASIBILITY.md`, `M04_CABLE_BAKED_MODEL_FEASIBILITY.md`, `M04_RECOVERY.md`.
- Source: `ic2 classic\reference\decompiled-1.7.10\` (763 `.java`); `PROVENANCE.md`.
- Snapshot: `archive\ic2 classic\` (see `STATUS.md`).
- Framework references: `docs\subsystems\RENDERING.md`, `docs\subsystems\NETWORKING.md`, `docs\subsystems\ENERGY_AND_CAPABILITIES.md`, `docs\subsystems\TILE_ENTITIES_AND_DATA.md`.
