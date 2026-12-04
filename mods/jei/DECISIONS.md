# DECISIONS — JustEnoughItems (JEI)

> Each: decision | reason | alternatives considered | evidence. Format per `mods/_TEMPLATE.md` and `docs/core/DOCUMENTATION_STANDARDS.md` §7. Evidence: `staging/_audit/jei.md` §I; `staging/00_DOCUMENTATION_INVENTORY.md` §1.1 (#11).

- **Backport, not forward port (CLASS B)** | 1.10.2 source → 1.8.9 target is a downgrade in API terms | NOT STATED as an alternative in the docs | `STATE.md` §Mission parameters, `CLASS`.
- **Full source tree copied, architecture preserved; adapt per `API_DELTA.md` rather than restructure** | preserve faithful port; "No refactors, no rebalance" | A restructure was not documented as considered | `PORTING_LOG.md` header.
- **Unified event bus — no registration changes** | In 1.8.9 `FMLCommonHandler` sets `eventBus = MinecraftForge.EVENT_BUS`, so FML bus and Forge bus are the same object | re-registering handlers on a second bus was not needed | `API_DELTA.md` §C; record `REG-008`.
- **Keep the access transformer and treat it as load-bearing** | `RenderItem.renderModel` is private in 1.8.9; JEI needs to call it | Dropping the AT is not viable | `API_DELTA.md` §B; `MIXIN-014`; `BUILD-018`.
- **Re-derive the AT mechanically for `stable_22`** | MCP mapping change moves SRG/package (RenderItem `renderer` → `renderer.entity`) | "Reusing the source AT verbatim" was the documented incorrect approach | `STATE.md` §Gates passed Phase 2; `BUILD-018`; `MIXIN-014`.
- **Fluid capability → legacy substitution** | no fluid capability in Forge 2318 | `Capability`-based fluid handling not available on target | `API_DELTA.md` A13/A25.
- **Brewing reimplemented on 1.8.9 metadata potions, vanilla-only** | 1.9+ `PotionType`/`PotionUtils`/`PotionTypes` absent; metadata + `PotionHelper` is the 1.8.9 model | enumerating modded triples where not possible is a partial feature-loss | `FEATURE_LEDGER.md` F15. *(`getRecipes()` existence remains contradictory — `CONFLICT-053`.)*
- **Keep channel name `"JEI"` and the uppercase mod ID** | preserved exactly; 1.8.9 accepts uppercase IDs | lowercase rename not documented as considered | `ASSUMPTIONS.md` item 6; `FEATURE_LEDGER.md` F10.
- **Offline builds with a shared `~/.gradle` cache** | environment is offline; upstream repos dead/http | network builds not viable | `PORT_PLAN.md` header; `BUILD-012` context.
- **Add no new dependencies** | port must not add libraries/telemetry/network calls | NOT STATED | `ASSUMPTIONS.md` item 10.
- **Registry-free slice order collapses to scaffold → foundation → data → overlay → recipes → sync → polish** | JEI registers no blocks/items/worldgen | the default block-registry slice order | `PORT_PLAN.md` header.
- **`@Mod` version + Forge dep ranges** | `acceptedMinecraftVersions = "[1.8.9]"`, `required-after:Forge@[11.15.1.2318,)` | NOT STATED | `staging/_audit/jei.md` §I.
- **Colours world-independent only** | no `ItemColors`/`BlockColors` on 1.8.9; `getColorFromItemStack`/`colorMultiplier` used | NOT STATED | `PORTING_LOG.md` §Behavioral deviations item 6; `ITEM-018`.
- **Slice 7 excluded by instruction** | verification/polish deliberately deferred | NOT STATED | `PORTING_LOG.md` §Remaining; `STATE.md` §Current phase.
- **Blockers recorded as "None."** | no hard blocker documented | — | `STATE.md` §Blockers. *(Commit still withheld pending approval; no git repo — `STATE.md` §Next action.)*
