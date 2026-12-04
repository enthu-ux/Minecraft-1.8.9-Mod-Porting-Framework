# SOLUTION_RECORD — <ID>: <short problem name>

<!-- Canonical knowledge record. Aligns with docs/core/DOCUMENTATION_STANDARDS.md §3 and the
     staging/extractions/ record format. One problem per record. Record evidence; do not promote
     mod-specific workarounds to universal patterns without ≥2 independent mods + a corroborated cause. -->

## Problem ID
`<PREFIX-NNN>`  (prefix by subsystem: BUILD / MODEL / RENDER / REG / NET / ENERGY / COMPAT / TE / MIXIN / ITEM / GUI / WORLDGEN / API)

## Problem description
<What went wrong or was hard, in plain terms.>

## Original mod and Minecraft version
- Original mod: <…>
- Original Minecraft version: <…>
- Target Minecraft version: <1.8.9 / Forge 11.15.1.2318 / stable_22>
- Source document / section: <path §heading>

## Relevant subsystem
<docs/subsystems/<…>.md>  (and the owning reference file if a target fact is involved)

## Root cause
<The actual technical cause, or exactly: "Root cause not established in the documentation.">
- Confidence: <established / probable / unknown>

## Failed approaches
- <approach> — why it failed
- <approach> — why it failed
(If none: "None documented.")

## Successful solution
<What actually worked. Label a workaround as a workaround.>

## Technical explanation
<Why the solution works, tied to the 1.8.9/Forge mechanism.>

## Evidence
- Paths / headings: <…>
- Commits / jars / logs / hashes: <…>
- Record cross-references: <…>

## Verification status
- Feature verification (canonical, one of): `ASSERTED` / `BUILD_VERIFIED` / `SERVER_VERIFIED` / `USER_ATTESTED` / `PARTIALLY_VERIFIED` / `UNVERIFIED` / `REJECTED`
- Source / API confirmation (one of): `SOURCE_CONFIRMED` / `SOURCE_UNCONFIRMED` / `SOURCE_REJECTED` — method: <target source / javap / stable_22 mappings / runtime>
- Justification: <…>  (compile success is never runtime verification; `SERVER_VERIFIED` is not gameplay — docs/core/VALIDATION_AND_TESTING.md §2)

## Applicability
- Universal: <yes/no — evidence>
- Minecraft-version-specific: <…>
- Forge-version-specific: <…>
- Mod-specific: <…>
(Classes per docs/core/PORTING_PRINCIPLES.md §3.)

## Limitations
<When the solution may not apply; edge cases; what remains unverified.>

## Related documentation
- Subsystem: `docs/subsystems/<…>.md`
- Reference fact: `docs/reference/<…>.md §…`
- Related records: `<ID>`, `<ID>`
- Reverse-linked from: <mod docs / docs that cite this record>

## Universal knowledge candidate?
- [ ] Yes — ≥2 independent mods + corroborated root cause; promote to `docs/core/PORTING_PRINCIPLES.md` / `docs/subsystems/*` (cite candidate ID `U-…` if promoted).
- [ ] No — keep mod-specific (state why).
