# KNOWN_LIMITATIONS
### What the framework cannot yet rely on

- **Owns:** the live summary of limitations, open questions, and documentation conflicts. Full registers: `staging/06_UNRESOLVED_QUESTIONS.md` and `staging/07_DOCUMENTATION_CONFLICTS.md`.
- Nothing here is resolved. Do not treat any item as settled without new evidence; do not silently resolve a conflict (`docs/core/SOURCE_AUTHORITY.md` §8).

## 1. Absent-on-target APIs

Many source APIs do not exist on 1.8.9. The authoritative list is `docs/core/TARGET_ENVIRONMENT.md` §4.2 (Forge Energy, `RegistryEvent`, `IForgeRegistry*`, `ModelRegistryEvent`, `ItemStack.isEmpty/EMPTY`, `ItemColors/BlockColors`, `Capability.cast`, update-tags, `PotionShiftEvent`, `IIcon`/ISBRH, etc.). Always confirm with `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`.

## 2. Competing ports with no authority (`UNRESOLVED`)

Three mods have two independent ports each; no document names the authoritative one:
- Refined Storage Tree A (0.7.19/1.9.4) vs Tree B (1.4.21/1.11.2).
- Thermal Expansion Classic (1.5.2) vs archive/Series (1.7.10).
- IC2 Classic 1.7.10 line vs 1.10.2 line.

Investigation: a maintainer decision recorded in each `mods/<mod>/STATUS.md`.

## 3. Verification ceiling

- **No agent-run client test exists anywhere.** Client behaviour is at best `USER_ATTESTED` (feature axis). Do not claim a stronger feature label for client results, and remember that `SOURCE_CONFIRMED` (API axis) is not a feature-verification label. (`docs/core/VALIDATION_AND_TESTING.md` §2.)
- Several mods have **no dedicated-server smoke**: Baubles, Friendly Chests, Extra Utilities, DartCraft, OpenBlocks, IC2 Classic 1.7.10 line. Their side safety is effectively `UNVERIFIED`.
- `staging/06` lists 76 open-question bullets across the corpus.

## 4. Single-source / unverified technical facts

| Claim | Status | Where |
|---|---|---|
| FG 2.1 `:reobfJar` no-op / run-task repack internals | mechanism `UNRESOLVED` (behaviour observed) | `docs/reference/MAPPINGS_AND_API_DISCOVERY.md`, `BUILD-002/004` |
| Decompile pipeline (`joined.srg`→SpecialSource→Vineflower) | `UNVERIFIED` (single source) | `MAPPINGS_AND_API_DISCOVERY.md` §7 |
| `GlStateManager` caching *cause* | `UNRESOLVED` | `MINECRAFT_1.8.9.md` §3, `RENDER-006/007` |
| `AttachCapabilitiesEvent.Item` asymmetry mechanism | `UNRESOLVED` | `REG-012`, `ITEM-009` |
| Worldgen fdlibm `f64::sin/atan2` exactness | assumption (harness-ordered) | `WORLDGEN-011/020` |
| `sendProgressBarUpdate` "16-bit truncation" | documentation claim; **re-verify against 1.8.9 `S31`/`ICrafting`** | `NET-005`, `API-012` |
| `sendUsePacket` drop | `UNVERIFIED` single-mod decision | `NET-006` |
| `TextureStitchEvent.Pre` vs bake ordering | undocumented | `staging/06` |
| **Configuration** subsystem | no extraction source; stub | `docs/subsystems/CONFIGURATION.md` |

## 5. Documentation conflicts (`staging/07`, 182 items)

The register records both statements and the required investigation; **none are resolved**. Categories:

1. **Verification state** — "user-verified"/"complete" vs "pending"/"in progress" (Baubles, Friendly Chests, Extra Utilities M12/M13, Mekanism, Refined Storage A, OpenBlocks #8, JEI).
2. **Counts / hashes** — packet counts (RS 17 vs 19), AT entries (JEI 6 vs 7), class counts (AE1), remaining-file counts (EU), deployed-jar hashes (IC2, Mekanism, RS, BuildCraft, AE1).
3. **Authority / provenance** — competing ports; unknown upstream versions (Friendly Chests, RS-B); permission/license gaps (Baubles, Extra Utilities, AE1).
4. **Stale headers / dates** — DartCraft, Mekanism, Actually Additions, Thermal, BuildCraft, IC2.
5. **Dangling evidence** — docs citing files absent from disk (Actually Additions `smoke-server-last.log`; Thermal evidence scripts; AE1 slice smokes).
6. **In-record contradictions** — e.g. `ENERGY-005` vs `ENERGY-010` for the same Thermal symptom; JEI `getRecipes()`.

Summary per mod is in `staging/07_DOCUMENTATION_CONFLICTS.md` Part 1.

## 6. Do-not-rely-on list (until investigated)

- Any "port complete" claim in the corpus.
- Any "user-verified" client claim (treat as `USER_ATTESTED`).
- Any count or jar hash where two documents disagree.
- The 16-bit truncation mechanism and the decompile pipeline.
- `AttachCapabilitiesEvent.Item` behaviour assumptions.
- Configuration guidance (no verified source).

## 7. How a limitation is closed

1. Obtain new evidence (source read, `javap`, mapping, dedicated-server smoke, user test) per `docs/core/SOURCE_AUTHORITY.md` §9.
2. Update the authoritative home (`docs/reference/*` or `docs/subsystems/*`).
3. Annotate the `staging/07` entry with a pointer (do not delete it).
4. Remove the item from this file; record the resolution evidence.

## References

- `staging/06_UNRESOLVED_QUESTIONS.md`, `staging/07_DOCUMENTATION_CONFLICTS.md`.
- `docs/core/SOURCE_AUTHORITY.md` §8, `docs/core/VALIDATION_AND_TESTING.md` §2, `docs/core/TARGET_ENVIRONMENT.md` §4.2/§8.
