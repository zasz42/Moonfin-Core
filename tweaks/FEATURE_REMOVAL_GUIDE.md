# Moonfin beta.2 — MF-01–MF-05 Removal Guide

**Documentation folder:** https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks

**Applies to:** `zasz42/Moonfin-Core` `beta.2`
**Verified revision:** `aeff07d36de895afcaee25a60125f8ba48476ffa`
**Last reviewed:** 2026-11-21

This guide describes how to remove each of the five current feature slices without damaging the baseline Moonfin application. The stable identifiers are **MF-01** through **MF-05**. The older six-feature `beta.1` guide is obsolete: MF-06 and MF-07 are not part of this implementation.

## Removal principles

1. Remove a feature's settings, preference, integration and tests as one slice; do not leave a setting that no longer controls behavior.
2. Preserve baseline application behavior when a feature is disabled. Several integrations are deliberately optional/default-off.
3. Shared files contain narrow seams. Remove only feature-owned branches/parameters; retain the baseline widget, repository, player, or image implementation around them.
4. Keep localization generated files consistent with `lib/l10n/app_en.arb`; do not hand-delete only one locale subclass getter.
5. Run focused tests and analysis after each slice, then the full test suite.
6. Never remove unrelated upstream code simply because it shares a touched file.

## MF-01 — Compact Banner & Upcoming Releases

**Removal scope**

- `lib/ui/widgets/mediabar/upcoming_releases_rail.dart` — remove the feature-owned rail widget and its imports.
- `lib/ui/widgets/mediabar/banner_media_bar.dart` — remove compact 21:9 composition, 16:9/5:9 sizing, compact title/logo overlay branch, and Upcoming Releases rail slot. Preserve the ordinary banner implementation, slide rotation, and non-compact navigation behavior.
- `lib/ui/screens/home/home_screen.dart` — remove only compact-banner preference plumbing and compact-specific remote-navigation integration. Preserve unrelated home rows, sidebar, clock, preview, and navigation behavior.
- `lib/ui/screens/settings/media_bar_settings_screen.dart` — remove the two compact-banner controls.
- `lib/preference/user_preferences.dart` — remove `compactBannerEnabled`, `compactBannerUpcomingReleases`, and their synced preference keys.
- `lib/l10n/app_en.arb`, `lib/l10n/app_localizations.dart`, and all generated `lib/l10n/app_localizations_*.dart` — remove only MF-01 localization entries/getters, then regenerate using the repository's pinned localization toolchain.
- `test/ui/widgets/mediabar/banner_media_bar_test.dart` — remove MF-01-only test cases while retaining unrelated banner tests.

**Do not remove** the existing `CalendarRepository`/calendar models or shared sidebar clock. MF-01 consumes those baseline services; it does not own them. MF-05 may use the rail's image/card path, so coordinate the rail removal with MF-05 only if its calendar poster integration is still required elsewhere.

**Checks after removal**
- Banner renders in its standard layout with both compact preferences absent.
- No compact banner settings remain.
- Existing media-bar navigation/rotation tests pass.

## MF-02 — Compact Classic Home Rows

**Removal scope**

- `lib/ui/screens/home/home_screen.dart` — remove `compactClassicHomeRowEnabled` conditional geometry and compact-only constants/branches. Restore baseline Classic row spacing, focus movement, rail headroom and resume padding. Keep all unrelated home-screen code.
- `lib/ui/screens/settings/panel/home_screen_category_screen.dart` — remove the compact Classic row setting tile.
- `lib/preference/user_preferences.dart` — remove `compactClassicHomeRowEnabled` and its sync key.

**Do not remove** server/library ordering or add a replacement sort enum. `LibrarySorting` is not part of beta.2 and must remain absent.

**Checks after removal**
- Classic TV rows use baseline geometry.
- Modern and Carousel layouts remain unchanged.
- Home screen and preference analysis/tests pass.

## MF-03 — Delayed Auto-Skip

**Removal scope**

