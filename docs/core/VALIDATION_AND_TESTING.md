# VALIDATION_AND_TESTING
### Minecraft 1.8.9 Mod Porting Framework — build, verification, and the status taxonomy

- **Status:** populated from the approved architecture (`staging/08_FINAL_DOCUMENTATION_ARCHITECTURE.md`).
- **Evidence base:** `staging/extractions/01_build_toolchain_reobf.md` (`BUILD-001`…`BUILD-022`), `staging/01_UNIVERSAL_CANDIDATES.md` (`U-001`…`U-004`, `U-017`), plus the smoke/verification patterns across the mod audits.
- **Scope:** the authoritative home for (a) the **verification taxonomy**, (b) the **build → reobf → deploy ritual**, (c) **testing levels and evidence format**. This document does **not** restate API facts (→ `TARGET_ENVIRONMENT.md`) or process (→ `PORTING_WORKFLOW.md`).

---

## 1. Purpose

To ensure a port claim is only as strong as its evidence. This implements project principles 3 (no guessing), 6 (evidence-based decisions), and 8 (explicit failure). Every other document references this one for the meaning of a verification label.

## 2. Verification taxonomy (single authoritative home)

Verification has **two independent axes**. Keep them separate: an API that is confirmed to exist is not a feature that is verified to work.

### 2.1 Feature verification — did the feature work?

Canonical vocabulary. Use exactly these labels; **never** promote a claim to a stronger one without the corresponding evidence.

| Label | Meaning | Minimum evidence |
|---|---|---|
| `ASSERTED` | Stated in documentation only. | the document text |
| `BUILD_VERIFIED` | Compiles and reobfuscates. | build log `BUILD SUCCESSFUL`; reobf `javap` gate (§3) |
| `SERVER_VERIFIED` | A dedicated server starts and the feature's server path runs. | `runServer` smoke log / boot line / harness output |
| `USER_ATTESTED` | An in-game result reported by the user (the observed ceiling; no agent client test exists in the corpus). | user statement recorded with date |
| `PARTIALLY_VERIFIED` | Only some conditions tested. | evidence covering part of the claim |
| `UNVERIFIED` | Proposed or assumed; insufficient evidence. | none |
| `REJECTED` | Investigated and found incorrect. | the failure + replacement |

### 2.2 Source / API confirmation — does the API or mechanism exist as claimed?

Separate axis for target-source / mapping / `javap` investigation:

| Label | Meaning |
|---|---|
| `SOURCE_CONFIRMED` | Present/absent with the claimed signature, confirmed by the target source, `javap`, or `stable_22` mappings (the historical `[V]` marker). |
| `SOURCE_UNCONFIRMED` | Not yet confirmed against the target. |
| `SOURCE_REJECTED` | Confirmed absent or different from the claim. |

An API that is `SOURCE_CONFIRMED` does **not** make the feature using it `BUILD_VERIFIED` / `SERVER_VERIFIED` / `USER_ATTESTED`. Record both axes when relevant (`templates/SOLUTION_RECORD.md`).

### 2.3 Strict rules
- **Compile success is never runtime verification.** A green build is `BUILD_VERIFIED` only.
- **Server boot is never gameplay verification.** `Done (…)` ≠ the feature works; it is `SERVER_VERIFIED` only.
- **"User-verified" in a source doc is `USER_ATTESTED`** — not `VERIFIED`, not `BUILD_VERIFIED`.
- An `ASSERTED` claim is never a verification result.

### 2.4 Historical terminology (migration)

Older documents and the **frozen** `staging/extractions/` records use labels that are not canonical. Map them when restating; do not rewrite the frozen records (`DOCUMENTATION_STANDARDS.md` §Frozen evidence).

| Historical | Canonical |
|---|---|
| `VERIFIED` | the strongest label actually supported (`SERVER_VERIFIED` / `USER_ATTESTED` / `BUILD_VERIFIED`); if unclear, `UNVERIFIED` |
| `RUNTIME_VERIFIED` | `SERVER_VERIFIED` if a server ran it; `USER_ATTESTED` if only a user observed it |
| `PARTIAL` | `PARTIALLY_VERIFIED` |
| `[V]` | `SOURCE_CONFIRMED` (source/API axis) |
| `UNRESOLVED` | not a verification label — a status meaning "no established cause/solution" |

## 3. The build ritual

Target baseline is fixed (`TARGET_ENVIRONMENT.md` §2): Forge 2318, `stable_22`, JDK 8, FG 2.1, Gradle 2.7.

```
1. Remove stale output subdirs (build/classes, build/libs, build/resources, build/sources).
   NEVER run bare `gradlew clean` if it destroys reusable decompiled MC sources. (BUILD-008)
2. Full build (offline): gradlew build --offline   (or compileJava + build)   (BUILD-012)
3. EXPLICIT reobf: gradlew reobfJar            (BUILD-002/003)
4. Reobf gate: two-direction javap             (BUILD-005/006)
      - a probe class that overrides a vanilla method shows the mapped call PRESENT
      - MCP names ABSENT across probe classes (0 hits, scanned twice)
5. Record SHA-256 of the built jar.            (BUILD-016)
```

