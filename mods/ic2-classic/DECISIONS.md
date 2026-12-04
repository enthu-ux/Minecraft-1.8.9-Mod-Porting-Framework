# DECISIONS — IC2 Classic (1.7.10 line)

Each entry: **decision | reason | alternatives considered | evidence**. Sourced from audit `staging\_audit\ic2-classic.md` §I.1/§Q and the cited `ic2 classic\*` docs. Conflicting decisions are preserved, not resolved, per `staging\07_DOCUMENTATION_CONFLICTS.md`.

## Decisions

1. **Faithful 1:1 port; 1.7.10 source is highest authority.**
   - Reason: preserve behavior; only mechanical API swaps; obvious bugs fixed with `// FIX` markers.
   - Alternatives: opportunistic refactor/reimplementation.
   - Evidence: `HANDOFF.md` §4 rules 2–3; audit §I.1.

2. **Keep decompiled rawness (raw `Map`/`List`).**
   - Reason: reduce divergence from source; aid parity checks.
   - Alternatives: idiomatic generics rewrite.
   - Evidence: `HANDOFF.md` §4 rule 3; audit §I.1.

3. **Custom network stack via `FMLIndexedMessageToMessageCodec` (no `SimpleNetworkWrapper`).**
   - Reason: match the source's raw-Netty codec; the port target supports the Forge channel API.
   - Alternatives: `SimpleNetworkWrapper` (used by other ports).
   - Evidence: `ARCHITECTURE.md` §Networking; `KNOWN_ISSUES.md` #1/#14; `K.2` in audit.

4. **Fully custom energy net (not Forge Energy).**
   - Reason: Forge Energy does not exist in 1.8.9 (`ENERGY-002`); the source energy net is custom.
   - Alternatives: substitute RF/Forge Energy.
   - Evidence: `ARCHITECTURE.md` §Energy; `TARGET_ENVIRONMENT.md` §4.2.

5. **Single byte-identical sprite-sheet atlas + sub-icon stitch.**
   - Reason: preserve the source atlas layout; this was the largest identified risk.
   - Alternatives: per-texture JSON models.
   - Evidence: `RENDERING_NOTES.md` §1.8.9 port strategy ("ATLAS DECIDED"); `PORTING_STATUS.md` line 231.

6. **Cables: keep TESR; baked-cable prototype REJECTED (verdict C, user decision 2026-09-15).**
   - Reason: the prototype "broke things in-game" (root cause not established).
   - Alternatives: flag-gated baked cable `e317d7d`.
   - Evidence: `M04_CABLE_BAKED_MODEL_FEASIBILITY.md` §I; `KNOWN_ISSUES.md` §M04 (`c5bc977` reverts `e317d7d`); `RENDER-020`.

7. **2026-11-30 superseding decision: TESR→baked for machines/generators/pads/storage/cables via extended-state unlisted properties (option B).**
   - Reason: reuse the 1.10.2 backport's working `ISmartBlockModel` mechanism; option A (state-based facing/active) touches every block/NBT/network/placement.
   - Alternatives: option A; keep all TESRs.
   - Evidence: `RENDERING_MIGRATION.md` §Our obstacle/§Slices; `RENDER-004`.
   - **Contradiction (open):** `RENDERING_MIGRATION.md` cites the 1.10.2 backport as authority with "zero `bindTileEntitySpecialRenderer` calls", while `porting ic2c...\PORTING\RENDERING.md` states machines/generators use TESR (`staging\07` CONFLICT-009). Not resolved.

8. **Deploy ritual: build → wide two-direction `javap` → record hash → deploy with NO Gradle between verify and copy → verify Prism copy → smoke LAST.**
   - Reason: `runServer` repacks `build/libs` unmapped; a verified pre-smoke jar can differ from the deployed jar.
   - Alternatives: verify with a small `javap` sample; deploy after smoke.
   - Evidence: `HANDOFF.md` top blockquote; `KNOWN_ISSUES.md` §Build hygiene; `BUILD-003`/`BUILD-004`/`BUILD-011`.

9. **Server-run rule: `runServer` smoke only twice per milestone.**
   - Reason: cost/consistency discipline.
   - Alternatives: smoke per change.
   - Evidence: `HANDOFF.md` top; audit §I.1.

10. **Bake installed at the exact blockstate location / registry name.**
    - Reason: 1.8.9 bake is keyed by blockstate location; a wrong name silently installs nothing.
    - Alternatives: key on model name.
    - Evidence: `PORTING_LOG.md` M10 polish 2b (`"cable"`→`"cableBlock"`); `MODEL-007`.

11. **User is the sole client verifier.**
    - Reason: the assistant must never claim in-game verification it did not perform.
    - Alternatives: agent-run client test.
    - Evidence: `HANDOFF.md` §4 rule 4; `VALIDATION_AND_TESTING.md` §2.

> Every decision above is a **documented** decision; none implies the port is complete. Current state (M12 pending; M13 verdict; M14/M15 not started) is in `STATUS.md`.
