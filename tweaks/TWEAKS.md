# Moonfin beta.2 feature reference

**Documentation folder:** https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks

**Source of truth:** `zasz42/Moonfin-Core`, branch `beta.2`
**Verified revision:** `aeff07d36de895afcaee25a60125f8ba48476ffa`
**Feature identifiers:** MF-01 through MF-05
**Last reviewed:** 2026-11-21

This document describes the implementation that is actually present in `beta.2`. The MF identifiers are stable labels for the five independently removable feature slices. They replace the old numbered tweak/patch narrative. Do not use the retired `beta.1` notes below as a description of current code.

## At a glance

| ID | Feature | Main ownership | Default |
|---|---|---|---|
| **MF-01** | Compact Banner & Upcoming Releases | Compact TV banner layout and calendar rail | Off |
| **MF-02** | Compact Classic Home Rows | TV Classic home-row geometry | Off |
| **MF-03** | Delayed Auto-Skip | Per-segment 10-second cancellable auto-skip | Per-segment opt-in |
| **MF-04** | tvOS Sideload Workflow Fix | GitHub Actions tvOS build validation | Workflow behavior |
| **MF-05** | Better Posters | btttr.cc poster resolution/cache/fallback | Off |

The code is implemented on the `beta.2` baseline and follows the existing application patterns. Feature-owned services/widgets are kept separate where practical; shared files contain narrow preference, rendering, or playback integration points.

---

## MF-01 — Compact Banner & Upcoming Releases

**Purpose.** Provide a compact TV banner composition while retaining the existing media-bar/banner behavior, with an Upcoming Releases calendar rail alongside the banner.

**Behavior (clarified target).**
- Controlled by `compactBannerEnabled` (default false).
- Banner artwork and Upcoming Releases rail are separate containers side by side. The banner image is a 16:9 frame; the overall composition is approximately 21:9.
- Historical beta.1 sizing reference: 32px horizontal inset, 24px gap, compact height based on half the available width at 21:9 proportions, banner width = height x 16:9, rail receives remaining width. Recalculate poster sizing so eight fit.
- Fixed TV slot sizing: derive the compact slot from the standard banner height as `(standardHeight * 5 / 6) - 24px` (for the standard 320px TV banner, approximately 242.7px). The image remains 16:9 and uses the 20px top / 6px bottom inset within that slot. Keep `_mediaBarExtent()` and the height passed to `BannerMediaBar` in sync so the first home row starts at the compact slot's lower edge.
- Backdrop must be logo/title-free. Title or official logo is a separate overlay at bottom-left.
- `compactBannerUpcomingReleases` controls the rail and is offered only when compact banner is enabled.
- Upcoming Releases is a horizontal poster row styled like the vanilla Upcoming Releases home row, showing up to eight posters. Posters must be smaller than home-row posters at the Large setting.
- Each poster has two text lines only: series/movie title; release countdown as `today`, `2 days` through `7 days`, then the release date for anything more than seven days out. No season/episode number or episode details.
- Add the clock at top-right using the same style and placement as Top Bar navigation when Left Sidebar navigation is enabled.
- Banner slide rotation remains; poster-row focus/navigation should match existing home-row conventions.
- Add `External` to the media-bar Source list. When selected, only externally added lists are displayed in the media bar.

**Settings and localization.** TV-only controls live in Media Bar settings. Preference labels are in `lib/l10n/app_en.arb` and generated `AppLocalizations` APIs/fallbacks.

**Primary files.**
- `lib/ui/widgets/mediabar/banner_media_bar.dart` — compact composition and banner behavior.
- `lib/ui/widgets/mediabar/upcoming_releases_rail.dart` — feature-owned calendar rail.
- `lib/ui/screens/home/home_screen.dart` — narrow home-screen integration and remote/navigation context.
- `lib/ui/screens/settings/media_bar_settings_screen.dart` — settings controls.
- `lib/preference/user_preferences.dart` — `compactBannerEnabled`, `compactBannerUpcomingReleases` and sync keys.
- `lib/l10n/app_en.arb`, `lib/l10n/app_localizations*.dart` — labels and generated localization API.
- `test/ui/widgets/mediabar/banner_media_bar_test.dart` — compact layout and eight-entry rail coverage.

**Dependencies/boundary.** Uses the existing calendar repository and sidebar clock. MF-05 may supply optional poster URLs/cache behavior, but MF-01 remains separable from that service. Keep the rail free of cross-server/custom-row dependencies.

## MF-02 — Compact Classic Home Rows

**Purpose.** Tighten Classic (v1) home-row geometry on TV without changing Modern or Carousel layouts.

