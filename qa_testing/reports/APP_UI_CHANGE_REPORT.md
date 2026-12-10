# TrueLern Flutter Application — UI & Navigation Change Report

> **Scope & Compliance**: This log tracks every approved UI/navigation code modification across phases. All business logic, authentication, API endpoints, request/response schemas, controllers, and state machines remain untouched.

---

## Summary Metrics

| Metric | Count |
|---|---|
| **Total Application Files Modified** | **46** *(across Phase 2, Phase 3, Phase 3B, and Phase 4 with overlaps; plus 6 test files)* |
| **Total Application Files Created** | **4** (`add_child_bottom_sheet.dart`, `child_enrollment_status_card.dart`, `glass_child_selector.dart`, `assets/images/truelern_typography.png`; plus 1 widget test file & QA reports under `qa_testing/reports/`) |
| **Total Approved Improvements** | **15** (`Phase 2 — Option 1`, `Phase 3 — Transparent Home-Matched AppBars`, `Phase 3B — Bottom-Tab AppBar Parity`, `Phase 4 — Unenrolled Status Cards, Demo Back Nav & Add Child Pill`, `Phase 4B — Unified Back Arrow & Assessments Header Cleanup`, `Phase 4C — iOS-Style Page Transitions`, `Phase 4D — Certificates AppBar & Home Wordmark`, `Phase 4D — Assessments Centered AppBar & Notification Bell`, `Phase 4D — Home Wordmark Optical Center Alignment`, `Phase 4D — Demo Booking Notification Bell`, `Phase 4D — Demo Slots Date Selector & See More`, `Phase 4D — Blue-Tinted iOS Glassmorphic Children Dropdown Selector`, `Phase 4D — Profile Tab Log Out (Cool Slate Gray) & iOS Confirmation Dialogs`, `Phase 4D — Delete Account Cancel Blank-Screen Fix`, `Phase 4D — Login Double-Box Fix, Separate Button Spinners & Google Retry Picker Fix`) |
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
| `UI-046` | Phase 3B | [parent_classes_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/parent_classes_screen.dart) | L5, L294-L351 | Replaced top-right placeholder Filter button (`Icons.tune_rounded`) with Home blue Notification bell (`Icons.notifications_none_rounded`, `#1E4ED8`) pushing `AppRoutePaths.notifications`; matched `padding: symmetric(h: 16, v: 8)` | Match Home bottom-tab AppBar icons, color, and position | Static checks + 31/31 tests passed; pending device check |
| `UI-047` | Phase 3B | [assignments_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/assignments_screen.dart) | L230-L276 | Switched top-right icon from `Icons.notifications_outlined` (`#191C1E`) to `Icons.notifications_none_rounded` (`#1E4ED8`); matched `padding: symmetric(h: 16, v: 8)` | Match Home Notification bell icon and `#1E4ED8` blue color | Static checks + 31/31 tests passed; pending device check |
| `UI-048` | Phase 3B | [parent_profile_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_profile_screen.dart) | L106-L192 | Wrapped hero top section in `SafeArea(bottom: false)`, standardized `height: 59`, `padding: symmetric(h: 16, v: 8)`, replaced custom `_HamburgerIcon` with white `IconButton(Icons.menu_rounded)`, and replaced top-right Edit badge with white `IconButton(Icons.notifications_none_rounded)` pushing `AppRoutePaths.notifications` (removed unused `_HamburgerIcon`/`_Line`) | Match Home/Classes/Assignments position, size, hamburger, and Notification icon (white on dark hero) | Static checks + 31/31 tests passed; pending device check |
| `UI-049` | Phase 3B | [parent_classes_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/classes/parent_classes_screen_test.dart) | L157-L160 | Updated top-right AppBar key assertion from `classes_filter_icon_button` to `classes_notifications_button` | Align widget test with approved notification icon replacement | 31/31 tests passed |
| `UI-050` | Phase 4 | [add_child_bottom_sheet.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/add_child_bottom_sheet.dart) | New file + [parent_my_child_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_my_child_screen.dart) | Extracted private `_AddChildBottomSheet` into shared `AddChildBottomSheet` + `showAddChildModal` helper | Reuse exact My Child add-child modal from Home Dashboard without duplicating logic | Static checks + 32/32 tests passed; pending device check |
| `UI-051` | Phase 4 | [child_selector_row.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/child_selector_row.dart) | L14-L56, L186-L246 | Added optional `onAddChild` callback and trailing `_AddChildPillItem` (`+` inside circle + `"Add child"`) | Let parents launch the Add Child flow directly from Home's child selector strip | Static checks + 32/32 tests passed; pending device check |
| `UI-052` | Phase 4 | [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) | `_buildTopAppBar` | Show `Icons.arrow_back_rounded` (`demo_dashboard_back_button`) popping cleanly when `Navigator.of(context).canPop()` is true; keep drawer hamburger on root cold-start | Fix Android/AppBar back navigation when entered from Home Dashboard | Static checks + 32/32 tests passed; pending device check |
| `UI-053` | Phase 4 | [child_enrollment_status_card.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/child_enrollment_status_card.dart) | New file | Created `ChildEnrollmentStatusCard` for Demo Pending, Waiting for Admin Enrollment, and Payment Pending stages | Replace misleading `"No live class today"` card for unenrolled children and route to the right action page | Static checks + 32/32 tests passed; pending device check |
| `UI-054` | Phase 4 | [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart) | `parentChildStatusProvider`, `ChildSelectorRow`, `_buildPrimaryDashboardCard`, `_pushAndRefresh` | Switched child-switch nav to `context.push` (`Option A`), added read-only `GET /api/parent/status` lookup for unenrolled children, wired `ChildEnrollmentStatusCard`, and passed `onAddChild` | Prevent Android back from exiting app, show actionable enrollment status card when back on Home, and support `"Add child"` pill | Static checks + 32/32 tests passed; pending device check |
| `UI-055` | Phase 4 | [dashboard_unenrolled_status_and_add_child_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/dashboard_unenrolled_status_and_add_child_test.dart) | New test file | Added 4 widget tests covering `"Add child"` pill + modal launch and `STATE_2` / `STATE_3` / `STATE_4` card rendering & `context.push` redirects | Verify new Phase 4 UI & navigation behaviors cleanly | 32/32 tests passed |
| `UI-056` | Phase 4B | 6 Circular Back-Button Screens (`CurrentProgram`, `ParentAssessments`, `AssessmentRunner`, `ClassPreview`, `DemoClassPreJoin`, `DemoClassWaiting`) | Top AppBar leading (plus removed right hamburger on `ParentAssessmentsScreen`) | Removed circular borders/shadows around back buttons and replaced icon with `Icons.arrow_back_ios_new` (`size: 20`, `#191C1E`); removed right-aligned drawer button on `ParentAssessmentsScreen` | Match Waiting for Admin clean chevron back arrow without circles and declutter Assessments header | Static checks + 91/91 tests passed; pending device check |
| `UI-057` | Phase 4B | 14 Stem/Rounded Back-Button Screens (`DemoBookingDashboard`, `ParentClasses`, `ClassDetails`, `TopicDetail`, `AssignmentSubmission`, `ParentMyChild`, `ParentNotifications`, `ParentInvoices`, `ParentInvoiceDetail`, `ParentAccountSettings`, `ParentAchievements`, `ParentSecurityPrivacy`, `ParentLoginDevices`, `ParentLoginMethods`) | Top AppBar leading | Replaced stem back SVGs and `Icons.arrow_back_rounded` with `Icons.arrow_back_ios_new` (`size: 20`, `#191C1E`) without adding back buttons where absent | Consistent back arrow icon across all sub-screens | Static checks + 91/91 tests passed; pending device check |
| `UI-058` | Phase 4C | [app_theme.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart) | L1, L34-L42 | Configured `PageTransitionsTheme` with `CupertinoPageTransitionsBuilder` across Android, iOS, and desktop platforms | Enable iOS horizontal slide transitions and swipe-back gestures across all pushed routes | Static checks + 41/41 tests passed; pending device check |
| `UI-059` | Phase 4C | [stripe_checkout_launcher.dart](file:///s:/CodeX/truelernapp_backend/lib/features/finance/presentation/services/stripe_checkout_launcher.dart) | L46-L54 | Set `fullscreenDialog: true` on `MaterialPageRoute` launching `StripeCheckoutScreen` | Present modal checkout sheet bottom-to-top (iOS sheet style) matching its `X` close action | Static checks + 41/41 tests passed; pending device check |
| `UI-060` | Phase 4C | [app_router.dart](file:///s:/CodeX/truelernapp_backend/lib/core/router/app_router.dart) | `_cupertinoPage` + 37 `GoRoute` `pageBuilder`s | Added `_cupertinoPage` helper returning `CupertinoPage<void>` for all flow and pushed `GoRoute`s (leaving `Splash` and the 4 `StatefulShellRoute` bottom tabs instant) | Bypass `go_router 18.0.1`'s `NoTransitionPage` fallback caused by `flutter/material.dart` vs `material_ui` `MaterialApp` mismatch so iOS slide + swipe-back actually run on device | Static checks + 56/56 tests passed; pending device check |
| `UI-061` | Phase 4D | [certificates_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/certificates/presentation/screens/certificates_screen.dart) | `_buildTopAppBar` (L195-L246) | Removed right-aligned hamburger button (`certificates_drawer_menu_button`) and replaced with Dashboard Notification bell (`Icons.notifications_none_rounded`, `#1E4ED8`) pushing `AppRoutePaths.notifications`; matched `Icons.arrow_back_ios_new` (`#191C1E`) and `padding: symmetric(h: 16, v: 8)` | Remove redundant right hamburger and align Certificates AppBar with Dashboard | Static checks + 14/14 tests passed; pending device check |
| `UI-062` | Phase 4D | [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart) + [truelern_typography.png](file:///s:/CodeX/truelernapp_backend/assets/images/truelern_typography.png) | `_buildTopAppBar` (L643-L649) | Cropped `TrueLern` wordmark (`956x207` transparent PNG) from `truelern_logo.png` and replaced `"Dashboard"` text in Home Screen AppBar with `Image.asset('assets/images/truelern_typography.png', height: 26)` | Feature cropped TrueLern brand typography in Home Screen header | Static checks + 23/23 tests passed; pending device check |
| `UI-063` | Phase 4D | [parent_assessments_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assessments/presentation/screens/parent_assessments_screen.dart) | `_buildTopAppBar` (L268-L324) | Matched `CertificatesScreen` header layout (`padding: symmetric(h: 16, v: 8)`, `mainAxisAlignment: spaceBetween`), centered `'Assessments'` title (`fontSize: 20`, `#191C1E`), and added right-side Notification bell (`Icons.notifications_none_rounded`, `#1E4ED8`) pushing `AppRoutePaths.notifications` | Align Assessments AppBar with Certificates and restore Notifications shortcut | Static checks + 19/19 tests passed; pending device check |
| `UI-064` | Phase 4D | [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart) | `_buildTopAppBar` (L643-L653) | Wrapped wordmark `Image.asset` in `Transform.translate(offset: const Offset(0, -3))` | Optically align lowercase-heavy `TrueLern` wordmark midline with left hamburger & right notification icons | Static checks + 23/23 tests passed; pending device check |
| `UI-065` | Phase 4D | [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) | `_buildTopAppBar` (L355-L365) | Replaced non-functional `demo_bell.svg` + hardcoded red dot (`onTap: () {}`) with Home blue Notification `IconButton` (`Icons.notifications_none_rounded`, `#1E4ED8`) pushing `AppRoutePaths.notifications` (kept `'Dashboard'` title intact) | Make Demo Booking AppBar notification button functional and consistent with Home | Static checks + 5/5 tests passed; pending device check |
| `UI-066` | Phase 4D | [classes_date_navigator.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/widgets/classes_date_navigator.dart) | Constructor, `_buildDates`, `padding` | Added optional `pastDays = 30` and `futureDays = 90` parameters and `pastDays == 0` initial offset/padding handling while keeping My Classes defaults untouched | Allow Demo Booking to reuse exact My Classes date strip starting strictly from today with no past dates | Static checks + 33/33 tests passed; pending device check |
| `UI-067` | Phase 4D | [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) + [demo_booking_dashboard_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/demo_booking_dashboard_screen_test.dart) | `_DemoBookingDashboardScreenState`, `_buildSlotsSection`, `_buildSelectedDateEmptyCard`, `_buildSlotsSeeMoreButton` | Added Today-onwards `ClassesDateNavigator(pastDays: 0)` using local timezone (`currentDeviceDateProvider`), UI filtering by selected date and `!isBefore(now)`, per-day empty card with next-available-date shortcut, and 3-slot threshold with inline `See More (N)` / `Show Less` toggle (Option 1) | Eliminate endless slot scrolling, honor local date/time cutoffs, and keep 6-7 daily slots manageable on mobile | Static checks + 33/33 tests passed; pending device check |
| `UI-068` | Phase 4D | [glass_child_selector.dart](file:///s:/CodeX/truelernapp_backend/lib/core/widgets/glass_child_selector.dart) + [classes_student_selector.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/widgets/classes_student_selector.dart) | New shared widget + `ClassesStudentSelector` | Created `GlassChildSelectorPill`, `showGlassChildPopoverMenu`, and `GlassChildOptionTile` with `#0037B1` / `#2563EB` frosted glass blur (`BackdropFilter`) and anchored iOS pull-down menu across My Classes, Assignments, Assessments, Certificates, Counselor & Learning Progress | Unify and modernize student switcher with blue-tinted iOS glassmorphic UI without altering selection logic | Static checks + 121/121 tests passed; pending device check |
| `UI-069` | Phase 4D | [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) + [parent_achievements_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_achievements_screen.dart) + [demo_request_status_and_dashboard_ui_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/demo_request_status_and_dashboard_ui_test.dart) | `_buildChildSelector`, `_showChildSelectionSheet`, `_buildChildTile` | Migrated Demo Booking child selector + sheet (preserving `Add Child` footer and all callbacks) and Achievements pill to blue-tinted `GlassChildSelectorPill` & `showGlassChildPopoverMenu`; aligned `AC 1`/`AC 8` fixture dates with `currentDeviceDateProvider` | Consistent blue-tinted iOS glassmorphic child selector across all screens | Static checks + 121/121 tests passed; pending device check |
| `UI-070` | Phase 4D | [parent_profile_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_profile_screen.dart) + [parent_identity_consistency_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/parent_identity_consistency_test.dart) | `_buildContentSurface`, `_buildSignOutRow`, `_showIosConfirmDialog` | Updated Profile `Log Out` row to Cool Slate Gray (`#F1F5F9` fill, `#E2E8F0` border, `#475569` icon/text/chevron) directly above `Delete Account` and added `CupertinoAlertDialog` confirmation (`Log Out of Your Account?` -> `Log Out` / `Cancel`) executing exact Hamburger Drawer `authController.logout()` + login redirect | Intuitive Log Out row visually distinct from menu items and Delete Account, with iOS safety confirmation | Static checks + 14/14 tests passed; pending device check |
| `UI-071` | Phase 4D | [parent_profile_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_profile_screen.dart) + [parent_identity_consistency_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/parent_identity_consistency_test.dart) | `_buildDeleteAccountRow`, `_showIosConfirmDialog` | Upgraded Delete Account dialog to matching iOS `CupertinoAlertDialog` and fixed `Cancel` / `Delete` blank-screen bug by popping `dialogContext` instead of outer `StatefulShellRoute` screen `context` | Matching iOS dialog across both actions and prevent popping Profile tab on dialog Cancel | Static checks + 14/14 tests passed; pending device check |
| `UI-072` | Phase 4D | [login_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart) + [login_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/auth/login_screen_test.dart) | Email & Password `InputDecoration` (L380-L545) | Set `filled: false`, `errorBorder: InputBorder.none`, and `focusedErrorBorder: InputBorder.none` inside Email and Password fields (Option 2) | Eliminate solid white inner box inherited from `AppTheme.inputDecorationTheme` inside `#F7F9FC` containers | Static checks + 42/42 auth tests passed; pending device check |
| `UI-073` | Phase 4D | [login_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart) + [login_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/auth/login_screen_test.dart) | `_isEmailSubmitting`, `_submitLogin`, CTA buttons | Separated `_isEmailSubmitting` from `_isGoogleSubmitting` while disabling both buttons via `isAnySubmitting` | Show loading spinner only inside the button tapped instead of spinning Continue with Google during email login | Static checks + 42/42 auth tests passed; pending device check |
| `UI-074` | Phase 4D *(Explicitly Approved Auth Fix)* | [auth_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_controller.dart) + [google_auth_controller_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/auth/google_auth_controller_test.dart) | `signInWithGoogle` `catch` block (L525-L530) | Called `await _googleSignInService.signOut()` on backend/auth failure in `signInWithGoogle()` (Option B) | Clear cached Play Services Google account when rejected so the account chooser re-opens cleanly on retry | Static checks + 42/42 auth tests passed; pending device check |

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
- **Related Git Commit Hash**: `8eeded2` (`8eeded29467a6878edd32127ad73cf0de2163b94`).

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
- **Related Git Commit Hash**: `8eeded2` (`8eeded29467a6878edd32127ad73cf0de2163b94`).

---

## Detailed Change Records (Phase 3B — Bottom-Tab AppBar Icon & Alignment Parity)

### `UI-046` through `UI-049` — Home / Classes / Assignments / Profile AppBar Parity (Option 1)
- **Phase**: Phase 3B — Bottom-Tab AppBar Polish
- **Requirement**: Match **Home** ([parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart#L454-L498)) left hamburger + right Notification bell placement, size (`height: 59`, `horizontal: 16`, `vertical: 8`), and color (`#1E4ED8` on light screens; `Colors.white` on Profile's dark hero header).
- **Files**:
  - [parent_classes_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/parent_classes_screen.dart)
  - [assignments_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/assignments_screen.dart)
  - [parent_profile_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_profile_screen.dart)
  - [parent_classes_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/classes/parent_classes_screen_test.dart)
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` info notices** (`156` pre-existing `package:flutter/material.dart` deprecation notices).
  - `flutter test` (`parent_dashboard_screen_test.dart`, `parent_classes_screen_test.dart`, `assignments_screen_test.dart`, `parent_identity_consistency_test.dart`): **31 / 31 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

---

## Detailed Change Records (Phase 4 — Unenrolled Child Status Cards, Demo Back Navigation & `"Add child"` Pill)

### `UI-050` through `UI-055` — Child Selector `"Add child"` Pill, Push Back Navigation & Status Cards (Option A)
- **Phase**: Phase 4 — Custom UI Polishing & Basic Navigation Improvements
- **Approved Requirements**:
  - Replace hamburger with Back arrow when navigating into Demo Booking from Home Dashboard (`context.push` instead of `context.go`), so Android Back & AppBar Back return to Home cleanly.
  - Fetch read-only `GET /api/parent/status?studentId={id}` when an active child has `enrolledBatches.isEmpty` and `upcomingClass == null`, rendering `ChildEnrollmentStatusCard` (`Take Free Demo Session`, `Waiting for Admin Enrollment`, or `Enrollment Approved — Complete Payment`) instead of `"No live class today"`.
  - Append an `"Add child"` pill at the end of `ChildSelectorRow` opening the shared `AddChildBottomSheet`.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` info notices** (`159` pre-existing `package:flutter/material.dart` deprecation notices across repo).
  - `flutter test` (`dashboard_unenrolled_status_and_add_child_test.dart`, `parent_dashboard_screen_test.dart`, `parent_my_child_screen_test.dart`, `demo_booking_dashboard_screen_test.dart`): **32 / 32 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

---

## Detailed Change Records (Phase 4B — Unified Back Navigation Icon & Assessments Header Cleanup)

### `UI-056` & `UI-057` — Unified `Icons.arrow_back_ios_new` Across 20 Back-Button Screens (Option 1)
- **Phase**: Phase 4B — Back Arrow Standardization
- **Requirement**: Match `DemoWaitingForAdminScreen` (`Icons.arrow_back_ios_new`, `size: 20`, `#191C1E`, no circular border) across all 20 screens that already have back navigation (skipping Onboarding inside-card steps and screens without back arrows), and remove the right-aligned hamburger button on `ParentAssessmentsScreen`.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` info notices** (`159` pre-existing `package:flutter/material.dart` deprecation notices).
  - `flutter test` (12 suites covering `assessments`, `classes`, `topic_detail`, `invoices`, `my_child`, `demo_booking_dashboard`, `notifications`, `login_methods`, `security_features`, `dashboard_unenrolled_status_and_add_child`): **91 / 91 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

---

## Detailed Change Records (Phase 4C — iOS-Style Page Transitions)

### `UI-058` through `UI-060` — Cupertino Horizontal Slide + Modal Sheet Checkout (`CupertinoPage` + `AppTheme`)
- **Phase**: Phase 4C — Visual Transition Polish
- **Requirement**: Apply iOS-style slide transitions globally across pushed routes (`CupertinoPage` via `_cupertinoPage` in `app_router.dart` + `CupertinoPageTransitionsBuilder` in `app_theme.dart`) plus bottom-to-top sheet presentation (`fullscreenDialog: true`) for `StripeCheckoutScreen`, with zero logic or navigation behavior changes.
- **Files**:
  - [app_theme.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart)
  - [stripe_checkout_launcher.dart](file:///s:/CodeX/truelernapp_backend/lib/features/finance/presentation/services/stripe_checkout_launcher.dart)
  - [app_router.dart](file:///s:/CodeX/truelernapp_backend/lib/core/router/app_router.dart)
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
  - `flutter test` (`router_test.dart`, `cold_start_app_lifecycle_test.dart`, `progress_to_classes_navigation_test.dart`, `topic_detail_navigation_test.dart`, `topic_detail_navigation_key_regression_test.dart`, `invoices_navigation_test.dart`, `dashboard_unenrolled_status_and_add_child_test.dart`, `hamburger_drawer_navigation_test.dart`, `parent_security_privacy_sub_screens_test.dart`, `stripe_checkout_integration_test.dart`): **56 / 56 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

---

## Detailed Change Records (Phase 4D — Certificates AppBar Cleanup)

### `UI-061` — Certificates Right Hamburger Replaced With Dashboard Notification Bell
- **Phase**: Phase 4D — Certificates AppBar Polish
- **File**: [certificates_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/certificates/presentation/screens/certificates_screen.dart#L195-L246)
- **What Changed**: Replaced right-aligned `certificates_drawer_menu_button` (`Icons.menu_rounded`) with `certificates_notifications_button` (`Icons.notifications_none_rounded`, `#1E4ED8`) pushing `AppRoutePaths.notifications`, normalized left back icon to `Icons.arrow_back_ios_new` (`#191C1E`, `size: 20`), and matched `padding: symmetric(horizontal: 16, vertical: 8)`.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
  - `flutter test test/features/certificates/certificates_test.dart`: **14 / 14 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-062` — Home Screen `"Dashboard"` Title Replaced With Cropped `TrueLern` Wordmark
- **Phase**: Phase 4D — Home AppBar Brand Typography
- **Files**:
  - [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart#L643-L649)
  - [truelern_typography.png](file:///s:/CodeX/truelernapp_backend/assets/images/truelern_typography.png) (`956 x 207` transparent PNG cropped from [truelern_logo.png](file:///s:/CodeX/truelernapp_backend/assets/images/truelern_logo.png))
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
  - `flutter test` (`parent_dashboard_screen_test.dart`, `dashboard_unenrolled_status_and_add_child_test.dart`, `parent_identity_consistency_test.dart`): **23 / 23 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-063` — Assessments AppBar Centered Title & Notification Bell (Option 1)
- **Phase**: Phase 4D — Assessments AppBar Parity
- **File**: [parent_assessments_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assessments/presentation/screens/parent_assessments_screen.dart#L268-L324)
- **What Changed**: Updated `ParentAssessmentsScreen._buildTopAppBar` to use `padding: symmetric(horizontal: 16, vertical: 8)` and `Row(mainAxisAlignment: MainAxisAlignment.spaceBetween)` matching `CertificatesScreen`, centered `'Assessments'` (`fontSize: 20`, `FontWeight.w700`, `Color(0xFF191C1E)`), and added the right-side Notification `IconButton` (`Key('assessments_notifications_button')`, `Icons.notifications_none_rounded`, `#1E4ED8`) pushing `AppRoutePaths.notifications`, while preserving left-side `Navigator.canPop` back/drawer behavior.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
  - `flutter test test/features/assessments/assessments_test.dart`: **19 / 19 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-064` — Home Wordmark Optical Vertical Alignment (Option 1)
- **Phase**: Phase 4D — Home AppBar Brand Typography
- **File**: [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart#L643-L653)
- **What Changed**: Wrapped `Image.asset('assets/images/truelern_typography.png', height: 26)` in `Transform.translate(offset: const Offset(0, -3))` so the optical midline of `"TrueLern"` (whose visual mass sits lower due to tight cropping and 6/8 lowercase non-descender letters) aligns cleanly with the horizontal midline of the hamburger and notification icons.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
  - `flutter test` (`parent_dashboard_screen_test.dart`, `dashboard_unenrolled_status_and_add_child_test.dart`, `parent_identity_consistency_test.dart`): **23 / 23 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-065` — Demo Booking AppBar Notification Button Matched to Home
- **Phase**: Phase 4D — Demo Booking AppBar Polish
- **File**: [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart#L355-L365)
- **What Changed**: Replaced the non-functional `InkWell(onTap: () {})` + `demo_bell.svg` + hardcoded red badge in `DemoBookingDashboardScreen._buildTopAppBar` with `IconButton(key: const Key('demo_dashboard_notifications_button'), icon: const Icon(Icons.notifications_none_rounded, color: Color(0xFF1E4ED8), size: 24), onPressed: () => context.push(AppRoutePaths.notifications), tooltip: 'Notifications')`. Kept `'Dashboard'` title and all existing demo logic unchanged as requested.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-066` & `UI-067` — Demo Slots Date Selector & `"See more"` Inline Toggle (Option 1)
- **Phase**: Phase 4D — Demo Slots UX & Filtering
- **Files**:
  - [classes_date_navigator.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/widgets/classes_date_navigator.dart)
  - [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart)
  - [demo_booking_dashboard_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/demo_booking_dashboard_screen_test.dart)
- **What Changed**:
  - Added optional `pastDays` (default `30`) and `futureDays` (default `90`) parameters to `ClassesDateNavigator` so My Classes remains unchanged while Demo Booking passes `pastDays: 0`.
  - Wired `_selectedDate` (initialized & clamped to local `currentDeviceDateProvider` today with `WidgetsBindingObserver` midnight-resume guard) and `ClassesDateNavigator(pastDays: 0)` below `"Next Available Slots"`.
  - Filtered displayed slots in UI only by `slot.startDateTime.toLocal()` matching `_selectedDate` and `!isBefore(now)` (leaving `DemoSlotsController`, `GET /parent/demo/availability`, and `bookSlot(...)` untouched).
  - Added `_buildSelectedDateEmptyCard` (when Today/selected day has 0 slots while future dates do, with `"View <NextDate> Slots"` shortcut) and capped initial visible cards per day at **3** with inline `See More (N)` / `Show Less` toggle when `daySlots.length > 3`.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`161` pre-existing SDK deprecation notices).
  - `flutter test` (`demo_booking_dashboard_screen_test.dart`, `classes_date_navigator_test.dart`, `parent_classes_screen_test.dart`, `scr13_calendar_date_behavior_test.dart`, `upcoming_classes_schedule_regression_test.dart`): **33 / 33 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-068` & `UI-069` — Blue-Tinted iOS Glassmorphic Children Dropdown Selector (Option 1)
- **Phase**: Phase 4D — Children Dropdown Selector Glassmorphic Redesign
- **Files**:
  - [glass_child_selector.dart](file:///s:/CodeX/truelernapp_backend/lib/core/widgets/glass_child_selector.dart) *(new)*
  - [classes_student_selector.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/widgets/classes_student_selector.dart)
  - [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart#L814-L930)
  - [parent_achievements_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_achievements_screen.dart#L198-L202)
  - [demo_request_status_and_dashboard_ui_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/demo_request_status_and_dashboard_ui_test.dart)
- **What Changed**:
  - Built shared `GlassChildSelectorPill` (`BackdropFilter(sigmaX: 18, sigmaY: 18)`, translucent `#0037B1` -> `#2563EB` glass gradient, white specular border, subtle ambient blue shadow) and `showGlassChildPopoverMenu` + `GlassChildOptionTile` (anchored iOS pull-down popover `336dp`–`344dp` wide with `sigma: 28` icy blue-tinted frosted glass gradient, blurred dimmed backdrop, `40x40` avatars, glossy active selection tint, and scale+fade transition).
  - Applied across `ClassesStudentSelector` (My Classes, Assignments, Assessments, Certificates, Counselor, Learning Progress), `DemoBookingDashboardScreen` (preserving `Add Child` footer and all switching callbacks), and `ParentAchievementsScreen` pill.
- **Verification Results**:
  - `flutter analyze`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`162` pre-existing SDK deprecation notices).
  - `flutter test` across 13 suites (`parent_classes_screen_test.dart`, `scr13_calendar_date_behavior_test.dart`, `assignments_screen_test.dart`, `assessments_test.dart`, `certificates_test.dart`, `counselor_test.dart`, `learning_progress_screen_test.dart`, `demo_booking_dashboard_screen_test.dart`, `dashboard_join_demo_flow_test.dart`, `demo_request_status_and_dashboard_ui_test.dart`, `demo_booking_flow_integration_test.dart`, `demo_session_eligibility_test.dart`, `progress_to_classes_navigation_test.dart`): **121 / 121 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-070` & `UI-071` — Cool Slate Gray `Log Out`, Matching iOS Dialogs & Delete Account Cancel Fix (Option 1)
- **Phase**: Phase 4D — Profile Tab Log Out, iOS Dialogs & Cancel Bug Fix
- **Files**:
  - [parent_profile_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_profile_screen.dart#L480-L600)
  - [parent_identity_consistency_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/dashboard/parent_identity_consistency_test.dart)
- **What Changed**:
  - Styled `_buildSignOutRow` (`Key('profile_sign_out_button')`) with Cool Slate Gray (`#F1F5F9` background fill, `#E2E8F0` border, `#475569` logout icon, `'Log Out'` label, and chevron) directly above `Delete Account`.
  - Extracted shared `_showIosConfirmDialog` using `showCupertinoDialog` + `CupertinoAlertDialog` + `CupertinoDialogAction` (Hanken Grotesk typography) for both `Log Out of Your Account?` and `Delete Account`, preserving exact `authController.logout()` -> login redirect on confirm and existing Delete button behavior.
  - Fixed the `Delete Account -> Cancel` blank-screen bug where `Navigator.of(context).pop()` previously popped the outer `StatefulShellRoute` Profile tab instead of the root-navigator dialog; both `Cancel` and confirm actions now pop `dialogContext`.
- **Verification Results**:
  - `flutter analyze --no-pub`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`164` pre-existing SDK deprecation notices).
  - `flutter test` (`parent_identity_consistency_test.dart`, `hamburger_drawer_navigation_test.dart`): **14 / 14 tests passed** (including `StatefulShellRoute` Cancel non-blank regression test).
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).

### `UI-072`, `UI-073` & `UI-074` — Login Double-Box Fix, Separate Spinners & Google Picker Reset on Error
- **Phase**: Phase 4D — Login Screen Polish & Approved Google Retry Fix
- **Files**:
  - [login_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart)
  - [auth_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_controller.dart#L525-L530)
  - [login_screen_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/auth/login_screen_test.dart)
  - [google_auth_controller_test.dart](file:///s:/CodeX/truelernapp_backend/test/features/auth/google_auth_controller_test.dart)
- **What Changed**:
  - **Double-box fix (Option 2)**: Kept the outer `#F7F9FC` containers in `LoginScreen` and set `filled: false`, `errorBorder: InputBorder.none`, and `focusedErrorBorder: InputBorder.none` on both Email and Password `InputDecoration`s so the global `AppTheme` white fill no longer paints a white box inside them.
  - **Independent button spinners**: Added `_isEmailSubmitting` in `_LoginScreenState` so tapping **Continue** spins only **Continue** (while `isAnySubmitting` keeps **Continue with Google** disabled cleanly) and tapping **Continue with Google** spins only **Continue with Google**.
  - **Google account chooser recovery (Option B — explicitly approved)**: Added `await _googleSignInService.signOut();` inside `AuthController.signInWithGoogle()`'s `catch` block so an unregistered/rejected Google account clears Play Services' cached selection and lets users pick a different Gmail on the next attempt.
- **Verification Results**:
  - `flutter analyze --no-pub`: **0 errors**, **0 warnings**, **0 non-`material.dart` / non-`cupertino.dart` info notices** (`164` pre-existing SDK deprecation notices).
  - `flutter test` (`login_screen_test.dart`, `google_auth_controller_test.dart`, `auth_controller_test.dart`, `cross_account_isolation_test.dart`): **42 / 42 tests passed**.
- **Physical-Device Verification Status**: Pending verification on `RMX3370` (`d26ba934`, Android 13 / API 33).
- **Related Git Commit Hash**: Pending (awaiting device verification).
