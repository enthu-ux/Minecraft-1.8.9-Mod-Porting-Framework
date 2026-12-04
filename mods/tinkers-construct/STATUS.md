# STATUS — Tinkers' Construct + Mantle

> **Not complete.** One feature is implemented, compiled, deployed, and *partly* user-verified.
> Do not mark this port complete. The source file self-contradicts on feature status (see below).

- Original Minecraft version: **MC 1.7.10** — source is Tinkers' Construct 1.7.10 mod `1.8.8` (Forge 10.13.3.1399) + **Mantle 1.7.10 mod `0.3.2`** (`tinkers construct\BACKPORT_STATUS.md` §Project, line 6).
- Target Minecraft version: **MC 1.8.9** (Forge **11.15.1.1761** for TConstruct, **11.15.1.1722** for Mantle; mappings `snapshot_20151212`) (`BACKPORT_STATUS.md` §Project, line 5).
- Upstream source version: the 1.8.9 tree is the **upstream TCon 2 / Mantle rewrite** (`slimeknights.*`); 1.7.10 is the original (`tconstruct.*` / `mantle.*`). "Faithful backporting therefore means re-implementing 1.7.10 behavior (`tconstruct` semantics) inside the 1.8.9 environment" (§Source trees, lines 24–27).
- Source location (path/jar/commit): `tinkers construct\` — `TinkersConstruct-1.7.10\`, `Mantle-1.7.10\`, `TinkersConstruct-1.8.9\`; primary doc `tinkers construct\BACKPORT_STATUS.md`. Git commits cited: `DEV.35f6634` (round 1), `DEV.2e4944d` (round 2), `DEV.5cb9d67` (build) (`BACKPORT_STATUS.md` §Testing/§Build).
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 **as the framework default**. **This mod documents a deviation:** it builds against Forge **1761/1722** and mappings `snapshot_20151212`, not `stable_22` (`BACKPORT_STATUS.md` §Project). Record the deviation; do not silently align (see `docs/core/TARGET_ENVIRONMENT.md` §6–§7).
- Current port status (as documented): Feature 1 = **"Additional inventory tab"** (vanilla/armor/knapsack) — "implemented, compiled, deployed. Test rounds 1–4 done … armor-slot ghost icons fixed, awaiting user confirmation. Still untested: knapsack GUI persistence + death drops, potion-offset alignment, smeltery/tool GUI regression" (§Current Feature, lines 43–47). **§Completed Features says "none — first feature in test"** (line 51) — **CONFLICT-147, unresolved**.
- Documented milestone/phase: milestone-style "Feature N" model (§Next Action), not the P0–P6 phase names. Feature 1 only.
- Completed milestones: Feature 1 implemented/compiled/deployed (claim); 8 compile errors traced & fixed (§Build, lines 286–288); Mantle embedding completed + standalone build + GitHub publish (§Mantle embedding; §Git); test-fix rounds 1–4 (§Testing). GL-leak fix + full `GlStateManager` conversion **user-confirmed** (round 3, line 336).
- Current milestone: confirm round-4 armor-slot ghost icons with the user; **do not start another feature until the inventory-tab feature is confirmed** (§Next Action, lines 406–411).
- Remaining work: unverified known problems (below); severed content riding with future features (keybinds, double-jump, goggles, belt, zoom; armor rendering/HUD hearts/tick handler; `toughRod` recipe; `key.tarmor`); **all other 1.7.10 modules not ported** (§Investigation, lines 72–100, 198).
- Known blockers: unverified ghost icons; unverified blue-tint flash; knapsack tab needs reopen after equipping (faithful 1.7.10 behaviour); no crafting recipe (`toughRod` unported); `key.tarmor` not ported (§Known Problems, lines 388–402).
- Verification level of the above: **BUILD_VERIFIED** (build + jar) plus **partial `USER_ATTESTED`** (round 3 brightening fix user-confirmed); several items **UNVERIFIED**. `staging/00_DOCUMENTATION_INVENTORY.md` §1.2 #19 tags it `BUILD-EVIDENCED, CONTESTED`.
- Evidence summary: `tinkers construct\BACKPORT_STATUS.md` §Build, §Testing, §Known Problems; audit `staging/_audit/lp-tinkers-ae1.md` Project 2 §A–Q; records `RENDER-006`, `MODEL-014`; `staging/00` §1.2 #19; `staging/03_VERSION_SPECIFIC_KNOWLEDGE.md` §B.3; `staging/07` §1.22.
- Last updated (from source docs): **NOT STATED** (no explicit date line).
- Contradictions in status (link conflicts, **not resolved**):
  1. **Feature status** — §In Progress "No code modified. No feature work started." vs §Current Feature "implemented, compiled, deployed"; §Completed Features "(none)". `staging/07` **CONFLICT-147**; audit §P1.
  2. **Mantle Maven vs embedded** — Maven wiring described, then "SUPERSEDED … Maven dependency is removed". `staging/07` **CONFLICT-148**; audit §P2.
  3. **Mantle tree existence** — §Source trees marks `Mantle-1.8.9\` **DELETED**, while §Files Changed reports edits to it. `staging/07` **CONFLICT-149**; audit §P3.
