# BUG_REPORT — <BUG-ID>: <short title>

<!-- Symptoms are observable; the root cause is what actually explains them. Do not merge the two.
     If the cause is not established, say so — do not guess (docs/core/PORTING_PRINCIPLES.md R-A2/R-A3).
     Record the failure and the investigation; see docs/core/SOURCE_AUTHORITY.md §9 for how to investigate. -->

| Field | Value |
|---|---|
| Bug ID | <BUG-…> |
| Mod | <name> |
| Subsystem | <docs/subsystems/<…>.md> |
| Severity | <crash / corruption / visible / minor> |
| Status | <open / investigating / fixed / rejected> |
| Reported (date/source) | <…> |

## 1. Symptoms (observable only)
- What is observed: <crash / missingno / wrong value / disconnect / …>
- Where: <world/client/server/GUI/log file>
- Reproduction steps: <1…, 2…, 3…>
- Environment / build: <jar + SHA-256, Forge, instance, side>
- Exact log/error: `<paste>`

## 2. Evidence
- Evidence artifacts: <log excerpt, crash report, screenshot, javap output, hash>
- Related record IDs: <TE-…, NET-…, …>

## 3. Root cause
- Established cause: <…>
  **or**
- Root cause **not established in the documentation** — investigation required: <specific action>
- Confidence: <established / probable / unknown>

## 4. Failed approaches
- <approach> — why it failed
- <approach> — why it failed
(If none: "None documented.")

## 5. Fix
- Solution: <what actually resolves the root cause, or "not yet fixed">
- Is it a workaround? <no / yes — label it>
- Verification: <label from docs/core/VALIDATION_AND_TESTING.md §2> — <evidence>

## 6. Follow-up
- Related issues: <…>
- Rejected approaches to preserve: <…>
- Next investigation: <…>
- Documentation updated: <mods/<mod>/KNOWN_ISSUES.md, … a SOLUTION_RECORD if reusable>
