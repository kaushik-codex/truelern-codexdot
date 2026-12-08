# TrueLern Flutter Application — Phase 2 Font & Typography Audit Report

> **Zero-Modification Compliance**: This report is a read-only audit of all font declarations, theme typography, `GoogleFonts` usages, and widget-level `TextStyle` definitions across `lib/` and `pubspec.yaml`. **No source code, `pubspec.yaml`, or asset files were modified.**

---

## 1. Executive Summary

- **Primary Font Family**: **Hanken Grotesk** (`GoogleFonts.hankenGrotesk`), matching the original Figma design specification.
- **Secondary Font Families Found**:
  1. **Be Vietnam Pro** (`GoogleFonts.beVietnamPro`) — used in [onboarding_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/onboarding_screen.dart) (all 4 text styles) and in `AppTypography.inputLabel`, `inputText`, and `inputHint` ([app_typography.dart#L115-L131](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_typography.dart#L115-L131)), which `AppTheme.lightTheme` wires into `InputDecorationTheme`.
  2. **System Default (`Roboto` on Android)** — triggered wherever `ThemeData.fontFamily` is unset and widgets use raw `TextStyle(...)` (45 occurrences across 13 files), unstyled `Text(...)` inside dialogs/snackbars/dropdowns, or omitted Material 3 `TextTheme` slots (`displaySmall`, `headlineLarge`, `headlineMedium`, `headlineSmall`).
  3. **`monospace`** — 1 explicit occurrence in [demo_booking_dashboard_screen.dart#L2005](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart#L2005) for displaying a Lead Reference ID.
- **Font Source**: **Runtime CDN fetching** via `google_fonts: ^8.2.1` ([pubspec.yaml#L39](file:///s:/CodeX/truelernapp_backend/pubspec.yaml#L39)). There are **no local `.ttf`/`.otf` font assets** bundled in `assets/` and **no `fonts:` declaration** in `pubspec.yaml`.
- **Consistency Verdict**: **Moderately Consistent in Intent, Fragmented in Implementation**. Most screens display Hanken Grotesk via **784 inline `GoogleFonts.hankenGrotesk(...)` calls**, bypassing the centralized `AppTypography` class (which is only used in `AppTheme` and a subset of Dashboard/Classes/Auth files).

---

## 2. Font Configuration & Asset Audit

### A. `pubspec.yaml` & Local Font Assets

- **File**: [pubspec.yaml](file:///s:/CodeX/truelernapp_backend/pubspec.yaml#L65-L99)
- **Bundled `fonts:` section**: **None** (commented out template only).
- **Font asset files in `assets/` or `android/`**: **None** (0 `.ttf` / `.otf` files).
- **Package dependency**: `google_fonts: ^8.2.1` ([pubspec.yaml#L39](file:///s:/CodeX/truelernapp_backend/pubspec.yaml#L39)).
- **Implications**:
  - On first launch on a physical Android device without cached fonts or on an offline/restricted network, `GoogleFonts` cannot download `Hanken Grotesk` and silently falls back to Android's system font (**Roboto**).
  - In Flutter widget tests where `GoogleFonts.config.allowRuntimeFetching = false` is set (observed in 15 test files), missing local font assets trigger font-loading warnings.

### B. Global Theme & `TextTheme` Configuration

- **Files**: [app_theme.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart), [app_typography.dart](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_typography.dart), [app.dart](file:///s:/CodeX/truelernapp_backend/lib/app.dart)
- **`ThemeData.fontFamily`**: **Not set** in `AppTheme.lightTheme`.
- **`TextTheme` slots configured** ([app_theme.dart#L104-L116](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart#L104-L116)):
  - **Configured (11 slots)**: `displayLarge`, `displayMedium`, `titleLarge`, `titleMedium`, `titleSmall`, `bodyLarge`, `bodyMedium`, `bodySmall`, `labelLarge`, `labelMedium`, `labelSmall` (all using `GoogleFonts.hankenGrotesk`).
  - **Missing / Unconfigured (4 Material 3 slots)**: `displaySmall`, `headlineLarge`, `headlineMedium`, `headlineSmall`. Material components such as `AlertDialog.title` (which defaults to `headlineSmall`) and `DatePicker` inherit Flutter's default **Roboto** instead of Hanken Grotesk.
- **`InputDecorationTheme`** ([app_theme.dart#L73-L81](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart#L73-L81)):
  - `hintStyle` -> `AppTypography.inputHint` (**Be Vietnam Pro**, 15px, `w400`)
  - `labelStyle` -> `AppTypography.inputLabel` (**Be Vietnam Pro**, 15px, `w500`)
  - Any `TextField` / `TextFormField` that omits an explicit `style:` or `hintStyle:` inherits **Be Vietnam Pro** for hints/labels and **Roboto** for typed text (since `AppTheme` does not set a global `fontFamily`).
- **`AppBarTheme`** ([app_theme.dart#L30-L37](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart#L30-L37)):
  - `titleTextStyle: AppTypography.titleLarge` (`21.5px`, `w700`, `Hanken Grotesk`).
- **`BottomNavigationBarThemeData`** ([app_theme.dart#L117-L124](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_theme.dart#L117-L124)):
  - Uses `AppTypography.labelMedium` (`13.0px`, `w600`/`w500`), though `ParentShellScreen` renders a custom bottom bar row with inline `GoogleFonts.hankenGrotesk(fontSize: 14)` instead.
- **Unconfigured Component Themes**: `dialogTheme`, `snackBarTheme`, `textButtonTheme`, `listTileTheme` are not configured in `AppTheme`, so plain `Text(...)` children inside `AlertDialog`, `SnackBar`, `TextButton`, and `DropdownMenuItem` default to **Roboto**.

### C. Font Weights & Sizing Inventory

Across `lib/`, the following `FontWeight` values are used:

| `FontWeight` | Count in `lib/` | Status with Hanken Grotesk |
|---|---|---|
| `FontWeight.w600` (SemiBold) | 272 | Supported by Google Fonts Hanken Grotesk |
| `FontWeight.w700` (Bold) | 229 | Supported by Google Fonts Hanken Grotesk |
| `FontWeight.w500` (Medium) | 160 | Supported by Google Fonts Hanken Grotesk |
| `FontWeight.w400` (Regular) | 94 | Supported by Google Fonts Hanken Grotesk |
| `FontWeight.w800` (ExtraBold) | 12 | Supported by Google Fonts Hanken Grotesk |
| `FontWeight.bold` (alias `w700`) | 9 | Mostly inside raw `TextStyle(...)` (renders in Roboto!) |
| `FontWeight.normal` (alias `w400`) | 5 | Used in raw `TextStyle(...)` or `GoogleFonts` |

> **Missing Weights**: If `Hanken Grotesk` is later bundled locally as static `.ttf` files instead of a variable font, **all 5 weights (`400`, `500`, `600`, `700`, `800`)** must be included (or `w800` consolidated to `w700` if desired). Currently, because `pubspec.yaml` bundles 0 font files, **every weight depends on runtime download**.

---

## 3. Identified Typography Inconsistencies & Problems

### 1. Secondary Font Leak (`Be Vietnam Pro` Instead of `Hanken Grotesk`)
- **Pre-Login Carousel (`OnboardingScreen`)**: [onboarding_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/onboarding_screen.dart) uses `GoogleFonts.beVietnamPro` exclusively (4 occurrences: Skip button, Title, Description, Next/Get Started button) instead of `Hanken Grotesk`.
- **`AppTypography` Input Tokens**: `AppTypography.inputLabel`, `inputText`, and `inputHint` ([app_typography.dart#L115-L131](file:///s:/CodeX/truelernapp_backend/lib/core/theme/app_typography.dart#L115-L131)) still use `GoogleFonts.beVietnamPro`, causing form inputs across screens that rely on `AppTheme.inputDecorationTheme` to mix `Be Vietnam Pro` with `Hanken Grotesk`.

### 2. Fallback to Android System Font (`Roboto`) via Raw `TextStyle(...)`
45 raw `TextStyle(...)` declarations across 13 files omit `GoogleFonts` and `AppTypography` (and because `ThemeData.fontFamily` is unset, they render in **Roboto**):
- [demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart) — **14** raw `TextStyle`s (loading cards, status badges `LIVE NOW` / `SCHEDULED` / `PENDING`, and `AlertDialog` title/body/buttons; plus 1 `fontFamily: 'monospace'`).
- [parent_my_child_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_my_child_screen.dart) — **12** raw `TextStyle`s (loading text, error text, `ACTIVE` badge, Add Child bottom sheet form title, input hints, DOB selector, Cancel/Add Child buttons).
- [class_preview_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_preview_screen.dart) — **6** raw `TextStyle`s (camera/mic permission overlay and button text).
- [classes_student_selector.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/widgets/classes_student_selector.dart) — **2** raw `TextStyle`s.
- [child_selector_row.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/child_selector_row.dart#L177) — **1** raw `TextStyle` (child avatar initial).
- [parent_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart#L367) — **1** raw `TextStyle` (`Retry` button).
- [login_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart#L193) — **1** raw `TextStyle` (Google sign-in error `SnackBar`).
- [class_details_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/class_details_screen.dart#L300) — **1** raw `TextStyle`.
- [joining_class_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/joining_class_screen.dart#L537) — **1** raw `TextStyle`.
- [attachment_viewer_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/assignments/presentation/screens/attachment_viewer_screen.dart#L728) — **1** raw `TextStyle`.
- [parent_data_privacy_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_data_privacy_screen.dart#L289), [parent_privacy_policy_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_privacy_policy_screen.dart#L239), [parent_terms_conditions_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_terms_conditions_screen.dart#L224) — **1** raw `TextStyle` each.

### 3. Bypassing `AppTypography` via 784 Inline `GoogleFonts.hankenGrotesk(...)` Calls
- Out of **50** screen files (`*_screen.dart`), **44** call `GoogleFonts.hankenGrotesk(...)` directly inline instead of using `AppTypography` or `Theme.of(context).textTheme`.
- Only **6** screens primarily use `AppTypography` (`LoginScreen`, `ParentDashboardScreen`, `ParentClassesScreen`, `ClassDetailsScreen`, `ClassPreviewScreen`, plus partial `AppTypography` usage in 5 Security/Privacy screens).
- Because `GoogleFonts.hankenGrotesk(...)` is repeated inline everywhere, font sizes, weights, and line heights have drifted across screens.

### 4. Inconsistent Font Sizes & Line-Height Ratios
- **Inconsistent Screen / AppBar Titles**:
  - `25.5px`, `w700`: `ParentDashboardScreen`, `ParentProfileScreen`, `ParentInvoicesScreen`, `ParentInvoiceDetailScreen`, `DemoBookingDashboardScreen`, etc.
  - `21.5px`, `w700`: `AppTypography.titleLarge` (used in `AppBarTheme` and `ParentClassesScreen`).
  - `18.0px`, `w700`: `DemoClassWaitingScreen`, `DemoClassPreJoinScreen`, `DemoWaitingForAdminScreen`.
- **Fractional Font Sizes with Mismatched `height` Ratios**:
  - Many screens have bumped sizes like `25.5` with `height: 32 / 24`, `21.5` with `height: 28 / 20`, `17.0` with `height: 24 / 16`, `15.0` with `height: 20 / 14`, `13.0` with `height: 16 / 12`, and `11.5` with `height: 16 / 11`.
  - These fractional sizes (`25.5`, `21.5`, `11.5`) appear alongside standard integer sizes (`24.0`, `22.0`, `20.0`, `16.0`, `14.0`, `12.0`, `11.0`) across different screens.

---

## 4. Screen-by-Screen Typography Summary

| Screen File | Primary Font Applied | Secondary / Fallback Fonts | `AppTypography` Calls | Inline `GoogleFonts` Calls | Raw `TextStyle` Calls | Assessment |
|---|---|---|---|---|---|---|
| `splash_screen.dart` | Hanken Grotesk | — | 0 | 1 (`hankenGrotesk`) | 0 | Consistent (inline) |
| `onboarding_screen.dart` | **Be Vietnam Pro** | — | 0 | **4 (`beVietnamPro`)** | 0 | **Wrong font family** |
| `login_screen.dart` | Hanken Grotesk | Roboto (`SnackBar`) | 12 | 0 | 1 | Mostly consistent; raw `SnackBar` style |
| `password_setup_screen.dart` | Hanken Grotesk | — | 0 | 12 | 0 | Consistent (inline) |
| `onboarding_child_screen.dart` | Hanken Grotesk | — | 0 | 13 | 0 | Consistent (inline) |
| `onboarding_interests_screen.dart` | Hanken Grotesk | — | 0 | 13 | 0 | Consistent (inline) |
| `onboarding_account_screen.dart` | Hanken Grotesk | — | 0 | 9 | 0 | Consistent (inline) |
| `onboarding_location_screen.dart` | Hanken Grotesk | — | 0 | 11 | 0 | Consistent (inline) |
| `parent_shell_screen.dart` | Hanken Grotesk | — | 0 | 1 | 0 | Consistent (inline) |
| `parent_dashboard_screen.dart` | Hanken Grotesk | Roboto (`Retry`) | 3 | 0 | 1 | Uses `AppTypography`; 1 raw `TextStyle` |
| `demo_booking_dashboard_screen.dart` | Hanken Grotesk | Roboto (14) + `monospace` (1) | 0 | 37 | **14** | **Mixed fonts in dialogs/badges/loaders** |
| `demo_session_booked_screen.dart` | Hanken Grotesk | — | 0 | 15 | 0 | Consistent (inline) |
| `demo_class_waiting_screen.dart` | Hanken Grotesk | — | 0 | 13 | 0 | Consistent (inline) |
| `demo_class_pre_join_screen.dart` | Hanken Grotesk | — | 0 | 23 | 0 | Consistent (inline) |
| `demo_waiting_for_admin_screen.dart` | Hanken Grotesk | — | 0 | 12 | 0 | Consistent (inline) |
| `parent_my_child_screen.dart` | Hanken Grotesk | Roboto (12) | 0 | 29 | **12** | **Mixed fonts in sheet/badges/errors** |
| `parent_profile_screen.dart` | Hanken Grotesk | — | 0 | 6 | 0 | Consistent (inline) |
| `parent_invoices_screen.dart` | Hanken Grotesk | — | 0 | 18 | 0 | Consistent (inline) |
| `parent_invoice_detail_screen.dart` | Hanken Grotesk | — | 0 | 25 | 0 | Consistent (inline) |
| `parent_payment_successful_screen.dart` | Hanken Grotesk | — | 0 | 6 | 0 | Consistent (inline) |
| `stripe_checkout_screen.dart` | Hanken Grotesk | — | 0 | 2 | 0 | Consistent (inline) |
| `parent_classes_screen.dart` | Hanken Grotesk | — | 3 | 0 | 0 | Consistent (`AppTypography`) |
| `class_details_screen.dart` | Hanken Grotesk | Roboto (1) | 24 | 0 | 1 | Mostly `AppTypography`; 1 raw `TextStyle` |
| `class_preview_screen.dart` | Hanken Grotesk | Roboto (6) | 13 | 0 | **6** | **Mixed fonts in camera overlay** |
| `joining_class_screen.dart` | Hanken Grotesk | Roboto (1) | 0 | 5 | 1 | Mostly inline; 1 raw `TextStyle` |
| `live_classroom_screen.dart` | Hanken Grotesk | — | 0 | 7 | 0 | Consistent (inline) |
| `class_summary_screen.dart` | Hanken Grotesk | — | 0 | 18 | 0 | Consistent (inline) |
| `current_program_screen.dart` | Hanken Grotesk | — | 0 | 25 | 0 | Consistent (inline) |
| `topic_detail_screen.dart` | Hanken Grotesk | — | 0 | 25 | 0 | Consistent (inline) |
| `assignments_screen.dart` | Hanken Grotesk | — | 0 | 7 | 0 | Consistent (inline) |
| `assignment_submission_screen.dart` | Hanken Grotesk | — | 0 | 35 | 0 | Consistent (inline) |
| `assignment_submitted_screen.dart` | Hanken Grotesk | — | 0 | 16 | 0 | Consistent (inline) |
| `attachment_viewer_screen.dart` | Hanken Grotesk | Roboto (1) | 0 | 13 | 1 | Mostly inline; 1 raw `TextStyle` |
| `parent_assessments_screen.dart` | Hanken Grotesk | — | 0 | 9 | 0 | Consistent (inline) |
| `assessment_runner_screen.dart` | Hanken Grotesk | — | 0 | 43 | 0 | Consistent (inline) |
| `parent_learning_progress_screen.dart` | Hanken Grotesk | — | 0 | 14 | 0 | Consistent (inline) |
| `parent_achievements_screen.dart` | Hanken Grotesk | — | 0 | 12 | 0 | Consistent (inline) |
| `certificates_screen.dart` | Hanken Grotesk | — | 0 | 20 | 0 | Consistent (inline) |
| `counselor_screen.dart` | Hanken Grotesk | — | 0 | 66 | 0 | Consistent (inline) |
| `parent_messages_screen.dart` | Hanken Grotesk | — | 0 | 16 | 0 | Consistent (inline) |
| `parent_notifications_screen.dart` | Hanken Grotesk | — | 0 | 24 | 0 | Consistent (inline) |
| `parent_account_settings_screen.dart` | Hanken Grotesk | — | 0 | 19 | 0 | Consistent (inline) |
| `parent_security_privacy_screen.dart` | Hanken Grotesk | — | 0 | 6 | 0 | Consistent (inline) |
| `parent_login_methods_screen.dart` | Hanken Grotesk | — | 0 | 7 | 0 | Consistent (inline) |
| `parent_login_devices_screen.dart` | Hanken Grotesk | — | 0 | 19 | 0 | Consistent (inline) |
| `parent_recent_security_activity_screen.dart` | Hanken Grotesk | — | 1 | 8 | 0 | Consistent (inline + `AppTypography`) |
| `parent_personal_info_screen.dart` | Hanken Grotesk | — | 1 | 9 | 0 | Consistent (inline + `AppTypography`) |
| `parent_privacy_preferences_screen.dart` | Hanken Grotesk | — | 1 | 8 | 0 | Consistent (inline + `AppTypography`) |
| `parent_communication_preferences_screen.dart` | Hanken Grotesk | — | 1 | 7 | 0 | Consistent (inline + `AppTypography`) |
| `parent_data_privacy_screen.dart` | Hanken Grotesk | Roboto (1) | 1 | 12 | 1 | Mostly consistent; 1 raw `TextStyle` |
| `parent_privacy_policy_screen.dart` | Hanken Grotesk | Roboto (1) | 1 | 5 | 1 | Mostly consistent; 1 raw `TextStyle` |
| `parent_terms_conditions_screen.dart` | Hanken Grotesk | Roboto (1) | 1 | 5 | 1 | Mostly consistent; 1 raw `TextStyle` |

*(Plus shared widgets in `lib/features/*/presentation/widgets/`: `parent_hamburger_drawer.dart`, `demo_booking_confirmation_popup.dart`, `demo_booking_confirmed_popup.dart`, `assignment_card.dart`, `assessment_card.dart`, `assessment_questions_sheet.dart`, `competitions_banner.dart`, `classes_date_navigator.dart`, `security_privacy_sub_app_bar.dart` use `GoogleFonts.hankenGrotesk`; `child_selector_row.dart` and `classes_student_selector.dart` mix `AppTypography` with raw `TextStyle`.)*

---

## 5. Suitability & Recommendations (Awaiting Approval)

1. **Suitability of Hanken Grotesk**:
   - **Hanken Grotesk** is already the dominant font (784 inline calls + `AppTypography`) and matches your original Figma design. It is a clean, geometric sans-serif well suited for both child/parent headings and dense dashboard metrics/tables.
2. **Recommended Options for Standardization**:
   - **Option 1 — Keep Hanken Grotesk & Standardize Globally (Recommended)**:
     - Set `GoogleFonts.hankenGroteskTextTheme(...)` (including all 15 Material 3 `TextTheme` slots + `fontFamily: GoogleFonts.hankenGrotesk().fontFamily`) in `AppTheme.lightTheme`.
     - Switch `AppTypography.inputLabel`, `inputText`, `inputHint` and `OnboardingScreen` from `Be Vietnam Pro` to `Hanken Grotesk`.
     - Replace the 45 raw `TextStyle(...)` fallbacks (which currently render in Roboto) with `GoogleFonts.hankenGrotesk` / `AppTypography`.
   - **Option 2 — Keep Hanken Grotesk + Bundle Offline Font Assets**:
     - Same as Option 1, plus bundle `HankenGrotesk-*.ttf` (`w400`, `w500`, `w600`, `w700`, `w800`) under `assets/fonts/` and declare them in `pubspec.yaml` so the app never falls back to Roboto offline or in tests.
   - **Option 3 — Adjust Sizes/Weights Only** (e.g., standardize AppBar title sizes across screens).
   - **Option 4 — Switch to Another Font** (e.g., Plus Jakarta Sans, Inter, DM Sans, Outfit) if you decide to move away from Hanken Grotesk.
