import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truelearn/core/router/route_paths.dart';
import 'package:truelearn/core/storage/secure_storage_service.dart';
import 'package:truelearn/features/auth/data/models/auth_response.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_controller.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_state.dart';
import 'package:truelearn/features/dashboard/data/repositories/dashboard_repository_impl.dart';
import 'package:truelearn/features/dashboard/data/repositories/parent_profile_repository_impl.dart';
import 'package:truelearn/features/dashboard/domain/entities/child_entity.dart';
import 'package:truelearn/features/dashboard/domain/entities/dashboard_entity.dart';
import 'package:truelearn/features/dashboard/domain/entities/parent_profile_entity.dart';
import 'package:truelearn/features/dashboard/domain/repositories/dashboard_repository.dart';
import 'package:truelearn/features/dashboard/domain/repositories/parent_profile_repository.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_dashboard_screen.dart';
import 'package:truelearn/features/dashboard/presentation/widgets/add_child_bottom_sheet.dart';
import 'package:truelearn/features/dashboard/presentation/widgets/child_enrollment_status_card.dart';

class _FakeDashboardRepository implements DashboardRepository {
  @override
  Future<List<ChildEntity>> getLinkedChildren() async => const [
        ChildEntity(
          studentId: 'alex_id',
          firstName: 'Alex',
          lastName: 'Smith',
          explicitAge: 9,
        ),
      ];

  @override
  Future<DashboardEntity> getChildDashboard({
    required String childStudentId,
  }) async =>
      const DashboardEntity(
        attendanceRate: null,
        upcomingClassesCount: 0,
        pendingAssignmentsCount: 0,
        totalBalanceDue: null,
        featuredClass: null,
        enrolledBatches: [],
      );
}

class _FakeSecureStorage implements SecureStorageService {
  final Map<String, String> _data = {};

  @override
  Future<String?> getAccessToken() async => _data['access_token'];

  @override
  Future<void> saveAccessToken(String token) async =>
      _data['access_token'] = token;

  @override
  Future<void> deleteAccessToken() async => _data.remove('access_token');

  @override
  Future<String?> getRefreshToken() async => _data['refresh_token'];

  @override
  Future<void> saveRefreshToken(String token) async =>
      _data['refresh_token'] = token;

  @override
  Future<void> deleteRefreshToken() async => _data.remove('refresh_token');

  @override
  Future<String?> getUserId() async => _data['user_id'];

  @override
  Future<void> saveUserId(String id) async => _data['user_id'] = id;

  @override
  Future<String?> getActiveChildId() async => _data['active_child_id'];

  @override
  Future<void> saveActiveChildId(String childId) async =>
      _data['active_child_id'] = childId;

  @override
  Future<void> deleteActiveChildId() async => _data.remove('active_child_id');

  @override
  Future<void> clearAuthSession() async => _data.clear();
}

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => const Authenticated(
        accessToken: 'tok',
        user: UserDto(
          id: 'p1',
          email: 'parent@truelearn.com',
          role: 'PARENT',
          name: 'Parent User',
        ),
      );
}

class _FakeParentProfileRepository implements ParentProfileRepository {
  static const _profile = ParentProfileEntity(
    id: 'p1',
    parentId: 'PAR-1',
    firstName: 'Parent',
    middleName: '',
    lastName: 'User',
    email: 'parent@truelearn.com',
    phone: '',
    alternatePhone: '',
    address: '',
    city: '',
    state: '',
    country: '',
    postalCode: '',
    status: 'ACTIVE',
    occupation: '',
    organization: '',
    designation: '',
  );

  @override
  Future<ParentProfileEntity> getParentProfile() async => _profile;

