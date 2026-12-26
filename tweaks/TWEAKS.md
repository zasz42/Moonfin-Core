# Moonfin-Core beta.2 — Feature and Change Reference

**Repository:** `https://github.com/zasz42/Moonfin-Core`
**Branch:** `beta.2`
**Documentation folder:** `https://github.com/zasz42/Moonfin-Core/tree/beta.2/tweaks`
**Audited source revision:** `22c15275f9178ba01d1d45ea63ecc8be6de97404`
**Compared baseline:** `origin/main` at `84cf0189119b3fba49c01a77a3350cec12c8ee9c`
**Last reviewed:** 2026-12-21

This is the single source of truth for beta.2-only behavior, touched files, feature boundaries, and safe removal instructions. The feature identifiers MF-01 through MF-05 are stable labels. The current source tree takes precedence over old patch notes and historical snapshots.

## Branch audit

At the audited revision, `git rev-list --left-right --count origin/main...HEAD` returned `0 27`: beta.2 was not behind `origin/main` and contained 27 commits not reachable from it (including upstream merge commits and documentation commits). The source comparison is `git diff origin/main...HEAD`; merge commits are not themselves feature changes.

The beta-only source changes are accounted for below under MF-01 through MF-05 and **Additional beta.2 maintenance changes**. Generated localization files are part of the owning feature changes, not separate features.

## At a glance

| ID | Feature | Main ownership | Default / scope |
|---|---|---|---|
| **MF-01** | Compact Banner & Upcoming Releases | TV Banner media bar and release rail | Off; TV Banner mode |
| **MF-02** | Compact Classic Home Rows and Home focus/backdrop refinements | Home row geometry, focus scrolling, backdrop quality | Compact Classic setting off; banner focus hold applies in Banner mode |
| **MF-03** | Delayed Auto-Skip | Per-segment playback action on Flutter and Apple TV | Per-segment opt-in |
| **MF-04** | tvOS Sideload Workflow Fix | GitHub Actions tvOS build preparation checks | CI workflow only |
| **MF-05** | Better Posters | Optional btttr.cc poster resolution and fallback | Off; device-local |

---

## MF-01 — Compact Banner & Upcoming Releases

### Current implementation

- `compactBannerEnabled` defaults to `false`. Its setting tile is available in Media Bar settings for non-mobile devices when the selected style is Banner; the compact layout and matching slot-height calculation themselves are guarded by `PlatformDetection.isTV`.
- Compact mode uses a 16:9 banner frame. The media-bar slot and the height passed to `BannerMediaBar` use the same calculation: `(standardHeight * 5 / 6) - 24px`. At a 320px standard slot this is approximately 242.7px. The artwork frame has a 20px top inset and 6px bottom gap; the frame width is its height multiplied by 16/9.
- When enabled, the banner and optional Upcoming Releases rail occupy separate side-by-side areas. The rail is controlled by `compactBannerUpcomingReleases` (default `false`) and shows up to eight passive, non-focusable release posters.
- The rail reads from the existing `CalendarRepository`; it does not own calendar models or services. Each card shows the title and a release label: `today`, a relative day count through seven days, or month/day beyond seven days. It does not show season/episode detail.
- Compact banner uses backdrop artwork rather than a title-bearing banner image, with title/logo content overlaid separately near the lower-left. Slide rotation remains part of the existing media bar.
- With the left sidebar/navbar position selected, the clock is placed at the upper-right of the compact banner only when the clock behavior is `always` or `inMenus`. The display uses the existing 12/24-hour preference. This is conditional; it is not always shown.
- Media Bar Source includes `External`. Selecting it returns only configured external-list items; it does not fall back to library items when those lists are empty (the repository reports an empty-source error). Independently, when external lists are selected and both Media Bar Source Libraries and Collections selections are empty, those external lists are the exclusive source: an empty/unavailable list result remains empty and must never fall back to all server libraries. If one or more library or collection sources are explicitly selected, normal mixed-source behavior remains available. MDBList-backed lists explicitly request `sort=rank&order=asc` from Moonbase, preserving the source's saved order (rank 1 first) before selected lists are interleaved round-robin.
- Better Posters may supply external art for Upcoming Releases when MF-05 is enabled; server poster art remains the fallback.

