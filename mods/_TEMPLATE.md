# MOD DOC TEMPLATE
Copy this field structure into each `mods/<mod>/<FILE>.md`. Populate only from evidence; write `NOT STATED` where absent; never mark an unfinished port complete; keep status and verification separate.

---

## STATUS.md
```
# STATUS — <Mod>
- Original Minecraft version:
- Target Minecraft version:
- Upstream source version:
- Source location (path/jar/commit):
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / stable_22 / JDK 8 / FG 2.1 / Gradle 2.7
- Current port status (as documented):
- Documented milestone/phase:
- Completed milestones:
- Current milestone:
- Remaining work:
- Known blockers:
- Verification level of the above (ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED / REJECTED):
- Evidence summary (paths/record IDs):
- Last updated (from source docs):
- Contradictions in status (link conflicts):
```

## SOURCE_ARCHITECTURE.md
```
# SOURCE_ARCHITECTURE — <Mod>
## Original mod architecture
## Important classes and systems
## Dependencies (required/optional/embedded; licenses)
## Mechanics and data flow
## Important source locations
```

## PORTING_PLAN.md
```
# PORTING_PLAN — <Mod>
## Porting milestones
## Dependencies between milestones
## Required investigations (unresolved API/behaviour questions)
## Implementation scope (in / out of scope; exclusions)
```

## IMPLEMENTATION_NOTES.md
```
# IMPLEMENTATION_NOTES — <Mod>
## Important implementation details
## Target API differences (1.8.9 vs source)
## Reusable framework references (docs/core, docs/reference, docs/subsystems)
## Port-specific workarounds (labelled as workarounds)
```

## KNOWN_ISSUES.md
```
# KNOWN_ISSUES — <Mod>
## Existing bugs
## Known root causes
## Failed fixes
## Unresolved problems
```

## TESTING.md
```
# TESTING — <Mod>
## Build results
## Runtime testing (client/server)
## Dedicated server testing
## Regression tests
## Known testing gaps
```

## DECISIONS.md
```
# DECISIONS — <Mod>
## Decisions
(each: decision | reason | alternatives considered | evidence)
```
