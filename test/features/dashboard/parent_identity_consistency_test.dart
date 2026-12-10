import 'package:flutter/cupertino.dart' show CupertinoAlertDialog;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:truelearn/core/router/route_paths.dart';
import 'package:truelearn/features/auth/data/models/auth_response.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_controller.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_state.dart';
import 'package:truelearn/features/dashboard/domain/entities/child_entity.dart';
import 'package:truelearn/features/dashboard/domain/entities/parent_profile_entity.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/children_controller.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/children_state.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/parent_profile_controller.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/parent_profile_state.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_account_settings_screen.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_profile_screen.dart';
import 'package:truelearn/features/dashboard/presentation/widgets/parent_hamburger_drawer.dart';

const kMockParentProfile = ParentProfileEntity(
  id: 'usr_rock_mercer',
  parentId: 'PAR-1001',
  firstName: 'Rock',
  middleName: '',
  lastName: 'Mercer',
  email: 'parent@truelern.com',
  phone: '+1 555-0199',
  alternatePhone: '+1 555-0198',
  address: '400 Castro Street Suite 500',
  city: 'San Francisco',
  state: 'CA',
  country: 'USA',
  postalCode: '94114',
  status: 'active',
  occupation: 'Architect',
  organization: 'Tech Corp',
  designation: 'Principal',
);

