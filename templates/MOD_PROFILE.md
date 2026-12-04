# MOD_PROFILE — <Mod name>

<!-- One-page index card for a port. Detail lives in mods/<mod>/ (STATUS, SOURCE_ARCHITECTURE, …).
     Populate only from evidence; write "NOT STATED" where absent. Never mark an unfinished port complete. -->

## Identity

| Field | Value |
|---|---|
| Mod name | <…> |
| Mod id | <…> |
| Original Minecraft version | <…> |
| Upstream source version | <…> |
| Source location (path / jar / commit) | <…> |
| Target baseline | MC 1.8.9 / Forge 11.15.1.2318 / MCP `stable_22` / JDK 8 / FG 2.1 / Gradle 2.7 |
| Target deviation (if any) | <none / describe; see docs/core/TARGET_ENVIRONMENT.md §7> |

## Provenance & license

- License / permission: <… or NOT STATED>
- Embedded / vendored dependencies (and licenses): <… or none>

## Dependencies

| Dependency | Kind (required / optional / embedded) | Notes |
|---|---|---|
| <…> | <…> | <…> |

## Port documentation

| Doc | Path |
|---|---|
| Status | `mods/<mod>/STATUS.md` |
| Source architecture | `mods/<mod>/SOURCE_ARCHITECTURE.md` |
| Plan | `mods/<mod>/PORTING_PLAN.md` |
| Implementation notes | `mods/<mod>/IMPLEMENTATION_NOTES.md` |
| Known issues | `mods/<mod>/KNOWN_ISSUES.md` |
| Testing | `mods/<mod>/TESTING.md` |
| Decisions | `mods/<mod>/DECISIONS.md` |

## Status (one line)

- Documented status: <…>
- Verification level: <ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED — see docs/core/VALIDATION_AND_TESTING.md §2>
- Key evidence (record IDs / paths): <…>

## References

- Principles: `docs/core/PORTING_PRINCIPLES.md`
- Authority: `docs/core/SOURCE_AUTHORITY.md`
- Template conventions: `docs/core/DOCUMENTATION_STANDARDS.md`