Rationale (all evidence-cited):
- FG 2.1 `:reobfJar` inside `gradlew build` can **silently no-op**; explicit reobf is required (`BUILD-002`).
- `gradlew runServer` / `runClient` **rewrite `build/libs` unmapped** — reobf must be the last Gradle step before deploy (`BUILD-004`).
- MIXED jars arise from stale incremental state (`BUILD-003`).
- `javap` "`func_` present" is insufficient; the gate is **MCP-name absence** plus a **present mapped call** (single scans are racy / can score 0 on failure) (`BUILD-005`, `BUILD-006`).
- Reobf does **not** remap inherited MC calls whose `invokevirtual` owner is the mod class → call through `super`/MC-typed reference (`BUILD-010`).

## 4. Deployment discipline

```
6. Deploy the verified jar to the single verified Prism instance.  (BUILD-011/019)
7. No Gradle task between verifying the hash and copying.          (BUILD-011)
8. Assert the Prism copy hash equals the built hash.               (BUILD-016)
```

Rationale: multiple same-name instances and re-builds make artifact identity ambiguous; a stale jar produced a false "still broken" diagnosis (`BUILD-019`, `BUILD-020`).

## 5. Testing levels (in order)

1. **Compile + reobf** (§3) → `BUILD_VERIFIED`.
2. **Asset lint** — walk registered blocks/items/variants and assert blockstate+model+texture+lang exist; run before deploy (`U-017`; Mekanism `asset-lint.ps1`, AA `tools/asset-lint.py`). Expect a report of missing assets **and** orphan textures.
3. **Dedicated-server smoke (`runServer`)** → `SERVER_VERIFIED`. Required before claiming server safety; catches side bugs compile cannot (`REG-001`, `REG-005`, `ENERGY-001`).
   - *Whitelist dev-environment noise* (FML binary-patch/signature, offline version check) and audit only for unexplained errors (`BUILD-017`).
4. **Client test** → `USER_ATTESTED`. No agent-run client test is documented in the corpus; record the user's statement, date, and instance.
5. **Determinism/parity** (where output must be bit-exact, e.g. worldgen) → oracle comparison against the real jars (`WORLDGEN-015`).

## 6. Evidence recording

Every verification result records:
- what was verified (feature/milestone);
- artifact identity (version + SHA-256);
- the raw evidence (build log excerpt, smoke output, screenshot, crash report);
- the label (§2);
- the date and environment (instance);
- any whitelisted noise.

Use the evidence fields in `templates/PORTING_MILESTONE.md` (completion evidence) and `templates/HANDOFF_REPORT.md` (build/testing status). Do not paraphrase evidence into a stronger claim. Cite record IDs where the fact came from `staging/extractions/`.

## 7. Testing matrix

Maintain a matrix with one row per acceptance criterion:
`ID | Feature | Test type (build/server/client/parity) | Method | Expected | Actual | Label | Evidence`.
**Do not leave a row implicitly passing.** The audit found test matrices where every row was `untested` while feature docs claimed "client-verified" (`staging/07`, JEI). A blank/`untested` row is `UNVERIFIED`.

## 8. What counts as a pass

- **BUILD**: build log GREEN + reobf gate (§3).
- **SERVER**: dedicated-server smoke reaches the expected state with no unexplained errors, including the feature's registration/load path.
- **CLIENT**: the user confirms the observable behaviour in the target instance (label `USER_ATTESTED`).
- **Release**: the release jar passed the above and its hash is recorded; remaining gaps are in `docs/KNOWN_LIMITATIONS.md`.

## 9. Common validation failures (warn)

- Trusting `:reobfJar` "ran" (`BUILD-002`).
- Deploying after running Gradle again (`BUILD-004`).
- Diagnosing code before confirming the deployed jar identity (`BUILD-020`).
- Treating dev-env log noise as failure (`BUILD-017`).
- Treating a compile as a runtime test (`staging/01` verification notes).
- Asset lint not run → orphan/missing assets ship (`MODEL-016`).

## 10. References

- `PORTING_PRINCIPLES.md` §4.E — build/verification rules.
- `PORTING_WORKFLOW.md` — where gates sit in the process.
- `TARGET_ENVIRONMENT.md` — the baseline this ritual assumes.
- `DOCUMENTATION_STANDARDS.md` — how evidence and status are written.
- `staging/extractions/01_build_toolchain_reobf.md` — all `BUILD-*` records.
- `staging/01_UNIVERSAL_CANDIDATES.md` — `U-001`…`U-004`, `U-017`.
- `staging/06_UNRESOLVED_QUESTIONS.md`, `staging/07_DOCUMENTATION_CONFLICTS.md` — verification gaps and conflicts.

*Populated from the approved architecture; this is the single home of the verification taxonomy. No technical fact invented.*
