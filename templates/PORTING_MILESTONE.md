# PORTING_MILESTONE — <MILESTONE-ID>: <title>

<!-- One milestone = one bounded feature/slice. Implement only this milestone; stop for approval before the next.
     See docs/core/PORTING_WORKFLOW.md §3. Keep status separate from verification. -->

| Field | Value |
|---|---|
| Mod | <name> |
| Milestone ID | <M00 / S1 / L-010 …> |
| Depends on | <prior milestones / nothing> |
| Status | <not started / in progress / blocked / done (with label)> |
| Verification level | <ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED — docs/core/VALIDATION_AND_TESTING.md §2> |

## Objective
<What capability is being ported and why, in one or two sentences.>

## Scope
- In scope: <…>
- Out of scope (explicit exclusions): <…>

## Source investigation
<Source files/classes/systems studied; behaviour to preserve (mechanics, formulas, recipes, state, NBT, GUI, networking, rendering intent). Cite source paths. For each target API used, state how presence/absence was confirmed (docs/reference/MAPPINGS_AND_API_DISCOVERY.md).>

## Implementation tasks
- [ ] <task> — <file(s)>
- [ ] <task>
- [ ] Register models/assets as applicable (docs/subsystems/MODELS_AND_TEXTURES.md)
- [ ] Verify client/server separation (docs/subsystems/CLIENT_SERVER_SEPARATION.md)
- [ ] Document decisions (mods/<mod>/DECISIONS.md)

## Acceptance criteria
1. <observable criterion>
2. <observable criterion>
3. <behaviour matches the original source under identical conditions>

## Build requirements
- Build offline per docs/core/VALIDATION_AND_TESTING.md §3 (clean subdirs → build → explicit reobf → two-direction `javap`).
- Expected artifact: <jar name>; record SHA-256.

## Runtime testing
- Dedicated server: <what to run/expect — mandatory before claiming side safety>.
- Client: <what to verify> (recorded as `USER_ATTESTED` unless an agent client test exists).
- Regression: <existing features to re-check>.

## Known risks
- <risk> → <mitigation / investigation>

## Completion evidence
- Build: <log / javap excerpt / jar hash>
- Server: <smoke output>
- Client: <user statement + date / screenshots>
- Evidence files: <paths>; record IDs: <…>

## References
- Workflow: `docs/core/PORTING_WORKFLOW.md`
- Validation: `docs/core/VALIDATION_AND_TESTING.md`
- Relevant subsystem doc(s): `docs/subsystems/<…>.md`
