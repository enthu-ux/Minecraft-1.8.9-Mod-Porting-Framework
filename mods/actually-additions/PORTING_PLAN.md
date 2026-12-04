# PORTING_PLAN — Actually Additions

## Porting milestones
From `PORT_PLAN.md` (M0–M9), with the documented status (audit §D–§E). An unfinished milestone is never marked complete.

- **M0 — Baseline checkpoint (DONE, documented):** toolchain pin + build + reobf + dedicated-server smoke. Evidence: `evidence/build-2318-baseline.log`, `evidence/reobf-javap-sample.txt`, `evidence/jar-hash-baseline.txt`; `PORTING_STATUS.md` line 5 ("DONE — awaiting user client test"). This is the **only** milestone documented complete.
- **M1 — Curated backports / "Registry + assets modernization":** status **contested** — `PORTING_STATUS.md` line 6 says "not started", while `SLICE.md` / `STATE.md` record "M1-slice-1 (auto-split button, r28)" and `PORTING_LOG.md` has slices r28, r29, r30, r31. Client tests pending. CONFLICT-001.
- **M2 — Core infrastructure parity:** not started (documented). A menu.
- **M3 — Tools and items parity:** not started. A menu.
- **M4 — Machine parity part 1:** not started. A menu.
- **M5 — Laser network + item logistics:** not started. A menu.
- **M6 — Farmer:** not started. A menu.
- **M7 — World: worm, lush caves, villages:** **not started.** `WORLDGEN-018`; `UQ-WORLDGEN-7`.
- **M8 — Booklet, JEI, trials:** not started. A menu.
- **M9 — Polish, docs, release verification:** not started. A menu.

Slice naming actually used in the port (per `PORTING_LOG.md`; audit §C): "SLICE 1" = auto-split button (Double Furnace / Double Crusher, r28); "SLICE 1b" = unlocalized tooltip fix (r29); "SLICE 2" = laser relay + storage crate models/textures/beam (r30); "SLICE 2b" = crate edge gaps, beam culling, crate break particles (r31).

## Dependencies between milestones
- "One milestone = one deployable verified artifact; no milestone starts before the previous is accepted" (`PORT_PLAN.md` line 3; `R-C1` in `docs/core/PORTING_PRINCIPLES.md` §4.C).
- M2–M8 are "**menus**, not an automatic sequence" — the user picks the next slice (`PORT_PLAN.md`).
- Curation rule: "Work is driven by the user's list, not by the delta table" (`ASSUMPTIONS.md`).
- Booklet (M8) ordering risk: "it documents features, so it must not be written against a moving target" (`PORT_PLAN.md` → `## Ordering rationale` item 5).

## Required investigations (unresolved API/behaviour questions)
- **Curation list** — blocking M1 (`STATE.md` §Pending user decisions); not yet enumerated.
- **Naming / save-compat** — whether the camelCase→snake_case rename and its `FMLMissingMappings` remap was ever executed (`UQ-REG-5` / `TE-014`; CONFLICT-005/007). Unresolved; do not resolve here.
- **Rendering open questions** (`RENDERING.md` → `## Open questions to verify when the first TESR lands`): `TileEntityRendererDispatcher` static-renderer fields vs instance registration; whether `EnumWorldBlockLayer.CUTOUT` must be returned for the laser relay/empowerer shells.
- **Laser client visuals** — the `RenderWorldLastEvent` replacement is `UNVERIFIED-CLIENT` (`UQ-RENDER-7` / `TE-003`).
- **Energy clamp-on-load** — `ENERGY-006` is a design commitment; no runtime evidence is cited.
- **93 orphan textures** — documented, no plan (audit §F, §K; `MODEL-016`).
- **RF classpath interaction** — AA ships RF `1.8.9R1.2.0B1`; the classpath-order/collision claim is unresolved (`ENERGY-003`; `UQ-ENERGY-3`).
- **M7 worldgen** — port + verify lush caves / black quartz against the r110 authority (`WORLDGEN-018`).

## Implementation scope (in / out of scope; exclusions)
- In scope: faithful curated backport of the 1.11.2 r110 behaviour onto the r26 1.8.9 fork; the M1–M9 slices above; CoFH RF energy; `PropertyInteger meta` block states; description-packet sync; `SimpleNetworkWrapper`; laser network; farming; booklet; JEI (soft).
- Explicitly dropped / out of scope: Tesla API and `CommonCapabilities` (`COMPAT-005`); a mass snake_case rename (the naming decision is self-marked **REVOKED — user curates**; CONFLICT-005); per-purpose packets (replaced by the generic packet pair).
- `NOT STATED`: multipart/addon compat scope; the exact curated block/item list; licence/permission terms (see `SOURCE_ARCHITECTURE.md`).

References: `docs/core/PORTING_WORKFLOW.md` (phase/milestone/gate model), `docs/core/PORTING_PRINCIPLES.md` §4.C, `docs/subsystems/WORLDGEN.md`, `docs/subsystems/RENDERING.md`.
