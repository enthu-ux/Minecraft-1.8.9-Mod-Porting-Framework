# DECISIONS — Thermal Expansion (Copy A, "classic")

> Copy A: TE 2.4.6.0 + CoFH Core 1.5.2.5, MC 1.5.2 → 1.8.9. Source tree `thermal expansion classic\`.
> Evidence: `staging\_audit\thermal-expansion.md` §I; docs in `...\PORTING\`. Format: decision | reason | alternatives considered | evidence.

- **One jar, two mod containers (`CoFHCore` + `ThermalExpansion`)** | preserve the upstream distribution layout | alternatives considered: NOT STATED | `ARCHITECTURE.md` §"One jar, two mod containers"; `ASSUMPTIONS.md` §Other assumptions #1.
- **Registry model: numeric id + 4-bit metadata → registry name + `IBlockState` + `IProperty`; machine type as `IProperty<Integer>`; facing property** | 1.8.9 has no numeric block ids; metadata → `IBlockState` | alternatives: NOT STATED | `ARCHITECTURE.md` §Registry model.
- **Tile entities: `updateEntity()` → `ITickable.update()`; coords → `pos`; description packet → `SPacketUpdateTileEntity`** | match 1.8.9 TE API | alternatives: NOT STATED | `ARCHITECTURE.md` §Tile entities.
- **Energy: ship the shaded BuildCraft API subset under the real `buildcraft.api` namespace for MJ interface identity; `S2-D7` supersedes `S1-D1`** | preserve cross-mod interface identity; `S1-D1`'s classpath-collision reason later recorded "unfounded" | alternatives: local namespace (`S1-D1`, struck through) | `ARCHITECTURE.md` §Energy; `API_DELTA.md` §Energy; `S1-D1`/`S2-D7`; `staging\07` CONFLICT-118 (**not resolved**).
- **Networking: `SimpleNetworkWrapper` on channel "CoFH"; preserve the CoFH packet id space; schedule on the main thread** | replace the removed legacy packet stack; keep id space | alternatives: NOT STATED | `ARCHITECTURE.md` §Networking; `S1-D3`; `NET-001`/`NET-002`.
- **Fluids: `net.minecraftforge.liquids` → Forge fluid API; `LiquidTankAdv` implements `IFluidTank`** | the 1.5.2 liquids package is gone | alternatives: NOT STATED | `ARCHITECTURE.md` §Fluids; `S3-D1`; `S6-D5`.
- **Rendering: `IIcon`/`registerIcons`/`RenderBlocks`/ISBRH → baked models + TESR/smart model** | 1.8.9 removed the 1.5.2 render pipeline | alternatives: keep ISBRH (not possible on 1.8.9) | `ARCHITECTURE.md` §Rendering; `RENDERING.md`; `RENDER-001`/`RENDER-002`.
- **Preserve 1.5.2 `PowerProviderAdv.configure(0, 2, …)` semantics and the `PowerProviderTesseract` double-`energyRequest` inversion verbatim** | faithful behaviour port; "the shipped behaviour … preserved verbatim" | alternatives: fix the apparent defect | `API_DELTA.md` §Energy; `S5-D8`.
- **Deferred-recipe scope rows `S2-D5`, `S4-D3`, `S5-D3` later replaced by `S6-D6`** | re-scope recipe chains during the fluids slice | alternatives: earlier deferral | `PORTING_LOG.md`; audit §I.
- **Legal gate: no LICENSE in the source; situation recorded as "INFERRED / needs user confirmation if distribution is ever intended"** | no licence text exists to copy | alternatives: NOT STATED | `ASSUMPTIONS.md` §LEGAL GATE; audit §H/§O.
- **Client test only via the user (no `runClient` from the agent harness)** | harness constraint | alternatives: NOT STATED | `HANDOFF.md` §Constraints; `ASSUMPTIONS.md` #6–#8.
- **Framework process references:** milestones/gates `docs\core\PORTING_WORKFLOW.md`; authority/deviation policy `docs\core\SOURCE_AUTHORITY.md` §6/§7; verification taxonomy `docs\core\VALIDATION_AND_TESTING.md` §2.
