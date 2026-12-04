# REGISTRIES_AND_LIFECYCLE
### Subsystem: registration, `@ObjectHolder`, and the mod lifecycle (MC 1.8.9 / Forge 2318)

- **Owns:** how to register and initialise a mod on the target. **Facts** from `FORGE_1.8.9.md` §1–2 / `MINECRAFT_1.8.9.md`; this file owns the **recipe/decision tree**.
- **Evidence:** `staging/extractions/04_registration_lifecycle_events.md` (`REG-*`), `12_vanilla_api_traps.md` (`API-*`). Status labels per `docs/core/VALIDATION_AND_TESTING.md`.
- **Rule:** reference the facts; do not restate them.

## 1. Decision tree

```
Is it a block/item?
  └─ Register in preInit: GameRegistry.registerBlock/registerItem + setRegistryName(lowercase)
     └─ Bind model at END of preInit (ModelLoader.setCustomModelResourceLocation)
        (no RegistryEvent, no ModelRegistryEvent — see FORGE_1.8.9 §2)
Is it a TileEntity?
  └─ GameRegistry.registerTileEntity(Class, id) ONCE, with a unique id
Is it a capability?
  └─ Register provider; attach via AttachCapabilitiesEvent (parent + instanceof filter)
Is it an event handler?
  └─ register(new Handler())  (never register(Class))
Is it a generic registry entry / entry migration?
  └─ GameRegistry + String names; FMLMissingMappingsEvent for renames
```

## 2. Recipe — preInit registration

1. Create the block/item with its source-identical registry name (**lowercase**; the mod-id prefix is applied by `GameData`).
2. `GameRegistry.registerBlock(block, ItemBlock.class, name)` / `registerItem(item, name)` (or `setRegistryName`).
3. Register TEs once: `GameRegistry.registerTileEntity(Clazz, "UniqueId")`.
4. At the **end of preInit**, bind item models and register dynamic models (`ModelBakeEvent`) and `registerItemVariants` for every mesh MRL.
5. Never read an `@ObjectHolder` field inside preInit (injection happens after preInit); use `GameRegistry.findItem/findBlock` instead.

**Failure cases:**
- `RegistryEvent.Register` assumed → items never registered (`REG-011`).
- Model binding in `init()` → too late (`MODEL-020`).
- `register(Class)` → silently no-op (`REG-007`).
- Reading `@ObjectHolder` fields in preInit → null (`REG-004`).

## 3. Recipe — registry-name change (save compatibility)

If and only if a rename is required:
1. Decide and document it (do not mass-rename silently; see the Actually Additions contradiction in `staging/07`).
2. Add an `FMLMissingMappingsEvent` handler with `MissingMapping.remap(Item/Block)` for every changed name.
3. Verify old worlds load.

If no rename, do **not** add a remap table (the counterpart error). Evidence: `REG-014`, `TE-014`.

## 4. Verification of this subsystem

| Check | Evidence type | Label |
|---|---|---|
| Registry names lowercase + present in jar | asset scan / `GameRegistry.find*` | `BUILD` |
| Model binds at end of preInit | client test | `USER` |
| No duplicate ids at server start | `runServer` clean | `SERVER` |
| `@ObjectHolder` injection after preInit | source read / runtime | `[V]` |

## 5. Known limitations / missing verification

- `AttachCapabilitiesEvent.Item` nested-subscription asymmetry — `UNRESOLVED` (`REG-012`).
- `GameRegistry.findBlock/findItem` were marked "inferred, re-confirm" (`REG-015`).
- No agent-run client test exists; model timing is `USER_ATTESTED`.

## 6. References

- `docs/reference/FORGE_1.8.9.md` §1–3.
- `docs/subsystems/EVENTS.md`, `MODELS_AND_TEXTURES.md`, `CLIENT_SERVER_SEPARATION.md`, `ENERGY_AND_CAPABILITIES.md`.
- `staging/extractions/04_registration_lifecycle_events.md`.