### Primary files

- `lib/ui/widgets/mediabar/banner_media_bar.dart` — compact frame, overlay, clock, rail placement and slide behavior.
- `lib/ui/widgets/mediabar/upcoming_releases_rail.dart` — passive eight-card calendar rail and release labels.
- `lib/ui/screens/home/home_screen.dart` — media-bar slot sizing and Home integration.
- `lib/ui/screens/settings/media_bar_settings_screen.dart` — compact banner/rail settings and External source option.
- `lib/data/repositories/media_bar_repository.dart` — External-only source selection and no-library-fallback behavior when external lists are the only selected sources.
- `lib/preference/user_preferences.dart` — compact preferences and synced keys.
- `lib/l10n/app_en.arb`, `lib/l10n/app_localizations*.dart` — localized settings labels.
- `test/ui/widgets/mediabar/banner_media_bar_test.dart`, `test/data/repositories/media_bar_external_lists_test.dart` — layout and source regression coverage, including empty external-only selections.

### Removal procedure

1. In `banner_media_bar.dart`, remove only the compact-banner layout branch, compact overlay/clock and Upcoming Releases slot. Preserve ordinary banner art, slide rotation, rating and navigation behavior.
2. Remove `upcoming_releases_rail.dart` and its imports/callers only after checking whether any other current caller exists. Do not remove `CalendarRepository`, calendar models, or the shared sidebar clock.
3. In `home_screen.dart`, remove the compact slot-height calculation and compact-specific Home integration. Restore the standard media-bar extent and drawn height together; keep them synchronized.
4. In `media_bar_settings_screen.dart`, remove the two compact controls and the External source option only as part of this feature's removal.
5. In `media_bar_repository.dart`, remove the External-only branch and its source constant/picker wiring; preserve ordinary configured external-list mixing and baseline library fallback semantics.
6. Remove `compactBannerEnabled`, `compactBannerUpcomingReleases`, and their sync keys from `user_preferences.dart`; remove only their localization entries/getters and regenerate localization outputs using the pinned toolchain.
7. Remove MF-01-only assertions from `banner_media_bar_test.dart` and External-source cases from `media_bar_external_lists_test.dart`; keep unrelated banner and repository tests.

**Do not remove:** calendar services/models, the normal Banner media bar, unrelated external-list configuration, or shared navigation/clock behavior.

---

## MF-02 — Compact Classic Home Rows, focus hold, and Home backdrop quality

### Current implementation

- `compactClassicHomeRowEnabled` defaults to `false`. The setting is shown for Classic (v1) home rows and is intended for TV Classic row spacing; Modern and Carousel layouts retain their own geometry.
- Compact Classic mode tightens the baseline vertical row spacing. Classic rows also retain a minimum 4px top headroom for the focus border when Modern spacing is not in use; dynamic headroom is added when card-focus expansion is enabled. The spacing/geometry branches live in `home_screen.dart` and `home_row_spacing.dart`.
- Separately from the Compact Classic preference, Banner media-bar mode holds the page at the top while focus moves through the first two home rows (row indices 0 and 1). Normal focus-band scrolling begins when focus reaches the third home row (index 2). This guard is keyed to Banner mode, not to `compactClassicHomeRowEnabled` or `compactBannerEnabled`.
- Focused-row extra vertical spacing has been removed entirely. Moving focus from the media bar to any Home row does not add or animate row padding, and the row-offset/scroll-target calculation no longer inserts focus-dependent spacing. Baseline row spacing, Compact Classic spacing and card-focus scaling remain separate behaviors.
- Compact Banner's media-bar slot height is documented under MF-01; do not duplicate or remove that sizing as part of the Classic row setting.
- Server-backed Home backdrop requests retain the original 1920px ceiling. `HomeBackdrop` caps decode width at 1920px and uses the existing reduced 0.3 decode scale when blur is enabled.
- TMDB/Seerr Home backdrops retain the original `w1920` image path; poster artwork continues to use its smaller poster-specific size.

