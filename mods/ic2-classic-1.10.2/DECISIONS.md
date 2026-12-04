# DECISIONS — IC2 Classic (1.10.2 line)

Each entry: **decision | reason | alternatives considered | evidence**. Sourced from audit `staging\_audit\ic2-classic.md` §I.2/§O/§Q and the cited `...\PORTING\*` docs. Conflicting decisions are preserved, not resolved, per `staging\07_DOCUMENTATION_CONFLICTS.md`.

## Decisions

1. **Port/adapt/reimplement/stub/drop per ledger file.**
   - Reason: a 1389-file port needs a per-file disposition; stubs/drops for impossible or out-of-scope API.
   - Alternatives: uniform rewrite.
   - Evidence: `FEATURE_LEDGER.md` §intro.

2. **Rendering pipeline ported essentially as-is; do NOT convert to vanilla JSON models.**
   - Reason: preserve the source's sprite-sheet/custom-`IBakedModel` architecture and visual parity.
   - Alternatives: vanilla JSON blockstate/model pipeline.
   - Evidence: `ARCHITECTURE.md` §A; `RENDERING.md`.

3. **Machines expose 16 metadata states; facing/active resolved in `getActualState`.**
   - Reason: 1.8.9 blockstate id = `blockId << 4 | metadata` (max 16 states); dynamic properties must live outside metadata.
   - Alternatives: encode all states into metadata; unlisted-property state mapper.
   - Evidence: `ARCHITECTURE.md` §I; `STATE.md` §Key 1.8.9 deltas.

4. **Cables: `ModelCable implements ISmartBlockModel` with `getExtendedState`.**
   - Reason: neighbour/state-dependent geometry cannot be baked statically; `IBakedModel` has no state argument in 1.8.9.
   - Alternatives: static baked cable; TESR.
   - Evidence: `ARCHITECTURE.md` §L; `RENDER-004`/`RENDER-011`.

5. **Keep TESR for dynamic machines/generators — "never convert a TESR to baked rendering for performance alone".**
   - Reason: per-frame data cannot be read by a static model.
   - Alternatives: baked models for machines.
   - Evidence: `RENDERING.md` §intro; `RENDER-001`.
   - **Contradiction (open):** the 1.7.10 port's `RENDERING_MIGRATION.md` cites this backport as having "**zero** `bindTileEntitySpecialRenderer` calls", while this line's `RENDERING.md` states machines/generators use TESR (`staging\07` CONFLICT-009). Not resolved.

6. **Networking: `@NetworkField` sync via the ported IC2 `NetworkManager` (not `SimpleNetworkWrapper`); Forge GUI-open bridge; defer `ChunkUpdater`.**
   - Reason: preserve IC2 sync semantics; `ChunkUpdater` not needed yet.
   - Alternatives: `SimpleNetworkWrapper`; eager `ChunkUpdater`.
   - Evidence: `ARCHITECTURE.md` §N; `REG-016`.

7. **Explicit reobf + two-direction `javap` gate (MCP-name absence) before deploy.**
   - Reason: FG 2.1 `:reobfJar` inside `gradlew build` can silently no-op → production `NoSuchMethodError`.
   - Alternatives: trust `gradlew build`; `func_`-presence check.
   - Evidence: `AUDIT.md`; `BUILD-002`/`BUILD-005`/`BUILD-006`.

8. **Deploy order: build → verify jar → copy to Prism → verify hash → smoke LAST.**
   - Reason: `runServer`/`runClient` rewrite `build/libs` unmapped; the verified jar must be the deployed jar.
   - Alternatives: deploy after smoke; skip hash.
   - Evidence: `ASSUMPTIONS.md` A-13; `BUILD-004`/`BUILD-011`/`BUILD-016`.

9. **Post-slice structural audit is mandatory; every diff triaged FIXED/DEFERRED.**
   - Reason: catch silent ports/misses across a 1389-file tree.
   - Alternatives: manual review only.
   - Evidence: `AUDIT.md` §Ritual; `PORT_PLAN.md` §Cross-slice rules.

10. **Smoke harness pins `level-seed=1` for a deterministic FLAT spawn.**
    - Reason: reproducible smoke runs.
    - Alternatives: default world.
    - Evidence: `STATE.md` §Environment facts.

11. **User-approval gate between slices.**
    - Reason: "Do NOT start the next slice until the user approves" (`PORTING_STATUS.md`).
    - Alternatives: continuous unattended progression.
    - Evidence: `PORTING_STATUS.md` line 41; `AUDIT.md`.

12. **Behaviour baseline is source-derived (A-02); SAVE COMPAT = no (A-07, ASSUMED).**
    - Reason: no live 1.10.2 reference instance was launched; registry-name String change breaks save compat.
    - Alternatives: observe a running 1.10.2 instance; attempt save migration.
    - Evidence: `ASSUMPTIONS.md` A-02/A-07; `TE-010`.

> Every decision above is a **documented** decision; none implies the port is complete. Current state (many slices remaining) is in `STATUS.md`. Assumptions A-02/A-07/A-14 remain `UNVERIFIED`.
