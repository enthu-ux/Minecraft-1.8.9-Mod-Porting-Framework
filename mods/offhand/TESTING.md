# TESTING — Offhand Backport

## Build results

- `gradlew.bat build --offline` GREEN on JDK 8 (offline build contract; `BUILD-012`). [audit §J; `MIXIN-001`]
- Bytecode verification: `javap`/`javap -v` on production jars for reobf behaviour and annotation survival (`offhand/PORTING_STATUS.md` §Authorities; `MIXIN-003`; `BUILD-005`/`006`).
- Jar hashes recorded per milestone (e.g. M2 `2E3CD56E`, M3 `FC7BFB9F`, M4 `5CB7E485`, M5 `A3C4A613`, tune probe `BC0A25C1`). [audit §B; `GUI-007`]
- Deploy discipline: hash-matched Prism copy, "no Gradle between verify/copy" (`BUILD-011`; audit §N).

## Runtime testing (client/server)

Evidence level is what the source documents assert; the audit re-ran nothing. Labels per `docs/core/VALIDATION_AND_TESTING.md` §2.

| Area | Result (as documented) | Record / evidence |
|---|---|---|
| M2 persistence | PROVEN — write/read round-trip through a real playerdata `.dat`; fresh world starts empty | `ITEM-003`; audit §G/§J |
| M2 death-drop | "VERIFIED by user" | `ITEM-004`; audit §G |
| M2 dep-gate | "VERIFIED by user … missing-dependency screen naming mixinbooter, no crash" | `MIXIN-007`; audit §G |
| M3 swap | "Swap VERIFIED by user: different items visibly exchange on F in both directions" | audit §G/§J |
| M4 GUI placement | "VERIFIED by user … 'exactly like 1.9'" | `ITEM-005`; `GUI-007` |
| M4 texture | "2531/2531 px = precisely the differing region" (pixel-measured via ImageIO; "never eyeballed") | `RENDERING.md` §M4 |
| M5 third-person | "third-person FIXED (user-confirmed) via the mirrored vanilla 1.8.9 chain + pre-angles heldItemLeft=1" | `ITEM-006` |
| M5 first-person | "BOTH HANDS RENDER in FPV" but residual "Offhand too high/flat vs 1.9" — **in progress** | `ITEM-006` |
| Mixin apply | `mixinbooter.log`: `Preparing mixins.offhand.json (1)`, `APPLY … -> InventoryPlayer`, "all 6 mixins apply" | `MIXIN-002`/`007`; `BUILD-015` |

Notes: no independent agent client/server test exists in the corpus; "user-verified" is `USER_ATTESTED`, not `VERIFIED` (`VALIDATION_AND_TESTING.md` §2). Probe-build marks are documented diagnostics, not releases.

## Dedicated server testing

- `NOT STATED` — no dedicated-server smoke is documented for offhand. The design separates `client`-section mixins (`MixinGuiInventory`, `MIXIN-007`) precisely to keep the client-only surface off the server, but a `runServer` smoke log is not recorded in the audited docs.
- Client/server safety references: `docs/subsystems/CLIENT_SERVER_SEPARATION.md`, `docs/reference/FORGE_1.8.9.md` §4.

## Regression tests

- M4 regression requested alongside the M5 visual test ("Awaiting user M4-regression + M5 visual test + commit approval"). [audit §B/§E]
- The swap path was validated "in both directions", which exercises packet → server rotate → container-tick sync-back. [audit §J]
- No automated regression harness is documented; probes are manual.

## Known testing gaps

- M5 first-person final visual not confirmed; placement tuning incomplete (`ITEM-006`).
- M6 sync untested (not started) → remote-player rendering unverified.
- `copyInventory` clone not runtime-tested (code-equivalence only, `ITEM-004`; UQ-ITEM-3).
- `storeItemStack` pickup-merge and `decrementAnimations` untested/deferred (`ITEM-007`).
- Death-drop invisibility transient was never reproduced with a mechanism (`ITEM-004`).
- No dedicated-server test (`NOT STATED`).
- Framework-level gap: no agent client test exists, so client outcomes remain `USER_ATTESTED` (`VALIDATION_AND_TESTING.md` §2).