- `lib/data/services/media_segment_service.dart` — remove delayed action emission/handling, retaining baseline `nothing`, `skip`, and `askToSkip` semantics.
- `lib/data/utils/media_segment_actions.dart` — remove the `delayedSkip` serialized value/mapping.
- `lib/ui/screens/playback/video_player_screen.dart` — remove delayed timer/deadline/cancelled-segment state and delayed seek scheduling; retain manual prompt and immediate skip behavior.
- `lib/ui/widgets/playback/skip_segment_overlay.dart` — remove delayed countdown/deadline presentation while preserving the ordinary skip prompt.
- `lib/ui/screens/playback/appletv_playback_prompt_controller.dart` — remove delayed timer/deadline and cancellation-marker behavior, preserving native prompt/manual skip behavior.
- `lib/ui/screens/playback/appletv_player_host_screen.dart`, `lib/playback/native_apple_player_backend.dart` — remove only delayed-skip bridge arguments/events.
- `tvos/Runner/Playback/NativeApplePlayerChannel.swift`, `NativeApplePlayerViewController.swift` — remove delayed deadline/ring countdown and delayed-cancel forwarding additions; retain baseline native Menu and skip prompt behavior.
- `lib/ui/screens/settings/panel/automation_queue_screen.dart` — remove the delayed action choice and delayed-only settings affordances.
- `lib/ui/screens/settings/live_preview/preview_row_options_home.dart`, `settings_live_preview.dart` — remove delayed action preview support.
- `lib/preference/preference_constants.dart` and localization files — remove only MF-03-specific persisted/localized additions.
- Tests: remove MF-03-only assertions from `test/data/services/media_segment_service_test.dart`, `test/data/utils/media_segment_actions_test.dart`, and `test/playback/appletv_prompt_controller_test.dart`.

**Critical coupling.** Flutter and native Apple TV implementations must be changed together. In particular, do not leave a native timer/ring or channel deadline active after removing Dart cancellation, or a hidden prompt could still seek playback. Preserve ordinary manual skip and Back/Menu dismissal semantics.

**Checks after removal**
- Existing action serialization accepts only baseline actions.
- Manual skip remains immediate on Flutter and Apple TV.
- No delayed seek can fire after prompt dismissal or service reload.
- Playback/controller tests pass; run native tvOS build on macOS.

## MF-04 — tvOS Sideload Workflow Fix

**Removal scope**

- `.github/workflows/build.yml` — revert only the MF-04 logging/signing-classification and generated-config/Pods framework-file checks to the baseline workflow steps.

**Do not remove** unrelated workflow jobs, signing configuration, dependency setup, or other platform build steps.

**Checks after removal**
- YAML parses.
- The workflow's intended unsigned-runner behavior is understood before removing signing-failure handling.
- A CI run confirms the remaining baseline workflow.

## MF-05 — Better Posters

**Removal scope**

- `lib/data/services/better_posters_service.dart` — remove the feature-owned service, persisted URL index, external URL resolution, dedicated cache manager, pruning and series-provider-ID enrichment.
- `lib/main.dart` — remove Better Posters service initialization/registration only.
- `lib/preference/user_preferences.dart` — remove `external_posters_enabled` and any related preference wiring.
- `lib/ui/screens/settings/panel/home_screen_category_screen.dart`, `lib/ui/screens/settings/settings_side_panel.dart` — remove the Better Posters setting and navigation/visibility integration.
- `lib/data/services/row_data_source.dart` — remove only MF-05 provider-ID enrichment from row loading; preserve baseline row loading and pagination.
- `lib/data/viewmodels/library_browse_view_model.dart`, `folder_browse_view_model.dart` — remove MF-05-only provider-ID enrichment.
- `lib/ui/screens/home/home_row_card_image.dart`, `home_screen.dart` — remove external poster URL selection and MF-05-specific image fallback/cache wiring; preserve baseline server image selection.
- `lib/ui/screens/browse/library_browse_screen.dart`, `folder_browse_screen.dart` — remove Better Posters resolution from library/folder grids; preserve normal server posters.
- `lib/ui/widgets/media_card.dart`, `bounded_network_image.dart`, `image_source.dart` — remove optional cache-manager/fallback plumbing only if no other caller uses it. These are shared components, so inspect all call sites before deleting parameters.
- `lib/ui/widgets/mediabar/upcoming_releases_rail.dart` — remove Better Posters-specific poster lookup/cache use if it is present in the current rail implementation; retain ordinary calendar poster paths.
- Tests: remove `test/data/services/better_posters_service_test.dart` and MF-05-only cases in `test/ui/screens/home/home_row_card_image_test.dart` and `home_row_image_url_test.dart`.