### Primary files

- `lib/ui/screens/home/home_screen.dart` — Classic row geometry, focus hold, removal of focus-dependent row spacing and Home backdrop URL selection.
- `lib/ui/widgets/home_row_spacing.dart` — row-spacing calculations.
- `lib/ui/screens/home/home_row_card_image.dart` — Seerr backdrop URL selection.
- `lib/ui/screens/home/home_backdrop.dart` — backdrop decode ceiling and blur decode scale.
- `lib/data/services/background_service.dart` — server image request ceiling and TMDB fallback URL.
- `lib/ui/screens/settings/panel/home_screen_category_screen.dart` — Compact Classic setting.
- `lib/preference/user_preferences.dart` — preference and sync key.
- `test/ui/screens/home/home_backdrop_top_test.dart`, `test/data/background_service_seerr_backdrop_test.dart` — 1920px decode ceiling, reduced blur decode scale and TMDB `w1920` path checks.

### Removal procedure

1. In `home_screen.dart` and `home_row_spacing.dart`, remove only `compactClassicHomeRowEnabled` conditionals, compact-only geometry and focus-ring clearance. Restore baseline Classic spacing without changing Modern or Carousel behavior.
2. Remove the Compact Classic setting tile from `home_screen_category_screen.dart` and its preference/sync key from `user_preferences.dart`.
3. The first-two-row Banner focus hold is a separate behavior in `home_screen.dart`: remove `_bannerScrollStartRowIndex`, `_bannerKeepsPositionAt`, and the corresponding guards in initial focus restoration, adjacent-row navigation, return realignment and full-screen row snapping only if that behavior is intentionally being reverted. Do not tie its removal to the Compact Classic setting.
4. Focus-dependent row spacing is intentionally absent. Do not reintroduce active-row padding or focused-row offsets when modifying focus navigation; card-focus scaling is separate.
5. If reverting the backdrop improvement, restore the previous request/decode ceilings consistently in `home_screen.dart`, `home_row_card_image.dart`, `home_backdrop.dart` and `background_service.dart`; update the backdrop tests. Do not change unrelated backdrop selection/fallback behavior.

**Do not remove:** baseline row spacing preferences, Modern/Carousel geometry, general focus navigation, or unrelated backdrop providers.

---

## MF-03 — Delayed Auto-Skip

### Current implementation

- Adds `MediaSegmentAction.delayedSkip`, stored as `delayedSkip` in the existing per-segment action preference. It is selected per segment type in Automation & Queue; it is not a global auto-skip toggle.
- On entering a segment configured for delayed skip, the player presents the skip affordance and schedules a seek to the segment end at `segment.start + 10 seconds`. If playback is already more than ten seconds into the segment when detected, the remaining delay is zero.
- The action seeks to the segment end; it does not advance the queue or exit playback by itself. Existing outro/Next Up handling still applies where the player already handles an outro.
- Manual Skip cancels the pending timer and takes immediate priority.
- On Flutter TV and native Apple TV, the first Back/Menu press during the countdown cancels the automatic seek while leaving the manual Skip prompt visible. A subsequent Back/Menu press dismisses the prompt.
- The cancelled segment ID/end are retained so the countdown does not silently re-arm for that same segment after prompt dismissal or service/controller reload. The marker clears after playback reaches/leaves the segment end or a new explicit entry/replay condition.
- Flutter and native Apple TV paths both implement this behavior; their timer, deadline, bridge event and cancellation logic must be kept in sync.

### Primary files

