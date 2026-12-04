# SOURCE_ARCHITECTURE — Logistics Pipes

> Population is from the two LP plan docs and the audit; where a detail is not present it is `NOT STATED`.
> No source tree was inspected beyond what the audit recorded.

## Original mod architecture
- **Identity:** LogisticsPipes (Krapht/RS485), LP 1.5.2, depending on BuildCraft 3.7.1 (`LP_1.8.9_PORT_DELTA.md` title block).
- **Scale:** 628 Java files under `common/logisticspipes` (`LP_1.8.9_PORT_DELTA.md` §intro, lines 6–7).
- **Port framing:** the work is "almost entirely the Minecraft 1.5.2 → 1.8.9 delta, which is unavoidable but mechanical… a *port*, not a rewrite" (§0, lines 33–34).
- **Build system (source):** Ant `build.xml` + jarjar for guava/gson (§6, line 218). Target scaffolding moves to ForgeGradle 2.1 / MCP `stable_22` / `runDir = "run"` (§6, lines 216–231).

## Important classes and systems
Documented as *to-be-ported subsystems* (`LP_1.8.9_PORT_DELTA.md` §2 table, lines 121–148) — **not claimed implemented**:
- **Pipe hierarchy** — must remain architecturally unchanged because the BC-1.8.9 port kept `Pipe` non-generic and `BlockGenericPipe.registerPipe(Class)` intact (§3, lines 152–174).
- **Routing / logistics core** — the routing subsystem (families counted in §10.2).
- **Liquid transport** — reference point `PipeTransportLiquids` for the `LiquidStack`→`FluidStack` migration (§1 S3, lines 58–62).
- **Networking** — 147 files, 126 packets (§Appendix A, lines 354–367); packet stack shell to mirror BC's `BuildCraftNetwork` (§1 S4, lines 64–71).
- **Proxies** — 49 proxy files; common/client split (§Appendix A).
- **Icons / models** — 46 `Icon` files to migrate to `TextureAtlasSprite`/JSON models (§1 S2; §9).
- **ASM coremod** — an `asm/` package to be **removed** (§5, lines 201–212).
- **Optional integrations** — to be **dropped** (§4, lines 179–181).

## Dependencies (required/optional/embedded; licenses)
- **Required:** BuildCraft — LP 1.5.2 depends on BC 3.7.1; target is the **faithful BC 3.7.4 → 1.8.9 port** (`LP_1.8.9_PORT_DELTA.md` title block; §3). The BC-API axis is called "already neutralized" by the 1.8.9 BC port (§0, line 17).
- **Optional integrations (upstream):** ComputerCraft, Forestry, IC2, Thaumcraft, Thermal Expansion (listed in `lp\LogisticsPipes-4eb0b5d...\README.md` as required dev APIs — audit §A). **Decision (confirmed): every optional-mod integration is dropped** for v1; only BuildCraft + LP remain (§4, lines 179–181). *(See CONFLICT-145: the §4 table still lists per-proxy port recommendations.)*
- **Embedded/bundled (source build):** guava/gson via jarjar (§6, line 218). Target-side handling `NOT STATED`.
- **Licenses:** a `LICENSE.md` exists at `lp\LogisticsPipes-4eb0b5d...\LICENSE.md` but was excluded as noise and not audited (`staging/_audit/lp-tinkers-ae1.md` §A). Licence status: **NOT STATED**.

## Mechanics and data flow
- **Pipe network / routing** is the core; the plan treats it as mechanically portable (§0, §2).
- **Networking:** legacy `Packet250CustomPayload`/`IPacketHandler` → `SimpleNetworkWrapper`/`IMessage`/`IMessageHandler`/`MessageContext` for 126 packets (§1 S4, lines 64–71; matrix §A #9–10).
- **Liquids:** `LiquidStack`→`FluidStack`, `ITankContainer`→`IFluidHandler` (§1 S3, lines 58–62; matrix §A #7–8).
- **Metadata/state:** metadata→`IBlockState`/`PropertyEnum` + `IStateMapper` for models (§8, lines 105–106; §3, lines 163–164) — note `MODEL-005` (blockstate `"model"` refs are relative to `models/block/`, `staging/extractions/02_models_blockstates_textures.md`).

## Important source locations
- Plan: `lp\LP_1.8.9_PORT_DELTA.md`.
- Verification matrix: `lp\LP_1.8.9_VERIFICATION_MATRIX.md`.
- Upstream tree: `lp\LogisticsPipes-4eb0b5df56f8e38afc85cb77512b45c4940a57df\`.
- BC reference trees: `lp\BuildCraft-7.2.x\` (1.8.9 BC line) and `lp\BuildCraft-3601df84...\` (BC 3.7.x era).
- Audit: `staging/_audit/lp-tinkers-ae1.md` Project 1 §A–Q.
