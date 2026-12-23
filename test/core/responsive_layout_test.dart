import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truelearn/core/storage/theme_preference_storage.dart';
import 'package:truelearn/core/theme/app_theme.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_controller.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_state.dart';
import 'package:truelearn/features/dashboard/domain/entities/parent_profile_entity.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/parent_profile_controller.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/parent_profile_state.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_privacy_policy_screen.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_profile_screen.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_security_privacy_screen.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_terms_conditions_screen.dart';
import 'package:truelearn/features/dashboard/presentation/widgets/parent_hamburger_drawer.dart';
import 'package:truelearn/features/finance/presentation/screens/stripe_checkout_screen.dart';

class _FakeAuthController extends AuthController {
  @override
  AuthState build() => const Authenticated(accessToken: 'test_token');
}

class _FakeParentProfileController extends ParentProfileController {
  @override
  ParentProfileState build() => const ParentProfileLoaded(
    profile: ParentProfileEntity(
      id: 'id-1',
      parentId: 'P-101',
      firstName: 'Amina',
      middleName: '',
      lastName: 'Khan',
      email: 'amina@example.com',
      phone: '+1 555 0100',
      alternatePhone: '',
      address: '',
      city: '',
      state: '',
      country: '',
      postalCode: '',
      status: 'active',
      occupation: '',
      organization: '',
      designation: '',
    ),
  );

  @override
  Future<void> loadProfile({bool refresh = false}) async {}
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  const viewports = <String, Size>{
    'narrow_iphone_320x568': Size(320, 568),
    'iphone_se_375x667': Size(375, 667),
    'iphone_landscape_844x390': Size(844, 390),
    'ipad_pro_1024x1366': Size(1024, 1366),
  };

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    ThemePreferenceStorage.resetCacheForTest(ThemeMode.light);
  });

  Future<void> pumpAtSize(
    WidgetTester tester,
    Size size,
    Widget child,
  ) async {
    tester.view.devicePixelRatio = 1.0;
    tester.view.physicalSize = size;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          authControllerProvider.overrideWith(_FakeAuthController.new),
          parentProfileControllerProvider.overrideWith(
            _FakeParentProfileController.new,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          home: child,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  group('Phase 2 Responsive Layout Verification', () {
    for (final entry in viewports.entries) {
      testWidgets('ParentProfileScreen renders cleanly at ${entry.key}', (
        tester,
      ) async {
        await pumpAtSize(tester, entry.value, const ParentProfileScreen());
        expect(find.byKey(const Key('parent_profile_screen')), findsOneWidget);
        expect(tester.takeException(), isNull);

        if (entry.value.width >= 1024) {
          final menuCardBox = tester.renderObject<RenderBox>(
            find.byKey(const Key('profile_dark_mode_row')),
          );
          expect(menuCardBox.size.width, lessThanOrEqualTo(600));
        }
      });

      testWidgets('ParentSecurityPrivacyScreen renders cleanly at ${entry.key}', (
        tester,
      ) async {
        await pumpAtSize(
          tester,
          entry.value,
          const ParentSecurityPrivacyScreen(),
        );
        expect(
          find.byKey(const Key('parent_security_privacy_screen')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('ParentPrivacyPolicyScreen & ParentTermsConditionsScreen render cleanly at ${entry.key}', (
        tester,
      ) async {
        await pumpAtSize(
          tester,
          entry.value,
          const ParentPrivacyPolicyScreen(),
        );
        expect(
          find.byKey(const Key('parent_privacy_policy_screen')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);

        await pumpAtSize(
          tester,
          entry.value,
          const ParentTermsConditionsScreen(),
        );
        expect(
          find.byKey(const Key('parent_terms_conditions_screen')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('StripeCheckoutScreen renders cleanly with SafeArea at ${entry.key}', (
        tester,
      ) async {
        await pumpAtSize(
          tester,
          entry.value,
          const StripeCheckoutScreen(
            checkoutUrl: 'https://checkout.stripe.com/c/pay/test_session',
            successUrlPrefix: 'https://truelern.com/checkout',
            cancelUrlPrefix: 'https://truelern.com/checkout',
          ),
        );
        expect(
          find.byKey(const Key('stripe_checkout_presentation_screen')),
          findsOneWidget,
        );
        expect(tester.takeException(), isNull);
      });

      testWidgets('ParentHamburgerDrawer fits within viewport at ${entry.key}', (
        tester,
      ) async {
        final scaffoldKey = GlobalKey<ScaffoldState>();
        await pumpAtSize(
          tester,
          entry.value,
          Scaffold(
            key: scaffoldKey,
            drawer: const ParentHamburgerDrawer(),
            body: const SizedBox.expand(),
          ),
        );
        scaffoldKey.currentState!.openDrawer();
        await tester.pumpAndSettle();

        final drawerFinder = find.byKey(const Key('parent_hamburger_drawer'));
        expect(drawerFinder, findsOneWidget);
        final drawerBox = tester.renderObject<RenderBox>(drawerFinder);
        expect(drawerBox.size.width, lessThanOrEqualTo(332.0));
        expect(
          drawerBox.size.width,
          lessThanOrEqualTo(entry.value.width * 0.85 + 0.01),
        );
        expect(tester.takeException(), isNull);
      });
    }
  });
}
