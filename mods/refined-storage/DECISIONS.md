# DECISIONS — Refined Storage (Tree A)

Format: decision | reason | alternatives considered | evidence.

1. Preserve the source architecture; make the "smallest mechanical change". | `ARCHITECTURE.md` 1.8.9 adaptation rule; keeps 0.7.19 behaviour intact. | A larger re-architecture was not taken. | `ARCHITECTURE.md` (`# ARCHITECTURE — Refined Storage 0.7.19 (source, preserved)`); audit §I.
2. Keep (embed) the RedstoneFlux API 1.8 as the energy bridge rather than dropping energy. | Forge Energy does not exist in 1.8.9; RF is core to the mod. | Dropping RF was not taken. | `PORTING_LOG.md` `## Incompatibility register` ("RF kept (core, not dropped)"); `DEPENDENCIES.md`; `ENERGY-008`; audit §I, §K.26.
3. Vendor Storage Drawers API for `M09` compat. | Cross-mod storage interop. | Initially DROPPED, then restored per user (reversal recorded). | `PORTING_LOG.md` `## M09`; `DEPENDENCIES.md` §Optional (M09); `COMPAT-002`; audit §P.2.
4. Exclude MFR `DeepStorageUnit` integration. | User decision. | Including it was not chosen. | `PORTING_STATUS.md` ("Excluded: MFR DeepStorageUnit only (user)"); `DEPENDENCIES.md` §EXCLUDED; `COMPAT-003`.
5. Restore JEI as a provided-scope soft dependency. | JEI search sync is needed when JEI is present; falls back cleanly otherwise. | Initially DROPPED, then reversed per user (M07). | `PORTING_LOG.md` `## M07`; `DEPENDENCIES.md`; `COMPAT-004`; audit §P.2-adjacent.
6. Omit source class `ContainerDummy`. | "verified unreferenced". | Keeping it was not chosen. | `PORTING_STATUS.md`; audit §B.
7. Preserve source quirks instead of "fixing" them (processor-gated recipes; `crafting_upgrade` ModelBakery quirk). | Source-faithful fidelity (authority rank 1). | Fixing them was not chosen. | `PORTING_STATUS.md`; audit §F, §N.8; `docs/core/SOURCE_AUTHORITY.md` §2.
8. Use explicit vanilla `display` transforms on flat items. | 1.8.9 `builtin/generated` lacks 1.9 implicit transforms; user-reported flat/oversized items. | Relying on implicit transforms failed. | `PORTING_LOG.md` `## M01 fix`; `RENDERING.md` `## Flat items`; `MODEL-018`.
9. Record the A-vs-B authority question as UNRESOLVED (not decided here). | Framework policy: do not choose between competing ports without maintainer decision. | Picking Tree A or B as authoritative was not taken. | `docs/core/SOURCE_AUTHORITY.md` §7; `staging/07_DOCUMENTATION_CONFLICTS.md`; `staging/06` C13; audit §P.8.