- `lib/data/services/media_segment_service.dart` — delayed action detection and segment identity.
- `lib/data/utils/media_segment_actions.dart` — action serialization/parsing.
- `lib/ui/screens/playback/video_player_screen.dart` — Flutter countdown, manual skip and Back cancellation.
- `lib/ui/widgets/playback/skip_segment_overlay.dart` — countdown presentation.
- `lib/ui/screens/playback/appletv_playback_prompt_controller.dart` — Apple TV timer and cancellation state.
- `lib/ui/screens/playback/appletv_player_host_screen.dart`, `lib/playback/native_apple_player_backend.dart` — native bridge integration.
- `tvos/Runner/Playback/NativeApplePlayerChannel.swift`, `NativeApplePlayerViewController.swift` — native countdown ring and Menu handling.
- `lib/ui/screens/settings/panel/automation_queue_screen.dart`, `lib/ui/screens/settings/live_preview/preview_row_options_home.dart`, `lib/ui/screens/settings/live_preview/settings_live_preview.dart` — settings and preview.
- `lib/preference/preference_constants.dart`, `lib/l10n/app_en.arb`, generated localization files — enum/action label support.
- `test/data/services/media_segment_service_test.dart`, `test/data/utils/media_segment_actions_test.dart`, `test/playback/appletv_prompt_controller_test.dart` — action/controller coverage.

### Removal procedure

1. Remove `delayedSkip` from `MediaSegmentAction`, `media_segment_actions.dart`, `media_segment_service.dart` and its persisted serialization. Preserve baseline `nothing`, `skip` and `askToSkip` semantics.
2. Remove delayed timer/deadline/cancelled-segment state from `video_player_screen.dart` and delayed countdown presentation from `skip_segment_overlay.dart`; retain the ordinary manual skip prompt.
3. Remove delayed timer/deadline/cancellation state from `appletv_playback_prompt_controller.dart`, and remove only delayed-skip bridge events/arguments from `appletv_player_host_screen.dart` and `native_apple_player_backend.dart`.
4. Remove the native deadline/ring and Menu cancellation additions from `NativeApplePlayerChannel.swift` and `NativeApplePlayerViewController.swift`. Preserve ordinary native Menu and manual Skip behavior.
5. Remove the delayed action choice and preview support from Automation & Queue/live preview, plus only its preference/localization additions.
6. Remove delayed-skip-specific test cases while retaining tests for baseline segment actions, manual skip and Next Up behavior.

**Critical coupling:** Flutter and native Apple TV changes must be removed together. Do not leave a native countdown or bridge event that can seek after the Dart cancellation path is removed.

---

## MF-04 — tvOS Sideload Workflow Fix

### Current implementation

- `.github/workflows/build.yml` captures `flutter-tvos build tvos` output in a temporary log.
- A non-zero result is tolerated only if the log matches a recognized code-signing/provisioning limitation expected on the unsigned CI runner. Other failures print the log tail and fail with the original status.
- The workflow requires a non-empty `tvos/Flutter/Generated.xcconfig` and ensures `FLUTTER_ROOT` is present.
- After plugin restoration and `pod install`, the workflow verifies both Pods-Runner Release framework input/output xcfilelists exist.
- These checks validate workflow preparation and expected unsigned-runner behavior; they do not prove a signed tvOS archive or installable app was produced.

### Primary file

- `.github/workflows/build.yml`.

### Removal procedure

- Revert only the MF-04 logging/signing-classification and generated-config/Pods xcfilelist checks in the tvOS build job. Preserve unrelated workflow jobs, signing configuration, dependencies and platform build steps.
- Validate YAML and run the affected GitHub Actions workflow. Confirm the intended unsigned-runner behavior before removing the signing-failure classification.

**Validation status:** a successful signed macOS/Xcode tvOS archive and a current GitHub Actions result have not been established by this audit. Do not mark them passed without a completed run.

---

## MF-05 — Better Posters

### Current implementation

- `external_posters_enabled` defaults to `false` and is device-local. When enabled, IMDb-backed poster URLs can resolve through `https://btttr.cc/poster-qa/...`; server artwork remains the fallback.
- The service maintains a persisted item-to-URL index, enriches episode/season items with parent-series provider IDs when needed, and prunes stale entries. The dedicated btttr.cc image cache is bounded (2,000 objects, 30-day stale period); the URL index is capped at 10,000 entries and stale entries are pruned on a 24-hour cadence.
- External poster art is used in Home poster rows, Upcoming Releases, and library/folder browse grids. It is not wired into detail-page artwork.
- Home row URL cache keys include the currently resolved external URL (including parent-series URL) and enabled state, so late Better Posters index/registration results invalidate stale cached server/null poster choices.
- `MediaCard` supports an optional fallback URL and cache manager. The fallback preserves server artwork if the external poster fetch fails.
- **Device verification remains outstanding:** the earlier report was that external posters initially failed in some Home rows until visiting My Media. The cache-key correction is present, and code-level tests cover URL selection and service behavior, but this audit did not verify the behavior on a physical TV. Do not describe that reported symptom as conclusively fixed until device validation.