**Behavior (clarified target).**
- Controlled by `compactClassicHomeRowEnabled` (default false).
- Reduce vertical padding/spacing between home rows.
- Ensure the full selection border around the focused poster is visible; its top edge must not be clipped. Preserve enough inset for the focus outline. The interim implementation adds 5px compact-mode top headroom to match the card focus-ring inset.
- When navigating down from the media bar, do not scroll immediately. Keep the media bar and first two home rows visible together; defer page scrolling until focus reaches the third home row.
- Home backdrop source and decode requests use up to 1920px artwork (including TMDB/Seerr backdrops); retain the 1920px decode ceiling for 4K TV viewports.
- Setting is exposed in Classic home-row settings and synced.
- Geometry changes apply only to TV Classic rows; non-TV and other layouts retain normal geometry.

**Primary files.**
- `lib/ui/screens/home/home_screen.dart` — geometry and TV Classic conditional behavior.
- `lib/ui/screens/settings/panel/home_screen_category_screen.dart` — setting.
- `lib/preference/user_preferences.dart` — preference and sync key.

**Boundary.** MF-02 does not add or depend on a library sorting feature. Library ordering remains the existing server/library-order behavior.

## MF-03 — Delayed Auto-Skip

**Purpose.** Add an optional delayed automatic seek for media segments while preserving a manual skip action and explicit cancellation.

**Behavior.**
- Adds `MediaSegmentAction.delayedSkip`, serialized as `delayedSkip` in the existing per-segment action preference.
- Starts a 10-second countdown from segment start, then seeks to the segment end. It does not advance or exit playback.
- Applies to the Flutter player and native Apple TV prompt path.
- Manual skip cancels the pending timer and takes immediate priority.
- First Back/Menu cancels the pending automatic seek but leaves the manual skip prompt available; a subsequent Back/Menu hides the prompt.
- Cancelled segment identity/end are retained across prompt dismissal and service reloads, preventing the same segment from silently re-arming. The cancellation marker is cleared after playback leaves the segment.

**Settings and localization.** The delayed action is the additional per-segment choice in Automation & Queue; live preview and localized label are wired to the same action.

**Primary files.**
- `lib/data/services/media_segment_service.dart` — segment action handling.
- `lib/data/utils/media_segment_actions.dart` — action serialization/name mapping.
- `lib/ui/screens/playback/video_player_screen.dart` — Flutter countdown, cancellation and seek.
- `lib/ui/widgets/playback/skip_segment_overlay.dart` — countdown presentation.
- `lib/ui/screens/playback/appletv_playback_prompt_controller.dart` — Apple TV prompt/timer state.
- `lib/ui/screens/playback/appletv_player_host_screen.dart` and `lib/playback/native_apple_player_backend.dart` — bridge integration.
- `tvos/Runner/Playback/NativeApplePlayerChannel.swift` and `NativeApplePlayerViewController.swift` — native tvOS Menu/ring behavior.
- `lib/ui/screens/settings/panel/automation_queue_screen.dart`, `lib/ui/screens/settings/live_preview/preview_row_options_home.dart`, `lib/ui/screens/settings/live_preview/settings_live_preview.dart` — settings and preview.
- `lib/preference/preference_constants.dart`, `lib/l10n/app_en.arb`, generated localization files — persisted action/label support.
- Tests: `test/data/services/media_segment_service_test.dart`, `test/data/utils/media_segment_actions_test.dart`, `test/playback/appletv_prompt_controller_test.dart`.

**Boundary.** MF-03 reuses the existing segment prompt and player paths. Remove its action/timer state from both Flutter and Apple TV implementations together; do not leave the native countdown bridge active on its own.

## MF-04 — tvOS Sideload Workflow Fix

**Purpose.** Make the CI tvOS build step distinguish expected unsigned-runner signing limitations from genuine build failures and verify generated CocoaPods framework integration.

**Behavior.** `.github/workflows/build.yml` captures `flutter-tvos` output in a temporary log. A non-zero build result is tolerated only when the log matches a recognized code-signing/provisioning limitation. Other failures print the log tail and fail with the original exit status. The workflow also requires a non-empty `tvos/Flutter/Generated.xcconfig` and checks the Pods-Runner Release framework input/output xcfilelists after `pod install`.

**Primary file.** `.github/workflows/build.yml`.

**Validation status.** YAML parsing and `git diff --check` passed locally. The actual GitHub Actions run and macOS/Xcode tvOS build are post-push checks and must be recorded separately; a signing-limited build is not equivalent to a successful signed tvOS app build.

**Boundary.** This feature is workflow-only. It does not own application runtime code.

## MF-05 — Better Posters

