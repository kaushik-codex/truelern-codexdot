# TrueLern Flutter Application — Phase 1 Post-Login Child Enrollment Logic Audit

> **Audit Scope & Zero-Modification Compliance**: This report documents a read-only reverse-engineering audit of the existing post-login child-registration, demo-booking, approval, payment, and enrollment workflow in the TrueLern Flutter application. **Zero lines of application source code were modified.** All findings are derived directly from inspecting the current codebase and existing QA API logs.

---

## 1. Application Post-Login Architecture

The TrueLern Flutter app uses **Riverpod** (`flutter_riverpod`) for state management, **GoRouter** (`go_router`) with a `RouterNotifier` redirect guard for route enforcement, and **Dio** (`ApiClient` + `AuthInterceptor`) targeting `https://truelern.visital.in/api`.

### Key Architectural Components Involved Post-Login

| Layer | File | Symbol(s) | Responsibility |
|---|---|---|---|
| **Router & Redirect Guard** | [app_router.dart](file:///s:/CodeX/truelernapp_backend/lib/core/router/app_router.dart) | `RouterNotifier.redirect`, `routerProvider` | Enforces session boundaries, transient route hydration checks, and post-login destination bouncing based on `AuthState` |
| **Route Constants** | [route_paths.dart](file:///s:/CodeX/truelernapp_backend/lib/core/router/route_paths.dart) | `AppRoutePaths` | Defines route paths (`/onboarding/child`, `/onboarding/interests`, `/demo-booking-dashboard`, `/parent/dashboard`, `/parent/demo-class/waiting-for-admin`, `/parent/invoices`, etc.) |
| **Auth State & Destinations** | [auth_state.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_state.dart) | `AuthState`, `Authenticated`, `AuthDestination` | Defines the 5 post-login destinations: `passwordSetup`, `onboardingChild`, `onboardingInterests`, `demoBookingDashboard`, `studentDashboard` |
| **Auth Controller** | [auth_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_controller.dart) | `AuthController.checkSession`, `login`, `signInWithGoogle`, `resolveAuthoritativeDestination` | Central post-login decision engine evaluating password setup, user role, linked children, enrollment status, and demo/parent status |
| **Auth Repository** | [auth_repository_impl.dart](file:///s:/CodeX/truelernapp_backend/lib/features/auth/data/repositories/auth_repository_impl.dart) | `AuthRepositoryImpl` | Executes `/auth/mobile/me`, `/parent/security/password-prompt-status`, `/parent/children/{id}/dashboard`, `/parent/status`, `/parent/demo` |
| **Onboarding State & Flow** | [onboarding_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/onboarding/presentation/controllers/onboarding_controller.dart) | `OnboardingController`, `OnboardingState` | Holds selected course/timezone/child form state and `restoreDemoBookingState` |
| **Children & Dashboard** | [children_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/controllers/children_controller.dart), [dashboard_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/controllers/dashboard_controller.dart) | `ChildrenController`, `DashboardController` | Loads `/parent/children`, persists `activeChildId` in `SecureStorageService`, loads `/parent/children/{id}/dashboard` |
| **Demo Status & Slots** | [child_demo_status_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/controllers/child_demo_status_controller.dart), [demo_slots_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/controllers/demo_slots_controller.dart) | `ChildDemoStatusController`, `DemoSlotsController` | Resolves child-specific demo booking state (`ChildDemoNone`, `ChildDemoPendingConfirmation`, `ChildDemoScheduledTooEarly`, `ChildDemoEligibleToJoin`, `ChildDemoTerminal`, `ChildDemoError`) |
| **Demo Time Gate** | [demo_session_eligibility.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/domain/entities/demo_session_eligibility.dart), [demo_booking_entity.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/domain/entities/demo_booking_entity.dart) | `DemoSessionEligibility`, `DemoBookingEntity`, `resolveAuthoritativeStudent` | Evaluates 15-minute pre-join window (`T - 15m <= now < end`), expiry, cancellation, and authoritative child matching |
| **Finance & Payment** | [finance_controller.dart](file:///s:/CodeX/truelernapp_backend/lib/features/finance/presentation/controllers/finance_controller.dart) | `FinanceController` | Loads `/parent/children/{id}/finance`, creates Stripe Checkout sessions, polls `/finance/invoices/{id}` |

---

## 2. Actual Post-Login Execution Sequence

There are three entry points into the post-login resolution pipeline, all converging on `AuthController.resolveAuthoritativeDestination()` ([auth_controller.dart#L234-L443](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_controller.dart#L234-L443)):

1. **Cold Start / Session Resume**: `SplashScreen._bootstrap()` ([splash_screen.dart#L34-L81](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/splash_screen.dart#L34-L81)) calls `AuthController.checkSession()`, which reads the persisted JWT, decodes `role` and `userId`, and runs `resolveAuthoritativeDestination(fallbackUser: fallbackUser)`.
2. **Email/Password Login**: `LoginScreen._submitLogin()` ([login_screen.dart#L71-L130](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart#L71-L130)) calls `AuthController.login()`, persists tokens, and runs `resolveAuthoritativeDestination(fallbackUser: response.user)`.
3. **Google Sign-In**: `LoginScreen._onGoogleLoginTapped()` ([login_screen.dart#L132-L212](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/screens/login_screen.dart#L132-L212)) exchanges the Google ID token at `POST /api/auth/mobile/google` and runs `resolveAuthoritativeDestination(fallbackUser: authResponse.user)`.

### Step-by-Step Resolution Inside `resolveAuthoritativeDestination`

1. **Password Setup Check (Step 1)**:
   - Calls `GET /api/parent/security/password-prompt-status` ([auth_repository_impl.dart#L101-L111](file:///s:/CodeX/truelernapp_backend/lib/features/auth/data/repositories/auth_repository_impl.dart#L101-L111)).
   - Sets `requiresPasswordSetup = promptStatus.showPrompt`, where `showPrompt = payload['showPrompt'] == true || (payload['eligible'] == true && payload['hasPassword'] != true)`.
   - Any exception is swallowed (`catch (_) => requiresPasswordSetup = false`).
   - If `true`, `destination` becomes `AuthDestination.passwordSetup`, while `resolvedTargetDestination` stores the true target destination for after `PasswordSetupScreen` finishes or is dismissed (`markPasswordSetupCompleted()`).

2. **Authenticated Context & Role Check (Step 2)**:
   - Calls `GET /api/auth/mobile/me` ([auth_repository_impl.dart#L145-L153](file:///s:/CodeX/truelernapp_backend/lib/features/auth/data/repositories/auth_repository_impl.dart#L145-L153)).
   - Extracts `data['user']` into `UserDto` (`role` parsed from either `role['name']` or string `role`).
   - If `(resolvedUser?.role ?? fallbackUser?.role ?? '').toLowerCase() == 'student'`, immediately returns `AuthDestination.studentDashboard` (`/parent/dashboard`).

3. **Linked Children Existence Check (Step 3)**:
   - Reads `children = data['children']` from `/auth/mobile/me`.
   - If `children is! List || children.isEmpty`:
     - Calls parent-level `GET /api/parent/demo` (no `studentId`) as a defensive check for a parent-level CRM demo lead.
     - If `parentDemo != null && parentDemo.isNotEmpty`, routes to `AuthDestination.demoBookingDashboard` (`/demo-booking-dashboard`) with `requiresOnboarding: false`.
     - Otherwise, routes to `AuthDestination.onboardingChild` (`/onboarding/child`) with `requiresOnboarding: true`.

4. **First Child Selection & Active Enrollment Verification (Step 4)**:
   - Loops through `children` and selects **only the first valid child ID** (`child['studentId']?.toString() ?? child['_id']?.toString()` -> `firstChildStudentId`).
   - **Check 4A**: Calls `GET /api/parent/children/{firstChildStudentId}/dashboard`. If `dashboardData['enrolledBatches']` is a non-empty `List`, sets `isEnrolled = true`.
   - **Check 4B**: Calls `GET /api/parent/status?studentId={firstChildStudentId}` (or falls back to parent-level `GET /api/parent/status` only if the first call returns `null`). If `stateCode == 'STATE_5'` or `action == 'dashboard'`, sets `isEnrolled = true`.
   - If `isEnrolled == true`, returns `AuthDestination.studentDashboard` (`/parent/dashboard`).

5. **Non-Enrolled Child: Demo & State Machine Evaluation (Step 5)**:
   - **5A**: Calls `GET /api/parent/demo?studentId={firstChildStudentId}`.
   - **5B**: If `demoData == null || demoData.isEmpty`, falls back to parent-level `GET /api/parent/demo` (no `studentId`).
   - **5C**: If `demoData == null || demoData.isEmpty`, calls `GET /api/parent/status?studentId={firstChildStudentId}`; if `parentStatus == null || state == 'STATE_2'`, also checks parent-level `GET /api/parent/status`.
     - If `stateCode` is `'STATE_2'`, `'STATE_3'`, or `'STATE_4'`, OR `action` is `'schedule_demo'`, `'join_demo'`, or `'payment'`, sets `demoData = parentStatus`.
   - If `demoData != null && demoData.isNotEmpty`, returns `AuthDestination.demoBookingDashboard` (`/demo-booking-dashboard`) with `demoData` attached.

6. **Child Exists, No Demo/Lead/Status Match (Step 6)**:
   - Returns `AuthDestination.onboardingInterests` (`/onboarding/interests`) with `requiresOnboarding: true`.

7. **Routing Execution**:
   - Both `SplashScreen._bootstrap()` / `LoginScreen` (imperative `context.go(...)`) and `RouterNotifier.redirect()` (reactive GoRouter redirect when on `/login`, `/splash`, or `/onboarding`) enforce the resolved `AuthDestination`.
   - When `destination == AuthDestination.demoBookingDashboard` and `authState.demoData != null`, `SplashScreen`, `LoginScreen`, and `PasswordSetupScreen` call `OnboardingController.restoreDemoBookingState(leadId: ..., courseName: ...)` before navigating.

---

## 3. Four Child Scenarios — Existing Behavior vs. Conceptual Expectations

### Scenario 1 — No Child Enrolled / No Child Details

* **Expected Conceptual Behavior**:
  * System detects no child associated with the parent account and directs the parent to child registration/onboarding so they can add their child.
* **Existing Behavior in Code**:
  * Checked via `data['children']` in `GET /api/auth/mobile/me`.
  * If `children` is `null`, not a `List`, or `isEmpty`, the app does **not** immediately route to child registration; it first calls `GET /api/parent/demo`.
  * Only if `parentDemo == null || parentDemo.isEmpty` does it route to `OnboardingChildScreen` (`/onboarding/child`).
  * On `OnboardingChildScreen` ([onboarding_child_screen.dart#L119-L161](file:///s:/CodeX/truelernapp_backend/lib/features/onboarding/presentation/screens/onboarding_child_screen.dart#L119-L161)), because `authState is Authenticated`, tapping **Continue** immediately creates and links the child in the backend via `POST /api/parent/children` (defaulting `gender: 'male'`, `relationshipType: 'guardian'`, `dateOfBirth: '$birthYear-06-15'`), reloads `ChildrenController`, sets the new child as active, and pushes `OnboardingInterestsScreen` (`/onboarding/interests`).
  * On `OnboardingInterestsScreen` ([onboarding_interests_screen.dart#L88-L96](file:///s:/CodeX/truelernapp_backend/lib/features/onboarding/presentation/screens/onboarding_interests_screen.dart#L88-L96)), because `authState is Authenticated`, tapping **Continue** skips Step 3 (`OnboardingAccountScreen`) and Step 4 (`OnboardingLocationScreen`) and navigates straight to `DemoBookingDashboardScreen` (`/demo-booking-dashboard`).
  * If a zero-child user reaches `ParentDashboardScreen` directly (e.g., via deep link or after unlinking all children), `DashboardController` enters `DashboardNoChild`, **but `ParentDashboardScreen` never renders `EmptyDashboardWidget`** — it renders the standard dashboard layout with `'Welcome! Let\'s go on today\'s adventure!'`, `'No live class today'`, `'No enrolled courses'`, and `'--'` metrics.

### Scenario 2 — Child Details Exist, But Demo or Payment Is Pending

* **Expected Conceptual Behavior**:
  * Child details are registered, but one or more steps (demo class and/or payment) are pending.
* **Actual Sequence Discovered in Code**:
  * The application's business sequence is **strictly Demo First -> Admin Review -> Payment -> Active Enrollment** (payment never happens before demo booking/review).
  * Backend `/parent/status` models this progression using state codes `STATE_1` through `STATE_5`:
    * `STATE_1`: Child exists, no demo interest/booking yet -> `OnboardingInterestsScreen` (only handled on `ChildSelectorRow` switch; initial login uses missing `demoData` to reach `OnboardingInterestsScreen`).
    * `STATE_2` (`action: schedule_demo` / `join_demo`): Demo booking/joining pending -> `DemoBookingDashboardScreen`.
    * `STATE_3`: Demo completed, awaiting admin enrollment review -> `DemoWaitingForAdminScreen`.
    * `STATE_4` (`action: payment`): Enrollment approved, invoice generated & payment due -> `ParentInvoicesScreen`.
    * `STATE_5` (`action: dashboard`): Enrolled & active -> `ParentDashboardScreen`.
* **Existing Post-Login Behavior**:
  * **On initial login / app restart**: `AuthController.resolveAuthoritativeDestination()` treats `STATE_2`, `STATE_3`, and `STATE_4` identically! Any non-empty `demoData` or `parentStatus` matching `STATE_2`, `STATE_3`, `STATE_4`, `schedule_demo`, `join_demo`, or `payment` routes to **`AuthDestination.demoBookingDashboard` (`DemoBookingDashboardScreen`)**.
  * **Inside `DemoBookingDashboardScreen`** ([demo_booking_dashboard_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart)):
    * `ChildDemoStatusController.resolveStatusForChild(studentId: activeStudentId)` calls `GET /api/parent/demo?studentId={id}` (it does **not** call `/parent/status`).
    * Depending on the demo record and current time (`DemoSessionEligibility`), the screen displays:
      * `ChildDemoNone`: Shows `"Apply for Demo Class"` FAB and available slots from `GET /api/parent/demo/availability`. Booking a slot opens `DemoBookingConfirmationPopup` -> `POST /api/parent/demo` -> `DemoBookingConfirmedPopup` -> `DemoSessionBookedScreen`.
      * `ChildDemoPendingConfirmation` (`status` in `['pending', 'requested', 'submitted', 'awaiting_confirmation']` or session-local `onboardingState.isSubmitted`): Shows green `"Demo Request Received"` banner (and hides FAB).
      * `ChildDemoScheduledTooEarly` (`now < startDateTime - 15m`): Shows `"Join Demo Class [SCHEDULED]"` card -> opens `DemoClassWaitingScreen` (live countdown until `T - 15m`).
      * `ChildDemoEligibleToJoin` (`T - 15m <= now < effectiveEndTime`, or `status` in `['live', 'ongoing', 'in_progress']`): Shows `"Join Demo Class [LIVE NOW]"` card -> opens `DemoClassPreJoinScreen` (camera/mic check + `POST /api/live-classes/{id}/token` or booking `meetingUrl`) -> `LiveClassroomScreen`.
  * **When switching children inside `ParentDashboardScreen`** ([parent_dashboard_screen.dart#L295-L323](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart#L295-L323)):
    * `ChildSelectorRow.onSelectChild` calls `GET /api/parent/status?studentId={childId}` and DOES distinguish between `STATE_4`/`payment` (`-> /parent/invoices`), `STATE_3` (`-> /parent/demo-class/waiting-for-admin`), `STATE_2`/`schedule_demo`/`join_demo` (`-> /demo-booking-dashboard`), and `STATE_1` (`-> /onboarding/interests`).

### Scenario 3 — Demo Completed, Awaiting Admin Enrollment

* **Expected Conceptual Behavior**:
  * Child completed the demo class and is awaiting administrative enrollment approval and/or payment.
* **Existing Behavior in Code**:
  * **Immediate Post-Demo Exit**: When a user leaves `LiveClassroomScreen` during a demo session (`_isDemoSession == true`), `_handleClassroomExit()` ([live_classroom_screen.dart#L548-L565](file:///s:/CodeX/truelernapp_backend/lib/features/classes/presentation/screens/live_classroom_screen.dart#L548-L565)) navigates to **`DemoWaitingForAdminScreen`** (`/parent/demo-class/waiting-for-admin`).
  * **Waiting/Pre-Join Expiry Redirect**: If `DemoClassWaitingScreen` or `DemoClassPreJoinScreen` detects `isExpired(now) || status == 'completed'`, it executes `pushReplacement` to `DemoWaitingForAdminScreen`.
  * **Status Polling Inside `DemoWaitingForAdminScreen`** ([demo_waiting_for_admin_screen.dart#L70-L184](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_waiting_for_admin_screen.dart#L70-L184)):
    * Polls `GET /api/parent/status?studentId={studentId}` every **12 seconds**, on app resume (`AppLifecycleState.resumed`), and on manual refresh / `"Check Status"`.
    * **Admin Approval Not Yet Done** (any state other than `STATE_4`/`payment`/`STATE_5`/`dashboard`): Displays badge `"Demo Completed — Awaiting Review"` and message explaining the academic team is reviewing the demo and that the invoice will become available once enrollment is approved.
    * **Admin Approved, Payment Pending (`state == 'STATE_4' || action == 'payment'`)**: Sets `_isEnrollmentApproved = true`, updates badge to `"Enrollment Approved — Invoice Ready"`, and shows `"View Invoices & Pay"` CTA navigating to `ParentInvoicesScreen` (`/parent/invoices`).
    * **Payment Flow**: `ParentInvoicesScreen` -> `ParentInvoiceDetailScreen` -> `POST /api/finance/stripe/create-checkout` -> Stripe Checkout -> polls `GET /api/finance/invoices/{id}` (5 attempts x 2s) -> when `isPaid` (`status == 'paid' | 'settled' || amountDue <= 0.01`), calls `refreshAllAfterConfirmedPayment` and navigates to `ParentPaymentSuccessfulScreen`.
    * **Admin / Payment Enrollment Active (`state == 'STATE_5' || action == 'dashboard'`)**: Sets `_isEnrollmentActive = true`, resets `childDemoStatusControllerProvider` and `demoSlotsControllerProvider`, and automatically navigates via `context.go('/parent/dashboard')`.
  * **Critical Post-Login Gap in Scenario 3**:
    * If the parent closes the app or logs in fresh while in Scenario 3 (`STATE_3` or `STATE_4`), `AuthController.resolveAuthoritativeDestination()` does **NOT** route to `DemoWaitingForAdminScreen` or `ParentInvoicesScreen`. It sees `isEnrolled == false`, finds the demo record (or `STATE_3`/`STATE_4`), and routes to **`DemoBookingDashboardScreen`**. On `DemoBookingDashboardScreen`, `ChildDemoStatusController` classifies `status == 'completed'` or expired bookings as `ChildDemoTerminal`, which **hides the Join card** and shows the generic `"Next Available Slots"` booking UI!

### Scenario 4 — Child Already Enrolled

* **Expected Conceptual Behavior**:
  * System recognizes active enrollment and directs the user to the main enrolled-child dashboard with full access to classes, assignments, progress, and profile.
* **Existing Behavior in Code**:
  * **Student Role**: `user.role.toLowerCase() == 'student'` directly resolves to `AuthDestination.studentDashboard` (`/parent/dashboard`), and `ParentDashboardScreen` loads via `DashboardController.loadStudentDashboard()`.
  * **Parent Role**: `isEnrolled` becomes `true` if **either**:
    1. `GET /api/parent/children/{firstChildStudentId}/dashboard` returns `enrolledBatches` as a non-empty `List`, **OR**
    2. `GET /api/parent/status?studentId={firstChildStudentId}` (with parent-level fallback if `null`) returns `state == 'STATE_5'` (case-insensitive) **OR** `action == 'dashboard'` (case-insensitive).
  * **Destination**: `ParentShellScreen` ([parent_shell_screen.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_shell_screen.dart)) with 4 persistent bottom navigation tabs (`Home` -> `ParentDashboardScreen`, `My Classes` -> `ParentClassesScreen`, `Assignment` -> `AssignmentsScreen`, `Profile` -> `ParentProfileScreen`) and `ParentHamburgerDrawer`.
  * **Dashboard Loading**: `ParentDashboardScreen` loads `ChildrenController.loadChildren()`, restores persisted `activeChildId` from `SecureStorageService` (or falls back to `children.first.studentId`), and loads `DashboardController.loadDashboard(childStudentId: activeChildId)` which fetches `/dashboard`, `/live-classes`, `/progress`, and `/program` concurrently.

---

## 4. Detailed Conditions & Status Mappings

### A. `AuthController.resolveAuthoritativeDestination` Conditions

| Check Order | Condition Evaluated | Exact Dart Expression / Values | Outcome |
|---|---|---|---|
| 1 | Password setup prompt | `promptStatus.showPrompt` (`showPrompt == true \|\| (eligible == true && hasPassword != true)`) | Wraps `destination = AuthDestination.passwordSetup`, keeps target in `resolvedTargetDestination` |
| 2 | Student role | `(resolvedUser?.role ?? fallbackUser?.role ?? '').toLowerCase() == 'student'` | `AuthDestination.studentDashboard` |
| 3a | Zero linked children + parent demo exists | `children is! List \|\| children.isEmpty` AND `parentDemo != null && parentDemo.isNotEmpty` | `AuthDestination.demoBookingDashboard` (`requiresOnboarding: false`) |
| 3b | Zero linked children + no parent demo | `children is! List \|\| children.isEmpty` AND `(parentDemo == null \|\| parentDemo.isEmpty)` | `AuthDestination.onboardingChild` (`requiresOnboarding: true`) |
| 4a | First child has enrolled batches | `dashboardData['enrolledBatches'] is List && batches.isNotEmpty` | `isEnrolled = true` -> `AuthDestination.studentDashboard` |
| 4b | First child status is active dashboard | `stateCode == 'STATE_5' \|\| action == 'dashboard'` | `isEnrolled = true` -> `AuthDestination.studentDashboard` |
| 5a | Child-scoped demo exists | `GET /parent/demo?studentId={firstChildStudentId}` returns non-empty Map | `AuthDestination.demoBookingDashboard` |
| 5b | Parent-scoped demo exists | `GET /parent/demo` returns non-empty Map | `AuthDestination.demoBookingDashboard` |
| 5c | Parent status indicates pre-enrollment | `stateCode` in `{'STATE_2', 'STATE_3', 'STATE_4'}` OR `action` in `{'schedule_demo', 'join_demo', 'payment'}` | `AuthDestination.demoBookingDashboard` |
| 6 | Child exists, no demo/status match | Fallthrough after Steps 4 & 5 | `AuthDestination.onboardingInterests` (`requiresOnboarding: true`) |

### B. `ChildDemoStatusController` Status Mapping (Inside `DemoBookingDashboardScreen`)

| Backend / Local Input | Exact Condition | Resolved State | UI Behavior |
|---|---|---|---|
| API error (non-404) | Exception without `'404'` or `'not found'` | `ChildDemoError` | Join card shows retry snackbar if tapped; FAB hidden |
| Cancelled / Completed / Expired | `status` in `{'cancelled', 'canceled', 'completed'}` OR `booking.isExpired(now)` (`now >= effectiveEndTime`) | `ChildDemoTerminal` | Join card hidden; shows 3 benefit cards; FAB hidden |
| Pending counselor confirmation | `status` in `{'pending', 'requested', 'submitted', 'awaiting_confirmation'}` OR (`onboardingState.isSubmitted` matching child name + `submissionLeadId != null`) | `ChildDemoPendingConfirmation` | Shows green `"Demo Request Received"` banner; FAB hidden |
| Eligible join window | `booking.canEnterDemoClass(now)` (`!isCancelled && ((isLive && !now.isAfter(end)) \|\| (T - 15m <= now < end))`) | `ChildDemoEligibleToJoin` | Shows `"Join Demo Class"` card with `LIVE NOW` badge -> `DemoClassPreJoinScreen` |
| Scheduled too early | `booking.isTooEarly(now)` (`now < T - 15m` and not cancelled/live) | `ChildDemoScheduledTooEarly` | Shows `"Join Demo Class"` card with `SCHEDULED` badge -> `DemoClassWaitingScreen` |
| No booking / 404 / child mismatch | `booking == null` (including mismatched `studentId` or `resolveAuthoritativeStudent == null`) and no session submission | `ChildDemoNone` | Shows `"Apply for Demo Class"` FAB + benefit cards |

### C. `/parent/status` State Machine Mapping (Where Actually Checked)

| `/parent/status` Payload | `AuthController` (Initial Login) | `ParentDashboardScreen` (Child Switcher) | `DemoWaitingForAdminScreen` (Post-Demo Poll) |
|---|---|---|---|
| `STATE_1` | Not explicitly matched (falls through to `onboardingInterests` if no demo) | `context.go('/onboarding/interests')` | Shows `"Demo Completed — Awaiting Review"` |
| `STATE_2` / `schedule_demo` / `join_demo` | `AuthDestination.demoBookingDashboard` | `context.go('/demo-booking-dashboard')` | Shows `"Demo Completed — Awaiting Review"` |
| `STATE_3` | `AuthDestination.demoBookingDashboard` *(Gap)* | `context.go('/parent/demo-class/waiting-for-admin')` | Shows `"Demo Completed — Awaiting Review"` |
| `STATE_4` / `payment` | `AuthDestination.demoBookingDashboard` *(Gap)* | `context.go('/parent/invoices')` | Sets `_isEnrollmentApproved = true` -> `"View Invoices & Pay"` CTA |
| `STATE_5` / `dashboard` | `AuthDestination.studentDashboard` | Remains on `ParentDashboardScreen` | Sets `_isEnrollmentActive = true` -> `context.go('/parent/dashboard')` |

---

## 5. API & Data Dependencies

| Operation | Endpoint | Method | Callers | Key Fields Inspected |
|---|---|---|---|---|
| Password prompt gate | `/parent/security/password-prompt-status` | `GET` | `AuthController` | `showPrompt`, `eligible`, `hasPassword` |
| Account & children bootstrap | `/auth/mobile/me` | `GET` | `AuthController` | `data.user` (`role`, `_id`, `email`, `firstName`/`lastName`), `data.children` (`studentId`, `_id`) |
| Linked children list | `/parent/children` | `GET` | `ChildrenController` | `data[]` (`studentId`, `firstName`, `lastName`, `studentCode`, `dob`, `age`, `gender`) |
| Add child during onboarding/profile | `/parent/children` | `POST` | `OnboardingChildScreen`, `ParentMyChildScreen` | Request: `firstName`, `lastName`, `gender`, `relationshipType`, `dateOfBirth` |
| Child dashboard & enrollment check | `/parent/children/{childStudentId}/dashboard` | `GET` | `AuthController`, `DashboardController`, `ParentMyChildScreen` | `data.enrolledBatches`, `data.upcomingLiveClasses`, `data.attendance`, `data.feeOverview` |
| Parent/child state machine | `/parent/status` (optional `?studentId=`) | `GET` | `AuthController`, `ParentDashboardScreen`, `DemoWaitingForAdminScreen` | `state` (`STATE_1`..`STATE_5`), `action`, `demoId`, `enrollmentId`, `invoiceId`, `outstandingAmount` |
| Parent/child demo booking | `/parent/demo` (optional `?studentId=`) | `GET` | `AuthController`, `ChildDemoStatusController`, `DemoSlotsController` | `demoId`, `demoCode`, `studentId`, `status`, `interestedCourse`, `scheduledStart`, `scheduledEnd`, `joinEligible`, `meetingUrl`/`meetingLink`, `teacher` |
| Available demo slots | `/parent/demo/availability` | `GET` | `DemoSlotsController` | `slotsByDate`, `slots`, `availability` |
| Book demo slot | `/parent/demo` | `POST` | `DemoSlotsController` | Request: `studentId`, `courseId`, `slotId`, `availabilityId`, `startDateTime` |
| Public courses & lead | `/public/courses`, `/public/lead` | `GET`, `POST` | `OnboardingController` | Course catalog; guest onboarding lead submission |
| Live classroom token | `/live-classes/{classId}/token` (fallback `/parent/demo/{classId}/token`) | `POST` | `DemoClassPreJoinScreen`, `ClassesRepositoryImpl` | Jitsi `token`, `roomName`, `meetingUrl`, `jitsiDomain` |
| Child finance & Stripe | `/parent/children/{id}/finance`, `/finance/stripe/create-checkout`, `/finance/invoices/{id}` | `GET`, `POST` | `FinanceController`, `ParentInvoiceDetailScreen` | `overview`, `invoices[]` (`status`, `amountDue`, `amountPaid`), `checkoutSession.url` |

---

## 6. Existing Navigation Destinations

| `AuthDestination` / Trigger | Route Path (`AppRoutePaths`) | Screen Widget | Notes |
|---|---|---|---|
| `AuthDestination.passwordSetup` | `/auth/password-setup` | `PasswordSetupScreen` | Transient wrapper; forwards to `resolvedTargetDestination` upon save or `"Maybe Later"` / `"Don't Ask Again"` |
| `AuthDestination.onboardingChild` | `/onboarding/child` | `OnboardingChildScreen` | Step 1 of onboarding; creates child via `POST /parent/children` when authenticated, then pushes `/onboarding/interests` |
| `AuthDestination.onboardingInterests` | `/onboarding/interests` | `OnboardingInterestsScreen` | Step 2 of onboarding; when authenticated, skips `/onboarding/account` & `/onboarding/location` and pushes `/demo-booking-dashboard` |
| `AuthDestination.demoBookingDashboard` | `/demo-booking-dashboard` | `DemoBookingDashboardScreen` | Displays courses, available slots, child selector, and `Join Demo Class` card |
| `AuthDestination.studentDashboard` | `/parent/dashboard` | `ParentShellScreen` -> `ParentDashboardScreen` | 4-tab bottom navigation shell (`Home`, `My Classes`, `Assignment`, `Profile`) + `ParentHamburgerDrawer` |
| Demo booking confirmed | `/parent/demo-booked` | `DemoSessionBookedScreen` | Shown after `DemoBookingConfirmedPopup` auto-redirects |
| Demo too early (`now < T - 15m`) | `/parent/demo-class/waiting` | `DemoClassWaitingScreen` | Countdown timer; auto-replaces with `DemoClassPreJoinScreen` when `T - 15m` reached |
| Demo joinable (`T - 15m` to `end`) | `/parent/demo-class/pre-join` | `DemoClassPreJoinScreen` | Camera/mic check + live classroom token fetch; replaces with `/parent/classes/{id}/live` |
| Demo classroom exit | `/parent/demo-class/waiting-for-admin` | `DemoWaitingForAdminScreen` | Polls `/parent/status` every 12s; routes to `/parent/invoices` (`STATE_4`) or `/parent/dashboard` (`STATE_5`) |
| Invoice payment | `/parent/invoices` -> `/parent/invoices/:invoiceId` -> `/parent/payment-successful` | `ParentInvoicesScreen`, `ParentInvoiceDetailScreen`, `ParentPaymentSuccessfulScreen` | Stripe Checkout + bounded 5-attempt polling -> success confirmation |

---

## 7. Existing Post-Login Logic Flow Diagram (Actual Code)

```mermaid
flowchart TD
    Start(["User Authenticated: Splash / Login / Google"]) --> Step1["GET /parent/security/password-prompt-status"]
    Step1 --> Step2["GET /auth/mobile/me"]
    Step2 --> RoleCheck{"user.role == 'student'?"}

    RoleCheck -->|Yes| TargetStudent["Target = studentDashboard"]
    RoleCheck -->|No: Parent| ChildrenCheck{"data.children is non-empty List?"}

    ChildrenCheck -->|No / Empty| ParentDemoCheck["GET /parent/demo without studentId"]
    ParentDemoCheck --> HasParentDemo{"parentDemo != null and isNotEmpty?"}
    HasParentDemo -->|Yes| TargetDemo["Target = demoBookingDashboard"]
    HasParentDemo -->|No| TargetOnboardChild["Target = onboardingChild"]

    ChildrenCheck -->|Yes| FirstChild["Select ONLY firstChildStudentId"]
    FirstChild --> DashCheck["GET /parent/children/firstId/dashboard"]
    DashCheck --> BatchesCheck{"enrolledBatches isNotEmpty?"}
    BatchesCheck -->|Yes| TargetStudent
    BatchesCheck -->|No| StatusCheck1["GET /parent/status?studentId=firstId or parent fallback"]
    StatusCheck1 --> IsState5{"state == STATE_5 or action == dashboard?"}
    IsState5 -->|Yes| TargetStudent
    IsState5 -->|No| DemoChild["GET /parent/demo?studentId=firstId"]
    DemoChild --> HasDemo1{"demoData non-empty?"}
    HasDemo1 -->|Yes| TargetDemo
    HasDemo1 -->|No| DemoParent["Fallback GET /parent/demo without studentId"]
    DemoParent --> HasDemo2{"demoData non-empty?"}
    HasDemo2 -->|Yes| TargetDemo
    HasDemo2 -->|No| StatusCheck2["GET /parent/status child -> parent if null or STATE_2"]
    StatusCheck2 --> IsState234{"state in STATE_2/3/4 or action in schedule_demo/join_demo/payment?"}
    IsState234 -->|Yes| TargetDemo
    IsState234 -->|No| TargetInterests["Target = onboardingInterests"]

    TargetStudent --> PwGate{"requiresPasswordSetup == true?"}
    TargetDemo --> PwGate
    TargetOnboardChild --> PwGate
    TargetInterests --> PwGate

    PwGate -->|Yes| PwScreen["PasswordSetupScreen"]
    PwScreen -->|Save or Dismiss| DispatchTarget["Navigate to resolvedTargetDestination"]
    PwGate -->|No| DispatchTarget

    DispatchTarget -->|onboardingChild| OnboardChildScreen["OnboardingChildScreen: POST /parent/children"]
    OnboardChildScreen --> OnboardInterestsScreen["OnboardingInterestsScreen"]
    DispatchTarget -->|onboardingInterests| OnboardInterestsScreen
    OnboardInterestsScreen --> DemoDashScreen["DemoBookingDashboardScreen"]
    DispatchTarget -->|demoBookingDashboard| DemoDashScreen

    DemoDashScreen --> DemoStatus["ChildDemoStatusController: GET /parent/demo?studentId=activeId"]
    DemoStatus -->|ChildDemoNone| BookSlot["Book Slot: POST /parent/demo"]
    BookSlot --> DemoBooked["DemoSessionBookedScreen"]
    DemoStatus -->|ChildDemoPendingConfirmation| PendingBanner["Show Demo Request Received Banner"]
    DemoStatus -->|ChildDemoScheduledTooEarly| WaitingRoom["DemoClassWaitingScreen"]
    WaitingRoom -->|T - 15m reached| PreJoin["DemoClassPreJoinScreen"]
    DemoStatus -->|ChildDemoEligibleToJoin| PreJoin
    DemoStatus -->|ChildDemoTerminal| TerminalHidden["Hide Join Card / Show Benefit Cards"]

    PreJoin -->|Join Classroom| LiveClass["LiveClassroomScreen"]
    LiveClass -->|Exit Demo Class| WaitAdmin["DemoWaitingForAdminScreen: poll /parent/status every 12s"]
    WaitAdmin -->|STATE_4 or payment| Invoices["ParentInvoicesScreen -> Stripe Checkout"]
    WaitAdmin -->|STATE_5 or dashboard| ParentDash["ParentShellScreen / ParentDashboardScreen"]

    DispatchTarget -->|studentDashboard| ParentDash
    ParentDash -->|ChildSelectorRow Tap| SwitchStatus["GET /parent/status?studentId=childId"]
    SwitchStatus -->|STATE_1| OnboardInterestsScreen
    SwitchStatus -->|STATE_2 or schedule/join_demo| DemoDashScreen
    SwitchStatus -->|STATE_3| WaitAdmin
    SwitchStatus -->|STATE_4 or payment| Invoices
    SwitchStatus -->|STATE_5 or other| ParentDash
```

---

## 8. Scenario Comparison Table

| Scenario | Actual Condition in Code | Data/API Source | Current Destination Screen | Status |
|---|---|---|---|---|
| **Scenario 1: No Child Enrolled / No Child Details** | `data['children']` is `null`, non-List, or empty `[]`, **AND** fallback `GET /parent/demo` returns `null` or `{}`. | `GET /api/auth/mobile/me`, `GET /api/parent/demo` | `OnboardingChildScreen` (`/onboarding/child`) -> `OnboardingInterestsScreen` -> `DemoBookingDashboardScreen` | **Partially Matches** (if `/parent/demo` returns a parent-level lead or non-empty envelope wrapper, user bypasses child registration) |
| **Scenario 2: Child Details Exist, Demo or Payment Pending** | Child exists (`children.isNotEmpty`), `enrolledBatches` is empty, status is not `STATE_5`/`dashboard`, and `/parent/demo` or `/parent/status` (`STATE_2`/`3`/`4`) is non-empty. Inside `DemoBookingDashboardScreen`, `ChildDemoStatusController` checks `DemoBookingEntity.status` & time gate. | `GET /api/parent/children/{id}/dashboard`, `GET /api/parent/status`, `GET /api/parent/demo`, `GET /api/parent/demo/availability` | `DemoBookingDashboardScreen` (`/demo-booking-dashboard`) -> `DemoClassWaitingScreen` or `DemoClassPreJoinScreen` (if booked) or `OnboardingInterestsScreen` (if no demo/status) | **Partially Matches** (Demo-before-payment sequence is clear, but initial login collapses `STATE_2`, `STATE_3`, and `STATE_4` onto `DemoBookingDashboardScreen`) |
| **Scenario 3: Demo Completed, Awaiting Admin Enrollment** | **In-session**: Exiting `LiveClassroomScreen` (`fromDemo == true`) or expired/completed demo in waiting/pre-join routes to `DemoWaitingForAdminScreen`, which polls `/parent/status` (`STATE_3` = awaiting review, `STATE_4`/`payment` = invoice ready, `STATE_5`/`dashboard` = enrolled). **On re-login**: Treated identically to Scenario 2. | `GET /api/parent/status?studentId={id}`, `GET /api/parent/demo?studentId={id}`, `GET /api/parent/children/{id}/finance` | **In-session**: `DemoWaitingForAdminScreen` -> `ParentInvoicesScreen`<br>**On re-login**: `DemoBookingDashboardScreen` *(with Join card hidden!)* | **Inconsistent / Gap on Re-Login** (Works during live session and on `ChildSelectorRow` switch, but cold-start/login cannot restore `DemoWaitingForAdminScreen` or `ParentInvoicesScreen`) |
| **Scenario 4: Child Already Enrolled** | `user.role == 'student'`, **OR** `enrolledBatches` from first child's `/dashboard` is non-empty, **OR** `/parent/status` returns `state == 'STATE_5'` or `action == 'dashboard'`. | `GET /api/auth/mobile/me`, `GET /api/parent/children/{firstId}/dashboard`, `GET /api/parent/status` | `ParentShellScreen` -> `ParentDashboardScreen` (`/parent/dashboard`) | **Matches for Single Child / First Child** (Ambiguous for multi-child accounts where Child 1 is unenrolled and Child 2 is enrolled) |

---

## 9. Identified Inconsistencies

1. **`AuthDestination` Lacks Destinations for `STATE_3` (Admin Review) and `STATE_4` (Payment Due)**:
   * `AuthDestination` ([auth_state.dart#L24-L30](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_state.dart#L24-L30)) only defines `passwordSetup`, `onboardingChild`, `onboardingInterests`, `demoBookingDashboard`, and `studentDashboard`.
   * Consequently, on cold start or login, a parent in `STATE_3` (demo completed, waiting for admin) or `STATE_4` (admin approved, invoice ready) is routed to `DemoBookingDashboardScreen`, whereas `ParentDashboardScreen.ChildSelectorRow` ([parent_dashboard_screen.dart#L311-L321](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_dashboard_screen.dart#L311-L321)) explicitly routes `STATE_3` to `/parent/demo-class/waiting-for-admin` and `STATE_4` to `/parent/invoices`.
2. **`AuthRepositoryImpl.getParentDemo()` Returns Non-Empty Envelope Map When `data` Is `null` or `[]`**:
   * In [auth_repository_impl.dart#L166-L181](file:///s:/CodeX/truelernapp_backend/lib/features/auth/data/repositories/auth_repository_impl.dart#L166-L181), if the backend returns HTTP 200 `{ "success": true, "message": "...", "data": null }` (or `"data": []`), none of the `if` branches match and line 180 executes `return map;`.
   * Because `map` has keys (`success`, `message`, `data`), `parentDemo.isNotEmpty` in `AuthController` evaluates to `true`, which can falsely route a zero-child user to `DemoBookingDashboardScreen` instead of `OnboardingChildScreen` (or a non-demo child away from `OnboardingInterestsScreen`).
3. **Only the First Child (`children.first`) Is Evaluated at Login**:
   * `resolveAuthoritativeDestination()` ([auth_controller.dart#L306-L315](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_controller.dart#L306-L315)) breaks on the first child in `data['children']` and never checks sibling children or the persisted `activeChildId` from `SecureStorageService`.
   * If Child 1 is in demo/onboarding and Child 2 is enrolled (`STATE_5`), login sends the parent to `DemoBookingDashboardScreen` instead of `ParentDashboardScreen`.
4. **Parent-Level `/parent/status` Fallback Can Mix Status Across Children**:
   * In Step 5C ([auth_controller.dart#L396-L401](file:///s:/CodeX/truelernapp_backend/lib/features/auth/presentation/controllers/auth_controller.dart#L396-L401)), if child-scoped `/parent/status?studentId=...` returns `STATE_2`, the code re-queries parent-level `GET /parent/status` and overwrites `parentStatus` if non-null. Live API logs (`STAT-01` vs `STAT-02`) show parent-level `/parent/status` can return a different child's `STATE_4`/`STATE_5` enrollment/invoice state than the child-scoped query.
5. **`ParentMyChildScreen` vs `ChildSelectorRow` Child-Switch Discrepancy**:
   * Tapping a child in `ChildSelectorRow` on `ParentDashboardScreen` queries `/parent/status?studentId=...` and redirects unenrolled children to onboarding/demo/waiting/invoices.
   * Tapping `"VIEW CHILD"` on `ParentMyChildScreen` ([parent_my_child_screen.dart#L374-L379](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_my_child_screen.dart#L374-L379)) sets `activeChildId` and navigates straight to `/parent/dashboard` **without** checking `/parent/status`, allowing an unenrolled child's empty `ParentDashboardScreen` to be displayed.
6. **Hardcoded Defaults in `OnboardingChildScreen` vs `ParentMyChildScreen`**:
   * Authenticated `OnboardingChildScreen` submits `gender: 'male'`, `relationshipType: 'guardian'`, and `dateOfBirth: '$birthYear-06-15'` ([onboarding_child_screen.dart#L121-L127](file:///s:/CodeX/truelernapp_backend/lib/features/onboarding/presentation/screens/onboarding_child_screen.dart#L121-L127)), whereas `ParentMyChildScreen` lets the user choose relationship, gender, and optional DOB.
7. **Unused `EmptyDashboardWidget` & Duplicate `/parent` Route**:
   * `EmptyDashboardWidget` ([empty_dashboard_widget.dart](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/widgets/empty_dashboard_widget.dart)) is never rendered when `DashboardController` is in `DashboardNoChild`.
   * `AppRoutePaths.parent` (`/parent`) is registered twice in [app_router.dart#L236-L239](file:///s:/CodeX/truelernapp_backend/lib/core/router/app_router.dart#L236-L239) and [app_router.dart#L310-L313](file:///s:/CodeX/truelernapp_backend/lib/core/router/app_router.dart#L310-L313).

---

## 10. Missing or Ambiguous Logic

1. **No Unified Status Awareness Inside `DemoBookingDashboardScreen`**:
   * `DemoBookingDashboardScreen` watches `ChildDemoStatusController` (`/parent/demo?studentId=...`) but never checks `/parent/status?studentId=...`. When a child's demo is `completed` (`ChildDemoTerminal`), the screen neither shows a `"Waiting for Admin Enrollment"` card nor a `"Pay Tuition Invoice"` CTA — it simply hides the `"Join Demo Class"` card and shows `"Next Available Slots"` + `"Free live demo"` benefit cards.
2. **Post-Payment Transition to `ParentDashboardScreen` When Admin Auto-Enrolls vs. Manual Enrollment**:
   * `ParentPaymentSuccessfulScreen` offers `"Back to Invoices"` and `"Go to Dashboard"` ([parent_payment_successful_screen.dart#L261-L329](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/parent_payment_successful_screen.dart#L261-L329)), and `FinanceController.verifyAndPollInvoicePayment` refreshes finance & enrollments, but `ChildrenController` / `DashboardController` are not explicitly invalidated upon payment, and whether payment immediately moves `/parent/status` from `STATE_4` to `STATE_5` or requires an additional admin action depends on backend webhook/admin behavior (not determinable from Flutter code alone — **BACKEND-DEPENDENT**).
3. **Unauthenticated vs. Authenticated Onboarding Step 3 & Step 4**:
   * `OnboardingChildScreen` is labeled `"STEP 1 OF 4"` and `OnboardingInterestsScreen` is labeled `"STEP 2 OF 4"`, yet for authenticated parents `OnboardingInterestsScreen` jumps straight to `DemoBookingDashboardScreen`, making Steps 3 & 4 (`OnboardingAccountScreen`, `OnboardingLocationScreen`, and `POST /public/lead`) unreachable in the authenticated parent post-login flow.
4. **Demo Slot Booking Without Linked Child**:
   * If a parent reaches `DemoBookingDashboardScreen` with `children.isEmpty` (via parent-level lead fallback in Step 3), `studentId` passed to `DemoSlotsController.bookSlot()` is `''` (empty string) ([demo_booking_dashboard_screen.dart#L1487-L1489](file:///s:/CodeX/truelernapp_backend/lib/features/dashboard/presentation/screens/demo_booking_dashboard_screen.dart#L1487-L1489)), and `ChildDemoStatusController` is never invoked (`activeStudentId == null`).

---

## 11. Recommendations (For Review Only — No Code Modified)

> Per Phase 1 rules, **no changes have been made**. The items below are documented for your decision on whether to preserve existing behavior as-is or discuss future improvements separately from UI polishing.

1. **Keep Business Logic Preserved During UI Phases (Default)**:
   * Proceed to Phase 2 (Font & Typography Audit) and Phase 3 (AppBar Standardization) without touching `AuthController`, `AuthRepositoryImpl`, `ChildDemoStatusController`, or `/parent/status` routing rules.
2. **Optional Future Logic Fixes (Requires Explicit Separate Approval)**:
   * Add `demoWaitingForAdmin` (`STATE_3`) and `parentInvoices` (`STATE_4`) support to `AuthDestination` and `resolveAuthoritativeDestination()` so cold restarts / re-logins restore the exact waiting-for-admin or invoice-payment screen instead of dropping back onto `DemoBookingDashboardScreen`.
   * Fix `AuthRepositoryImpl.getParentDemo()` so `{ "data": null }` or `{ "data": [] }` returns `null` rather than the raw envelope map.
   * Evaluate `persistedActiveChildId` (or scan all linked children for an enrolled child) in `resolveAuthoritativeDestination()` instead of checking only `children.first`.
   * Align `OnboardingChildScreen` step badge (`STEP 1 OF 2` when authenticated, or clarify the flow) and `ParentDashboardScreen` empty-child handling (`EmptyDashboardWidget`).
