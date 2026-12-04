# Changelog

Versioning applies to the **framework's own documentation** (see `VERSION`), not to any ported mod.

## 0.1.0 — 2026-12-04

Initial public framework.

- **Core** (`docs/core/`): `PORTING_PRINCIPLES`, `SOURCE_AUTHORITY`, `TARGET_ENVIRONMENT`, `PORTING_WORKFLOW`, `VALIDATION_AND_TESTING`, `DOCUMENTATION_STANDARDS`.
- **Reference** (`docs/reference/`): `MINECRAFT_1.8.9`, `FORGE_1.8.9`, `MAPPINGS_AND_API_DISCOVERY`.
- **Subsystems** (`docs/subsystems/`): 16 implementation guides.
- **Failures / limits**: `docs/REJECTED_APPROACHES.md`, `docs/KNOWN_LIMITATIONS.md`.
- **Per-mod docs** (`mods/`): 21 discovered ports × 7 files, plus `README.md` and `_TEMPLATE.md`.
- **Templates** (`templates/`): `MOD_PROFILE`, `PORTING_MILESTONE`, `BUG_REPORT`, `SOLUTION_RECORD`, `HANDOFF_REPORT`.
- **Agent skill**: `.opencode/skills/minecraft-189-mod-porting/SKILL.md`.
- **Frozen evidence layer** (`staging/`): audit (`00`), analysis (`01`–`07`), architecture (`08`), framework audit (`09`), pilot test (`10`), and the 216 extraction records under `extractions/`.

### Fixes after review

- **Verification vocabulary unified.** `docs/core/VALIDATION_AND_TESTING.md` §2 now defines the canonical feature labels (`ASSERTED`, `BUILD_VERIFIED`, `SERVER_VERIFIED`, `USER_ATTESTED`, `PARTIALLY_VERIFIED`, `UNVERIFIED`, `REJECTED`) and a separate **source/API confirmation** axis (`SOURCE_CONFIRMED` / `SOURCE_UNCONFIRMED` / `SOURCE_REJECTED`). A migration rule covers historical `VERIFIED`, `RUNTIME_VERIFIED`, `PARTIAL`, and `[V]`. `templates/SOLUTION_RECORD.md` and `docs/KNOWN_LIMITATIONS.md` updated; legacy `PARTIAL` normalized across the live docs.
- **Mod documentation paths corrected.** `docs/core/DOCUMENTATION_STANDARDS.md`, `SOURCE_AUTHORITY.md`, and `TARGET_ENVIRONMENT.md` now reference the per-mod **directory** `mods/<mod>/` (seven files), not `mods/<mod>.md`.
- **Global skill install instructions corrected.** `README.md` now explains that the repository root must not be copied as-is; the skill file and its documentation must be placed beside each other under `<global-skills>/minecraft-189-mod-porting/`. `SKILL.md` resolves paths from its own base directory.
- **Stale "planned" wording removed** from `PORTING_PRINCIPLES.md` and `TARGET_ENVIRONMENT.md` (the reference docs exist).
- **Append-only frozen-evidence policy added** (`DOCUMENTATION_STANDARDS.md` §12).
- **Added**: `LICENSE`, `NOTICE.md`, `VERSION`, `tools/check-docs.ps1`.
