import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:campsense/core/constants/strings.dart';
import 'package:campsense/core/theme/app_theme.dart';
import 'package:campsense/features/user/models/user.dart';
import 'package:campsense/features/user/widgets/emergency_numbers_card.dart';
import 'package:campsense/features/user/widgets/personal_details_card.dart';

void main() {
  const baseUser = User(
    id: 1,
    fullName: 'Azza Drissi',
    email: 'azza@example.com',
    passwordHash: 'hash',
    salt: 'salt',
    role: 'camper',
    experienceLevel: 'intermediate',
    phone: '+21622332751',
    createdAt: '2026-01-01',
    updatedAt: '2026-01-01',
  );

  Widget wrap(Widget child) {
    return MaterialApp(
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      home: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: child,
        ),
      ),
    );
  }

  group('EmergencyNumbersCard', () {
    testWidgets('starts collapsed showing add button and SAMU 190 only',
        (tester) async {
      await tester.pumpWidget(wrap(const EmergencyNumbersCard(user: baseUser)));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.emergencyNumbersTitle), findsOneWidget);
      expect(find.text(AppStrings.addEmergencyContactButton), findsOneWidget);
      expect(find.text(AppStrings.emergencySamuLabel), findsOneWidget);
      expect(find.text('190'), findsOneWidget);

      // Additional numbers hidden while collapsed
      expect(find.text('197'), findsNothing);
      expect(find.text('193'), findsNothing);
      expect(find.text('198'), findsNothing);
      expect(find.text('194'), findsNothing);

      // Expand by tapping "Voir plus"
      await tester.tap(find.text(AppStrings.seeMoreInfo));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.seeLessInfo), findsOneWidget);
      expect(find.text(AppStrings.emergencyPoliceLabel), findsOneWidget);
      expect(find.text('197'), findsOneWidget);
      expect(find.text(AppStrings.emergencyNationalGuardLabel), findsOneWidget);
      expect(find.text('193'), findsOneWidget);
      expect(
        find.text(AppStrings.emergencyCivilProtectionLabel),
        findsOneWidget,
      );
      expect(find.text('198'), findsOneWidget);
      expect(
        find.text(AppStrings.emergencyMaritimeGuardLabel),
        findsOneWidget,
      );
      expect(find.text('194'), findsOneWidget);

      // Collapse again
      await tester.tap(find.text(AppStrings.seeLessInfo));
      await tester.pumpAndSettle();
      expect(find.text('197'), findsNothing);
      expect(find.text(AppStrings.seeMoreInfo), findsOneWidget);
    });

    testWidgets('shows personal emergency contact and edit icon when present',
        (tester) async {
      final userWithContact = baseUser.copyWith(
        emergencyContactName: 'Sami Ben Ali',
        emergencyContactPhone: '+21698112233',
      );
      await tester.pumpWidget(
        wrap(EmergencyNumbersCard(user: userWithContact)),
      );
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.addEmergencyContactButton), findsNothing);
      expect(find.text('Sami Ben Ali'), findsOneWidget);
      expect(find.text('+21698112233'), findsOneWidget);
      expect(find.byTooltip(CommonStrings.edit), findsOneWidget);
    });

    testWidgets('tapping SAMU 190 opens confirmation dialog (Option B)',
        (tester) async {
      await tester.pumpWidget(wrap(const EmergencyNumbersCard(user: baseUser)));
      await tester.pumpAndSettle();

      await tester.tap(find.text(AppStrings.emergencySamuLabel));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.confirmCallTitle), findsOneWidget);
      expect(
        find.text(
          AppStrings.confirmCallMessage(
            AppStrings.emergencySamuLabel,
            '190',
          ),
        ),
        findsOneWidget,
      );

      // Dismiss cleanly
      await tester.tap(find.text(CommonStrings.cancel));
      await tester.pumpAndSettle();
      expect(find.text(AppStrings.confirmCallTitle), findsNothing);
    });
  });

  group('PersonalDetailsCard', () {
    testWidgets('does not display experience level or emergency contact',
        (tester) async {
      final userWithContact = baseUser.copyWith(
        emergencyContactName: 'Sami Ben Ali',
        emergencyContactPhone: '+21698112233',
      );
      await tester.pumpWidget(
        wrap(
          PersonalDetailsCard(
            user: userWithContact,
            onEditPressed: () {},
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Collapsed: only email and phone
      expect(find.text('azza@example.com'), findsOneWidget);
      expect(find.text('+21622332751'), findsOneWidget);

      await tester.tap(find.text(AppStrings.seeMoreInfo));
      await tester.pumpAndSettle();

      expect(find.text(AppStrings.experienceLevelLabel), findsNothing);
      expect(find.text(AppStrings.emergencyContactTitle), findsNothing);
      expect(find.text('Sami Ben Ali'), findsNothing);
      expect(find.text(AppStrings.birthDateLabel), findsOneWidget);
      expect(find.text(AppStrings.countryLabel), findsOneWidget);
      expect(find.text(AppStrings.cityLabel), findsOneWidget);
    });
  });
}
