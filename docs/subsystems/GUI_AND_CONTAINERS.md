# GUI_AND_CONTAINERS
### Subsystem: GUIs, containers, slots, and client display

- **Owns:** GUI/container recipe. **Facts** from `MINECRAFT_1.8.9.md` §5.
- **Evidence:** `staging/extractions/10_gui_containers.md` (`GUI-*`), `05_networking_sync.md` (`NET-005`). Status per `docs/core/VALIDATION_AND_TESTING.md`.

## 1. Decision tree

```
Port a container screen?      → GuiContainer self-dims; do NOT also drawDefaultBackground  [GUI-001]
Add/relocate slots?           → port the whole canvas/layout, not just slot coords         [GUI-007]
Shift-click transfer?         → check the generic transferStackInSlot else-range           [GUI-008]
Player inventory handler?     → wrap PlayerMainInvWrapper (no capability on players)       [GUI-006]
Large synced values?          → 16-bit split bars, capacity first                          [GUI-005]
Tabbed UI?                    → use the real framework, not an approximation               [GUI-004]
Packet-driven GUI update?     → addScheduledTask on the client thread                      [GUI-003]
```

## 2. Recipes

### 2.1 Screen
- `GuiContainer.drawScreen` already dims the background; drop the explicit `drawDefaultBackground()` (`GUI-001`, `API-005`).
- No `getGuiLeft`/`getGuiTop`; read protected `guiLeft`/`guiTop` via `ReflectionHelper` (`API-014`).
- No `renderHoveredToolTip`; the hovered-slot tooltip is drawn by `super.drawScreen` (`API-014`).

### 2.2 Slots / layout
- Port the **canvas/layout**, not just slot coordinates ("same numbers ≠ same pixels"); move the whole crafting cluster and update the GUI texture frame (`GUI-007`).
- `Slot.onPickupFromSlot` returns `void` (`API-014`).
- Running `ContainerPlayer` armor math `getSizeInventory()-1-k` means appending a slot shifts armor indices — see offhand handling (`ITEM-002`, mod doc).

### 2.3 Shift-click transfer
- Know the container index ranges; the generic `else` in `transferStackInSlot` may not target a newly appended slot (`GUI-008`).
- For item-handler slots, override all six slot ops (`getStack`, `putStack`, `isItemValid`, `decrStackSize`, `getItemStackLimit`, …) and pass the live inventory to super (`GUI-008`).

### 2.4 Player inventory handler
- 1.8.9 registers but does not attach `ITEM_HANDLER_CAPABILITY` to players; use `new PlayerMainInvWrapper(player.inventory)` (`GUI-006`, `ENERGY-007`).

### 2.5 Synced values
- Split 32-bit values into 16-bit halves across bar indices, capacity first (`GUI-005`, `NET-005`, `API-012`).

### 2.6 Tabs
- Copy the real CoFH/TE tab framework source rather than a hand-rolled approximation (`GUI-004`; `BUILD` verified, user verdict pending).

## 3. Failure cases

| Failure | Cause | Record |
|---|---|---|
| Double-dimmed GUI | explicit `drawDefaultBackground()` + super | `GUI-001` |
| Slot overlaps crafting grid | only coords ported, not the canvas | `GUI-007` |
| Shift-click doesn't reach new slot | generic else range | `GUI-008` |
| Shift-pull null / freeze | no player item-handler capability | `GUI-006` |
| Clamped energy/tank display | 32-bit value on one short bar | `GUI-005` |
| Tabs don't match source | hand-rolled approximation | `GUI-004` |
| Client NPE on open | GUI mutated off-thread | `GUI-003` |

## 4. Verification

- `GUI-001` → screenshot/parity; `GUI-005` → harness (`120000 RF`).
- `GUI-007` → `USER` ("exactly like 1.9").
- `GUI-003` → `USER` (Mekanism P0-7).
- `GUI-004` → `BUILD`; user verdict pending.
- `GUI-006` → deploy-verified; retest pending.

## 5. Missing verification

- Tinkers' dark ghost-icon issue — `UNVERIFIED`.
- BFS/container-transfer documentation is indirect (`GUI-009` caveat).

## 6. References

- `docs/reference/MINECRAFT_1.8.9.md` §5; `docs/reference/FORGE_1.8.9.md` §3/§6.
- `docs/subsystems/NETWORKING.md`, `TILE_ENTITIES_AND_DATA.md`.
- `staging/extractions/10_gui_containers.md`.
