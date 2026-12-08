# TrueLern Flutter Application — UI & Navigation Change Report

> **Scope & Compliance**: This log tracks every approved UI/navigation code modification across phases. All business logic, authentication, API endpoints, request/response schemas, controllers, and state machines remain untouched.

---

## Summary Metrics

| Metric | Count |
|---|---|
| **Total Application Files Modified** | **40** *(16 in Phase 2 + 29 in Phase 3, with 5 overlapping files)* |
| **Total Application Files Created** | **0** *(QA reports created under `qa_testing/reports/`)* |
| **Total Approved Improvements** | **2** (`Phase 2 — Option 1: Keep Hanken Grotesk & Standardize Globally`, `Phase 3 — Transparent Home-Matched AppBars`) |
| **Pending Improvements** | **0** *(Phase 4 UI/Navigation not yet requested)* |
| **Rejected Improvements** | **0** |
| **Deferred Improvements** | **Phase 1 Post-Login Logic Audit Items** *(kept aside for senior review)* |

---

## Master Change Table

| Change ID | Phase | File | Location | What Changed | Reason | Verification |
|---|---|---|---|---|---|---|
| `UI-001` | Phase 2 | [app_typography.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_typography.dart) | L6-L9, L114-L131 | Switched `inputLabel`, `inputText`, `inputHint` from `GoogleFonts.beVietnamPro` to `GoogleFonts.hankenGrotesk` | Eliminate secondary font leak in form inputs | Verified on device |
| `UI-002` | Phase 2 | [app_theme.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart) | L1-L3, L26-L31, L108-L133 | Set `fontFamily: GoogleFonts.hankenGrotesk().fontFamily`, wired all 15 Material 3 `TextTheme` slots via `GoogleFonts.hankenGroteskTextTheme()`, added `dialogTheme` and `snackBarTheme` | Prevent fallback to Android `Roboto` for unstyled text, dialogs, snackbars, and omitted M3 slots | Verified on device |
| `UI-003` | Phase 2 | [onboarding_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/onboarding_screen.dart) | L184, L345, L363, L533 | Replaced all 4 `GoogleFonts.beVietnamPro` styles (Skip, Title, Description, CTA button) with `GoogleFonts.hankenGrotesk` | Align pre-login onboarding carousel with primary design font | Verified on device |
| `UI-004` | Phase 2 | [login_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart) | L191-L197 | Replaced raw `const TextStyle(...)` in Google Sign-In error `SnackBar` with `AppTypography.bodyMedium.copyWith(...)` | Prevent `SnackBar` error text from rendering in `Roboto` | Verified on device |
| `UI-005` | Phase 2 | [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart) | L363-L370 | Replaced raw `const TextStyle(fontWeight: FontWeight.bold)` on error banner `Retry` button with `AppTypography.labelLarge.copyWith(...)` | Keep dashboard error retry CTA in Hanken Grotesk | Verified on device |
| `UI-006` | Phase 2 | [child_selector_row.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/child_selector_row.dart) | L174-L183 | Replaced raw `TextStyle(...)` in `_buildInitial` avatar initial with `AppTypography.titleMedium.copyWith(...)` | Keep child selector avatar initials in Hanken Grotesk | Verified on device |
| `UI-007` | Phase 2 | [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) | L973-L989, L1204-L1216, L1680-L1729, L1978-L2086 | Replaced 13 raw `TextStyle(...)` calls (loading indicators, status badges, and dialogs) with `GoogleFonts.hankenGrotesk(...)` (preserved intentional `monospace` on Lead Reference ID) | Eliminate `Roboto` fallback across demo dashboard cards and dialogs | Verified on device |
| `UI-008` | Phase 2 | [parent_my_child_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_my_child_screen.dart) | L245-L261, L292-L296, L707-L716, L1081-L1087, L1249-L1256, L1443-L1449, L1471-L1570, L1751-L1826 | Replaced 12 raw `TextStyle(...)` calls (loading/error states, `ACTIVE` badge, info chips, Add Child modal hints & buttons) with `GoogleFonts.hankenGrotesk(...)` | Eliminate `Roboto` fallback in My Child cards and Add Child sheet | Verified on device |
| `UI-009` | Phase 2 | [class_details_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_details_screen.dart) | L298-L301 | Replaced raw `const TextStyle(color: Colors.white)` on `Retry` button with `AppTypography.buttonText.copyWith(color: Colors.white)` | Keep button label in Hanken Grotesk | Verified on device |
| `UI-010` | Phase 2 | [class_preview_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_preview_screen.dart) | L713-L791, L836-L843, L1014-L1021 | Replaced 6 raw `TextStyle(...)` calls (camera permission/error views and device check status) with `AppTypography.*` | Eliminate `Roboto` fallback on pre-join camera preview screen | Verified on device |
| `UI-011` | Phase 2 | [joining_class_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/joining_class_screen.dart) | L535-L538 | Replaced raw `const TextStyle(color: Colors.white)` on `Retry` button with `GoogleFonts.hankenGrotesk(color: Colors.white)` | Keep retry label in Hanken Grotesk | Verified on device |
| `UI-012` | Phase 2 | [classes_student_selector.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/widgets/classes_student_selector.dart) | L111-L115, L160-L163 | Replaced 2 raw `TextStyle(...)` calls (avatar initials) with `AppTypography.bodySmall.copyWith(...)` | Keep student selector initials in Hanken Grotesk | Verified on device |
| `UI-013` | Phase 2 | [attachment_viewer_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/attachment_viewer_screen.dart) | L726-L729 | Replaced raw `const TextStyle(color: Colors.white)` on image error fallback with `GoogleFonts.hankenGrotesk(color: Colors.white)` | Keep viewer error text in Hanken Grotesk | Verified on device |
| `UI-014` | Phase 2 | [parent_data_privacy_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_data_privacy_screen.dart) | L287-L291 | Replaced raw `TextStyle` on bullet glyph with `GoogleFonts.hankenGrotesk(...)` | Keep bullet rendering consistent with body text | Verified on device |
| `UI-015` | Phase 2 | [parent_privacy_policy_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_privacy_policy_screen.dart) | L237-L241 | Replaced raw `TextStyle` on bullet glyph with `GoogleFonts.hankenGrotesk(...)` | Keep bullet rendering consistent with body text | Verified on device |
| `UI-016` | Phase 2 | [parent_terms_conditions_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_terms_conditions_screen.dart) | L222-L226 | Replaced raw `TextStyle` on bullet glyph with `GoogleFonts.hankenGrotesk(...)` | Keep bullet rendering consistent with body text | Verified on device |
| `UI-017` | Phase 3 | [security_privacy_sub_app_bar.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/security_privacy_sub_app_bar.dart) | Shared sub-screen header | Removed white background/border/shadow; standardized `height: 59`, `horizontal: 16` padding | Match Home Screen transparent header across all 6 Security & Privacy sub-screens | Verified on device |
| `UI-018` | Phase 3 | [parent_my_child_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_my_child_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-019` | Phase 3 | [parent_invoices_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_invoices_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-020` | Phase 3 | [parent_invoice_detail_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_invoice_detail_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-021` | Phase 3 | [parent_account_settings_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_account_settings_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` (used `SizedBox` spacer) | Match Home Screen transparent AppBar | Verified on device |
| `UI-022` | Phase 3 | [parent_achievements_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_achievements_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` (used `SizedBox` spacer) | Match Home Screen transparent AppBar | Verified on device |
| `UI-023` | Phase 3 | [parent_security_privacy_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_security_privacy_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-024` | Phase 3 | [parent_login_devices_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_login_devices_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-025` | Phase 3 | [parent_login_methods_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_login_methods_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-026` | Phase 3 | [demo_waiting_for_admin_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_waiting_for_admin_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-027` | Phase 3 | [assignment_submission_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/assignment_submission_screen.dart) | Top AppBar | Removed white background/shadow/border; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-028` | Phase 3 | [parent_learning_progress_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_learning_progress_screen.dart) | Top AppBar | Removed frosted `BackdropFilter`, white tint, and border; removed unused `dart:ui`; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-029` | Phase 3 | [certificates_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/certificates/presentation/screens/certificates_screen.dart) | Top AppBar | Removed frosted `BackdropFilter`, white tint, and border; removed unused `dart:ui`; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-030` | Phase 3 | [counselor_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/counselor/presentation/screens/counselor_screen.dart) | Top AppBar | Removed frosted `BackdropFilter`, white tint, and border; removed unused `dart:ui`; set `height: 59`, `horizontal: 16` | Match Home Screen transparent AppBar | Verified on device |
| `UI-031` | Phase 3 | [parent_messages_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_messages_screen.dart) | Stack -> Column header | Converted floating white `Positioned` header to `Column` header (`height: 59`, transparent) + `Expanded` content and adjusted top scroll padding | Prevent scroll-collision behind transparent AppBar & match height/position | Verified on device |
| `UI-032` | Phase 3 | [parent_notifications_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_notifications_screen.dart) | Stack -> Column header | Converted floating white `Positioned` header to `Column` header (`height: 59`, transparent) over subtle sky gradient + adjusted top scroll padding | Prevent scroll-collision behind transparent AppBar & remove flat white top bar | Verified on device |
| `UI-033` | Phase 3 | [current_program_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/current_program_screen.dart) | Stack -> Column header | Converted floating `Positioned` header to `Column` header (`height: 59`, transparent) + adjusted top scroll padding | Prevent scroll-collision behind transparent AppBar & match height/position | Verified on device |
| `UI-034` | Phase 3 | [topic_detail_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/topic_detail_screen.dart) | Stack -> Column header | Converted floating `Positioned` header to `Column` header (`height: 59`, transparent) + adjusted top scroll padding | Prevent scroll-collision behind transparent AppBar & match height/position | Verified on device |
| `UI-035` | Phase 3 | [class_summary_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_summary_screen.dart) | Stack -> Column header | Converted floating `Positioned` header to `Column` header (`height: 59`, transparent) + adjusted top scroll padding | Prevent scroll-collision behind transparent AppBar & match height/position | Verified on device |
| `UI-036` | Phase 3 | [parent_classes_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/parent_classes_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-037` | Phase 3 | [assignments_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/assignments_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-038` | Phase 3 | [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-039` | Phase 3 | [parent_assessments_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assessments/presentation/screens/parent_assessments_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-040` | Phase 3 | [class_details_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_details_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-041` | Phase 3 | [class_preview_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_preview_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-042` | Phase 3 | [demo_class_waiting_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_class_waiting_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-043` | Phase 3 | [demo_class_pre_join_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_class_pre_join_screen.dart) | Top AppBar | Aligned height (`59`) and `horizontal: 16` padding with transparent Home Screen header | Uniform size and vertical position | Verified on device |
| `UI-044` | Phase 3 | [attachment_viewer_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/attachment_viewer_screen.dart) | Material `AppBar` | Set `backgroundColor: Colors.transparent`, `elevation: 0`, `scrolledUnderElevation: 0`, `toolbarHeight: 59` | Match transparent height/position on viewer screen | Verified on device |
| `UI-045` | Phase 3 | [stripe_checkout_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/finance/presentation/screens/stripe_checkout_screen.dart) | Material `AppBar` | Set `backgroundColor: Colors.transparent`, `elevation: 0`, `scrolledUnderElevation: 0`, `toolbarHeight: 59` | Match transparent height/position on checkout screen | Verified on device |

---

## Detailed Change Records (Phase 2 — Option 1)

### `UI-001` & `UI-002` — Global Theme & Typography Standardization
- **Phase**: Phase 2 — Font & Typography Standardization
- **Requirement**: Option 1 — Keep Hanken Grotesk & Standardize Globally (`FONT_AUDIT_REPORT.md`)
- **Files**:
  - [app_typography.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_typography.dart) (`AppTypography.inputLabel`, `inputText`, `inputHint`)
  - [app_theme.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart) (`AppTheme.lightTheme`)
- **Previous Implementation**:
  - `AppTypography.inputLabel`, `inputText`, and `inputHint` used `GoogleFonts.beVietnamPro(...)`.
  - `AppTheme.lightTheme` omitted `ThemeData.fontFamily`, configured only 11 of 15 `TextTheme` slots, and did not configure `dialogTheme` or `snackBarTheme`.
- **New Implementation**:
  - `AppTypography.inputLabel`, `inputText`, and `inputHint` now use `GoogleFonts.hankenGrotesk(...)`.
  - `AppTheme.lightTheme` sets `fontFamily: GoogleFonts.hankenGrotesk().fontFamily`, derives `baseTextTheme = GoogleFonts.hankenGroteskTextTheme()` merged with `AppTypography` tokens (covering all 15 Material 3 slots), and configures `dialogTheme` and `snackBarTheme` with `AppTypography`.
- **Business Logic Preservation**: Confirmed — zero controller, state, validation, or routing logic touched.
- **API Call Preservation**: Confirmed — zero network, DTO, or repository code touched.
- **Static Analysis & Test Results**:
  - `flutter analyze`: **0 errors**, **0 warnings** (`156` pre-existing `package:flutter/material.dart` deprecation `info` notices across the repository).
  - `flutter test`: **40 / 40 tests passed** across `theme_test.dart`, `login_screen_test.dart`, `onboarding_screens_test.dart`, `parent_dashboard_screen_test.dart`, and `parent_my_child_screen_test.dart`.
- **Physical-Device Verification Status**: Verified on `RMX3370` (`d26ba934`, Android 13 / API 33) by user.
- **Related Git Commit Hash**: Committed locally *(see git log for Phase 2 & 3 UI commit)*.

### `UI-003` — Pre-Login Onboarding Font Standardization
- **Phase**: Phase 2 — Font & Typography Standardization
- **File**: [onboarding_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/onboarding_screen.dart) (`_OnboardingScreenState.build`, `_buildStepContent`, `_buildNextButton`)
- **What & Why**: Replaced all 4 `GoogleFonts.beVietnamPro(...)` calls with `GoogleFonts.hankenGrotesk(...)` while preserving exact font sizes, weights, colors, line heights, and letter spacing.
- **Business Logic & API Preservation**: Confirmed — slide navigation, `_onSkip`, and `_onNext` unchanged.

### `UI-004` through `UI-016` — Raw `TextStyle` Fallback Cleanup
- **Phase**: Phase 2 — Font & Typography Standardization
- **Files**: 13 screen/widget files listed in the Master Change Table above.
- **What & Why**: Replaced 44 raw `TextStyle(...)` declarations (which previously fell back to system `Roboto`) with `GoogleFonts.hankenGrotesk(...)` or `AppTypography.*.copyWith(...)`, preserving every color, font size, font weight, and line height. Preserved the single intentional `fontFamily: 'monospace'` on the Lead Reference ID pill in `DemoBookingDashboardScreen`.
- **Business Logic & API Preservation**: Confirmed — zero callbacks, validators, controllers, or API calls altered.

---

## Detailed Change Records (Phase 3 — Transparent Home-Matched AppBars)

### `UI-017` through `UI-045` — AppBar Transparency, Height (`59`), and Position Standardization
- **Phase**: Phase 3 — Global AppBar Audit & Standardization
- **Requirement**: Match `ParentDashboardScreen` (Home Screen) transparent AppBar (`SafeArea` -> `Column`, `height: 59`, `horizontal: 16` padding, no white fill, no blur, no shadow/border), while preserving all existing SVG icons, hamburger triggers, back buttons, and notification icons ([APPBAR_AUDIT_REPORT.md](file:///s:/CodeX/truelernapp_backend/qa_testing/reports/APPBAR_AUDIT_REPORT.md)).
- **Scope**: 29 files updated across three groups:
  1. **Solid white / frosted headers made transparent & sized (`UI-017`–`UI-030`)**: Removed `Colors.white`, frosted `BackdropFilter`, borders, and shadows; standardized to `height: 59` and `padding: const EdgeInsets.symmetric(horizontal: 16)`. Note: `SecurityPrivacySubAppBar` applies across all 6 Security & Privacy sub-screens (`ParentAccountPreferencesScreen`, `ParentCommunicationPreferencesScreen`, `ParentRecentSecurityActivityScreen`, `ParentDataPrivacyScreen`, `ParentPrivacyPolicyScreen`, `ParentTermsConditionsScreen`).
  2. **Floating `Stack`/`Positioned` headers converted to `Column` layout (`UI-031`–`UI-035`)**: Moved header out of `Positioned` overlay into `Column` above `Expanded` scroll content so scrolled cards never collide visually behind a transparent header, added the sky gradient background on `ParentNotificationsScreen`, and adjusted top scroll padding.
  3. **Already-transparent & Material `AppBar` screens aligned (`UI-036`–`UI-045`)**: Standardized `height: 59` (`toolbarHeight: 59`) and `horizontal: 16` spacing on existing custom headers, plus `backgroundColor: Colors.transparent`, `elevation: 0`, and `scrolledUnderElevation: 0` on `AttachmentViewerScreen` and `StripeCheckoutScreen`.
- **Intentionally Left Unchanged**:
  - `ParentDashboardScreen` (Home Screen reference).
  - `ParentProfileScreen` (dark `#0F172A` -> `#1E3A8A` hero header with white icons/title).
  - All SVG assets, notification bells, hamburger drawer triggers, and back navigation callbacks.
- **Business Logic & API Preservation**: Confirmed — zero navigation routes, API calls, Bloc/Cubit events, or data providers modified.
- **Combined Post-Phase-3 Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` info notices** (`156` pre-existing `package:flutter/material.dart` deprecation `info` notices across the repo).
  - `flutter test` (`*_test.dart` excluding `real_*` live integration tests): **603 tests passed**, **2 failed** — `phase1_real_auth_verification_test.dart` (live API session restore test) and `splash_screen_test.dart` (pre-existing expectation for `"Onboarding"` text on untouched `SplashScreen`).
- **Physical-Device Verification Status**: Verified on `RMX3370` (`d26ba934`, Android 13 / API 33) by user.
- **Related Git Commit Hash**: Committed locally *(see git log for Phase 2 & 3 UI commit)*.