  @override
  Future<ParentProfileEntity> updateParentProfile({
    required String firstName,
    required String lastName,
    String? phone,
    String? address,
    String? city,
    String? state,
    String? country,
    String? postalCode,
  }) async =>
      _profile;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  Widget buildSubject({
    required Map<String, dynamic> statusResponse,
    required List<String> pushedRoutes,
  }) {
    final router = GoRouter(
      initialLocation: AppRoutePaths.parentDashboard,
      routes: [
        GoRoute(
          path: AppRoutePaths.parentDashboard,
          builder: (context, state) => const ParentDashboardScreen(),
        ),
        GoRoute(
          path: AppRoutePaths.demoBookingDashboard,
          builder: (context, state) {
            pushedRoutes.add(AppRoutePaths.demoBookingDashboard);
            return const Scaffold(body: Text('Demo Booking Page'));
          },
        ),
        GoRoute(
          path: AppRoutePaths.demoWaitingForAdmin,
          builder: (context, state) {
            pushedRoutes.add(AppRoutePaths.demoWaitingForAdmin);
            return const Scaffold(body: Text('Waiting For Admin Page'));
          },
        ),
        GoRoute(
          path: AppRoutePaths.parentInvoices,
          builder: (context, state) {
            pushedRoutes.add(AppRoutePaths.parentInvoices);
            return const Scaffold(body: Text('Invoices Page'));
          },
        ),
      ],
    );

    return ProviderScope(
      overrides: [
        dashboardRepositoryProvider.overrideWithValue(_FakeDashboardRepository()),
        secureStorageProvider.overrideWithValue(_FakeSecureStorage()),
        authControllerProvider.overrideWith(_FakeAuthController.new),
        parentProfileRepositoryProvider.overrideWithValue(
          _FakeParentProfileRepository(),
        ),
        parentChildStatusProvider.overrideWith(
          (ref, studentId) async => statusResponse,
        ),
      ],
      child: MaterialApp.router(routerConfig: router),
    );
  }

  testWidgets('renders Add child pill at end of ChildSelectorRow and opens modal',
      (tester) async {
    final pushed = <String>[];
    await tester.pumpWidget(
      buildSubject(
        statusResponse: const {'state': 'STATE_2', 'action': 'schedule_demo'},
        pushedRoutes: pushed,
      ),
    );
    await tester.pumpAndSettle();

    final addPill = find.byKey(const Key('add_child_selector_pill'));
    expect(addPill, findsOneWidget);
    expect(find.text('Add child'), findsOneWidget);

    await tester.tap(addPill);
    await tester.pumpAndSettle();

    expect(find.byType(AddChildBottomSheet), findsOneWidget);
    expect(find.text('Add / Link Child'), findsOneWidget);
  });

  testWidgets('STATE_2 shows Demo Pending card and pushes DemoBookingDashboard',
      (tester) async {
    final pushed = <String>[];
    await tester.pumpWidget(
      buildSubject(
        statusResponse: const {'state': 'STATE_2', 'action': 'schedule_demo'},
        pushedRoutes: pushed,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(ChildEnrollmentStatusCard), findsOneWidget);
    expect(find.text('Take Free Demo Session'), findsOneWidget);
    expect(find.text('No live class today'), findsNothing);

    await tester.tap(find.byKey(const Key('child_status_action_button')));
    await tester.pumpAndSettle();

    expect(pushed, [AppRoutePaths.demoBookingDashboard]);
    expect(find.text('Demo Booking Page'), findsOneWidget);
  });

  testWidgets('STATE_3 shows Waiting for Admin card and pushes Waiting screen',
      (tester) async {
    final pushed = <String>[];
    await tester.pumpWidget(
      buildSubject(
        statusResponse: const {'state': 'STATE_3'},
        pushedRoutes: pushed,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Waiting for Admin Enrollment'), findsOneWidget);
    expect(find.text('No live class today'), findsNothing);

    await tester.tap(find.byKey(const Key('child_status_action_button')));
    await tester.pumpAndSettle();

    expect(pushed, [AppRoutePaths.demoWaitingForAdmin]);
    expect(find.text('Waiting For Admin Page'), findsOneWidget);
  });

  testWidgets('STATE_4 shows Payment Pending card and pushes Invoices screen',
      (tester) async {
    final pushed = <String>[];
    await tester.pumpWidget(
      buildSubject(
        statusResponse: const {'state': 'STATE_4', 'action': 'payment'},
        pushedRoutes: pushed,
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Enrollment Approved — Complete Payment'),
      findsOneWidget,
    );
    expect(find.text('No live class today'), findsNothing);

    await tester.tap(find.byKey(const Key('child_status_action_button')));
    await tester.pumpAndSettle();

    expect(pushed, [AppRoutePaths.parentInvoices]);
    expect(find.text('Invoices Page'), findsOneWidget);
  });
}
