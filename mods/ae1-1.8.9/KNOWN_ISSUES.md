# KNOWN_ISSUES — Applied Energistics 1 (AE1), 1.5.2 / rv14.dev2 → 1.8.9

> All "known bugs" below are described in-source as "deployed and awaiting retest". Status ≠ verification.

## Existing bugs
From `PORTING_STATUS.md` H2 "Known bugs" (each "deployed and awaiting retest"):
- **Client fix 5:** ME Drive see-through as an item; stray coloured dots / dark see-through holes on the panel.
- **Client fix 4:** slice-5 machines always faced north; ME Drive looked full when empty; powered terminals/monitors emitted no light.
- **Quartz-glass frame renderer:** slice 2 deferred the 1.5.2 quartz-glass special renderer → Quartz Glass/Vibrant rendered as a bare translucent cube with no frame.
- **Slices 4/5 client fix 3:** storage bus / level emitter hit box only the cable core (hard to break); colourless base "ME Cable" missing; every cable named "ME Cable". (Fixes 1 and 2 are superseded by 3.)
- **Historical server crash** `run\crash-reports\crash-2026-11-29_15.35.48-server.txt`: "Exception in server tick loop … Tile has no world … at appeng.api.TileRef.<init> … at appeng.common.Slice4SelfTest.run" (temporary self-test harness).

## Known root causes
- **Single-player grid never formed** — controller stayed at 0; dedicated server always worked. Root cause: gating on `FMLCommonHandler.getSide()` (physical) instead of `getEffectiveSide()` (thread-based). Fixed ("Root-cause fix 3b-4"; record **`TE-008`**).
- **Reobf crash** — interface call threw `AbstractMethodError` once the single-player grid ran ("Crash fix 3b-5"; record `BUILD-010`).
- **Controller item front invisible** — transparent/overlay texture used as a static item front; fixed with an opaque composited `controllerfront.png` (Slice 3a fix 2c).
- **Blockstate model-ref prefix doubled** — `block/` doubled; refs relative to `models/block/` (`API_DELTA.md` §9; record `MODEL-005`).
- **Controller meter seam** — coplanar overlay z-fight; fixed panel + overlay (Slice 3a fix 2b; record `RENDER-012`).
- **Cable hit box full-block** — fixed `setBlockBoundsBasedOnState` small box (Slice 3a fix 3a).
- **Cable items flat sprites** — fixed 3D bar JSON models (Slice 3a fix 3b).
- **Break particles always `block_side`** — fixed per-variant model location + `getParticleTexture()` (Slice 3a fix 3c).
- **Base ME cable missing / storage bus single-pass** — fixed two-pass 0.11 core + 0.18 sleeve (Client fix 2; record `RENDER-011`).
- **Missing colourless cable / wrong names** — `BlockColorlessCable` meta 14 + colour suffix (Client fix 3).
- **Drive item see-through / stray dots** — opaque `blockdriveface` item front + `blockhddrivefront` block front + half-texel-inset indicator (Client fix 5).

## Failed fixes
- **Client fix 1 and fix 2 were superseded** by fix 3 (`PORTING_STATUS.md` Known bugs).
- **TESR cable approach removed** by client fix 1 (baked models) — in-file supersession (**CONFLICT-135**).
- **`slice5_summary.txt` self-superseded** ("Client fix 1 supersedes it"; **CONFLICT-136**).

## Unresolved problems
- **Slices 4 + 5 combined client retest** pending — **CONFLICT-130/134** (fix 3 vs 4 vs 5).
- **Artifact identity** — class/size/SHA conflicts (**CONFLICT-129/131/132**).
- **Phase 2 per-slice sweep** not closed.
- **Legal/permission** unresolved (private-use only).
- **Deferred rendering** — LampFX particles; tab/priority sub-GUIs; crafting-monitor jobs (slice 6); storage-monitor world render; wireless range extenders; most remaining 1.5.2 packets; slice-2 quartz-glass special renderer.
- **`FINAL_REPORT.md`** is IN PROGRESS with next-steps still at slice 1 (**CONFLICT-133**).