**Purpose.** Optionally resolve better external poster artwork from btttr.cc while preserving the server-provided poster as a fallback.

**Behavior (clarified target and known regression).**
- Controlled by device-local `external_posters_enabled` (default false).
- Uses IMDb-backed poster URLs without rewriting server poster paths.
- Feature-owned service includes a bounded persisted item-to-URL index and separate disk cache, plus provider-ID enrichment for row items when needed.
- Server artwork is the fallback if external artwork is missing or fails.
- Applies only to home rows, MF-01 Upcoming Releases, and library/folder grids. Detail pages are excluded.
- **Reported bug:** Better Posters initially fail to load on home rows. My Media folder posters do load. After visiting My Media and returning Home, Continue Watching & Next Up shows external posters, but Recently Added Movies and Recently Added TV Shows continue using server artwork. Investigation found the Home row image URL cache did not include the resolved Better Posters URL state, which could pin a null/server poster result after IDs/index registration became available. An interim local fix adds that resolution to the cache key so the image URL recomputes when the Better Posters result changes. The reported behavior still needs device verification.

**Primary files.**
- `lib/data/services/better_posters_service.dart` — resolution, index persistence, cache manager and provider-ID enrichment.
- `lib/data/services/row_data_source.dart` — row data/provider-ID integration.
- `lib/data/viewmodels/library_browse_view_model.dart`, `folder_browse_view_model.dart` — browse data integration.
- `lib/ui/screens/home/home_row_card_image.dart`, `home_screen.dart` — home-row poster selection.
- `lib/ui/screens/browse/library_browse_screen.dart`, `folder_browse_screen.dart` — library/folder grids.
- `lib/ui/widgets/media_card.dart`, `bounded_network_image.dart`, `image_source.dart` — optional image cache/fallback plumbing.
- `lib/main.dart` — service initialization.
- `lib/preference/user_preferences.dart`, `lib/ui/screens/settings/panel/home_screen_category_screen.dart`, `lib/ui/screens/settings/settings_side_panel.dart` — preference and settings integration.
- `lib/ui/widgets/mediabar/upcoming_releases_rail.dart` — calendar poster presentation.
- Tests: `test/data/services/better_posters_service_test.dart`, `test/ui/screens/home/home_row_card_image_test.dart`, `test/ui/screens/home/home_row_image_url_test.dart`.

**Boundary.** Do not add Better Posters calls to detail-page screens or make MF-01's calendar data model depend on poster-service registration. The card/image fallback parameters are shared integration seams; keep them optional so the default image path is unchanged when the feature is disabled.

---

## Excluded / not present in beta.2

The following are explicitly outside this five-feature set and must not be described as part of this branch:
- **MF-06 Merge Servers** — not included in this recreation.
- **MF-07 Custom Row Sources** — not included in this recreation.
- **LibrarySorting** — not restored.
- Remux-specific server preferences, source prioritization, and row deduplication — not added.
- Better Posters overrides on detail pages — not added.

Do not copy old MF-06/MF-07 implementation blocks from the historical backup into `beta.2`.

## Clarified adjustment and bug backlog

The MF-01/MF-02 details above are clarified targets, not claims that all adjustments are already implemented. Historical beta.1 geometry is a reference and needs TV viewport validation. MF-05 home-row poster loading is an open regression.

## Validation snapshot

At the verified revision above:
- `flutter test`: **7,420 passed**, exit code 0.
- Focused analysis of changed Dart sources: **0 errors** (10 existing infos).
- Full `flutter analyze`: **0 errors**, but exits non-zero because the repository reports 431 warning/info diagnostics.
- `git diff --check`: passed.
- MF-04 workflow YAML parsing: passed.
- Native Swift/Xcode tvOS build and live GitHub Actions execution: **pending post-push CI**; do not mark as passed until the workflow completes.

## Keeping this document current

Use MF-01…MF-05 identifiers in issues, commits, test notes, and removal documentation. Update the owning feature section and the removal guide whenever an integration point changes. The `beta.2` branch and its current source tree are authoritative; historical patch backups are behavior references only.

### MF-01 clarification implementation update (2026-11-22)
- Upcoming Releases is a horizontal poster rail with up to eight cards; each card displays only title and `today`, relative days through 7, or the release date beyond that window.
- Compact banner area expands within the TV viewport to provide room for the separate poster rail. Clock visibility/format follows existing clock preferences and is positioned top-right.
- Media Bar Source `External` now selects only configured external lists, with no library fallback.
- Compact MF-01 now deliberately uses clean backdrop artwork in its banner container, keeping title/logo text as a separate bottom-left overlay.
- Release poster tiles retain server poster art under external artwork so failed external poster fetches fall back gracefully.
