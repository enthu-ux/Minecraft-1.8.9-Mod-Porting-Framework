# DECISIONS — Logistics Pipes

> Decisions recorded in the *plan*. LP has **no implementation**, so these are design decisions
> awaiting execution, not validated choices. Format: decision | reason | alternatives considered | evidence.

1. **Drop all optional-mod integrations.** | Reason: "Only BuildCraft and LP itself remain." | Alternatives: per-proxy port ("port with S1/S3", "verify, then port") listed in the same §4 table — the conflict is **unresolved** (CONFLICT-145). | Evidence: `LP_1.8.9_PORT_DELTA.md` §4 (lines 179–181, 183–194); `staging/07` CONFLICT-145.
2. **Remove the ASM coremod entirely.** | Reason: "eliminates a coremod from the stack entirely"; the receive-filter ASM patch is replaced by a BC hook. | Alternatives: keep/patch the `asm/` package. | Evidence: §5 (lines 201–212); §3 (lines 167–170); matrix §C (line 82).
3. **Keep the pipe hierarchy architecturally unchanged.** | Reason: the BC-1.8.9 port kept `Pipe` non-generic and `BlockGenericPipe.registerPipe(Class)` intact → "no architectural change" needed. | Alternatives: refactor LP pipes. | Evidence: §3 (lines 152–174).
4. **Build scaffolding: Ant/jarjar → ForgeGradle 2.1, MCP `stable_22`, `runDir = "run"`.** | Reason: target baseline (`docs/core/TARGET_ENVIRONMENT.md`). | Alternatives: keep Ant. | Evidence: §6 (lines 216–231).
5. **Ship v1 core-only, re-add integrations per slice.** | Reason: scope control; "Keeping them in makes every optional-mod API a moving target." | Alternatives: include integrations from the start. | Evidence: §4 (line 196); §9 (line 271); §10.
6. **Reuse the BC-1.8.9 port as the reference contract.** | Reason: direction helpers, liquid reference, networking shell, metadata/state mapping already solved there; the BC-API axis is "already neutralized". | Alternatives: re-derive LP-side. | Evidence: §1 S1/S3/S4; §0 line 17; `LP_1.8.9_VERIFICATION_MATRIX.md` §C; §Reference sources (lines 9–17).
7. **Treat all non-matrix-§A/§C claims as unverified before implementation.** | Reason: matrix rule lines 93–94. | Alternatives: assume source-compatibility. | Evidence: `LP_1.8.9_VERIFICATION_MATRIX.md` §D (lines 84–91), lines 93–94.

Cross-mod policy references (do not restate): `docs/core/SOURCE_AUTHORITY.md` §6 (deviations), §8 (conflicts); `docs/core/PORTING_WORKFLOW.md` §5 (decision queue).
