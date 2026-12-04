# DECISIONS — Offhand Backport

## Decisions

- **Additive storage, not a unified index.** | Reason: 1.8.9 `ContainerPlayer` derives armor slots from `getSizeInventory()-1-k`, so appending an offhand index would misplace armor; keeping size 40 leaves vanilla container/slot code untouched. | Alternatives considered: unified 1.9 index space (`getSizeInventory` 41) — explicitly deferred. | Evidence: `ITEM-001`/`ITEM-002`; `staging/04` §10.
- **1-slot `OffhandSlotInventory` wrapper for the container slot.** | Reason: add the GUI slot without reindexing the player inventory. | Alternatives considered: `NOT STATED`. | Evidence: `ITEM-005`; audit §I.
- **NBT slot id `-106` (unsigned 150).** | Reason: reproduce the 1.9 convention for faithful data/serialisation. | Alternatives considered: none documented. | Evidence: `ITEM-003`.
- **SRG-direct, refmap-less mixins with `remap=false`.** | Reason: no annotation processor on Gradle 2.7, and CleanMix 0.7.2 rejects classic owner-keyed refmaps; SRG strings pass through and reobf leaves annotation strings untouched. | Alternatives considered: hand-written classic refmap (rejected at boot), upstream `annotationProcessor mixin` + RetroFuturaGradle (unavailable). | Evidence: `BUILD-015`; `MIXIN-001`/`002`/`003`.
- **Interface + forwarder for superclass members.** | Reason: `@Invoker`/`@Accessor` only resolve members declared in the target class; casting to the `@Mixin` class `ClassCastException`s. | Alternatives considered: `@Accessor` confusing on subclass (apply failed). | Evidence: `MIXIN-004`/`008`.
- **A mixin must never extend its own target (may extend its superclass).** | Reason: stated as proven by startup crashes. | Alternatives considered: none; the "silent-skip suspicion" was unproven but the pattern was removed anyway. | Evidence: `MIXIN-005`.
- **Client-only mixins in the config `"client"` section.** | Reason: keep client-only transforms off the dedicated server; the `"client"` key is verified first-class. | Alternatives considered: `NOT STATED`. | Evidence: `MIXIN-007`.
- **Manifest `MixinConfigs` discovery + hard `required-after:mixinbooter`.** | Reason: no loader class needed; the hard dep converts a would-be crash into a clean missing-dependency screen. | Alternatives considered: running without MixinBooter (produced `ClassCastException`). | Evidence: `MIXIN-007`.
- **Networking: one `SimpleNetworkWrapper` channel, one server-bound message, no client prediction.** | Reason: minimal surface; server-authoritative rotate. | Alternatives considered: `NOT STATED`. | Evidence: audit §I; `NET-001`/`NET-002`.
- **Texture override of `assets/minecraft/textures/gui/container/inventory.png`** (1.8.9 base + 1.9 art pasted) | Reason: the 1.8.9 jar lacks the shield sprite. | Alternatives considered: code-drawn frames (see CONFLICT-082, unresolved). | Evidence: `ITEM-005`; `GUI-007`.
- **Build contract:** FG 2.1 + Gradle 2.7 + JDK 8, MCP `stable_22`, offline. | Reason: the proven toolchain; `stable_22` is the pinned baseline. | Alternatives considered: `NOT STATED`. | Evidence: `docs/core/TARGET_ENVIRONMENT.md` §2; `BUILD-001`.
- **MixinBooter consumed as the published jar, never built/bundled.** | Reason: it is compile-only; the shipped mod contains no `org/spongepowered` classes. | Alternatives considered: bundling (rejected). | Evidence: `MIXIN-001`; audit §I.

*Note: status-value decisions (e.g. whether M2/M3/M4 are "committed") remain contradictory across `PORTING_STATUS.md` and `PORTING_LOG.md` and are intentionally not resolved here — see `staging/07` §1.11.*
