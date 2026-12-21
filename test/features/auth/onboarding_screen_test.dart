import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:truelearn/core/router/route_paths.dart';
import 'package:truelearn/features/auth/presentation/screens/onboarding_screen.dart';
import 'package:truelearn/features/auth/presentation/widgets/grow_every_day_illustration.dart';
import 'package:truelearn/features/auth/presentation/widgets/onboarding_clay_stage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  GoogleFonts.config.allowRuntimeFetching = false;

  testWidgets(
    'OnboardingScreen renders animated GrowEveryDay & LearningWithoutLimits illustrations and launches rocket on Get Started',
    (WidgetTester tester) async {
      final router = GoRouter(
        initialLocation: AppRoutePaths.onboarding,
        routes: [
          GoRoute(
            path: AppRoutePaths.onboarding,
            builder: (context, state) => const OnboardingScreen(),
          ),
          GoRoute(
            path: AppRoutePaths.login,
            pageBuilder: (context, state) {
              if (state.extra == 'onboarding_fade') {
                return CustomTransitionPage<void>(
                  key: state.pageKey,
                  transitionDuration: const Duration(milliseconds: 550),
                  child: const Scaffold(
                    body: Center(child: Text('Login Placeholder')),
                  ),
                  transitionsBuilder:
                      (context, animation, secondaryAnimation, child) {
                    return FadeTransition(
                      opacity: CurvedAnimation(
                        parent: animation,
                        curve: Curves.easeInOut,
                      ),
                      child: child,
                    );
                  },
                );
              }
              return MaterialPage<void>(
                key: state.pageKey,
                child: const Scaffold(
                  body: Center(child: Text('Login Placeholder')),
                ),
              );
            },
          ),
        ],
      );

      await tester.pumpWidget(MaterialApp.router(routerConfig: router));
      await tester.pump();

      // Page 0: Learn with Fun + original logo, Skip button & animated LearnWithFunIllustration
      expect(find.text('Learn with Fun'), findsOneWidget);
      expect(find.text('Skip'), findsOneWidget);
      expect(find.text('Next'), findsOneWidget);
      expect(find.byType(LearnWithFunIllustration), findsOneWidget);
      expect(find.byType(GrowEveryDayIllustration), findsNothing);

      final funImages = find.descendant(
        of: find.byType(LearnWithFunIllustration),
        matching: find.byType(Image),
      );
      expect(funImages, findsNWidgets(6));

      // Verify horizontal swipe parallax on Page 0
      final funBefore = tester.getCenter(funImages.at(1));
      await tester.drag(find.byType(PageView), const Offset(-90.0, 0.0));
      await tester.pump();
      final funAfterDrag = tester.getCenter(funImages.at(1));
      expect(funAfterDrag.dx, isNot(equals(funBefore.dx)));
      await tester.pump(const Duration(milliseconds: 350));

      // Navigate to Page 1: Grow Every Day
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('Grow Every Day'), findsOneWidget);
      expect(find.byType(GrowEveryDayIllustration), findsOneWidget);

      final growImages = find.descendant(
        of: find.byType(GrowEveryDayIllustration),
        matching: find.byType(Image),
      );
      expect(growImages, findsNWidgets(4));

      // Verify Screen 2 z-order: hero_book_plant.png renders behind floating icons (puzzle above books)
      final growFirstWidget = tester.widget<Image>(growImages.at(0));
      final growLastWidget = tester.widget<Image>(growImages.at(3));
      expect(
        (growFirstWidget.image as AssetImage).assetName,
        equals('assets/images/hero_book_plant.png'),
      );
      expect(
        (growLastWidget.image as AssetImage).assetName,
        equals('assets/images/icon_puzzle.png'),
      );

      // Verify horizontal swipe triggers parallax translation cleanly
      final beforeCenter = tester.getCenter(growImages.first);
      await tester.drag(find.byType(PageView), const Offset(-120.0, 0.0));
      await tester.pump();
      final afterDragCenter = tester.getCenter(growImages.first);
      expect(afterDragCenter.dx, isNot(equals(beforeCenter.dx)));

      // Navigate to Page 2: Learning Without Limits
      await tester.tap(find.text('Next'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      expect(find.text('Learning Without Limits'), findsOneWidget);
      expect(find.text('Get Started'), findsOneWidget);
      expect(find.byType(LearningWithoutLimitsIllustration), findsOneWidget);

      // Hero rocket + 3 floating elements (star_left, star_top, cloud_right)
      final limitsImages = find.descendant(
        of: find.byType(LearningWithoutLimitsIllustration),
        matching: find.byType(Image),
      );
      expect(limitsImages, findsNWidgets(4));

      // Verify rocket launches diagonally upward while stars/cloud stay anchored
      final starBefore = tester.getCenter(limitsImages.at(0));
      final rocketBefore = tester.getCenter(limitsImages.at(3));
      await tester.tap(find.text('Get Started'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 450));

      final starMidLaunch = tester.getCenter(limitsImages.at(0));
      final rocketMidLaunch = tester.getCenter(limitsImages.at(3));
      expect(starMidLaunch.dx, closeTo(starBefore.dx, 0.5));
      expect(rocketMidLaunch.dx, greaterThan(rocketBefore.dx));
      expect(rocketMidLaunch.dy, lessThan(rocketBefore.dy));

      // Complete remaining launch duration -> begins FadeTransition into Login
      await tester.pump(const Duration(milliseconds: 250));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.byType(FadeTransition), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.text('Login Placeholder'), findsOneWidget);
    },
  );
}
