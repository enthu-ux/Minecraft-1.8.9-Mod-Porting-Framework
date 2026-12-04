# CONFIGURATION
### Subsystem: mod configuration on the target

- **Owns:** configuration recipe. **Evidence base:** almost none in the extraction corpus — this is a **documented gap** (`staging/06_UNRESOLVED_QUESTIONS.md` §10).
- **Rule:** do not invent configuration guidance. What follows is the only configuration-related material present in the audited docs, plus the home for future entries.

## 1. Documented configuration facts

| Fact | Detail | Record |
|---|---|---|
| Preserve config keys as identity | Keep config keys identical to the source where behaviour is preserved (AE1/IC2 policy). | `TE-012` |
| Integration config flags | Optional integrations are gated by `Loader.isModLoaded(...)` **AND** a per-module config flag. | `COMPAT-004`, `COMPAT-006` |
| Biome-id write-back | 1.5.2 numeric biome ids are relocated and the effective id is written back to config. | `WORLDGEN-019` |
| Remove updater/network config | Updater/telemetry/donator/auto-updater code was removed per user request (not a config pattern). | `Mekanism P0-9` (`staging/00`) |

## 2. What is missing (investigate from source, not docs)

- No extraction record covers: config file format, `Configuration` API usage, category/key registration, sync of config to clients, config UI, or per-world config.
- Therefore the framework **cannot** currently provide a verified 1.8.9 configuration recipe.

## 3. Required investigation

- Read each port's `@Mod` config handling / `net.minecraftforge.common.config.Configuration` usage from source.
- Produce `CONFIG`-prefixed knowledge records; then populate this file.
- Until then, any configuration guidance is `UNRESOLVED` and must not be presented as verified.

## 4. References

- `docs/core/SOURCE_AUTHORITY.md` §11 (missing verification).
- `docs/KNOWN_LIMITATIONS.md`.
- `staging/06_UNRESOLVED_QUESTIONS.md` §10.