### Primary files

- `lib/data/services/better_posters_service.dart` — URL resolution, persisted index, provider-ID enrichment and dedicated cache.
- `lib/main.dart` — service preference initialization.
- `lib/data/services/row_data_source.dart` — row/provider-ID registration.
- `lib/data/viewmodels/library_browse_view_model.dart`, `folder_browse_view_model.dart` — browse data enrichment.
- `lib/ui/screens/home/home_row_card_image.dart`, `home_screen.dart` — Home poster selection and URL cache key.
- `lib/ui/screens/browse/library_browse_screen.dart`, `folder_browse_screen.dart` — browse-grid poster selection/fallback.
- `lib/ui/widgets/media_card.dart`, `bounded_network_image.dart`, `image_source.dart` — optional cache/fallback plumbing.
- `lib/ui/widgets/mediabar/upcoming_releases_rail.dart` — optional calendar poster integration.
- `lib/preference/user_preferences.dart`, `lib/ui/screens/settings/panel/home_screen_category_screen.dart`, `lib/ui/screens/settings/settings_side_panel.dart` — device-local preference and settings.
- `test/data/services/better_posters_service_test.dart`, `test/ui/screens/home/home_row_card_image_test.dart`, `test/ui/screens/home/home_row_image_url_test.dart` — service and image URL coverage.

### Removal procedure

1. Remove `better_posters_service.dart`, its initialization/registration in `main.dart`, and its persisted index/cache only after removing all callers.
2. Remove `external_posters_enabled` and the related settings/navigation integration from `user_preferences.dart`, `home_screen_category_screen.dart` and `settings_side_panel.dart`.
3. Remove provider-ID enrichment from `row_data_source.dart`, `library_browse_view_model.dart` and `folder_browse_view_model.dart`; preserve baseline row loading and pagination.
4. Remove external poster URL selection and cache-key contribution from `home_row_card_image.dart` and `home_screen.dart`; preserve normal server poster selection and cache behavior.
5. Remove external URL/fallback/cache-manager arguments from library/folder grids and `MediaCard`/image widgets only after checking every call site. These are shared components; retain any parameters still used by unrelated callers.
6. Remove the rail's Better Posters lookup/cache use from `upcoming_releases_rail.dart`, but preserve ordinary calendar poster paths if MF-01 remains.
7. Remove MF-05-only tests and assertions. Keep baseline image API and detail-page artwork unchanged.

**Do not remove:** server poster paths, CalendarRepository/calendar models, baseline image widgets, or detail-page artwork.

---

## Additional beta.2 maintenance changes (outside MF-01…MF-05)

These changes are also present in the beta.2 source comparison and must not be lost when documenting or reverting a feature.

### Continue Watching / Next Up merged-row ordering

- `lib/ui/screens/home/home_view_model.dart` merges the two sources independently: Continue Watching remains ahead of Next Up, each source is sorted within its own group, duplicates are removed without moving the Continue Watching position, and a dated Next Up duplicate may enrich an undated Continue Watching item without changing its position.
- The same merge is used for initial loading and pagination.
- Regression coverage: `test/ui/screens/home/home_merged_resume_paging_test.dart`.

### Home/settings maintenance fixes

- `lib/ui/screens/settings/panel/home_screen_category_screen.dart` includes tvOS build repairs for the home-row style settings: the rows-style label helper and local `rowsStyle` value are defined, and stale controls/stray list syntax were removed in the associated build fix. These are not a new feature slice; preserve the current settings implementation when removing MF-02 or MF-05.
- The branch also contains upstream merge commits that brought `origin/main` into `beta.2`. Preserve those merges; do not merge beta.2 back into `main`.

---

## Cross-feature shared-file cautions

