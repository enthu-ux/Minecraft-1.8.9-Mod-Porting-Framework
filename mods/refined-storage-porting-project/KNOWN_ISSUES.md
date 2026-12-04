# KNOWN_ISSUES — Refined Storage (Tree B)

## Existing bugs
Quoted from `PORTING_STATUS.md` heading `## Known bugs / deferred (all tracked, none silent)` (audit §F):
1. "Render composition degraded to pass-through shells (disks/pattern/portable/TRSR, item color handlers, mesh definitions, model bake wrapping) — Slice 5."
2. "Reader/writer `IFluidHandler` exposure DONE 2026-10-08 (`TileReader`/`TileWriter` implement `IFluidHandler` → channel `tankReader`/`tankWriter`) — pending in-game fluid IO test."
3. "Upgrade-slot stack limits need 1.8.9 `Slot`-behavior verification — Slice 4b."
4. "`keyHandled` field re-declared (1.11 `GuiContainer` origin) — verify grid search behavior, Slice 4b."
5. "Durability-bar color is vanilla default (no `getRGBDurabilityForDisplay`) — Slice 5."
6. "Pattern/security-card/wireless connected-state model variants — Slice 5."
7. "Reader/writer energy channels removed with Forge Energy bridge — by design (L7.4)."
8. "StorageDrawers drawer specialization dropped (generic `IItemHandler` path covers drawers) — by design."
- Additional open item (same file, title + `## In progress`): "DRIVE DISKS STILL UNCONFIRMED (user: still invisible in daylight)."; "TREE IS DIRTY (15 java + 2 json, uncommitted since `c8f39a9`) — do NOT commit with TEMP RS-DIAG logging present (`BakedModelDiskDrive`)." (audit §F)

## Known root causes
- RF skew: "repeated FATAL `NoSuchMethodError EnergyStorageAdv.setCapacity(I)V` from `TileController.readUpdate` … AA ships NEWER cofh RF API (1.8.9R1.2.0B1, wins classpath alphabetically) which REMOVED `setCapacity(int)`" (audit §G; `ENERGY-003`).
- Disk-NBT sync: "1.8.9 chunk packets carry only `writeToNBT` … has no update-tag mechanism"; fixed by persisting disk state in `write()`/`read()` (audit §G; `TE-005`, `NET-009`).
- Drive render: "1.8.9's S35 handler applies tile data but NEVER re-renders"; fixed by `markBlockRangeForRenderUpdate` from `onDataPacket` (audit §G; `NET-009`).
- TRSR orientation: "ctor trans proved the bug — south (0,1,1) not (1,0,0) … The Y rotation was passed as X"; fixed in both `quatFromYXZ` call sites in `BakedModelTRSR` (audit §G).
- Disk manipulator freeze: "root cause = `SlotFilterType` passed null to `SlotItemHandler` super + overrode only `getItemHandler()`, which is VIRTUAL on 1.11 but a dead override on 1.8.9 … NPE on first slot touch"; fixed by passing the live inventory + overriding six slot ops (audit §G; `GUI-008`).
- External storage NPE: "server-tick crash, NPE `StorageItemItemHandler.getStacks:52`"; fixed by skipping null/empty slots (audit §G).
- Grid shift-pull: `player.getCapability(ITEM_HANDLER_CAPABILITY)` always null on 1.8.9; fixed with `PlayerMainInvWrapper` (audit §G; `GUI-006`).
- `ItemStack.isEmpty()` allowlist script misfired on qualified calls (audit §K.41; `API-002`).

## Failed fixes
- `E/W SWAP REVERTED 2026-10-09`: "user: swap build 'not fixed at all' … the sign-flip hypothesis is rejected and reverted." (audit §G, §M.6)
- `CUSTOM LOADER NEVER FIRED` first attempt: `StackOverflowError` at dev-client bake after the first `accepts()` fix; fixed by the `_smart` split (audit §G; `MODEL-024`).
- `IModel.bake` override initially returned `IBakedModel` and broke (fixed to `IFlexibleBakedModel`) (audit §F, §K.4).
- TEMP RS-DIAG diagnostic logging shipped then removed repeatedly (audit §M.7).
- False-clean verification: a single byte-scan returned 0 on a file with hits seconds later; `javap` failure/empty output also scored 0 (audit §M.2; `BUILD-006`).

## Unresolved problems
- Drive-disk render unconfirmed after the fix; stale-jar uncertainty is explicit ("treat 'still broken' reports as possibly stale-jar") (audit §O.3, §O.4; `UQ-BUILD-12`/`UQ-NET-3`).
- "Not started: Slice 5" vs "Slice 5 IN PROGRESS" contradiction (audit §P.5, §Q.2).
- Slice 5 committed vs "uncommitted tree" contradiction (audit §P.4).
- Multiple superseding deployed-jar SHA256s; current deployed identity unresolved (audit §P.6).
- FEATURES status: autocrafting, solderer, energy, fluids, events/security/redstone/wrench only "CODE" (compiles), not PLAY (audit §O.2).
- Capability API availability initially "UNVERIFIED"; never explicitly closed with a quoted test (audit §O.6, §P.9).
- Permission basis still open (audit §O.7).
- JEI restore awaiting user retest with and without JEI (`COMPAT-004`).
- A-vs-B authority (this tree vs `refined storage\`) is UNRESOLVED and is **not** resolved here — see `staging/07_DOCUMENTATION_CONFLICTS.md` and `staging/06_UNRESOLVED_QUESTIONS.md` C13.
