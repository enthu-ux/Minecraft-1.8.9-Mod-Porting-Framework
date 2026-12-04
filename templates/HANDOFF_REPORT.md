# HANDOFF_REPORT — <mod> — <date/session>

<!-- End-of-session/milestone handoff (docs/core/PORTING_WORKFLOW.md §6).
     State facts and evidence; do not overstate status. Record evidence; label verification. -->

| Field | Value |
|---|---|
| Mod | <name> |
| Session / date | <…> |
| Current phase | <P0…P6> |
| Current milestone | <MILESTONE-ID / none> |

## Completed work
- <what was finished this session>

## Modified files
- `<path>` — <what changed>
- (Do not include generated build output.)

## Build status
- Build: <GREEN/FAILED> — command/log: <…>
- Reobf gate (two-direction `javap`): <PASS/FAIL> — <…>
- Artifact + SHA-256: <jar> `<hash>`
- Deployed: <instance / not deployed> — copy hash matches: <yes/no>

## Testing status
- Dedicated server: <PASS/FAIL/NOT RUN> — <evidence>
- Client: <USER_ATTESTED / not run> — <who/when>
- Regression: <what was rechecked>
- Verification label(s): <docs/core/VALIDATION_AND_TESTING.md §2>

## Known problems
- <bug / blocker> — <BUG-ID or record> — <status>
- Open questions: <…>

## Documentation updates
- `mods/<mod>/STATUS.md` — <updated>
- `mods/<mod>/KNOWN_ISSUES.md` — <…>
- New/changed `SOLUTION_RECORD`s: <IDs>
- Conflicts/unresolved items recorded: <refs>

## Next recommended action
<The single next milestone or decision, with prerequisites and approval needed.>

## Blockers / approvals needed
- <…>