| Shared area | Feature(s) | Removal caution |
|---|---|---|
| `lib/ui/screens/home/home_screen.dart` | MF-01, MF-02, MF-05 | Remove only feature-owned branches. Preserve the upstream Home screen, row navigation, resume behavior and unrelated row types. |
| `lib/preference/user_preferences.dart` | MF-01, MF-02, MF-05 | Remove only named preferences and their sync entries. MF-05 is device-local; compact banner preferences are synced. |
| Localization files | MF-01, MF-03 | Remove only feature-owned ARB keys and regenerate all generated locale APIs. |
| `lib/ui/widgets/media_card.dart`, `bounded_network_image.dart`, `image_source.dart` | MF-05 | Optional fallback/cache arguments may have other callers; inspect all call sites first. |
| `upcoming_releases_rail.dart` | MF-01, MF-05 | MF-01 owns the rail/calendar presentation; MF-05 only supplies optional external poster resolution. |
| Playback Dart/native bridge and Swift | MF-03 | Remove Flutter and native delayed timer/deadline/cancellation logic together. |
| `.github/workflows/build.yml` | MF-04 | Revert only MF-04 steps; preserve other CI changes. |

## Explicitly absent from beta.2

- **MF-06 Merge Servers** — not implemented in this feature branch.
- **MF-07 Custom Row Sources** — not implemented in this feature branch.
- `LibrarySorting` — not restored.
- Remux-specific server preferences, source prioritization and row deduplication — not added.
- Better Posters overrides on detail pages — not added.

Do not copy old MF-06/MF-07 implementation blocks from historical backups into beta.2.

## Validation and known limits

- The historical validation snapshot at revision `aeff07d36de895afcaee25a60125f8ba48476ffa` reported 7,420 passing tests and a full analyzer run with 0 errors but 431 warning/info diagnostics. This is a historical snapshot, not validation of the current audited revision.
- For the 2026-12-21 MF-02 follow-up, `dart format` and `git diff --check` passed after removing focused-row spacing and correcting backdrop source/decode sizing. Focused Dart analysis completed with 0 errors and 0 warnings (two informational diagnostics, including existing Flutter import/deprecation notices). The focused Flutter tests could not start because `pdfium_dart` requires a native C compiler that is not configured on the Linux host.
- The 2026-12-21 follow-up adds repository regression coverage for empty external-only selections and explicitly selected-library fallback. The focused Flutter test command was blocked before test execution by the missing native C compiler noted above.
- Physical TV validation of first-two-row focus hold, no focus-dependent row spacing and Better Posters Home-row behavior remains outstanding.
- MF-04 GitHub Actions and a signed macOS/Xcode tvOS archive remain unverified.
- This documentation audit did not modify application code or rerun the full test suite.

## Ongoing maintenance

- Use MF-01…MF-05 identifiers in issues, commits, tests and this document.
- Keep implementation notes, removal scope and shared-file cautions together here. Do not create a second removal-guide document.
- Update the audited revision/date after each completed source audit. Record device/CI validation separately from local static checks.
- Treat `beta.2` source as authoritative; historical backups are reference-only.

## Upstream sync — 2026-12-25

- Merged the newer `origin/main` into `beta.2`; this is a one-way merge. No beta.2 changes are merged into `main`.
- Upstream brings the Flutter 3.50.4 / tvOS fork `v3.50.4-tvos.1.14.0` toolchain pins and the tvOS CI preparation step now explicitly compiles with `--dart-define=MOONFIN_TVOS=true`. Keep this define in ARM64 tvOS release builds; it is required for the tvOS-specific Dart modules and asset bundle.
- Preserved beta.2's first-two-row Banner focus hold, compact Banner slot sizing, MDBList rank ordering and the removal of focused-row extra spacing. The Home screen merge also retains upstream RTL row insets and layout handling.
- Combined the Home row item field request so both upstream `Path` and beta.2 `ProviderIds` are retained; MediaCard now uses upstream bidi-aware title rendering without removing beta.2 marquee behavior.
- English localization source is the union of beta.2-only strings and upstream additions; generated localization APIs were regenerated from that merged ARB source.