**Do not remove** the baseline image APIs, server poster paths, CalendarRepository, or detail-page image rendering. Detail pages are explicitly outside MF-05 and should remain unchanged throughout removal.

**Checks after removal**
- With the preference disabled/removed, all cards use the normal server image path.
- Server poster fallback works without network access to btttr.cc.
- No Better Posters service registration, preference, or URL-index access remains.
- Detail pages are unchanged.
- Home, library, folder and calendar poster tests pass.

## Clarified requirements and known regression
- MF-01: compact banner and Upcoming Releases are separate side-by-side containers. Backdrop is title/logo-free with a bottom-left title/logo overlay. Upcoming Releases is an eight-poster horizontal row matching the vanilla home row; posters smaller than Large; two metadata lines only (title, relative release day through seven days then date). No season/episode text. Add top-right clock matching Top Bar with Left Sidebar. Media-bar source includes External-only lists. Historical geometry reference: 32px inset, 24px gap, half-width height basis at 21:9 and 16:9 image frame; tune in a TV viewport.
- MF-02: focused poster border must not clip at the top; reduce row gaps; media bar and first two rows remain visible and scrolling begins only on row three.
- MF-05 known regression: home-row external posters initially fail; My Media folder posters load. Visiting My Media makes Continue Watching & Next Up show Better Posters on return, while Recently Added Movies and Recently Added TV Shows remain server artwork.

## Cross-feature interactions

| Shared area | Feature owners | Removal caution |
|---|---|---|
| `home_screen.dart` | MF-01, MF-02, MF-05 | Remove only the identified feature branches; preserve baseline home rows, clock, preview and upstream behavior. |
| `user_preferences.dart` | MF-01, MF-02, MF-05 | Remove only the named preference fields and sync entries. MF-05 uses a distinct device-local key. |
| Localization files | MF-01, MF-03 | Regenerate all locale subclasses after editing ARB; do not remove another feature's strings. |
| `media_card.dart` and image widgets | MF-05 | Optional cache/fallback arguments may be shared; check call sites before removing. |
| Upcoming Releases rail | MF-01, MF-05 | MF-01 owns calendar presentation; MF-05 only owns optional poster resolution. Keep the calendar feature independent of the poster service. |
| Playback bridge/native Swift | MF-03 | Remove Flutter and native deadline/cancellation logic together. |
| `.github/workflows/build.yml` | MF-04 | Workflow-only slice; do not revert unrelated CI changes. |

## Explicitly absent from beta.2

- **MF-06 Merge Servers** — not implemented in this feature branch; do not attempt to remove it from beta.2.
- **MF-07 Custom Row Sources** — not implemented in this feature branch; do not attempt to remove it from beta.2.
- `LibrarySorting` — absent and intentionally not restored.
- Remux-specific server preference/source-priority/row-deduplication changes — absent.

## Final verification checklist

After removing one or more features:

- [ ] `git diff --check` passes.
- [ ] `flutter analyze` has no new errors attributable to the removal; record repository baseline diagnostics separately.
- [ ] Focused feature and neighboring regression tests pass.
- [ ] Full `flutter test` passes.
- [ ] Generated localization sources compile after any ARB changes.
- [ ] For MF-03, compile/test the native Apple TV path on macOS.
- [ ] For MF-04, run the affected GitHub Actions workflow.
- [ ] Search for the removed preference, class, enum value, and bridge symbols to ensure no stale references remain.

### Interim Home-row poster cache adjustment

The Home row image URL cache key now incorporates the resolved Better Posters URL for poster requests (including a registered parent-series URL). If removing MF-05, remove this key contribution along with the external poster resolution path, but preserve the original server-image cache behavior.

### MF-01 implementation update (2026-11-22)
- The External source option is implemented within the existing Media Bar source picker and source repository logic; remove its constant, picker option, and external-only branch in `MediaBarRepository` to revert this portion.
- Upcoming poster rail and clock overlay remain isolated in `upcoming_releases_rail.dart` and `banner_media_bar.dart`.

### MF-02 interim implementation update
- Compact Classic first/second row scroll hold and 5px focus-ring headroom are in `home_screen.dart`. Revert only the MF-02 conditionals and top-headroom contribution to remove these adjustments.
