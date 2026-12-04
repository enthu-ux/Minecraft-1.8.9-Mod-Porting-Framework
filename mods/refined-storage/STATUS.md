# STATUS — Refined Storage (Tree A)

- Original Minecraft version: MC 1.9.4
- Target Minecraft version: MC 1.8.9
- Upstream source version: Refined Storage 0.7.19 (mod)
- Source location (path/jar/commit): source tree `refined storage\refined storage 1.9.4\` (read-only; Forge 12.17.0.1969, snapshot_20160518, FG 2.2); port target tree `refined storage\refined storage 1.8.9\`. Git: pushed to `https://github.com/Wasad12/RefinedStorage-1.8.9` (master) per `PORTING_STATUS.md` (audit §B, §P.8). MOD_ID `refinedstorage`.
- Target baseline: MC 1.8.9 / Forge 11.15.1.2318 / stable_22 / JDK 8 / FG 2.1 / Gradle 2.7
- Current port status (as documented): docs claim COMPLETE — `PORTING_STATUS.md` heading `# PORTING_STATUS — Refined Storage 0.7.19 → 1.8.9`: "Port complete: 20 blocks / 10 items / 18 TEs / 19 messages / 17 GUIs / JEI / Drawers." (audit §B, §D).
- Documented milestone/phase: milestone checklist M00–M10 (`PORTING_STATUS.md`; audit §A, §D).
- Completed milestones: all M00–M10 marked `[x]` (audit §D). Evidence is NOT uniform: M01 "user-tested PASS", M02 "user smoke PASS", M05 "user-tested", M08 "user-verified"; M03, M04, M06, M07, M09, M10 only "build GREEN, deployed, gameplay test pending" (audit §D, §O.1).
- Current milestone: none listed as remaining; `PORTING_STATUS.md`: "Blocked: none." (audit §E). This "none remaining" claim does not discharge the pending gameplay tests.
- Remaining work: per docs, nothing; in practice gameplay verification of M03/M04/M06/M07/M09/M10 is explicitly pending (audit §E, §O.1, §P.3). MFR `DeepStorageUnit` integration is excluded per user decision (audit §E; `COMPAT-003`).
- Known blockers: docs say "Blocked: none." (audit §E, §F).
- Verification level of the above (ASSERTED / BUILD_VERIFIED / SERVER_VERIFIED / USER_ATTESTED / PARTIALLY_VERIFIED / UNVERIFIED / REJECTED): CONTESTED (audit tag). Build/reobf/jar-hash per milestone = `BUILD_VERIFIED`; user-tested milestones (M01/M02/M05/M08) = `USER_ATTESTED`; gameplay for M03/M04/M06/M07/M09/M10 = `UNVERIFIED`. No dedicated-server smoke is documented. Do NOT treat "Port complete" as verified (audit §O.1; `docs/core/VALIDATION_AND_TESTING.md` §2).
- Evidence summary (paths/record IDs): `staging/_audit/refined-storage.md` §A–Q; source docs `refined storage\refined storage 1.8.9\{PORTING_STATUS.md, PORTING_LOG.md, ARCHITECTURE.md, FEATURES.md, DEPENDENCIES.md, RENDERING.md}`; records `ENERGY-008`, `COMPAT-002`, `COMPAT-003`, `COMPAT-004`, `MODEL-018`, `MODEL-024`, `UQ-BUILD-5`; `staging/04_MOD_SPECIFIC_KNOWLEDGE.md` §13.
- Last updated (from source docs): NOT STATED
- Contradictions in status (link conflicts): packet count 17 vs 19 (audit §P.1; `UQ-BUILD-5`); StorageDrawers/MFR "DROPPED per user" vs M09 "Storage Drawers compat … deployed" (audit §P.2); "Port complete" vs per-milestone "gameplay test pending" (audit §P.3); `ARCHITECTURE.md` stale (audit §Q.1). The A-vs-B authority question is UNRESOLVED and NOT resolved here — see `staging/07_DOCUMENTATION_CONFLICTS.md` and `staging/06_UNRESOLVED_QUESTIONS.md` C13; this tree's status must never be merged with Tree B (`mods/refined-storage-porting-project/`).
