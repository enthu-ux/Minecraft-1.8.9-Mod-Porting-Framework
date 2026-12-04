# DECISIONS — Applied Energistics 1 (AE1), 1.6.4 → 1.7.10

> From `PORTING/ARCHITECTURE.md`, `PORTING_LOG.md` (D001–D006), `ASSUMPTIONS.md`. Format: decision | reason | alternatives | evidence.

1. **Keep `appeng.*` packages, class names, TE registry strings, NBT keys, config keys, unlocalized names, and the `AE` channel; rename only when forced, each logged.** | Reason: source-faithful identity + save-compat intent. | Alternatives: mass rename. | Evidence: `ARCHITECTURE.md` §Package/source identity lines 112–117.
2. **Preserve the sub-block-per-metadata model (`AppEngMultiBlock`/`AppEngSubBlock`); register via `GameRegistry.registerBlock(block, ItemBlock.class, name)`.** | Reason: preserve metadata meanings. | Alternatives: one block per type. | Evidence: `ARCHITECTURE.md` lines 36–44.
3. **Legacy rendering pipeline only; no JSON blockstate/models.** | Reason: "Those do not exist in this target [1.7.10]." | Alternatives: modern model pipeline. | Evidence: `ARCHITECTURE.md` lines 55–56; `RENDERING.md` lines 19–20.
4. **`SimpleNetworkWrapper` + a tick-drained server queue.** | Reason: no `MinecraftServer.addScheduledTask` in 1.7.10. | Alternatives: ad-hoc per-packet scheduling. | Evidence: `ARCHITECTURE.md` lines 71–84; `API_DELTA.md` §E; `PORTING_LOG.md` D002 (record `NET-003`).
5. **Coremod/optional integrations: prefer local stubs + `Loader.isModLoaded`; keep ASM only if a verified 1.7.10 `IClassTransformer` path is required.** | Reason: avoid a coremod on the stack. | Alternatives: ASM path. | Evidence: `ARCHITECTURE.md` lines 94–102.
6. **Config numeric IDs become inert.** | Reason: numeric IDs are obsolete. | Alternatives: remove keys or remap. | Evidence: `ARCHITECTURE.md` lines 30–34; `PORTING_LOG.md` D001.
7. **Vertical slices; "No slice starts until the previous slice's server-testable acceptance passes".** | Reason: incremental, reviewable. | Alternatives: batch. | Evidence: `PORT_PLAN.md` lines 125–129.
8. **Guard neighbour probing with `chunkExists` + lazy rebuild.** | Reason: stop chunk-load recursion in `validate()`. | Alternatives: eager load. | Evidence: `PORTING_LOG.md` "Client fix 3-3"; record `TE-009`.
9. **SAVE COMPAT = not promised across versions.** | Reason: a raw 1.6.4 world is not promised to load. | Alternatives: migration layer. | Evidence: `ASSUMPTIONS.md` §Mission parameters line 22.

## Decisions still owned by the user
`PORTING_LOG.md` lines 149–155: licence; which optional integrations to restore; whether a 1.6.4 world save must load; whether obsolete numeric-ID config keys should be removed or kept inert.

Framework policy references (do not restate): `docs/core/SOURCE_AUTHORITY.md` §6 (deviations), §7 (competing sources); `docs/core/PORTING_WORKFLOW.md` §5 (decision queue).
