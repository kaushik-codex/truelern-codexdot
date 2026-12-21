import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truelearn/core/constants/storage_keys.dart';
import 'package:truelearn/core/storage/theme_preference_storage.dart';
import 'package:truelearn/core/theme/app_colors.dart';
import 'package:truelearn/core/theme/app_dimensions.dart';
import 'package:truelearn/core/theme/app_theme.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_controller.dart';
import 'package:truelearn/features/auth/presentation/controllers/auth_state.dart';
import 'package:truelearn/features/dashboard/domain/entities/parent_profile_entity.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/parent_profile_controller.dart';
import 'package:truelearn/features/dashboard/presentation/controllers/parent_profile_state.dart';
import 'package:truelearn/features/dashboard/presentation/screens/parent_profile_screen.dart';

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

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    ThemePreferenceStorage.resetCacheForTest(ThemeMode.light);
  });

  group('AppTheme Tests', () {
    test('lightTheme can be instantiated with Material 3', () {
      final theme = AppTheme.lightTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.colorScheme.primary, AppColors.primary);
      expect(theme.scaffoldBackgroundColor, AppColors.background);
      expect(theme.extension<AppThemeColors>(), AppThemeColors.light);
    });

    test('darkTheme configures dark brightness and dark surface tokens', () {
      final theme = AppTheme.darkTheme;
      expect(theme.useMaterial3, isTrue);
      expect(theme.brightness, Brightness.dark);
      expect(theme.colorScheme.primary, AppDarkColors.primary);
      expect(theme.scaffoldBackgroundColor, AppDarkColors.background);
      expect(theme.extension<AppThemeColors>(), AppThemeColors.dark);
    });

    test('colors match Figma design tokens', () {
      expect(AppColors.primary, const Color(0xFF0037B1));
      expect(AppColors.primaryDark, const Color(0xFF002B8C));
      expect(AppColors.slate900, const Color(0xFF0F172A));
      expect(AppColors.accentCyan, const Color(0xFF22D3EE));
      expect(AppColors.background, const Color(0xFFFAF8FF));
      expect(AppColors.surface, const Color(0xFFFFFFFF));
    });

    test('dimensions enforce Figma grid system', () {
      expect(AppDimensions.space8, 8.0);
      expect(AppDimensions.space16, 16.0);
      expect(AppDimensions.radius12, 12.0);
      expect(AppDimensions.radius16, 16.0);
      expect(AppDimensions.radius24, 24.0);
      expect(AppDimensions.radiusFull, 9999.0);
    });
  });

  group('ThemePreferenceStorage & ThemeModeController Tests', () {
    test('defaults to ThemeMode.light when no preference is stored', () async {
      final mode = await ThemePreferenceStorage.load();
      expect(mode, ThemeMode.light);
      expect(ThemePreferenceStorage.cachedThemeMode, ThemeMode.light);
    });

    test('persists dark mode preference via FlutterSecureStorage across reloads', () async {
      await ThemePreferenceStorage.save(true);
      expect(ThemePreferenceStorage.cachedThemeMode, ThemeMode.dark);

      // Simulate fresh process memory before calling load()
      ThemePreferenceStorage.resetCacheForTest(ThemeMode.light);
      expect(ThemePreferenceStorage.cachedThemeMode, ThemeMode.light);

      final restored = await ThemePreferenceStorage.load();
      expect(restored, ThemeMode.dark);

      final storedValue = await const FlutterSecureStorage().read(
        key: StorageKeys.darkMode,
      );
      expect(storedValue, 'true');

      await ThemePreferenceStorage.save(false);
      ThemePreferenceStorage.resetCacheForTest(ThemeMode.dark);
      expect(await ThemePreferenceStorage.load(), ThemeMode.light);
    });

    test('themeModeProvider updates and toggles persisted state', () async {
      final container = ProviderContainer();
      addTearDown(container.dispose);

      expect(container.read(themeModeProvider), ThemeMode.light);

      await container.read(themeModeProvider.notifier).setDarkMode(true);
      expect(container.read(themeModeProvider), ThemeMode.dark);

      await container.read(themeModeProvider.notifier).toggle();
      expect(container.read(themeModeProvider), ThemeMode.light);
    });
  });

  group('ParentProfileScreen Dark Mode Toggle Widget Tests', () {
    testWidgets('toggling iOS CupertinoSwitch in Account Overview switches theme and persists preference', (
      tester,
    ) async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            authControllerProvider.overrideWith(_FakeAuthController.new),
            parentProfileControllerProvider.overrideWith(
              _FakeParentProfileController.new,
            ),
          ],
          child: Consumer(
            builder: (context, ref, _) {
              final themeMode = ref.watch(themeModeProvider);
              return MaterialApp(
                theme: AppTheme.lightTheme,
                darkTheme: AppTheme.darkTheme,
                themeMode: themeMode,
                home: const ParentProfileScreen(),
              );
            },
          ),
        ),
      );
      await tester.pumpAndSettle();

      final switchFinder = find.byKey(const Key('profile_dark_mode_switch'));
      expect(switchFinder, findsOneWidget);
      expect(tester.widget<CupertinoSwitch>(switchFinder).value, isFalse);

      var scaffold = tester.widget<Scaffold>(
        find.byKey(const Key('parent_profile_screen')),
      );
      expect(scaffold.backgroundColor, const Color(0xFFF5F7FA));

      await tester.ensureVisible(switchFinder);
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(tester.widget<CupertinoSwitch>(switchFinder).value, isTrue);
      scaffold = tester.widget<Scaffold>(
        find.byKey(const Key('parent_profile_screen')),
      );
      expect(scaffold.backgroundColor, AppDarkColors.background);

      final persisted = await const FlutterSecureStorage().read(
        key: StorageKeys.darkMode,
      );
      expect(persisted, 'true');

      // Toggle back off and verify exact light color restoration
      await tester.tap(switchFinder);
      await tester.pumpAndSettle();

      expect(tester.widget<CupertinoSwitch>(switchFinder).value, isFalse);
      scaffold = tester.widget<Scaffold>(
        find.byKey(const Key('parent_profile_screen')),
      );
      expect(scaffold.backgroundColor, const Color(0xFFF5F7FA));
    });
  });
}