const List<ChildEntity> kMockChildren = [
  ChildEntity(
    studentId: 'child_1',
    firstName: 'Ethan',
    lastName: 'Mercer',
    grade: 'Grade 5',
  ),
  ChildEntity(
    studentId: 'child_2',
    firstName: 'Alex',
    lastName: 'Mercer',
    grade: 'Grade 3',
  ),
];

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Parent Identity Consistency Across All UI Screens', () {
    testWidgets(
      'Hamburger Drawer displays authenticated parent Rock Mercer and email',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => FakeAuthController(
                  Authenticated(
                    accessToken: 'token_123',
                    user: const UserDto(
                      id: 'usr_rock_mercer',
                      name: 'Rock Mercer',
                      email: 'parent@truelern.com',
                      role: 'parent',
                    ),
                  ),
                ),
              ),
              parentProfileControllerProvider.overrideWith(
                () => FakeParentProfileController(
                  const ParentProfileLoaded(profile: kMockParentProfile),
                ),
              ),
            ],
            child: const MaterialApp(
              home: Scaffold(
                drawer: ParentHamburgerDrawer(),
                body: Center(child: Text('Dashboard')),
              ),
            ),
          ),
        );

        // Open drawer
        final scaffoldState = tester.state<ScaffoldState>(
          find.byType(Scaffold),
        );
        scaffoldState.openDrawer();
        await tester.pumpAndSettle();

        // Verify Parent Name & Email
        expect(find.byKey(const Key('drawer_parent_name')), findsOneWidget);
        expect(find.text('Rock Mercer'), findsOneWidget);
        expect(find.byKey(const Key('drawer_parent_email')), findsOneWidget);
        expect(find.text('parent@truelern.com'), findsOneWidget);

        // Verify old hardcoded name is NOT present
        expect(find.text('Hi, PPs'), findsNothing);
        expect(find.text('PPs Mercer'), findsNothing);
        expect(find.text('alex.mercer@truelern.com'), findsNothing);
      },
    );

    testWidgets(
      'Parent Profile Screen displays authenticated parent Rock Mercer and email',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => FakeAuthController(
                  Authenticated(
                    accessToken: 'token_123',
                    user: const UserDto(
                      id: 'usr_rock_mercer',
                      name: 'Rock Mercer',
                      email: 'parent@truelern.com',
                      role: 'parent',
                    ),
                  ),
                ),
              ),
              parentProfileControllerProvider.overrideWith(
                () => FakeParentProfileController(
                  const ParentProfileLoaded(profile: kMockParentProfile),
                ),
              ),
            ],
            child: const MaterialApp(home: ParentProfileScreen()),
          ),
        );

        await tester.pumpAndSettle();

        // Verify Parent Profile Hero
        expect(find.byKey(const Key('profile_parent_name')), findsOneWidget);
        expect(find.text('Rock Mercer'), findsOneWidget);
        expect(find.byKey(const Key('profile_parent_email')), findsOneWidget);
        expect(find.text('parent@truelern.com'), findsOneWidget);

        // Verify old hardcoded name is NOT present
        expect(find.text('PPs Mercer'), findsNothing);
        expect(find.text('alex.mercer@truelern.com'), findsNothing);
      },
    );

    testWidgets(
      'Parent Account Settings Screen displays authenticated parent Rock Mercer and email',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => FakeAuthController(
                  Authenticated(
                    accessToken: 'token_123',
                    user: const UserDto(
                      id: 'usr_rock_mercer',
                      name: 'Rock Mercer',
                      email: 'parent@truelern.com',
                      role: 'parent',
                    ),
                  ),
                ),
              ),
              parentProfileControllerProvider.overrideWith(
                () => FakeParentProfileController(
                  const ParentProfileLoaded(profile: kMockParentProfile),
                ),
              ),
            ],
            child: const MaterialApp(home: ParentAccountSettingsScreen()),
          ),
        );

        await tester.pumpAndSettle();

        // Verify Parent Header & Personal Card
        expect(
          find.byKey(const Key('account_settings_parent_name')),
          findsOneWidget,
        );
        expect(
          find.text('Rock Mercer'),
          findsNWidgets(2),
        ); // Header + Personal row
        expect(find.text('parent@truelern.com'), findsOneWidget);
        expect(find.text('Parent Account'), findsOneWidget);

        // Verify old hardcoded name is NOT present
        expect(find.text('PPs'), findsNothing);
        expect(find.text('PPs Mercher'), findsNothing);
        expect(find.text('alex@rivers.com'), findsNothing);
        expect(find.text('Student Account'), findsNothing);
      },
    );

    testWidgets(
      'Switching active child NEVER changes authenticated Parent identity',
      (WidgetTester tester) async {
        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => FakeAuthController(
                  Authenticated(
                    accessToken: 'token_123',
                    user: const UserDto(
                      id: 'usr_rock_mercer',
                      name: 'Rock Mercer',
                      email: 'parent@truelern.com',
                      role: 'parent',
                    ),
                  ),
                ),
              ),
              parentProfileControllerProvider.overrideWith(
                () => FakeParentProfileController(
                  const ParentProfileLoaded(profile: kMockParentProfile),
                ),
              ),
              childrenControllerProvider.overrideWith(
                () => FakeChildrenController(
                  const ChildrenLoaded(
                    children: kMockChildren,
                    activeChildId: 'child_1', // Ethan
                  ),
                ),
              ),
            ],
            child: const MaterialApp(
              home: Scaffold(
                drawer: ParentHamburgerDrawer(),
                body: Center(child: Text('Dashboard Content')),
              ),
            ),
          ),
        );

        // Open drawer while child 1 (Ethan) is active
        final scaffoldState = tester.state<ScaffoldState>(
          find.byType(Scaffold),
        );
        scaffoldState.openDrawer();
        await tester.pumpAndSettle();

        expect(find.text('Rock Mercer'), findsOneWidget);
        expect(find.text('parent@truelern.com'), findsOneWidget);

        // Switch active child to child 2 (Alex) using the active container's notifier
        final container = ProviderScope.containerOf(
          tester.element(find.byType(Scaffold)),
        );
        (container.read(
          childrenControllerProvider.notifier,
        ) as FakeChildrenController).setActiveChild('child_2');
        await tester.pumpAndSettle();

        // Parent identity MUST REMAIN Rock Mercer
        expect(find.text('Rock Mercer'), findsOneWidget);
        expect(find.text('parent@truelern.com'), findsOneWidget);
        expect(find.text('Alex Mercer'), findsNothing);
        expect(find.text('Ethan Mercer'), findsNothing);
      },
    );

    testWidgets(
      'Profile Tab renders Cool Slate Gray Log Out near Delete Account with iOS confirm dialog',
      (WidgetTester tester) async {
        final fakeAuth = FakeAuthController(
          Authenticated(
            accessToken: 'token_123',
            user: const UserDto(
              id: 'usr_rock_mercer',
              name: 'Rock Mercer',
              email: 'parent@truelern.com',
              role: 'parent',
            ),
          ),
        );

        final router = GoRouter(
          initialLocation: AppRoutePaths.parentProfile,
          routes: [
            GoRoute(
              path: AppRoutePaths.parentProfile,
              builder: (_, _) => const ParentProfileScreen(),
            ),
            GoRoute(
              path: AppRoutePaths.login,
              builder: (_, _) => const Scaffold(body: Text('Login Screen')),
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(() => fakeAuth),
              parentProfileControllerProvider.overrideWith(
                () => FakeParentProfileController(
                  const ParentProfileLoaded(profile: kMockParentProfile),
                ),
              ),
            ],
            child: MaterialApp.router(routerConfig: router),
          ),
        );
        await tester.pumpAndSettle();

        final signOutBtn = find.byKey(const Key('profile_sign_out_button'));
        final deleteBtn = find.byKey(const Key('delete_account_button'));
        expect(signOutBtn, findsOneWidget);
        expect(deleteBtn, findsOneWidget);
        expect(find.text('Log Out'), findsOneWidget);
        expect(find.text('Delete Account'), findsOneWidget);

        // 1. Tap Log Out -> shows iOS CupertinoAlertDialog; Cancel aborts logout
        await tester.ensureVisible(signOutBtn);
        await tester.tap(signOutBtn);
        await tester.pumpAndSettle();

        expect(find.byType(CupertinoAlertDialog), findsOneWidget);
        expect(find.text('Log Out of Your Account?'), findsOneWidget);

        await tester.tap(find.byKey(const Key('profile_logout_cancel_button')));
        await tester.pumpAndSettle();

        expect(find.byType(CupertinoAlertDialog), findsNothing);
        expect(fakeAuth.logoutCalled, isFalse);
        expect(find.byType(ParentProfileScreen), findsOneWidget);

        // 2. Tap Log Out -> confirm Log Out -> calls logout & redirects to Login
        await tester.tap(signOutBtn);
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('profile_logout_confirm_button')));
        await tester.pumpAndSettle();

        expect(fakeAuth.logoutCalled, isTrue);
        expect(find.text('Login Screen'), findsOneWidget);
      },
    );

    testWidgets(
      'Delete Account iOS dialog Cancel inside StatefulShellRoute keeps Profile visible without blank screen',
      (WidgetTester tester) async {
        final shellRouter = GoRouter(
          initialLocation: AppRoutePaths.parentProfile,
          routes: [
            StatefulShellRoute.indexedStack(
              builder: (_, _, shell) => Scaffold(body: shell),
              branches: [
                StatefulShellBranch(
                  routes: [
                    GoRoute(
                      path: AppRoutePaths.parentProfile,
                      builder: (_, _) => const ParentProfileScreen(),
                    ),
                  ],
                ),
              ],
            ),
          ],
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              authControllerProvider.overrideWith(
                () => FakeAuthController(
                  Authenticated(
                    accessToken: 'token_123',
                    user: const UserDto(
                      id: 'usr_rock_mercer',
                      name: 'Rock Mercer',
                      email: 'parent@truelern.com',
                      role: 'parent',
                    ),
                  ),
                ),
              ),
              parentProfileControllerProvider.overrideWith(
                () => FakeParentProfileController(
                  const ParentProfileLoaded(profile: kMockParentProfile),
                ),
              ),
            ],
            child: MaterialApp.router(routerConfig: shellRouter),
          ),
        );
        await tester.pumpAndSettle();

        final deleteBtn = find.byKey(const Key('delete_account_button'));
        await tester.ensureVisible(deleteBtn);
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        expect(find.byType(CupertinoAlertDialog), findsOneWidget);
        expect(find.text('Delete Account'), findsNWidgets(2));

        // Cancel must close only the dialog and keep Profile intact (not blank!)
        await tester.tap(
          find.byKey(const Key('delete_account_cancel_button')),
        );
        await tester.pumpAndSettle();

        expect(find.byType(CupertinoAlertDialog), findsNothing);
        expect(find.byType(ParentProfileScreen), findsOneWidget);
        expect(find.byKey(const Key('profile_parent_name')), findsOneWidget);
      },
    );
  });
}

class FakeAuthController extends AuthController {
  final AuthState _initialState;
  bool logoutCalled = false;
  FakeAuthController(this._initialState);

  @override
  AuthState build() => _initialState;

  @override
  Future<void> logout() async {
    logoutCalled = true;
  }
}

class FakeParentProfileController extends ParentProfileController {
  final ParentProfileState _initialState;
  FakeParentProfileController(this._initialState);

  @override
  ParentProfileState build() => _initialState;

  @override
  Future<void> loadProfile({bool refresh = false}) async {}
}

class FakeChildrenController extends ChildrenController {
  final ChildrenState _initialState;
  FakeChildrenController(this._initialState);

  @override
  ChildrenState build() => _initialState;

  @override
  void setActiveChild(String childId) {
    if (state is ChildrenLoaded) {
      state = ChildrenLoaded(
        children: (state as ChildrenLoaded).children,
        activeChildId: childId,
      );
    }
  }
}
