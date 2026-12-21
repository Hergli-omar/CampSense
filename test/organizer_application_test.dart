import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:campsense/core/constants/strings.dart';
import 'package:campsense/core/utils/validators.dart';
import 'package:campsense/features/user/models/organizer_application.dart';
import 'package:campsense/features/user/models/user.dart';
import 'package:campsense/features/user/providers/admin_users_provider.dart';
import 'package:campsense/features/user/services/auth_service.dart';
import 'package:campsense/features/user/services/email_service.dart';
import 'test_helpers.dart';

class _FakeEmailService implements EmailService {
  final List<String> sentLog = [];

  @override
  Future<EmailDispatchResult> sendAccountConfirmation({
    required String toEmail,
    required String toName,
    required bool requestedOrganizer,
  }) async {
    sentLog.add('confirm:$toEmail:org=$requestedOrganizer');
    return const EmailDispatchResult(sent: true);
  }

  @override
  Future<EmailDispatchResult> sendOrganizerApproved({
    required String toEmail,
    required String toName,
  }) async {
    sentLog.add('approved:$toEmail');
    return const EmailDispatchResult(sent: true);
  }

  @override
  Future<EmailDispatchResult> sendOrganizerRejected({
    required String toEmail,
    required String toName,
    String? reason,
  }) async {
    sentLog.add('rejected:$toEmail:${reason ?? ''}');
    return const EmailDispatchResult(sent: true);
  }
}

void main() {
  group('Organizer Application Workflow & Validators Tests', () {
    late InMemoryUserRepository repo;
    late _FakeEmailService emailService;
    late AuthService authService;
    late AdminUsersProvider adminProvider;
    late User adminUser;

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      repo = InMemoryUserRepository();
      emailService = _FakeEmailService();
      authService = AuthService(
        userRepository: repo,
        emailService: emailService,
      );
      adminProvider = AdminUsersProvider(
        userRepository: repo,
        emailService: emailService,
      );
      adminUser = await repo.createUser(const User(
        fullName: 'Omar Admin',
        email: 'omar@campsense.com',
        passwordHash: 'hash',
        salt: 'salt',
        role: 'admin',
        experienceLevel: 'advanced',
        createdAt: '2026-01-01',
        updatedAt: '2026-01-01',
      ));
    });

    test('registering as organizer creates camper account + pending application + confirmation email', () async {
      final result = await authService.register(
        fullName: 'Sami Rando',
        email: 'sami@campsense.tn',
        password: 'Password123',
        role: 'organizer',
        experienceLevel: 'advanced',
        phone: '+21622332751',
        organizerType: OrganizerTypes.club,
        organizationName: 'Club Aventure TN',
        yearsExperience: 5,
        presentation: 'Organisation de 15 bivouacs et randonnées en Tunisie.',
        proofPath: '/tmp/certificat.pdf',
        acceptedSafetyCharter: true,
        socialLink: 'https://instagram.com/clubaventuretn',
      );

      expect(result.isSuccess, isTrue);
      // Account starts as standard camper until admin approval
      expect(result.user!.role, 'camper');

      final pending = await repo.getPendingOrganizerApplications();
      expect(pending.length, 1);
      expect(pending.first.organizerType, OrganizerTypes.club);
      expect(pending.first.organizationName, 'Club Aventure TN');
      expect(pending.first.status, OrganizerApplicationStatus.pending);
      expect(emailService.sentLog, contains('confirm:sami@campsense.tn:org=true'));
    });

    test('admin approving promotes user to organizer and sends approval email', () async {
      final reg = await authService.register(
        fullName: 'Sami Rando',
        email: 'sami@campsense.tn',
        password: 'Password123',
        role: 'organizer',
        experienceLevel: 'advanced',
        organizerType: OrganizerTypes.individual,
        yearsExperience: 3,
        presentation: 'Guide bénévole depuis 3 ans dans le nord-ouest.',
        proofPath: '/tmp/secourisme.jpg',
        acceptedSafetyCharter: true,
      );

      await adminProvider.loadPendingApplications();
      expect(adminProvider.pendingOrganizerCount, 1);

      final app = adminProvider.pendingApplications.first;
      final ok = await adminProvider.approveOrganizerApplication(
        adminUser: adminUser,
        application: app,
      );

      expect(ok, isTrue);
      final updatedUser = await repo.getUserById(reg.user!.id!);
      expect(updatedUser!.role, 'organizer');
      expect(adminProvider.pendingOrganizerCount, 0);
      expect(emailService.sentLog, contains('approved:sami@campsense.tn'));
    });

    test('admin rejecting keeps user as camper and sends rejection email with reason', () async {
      final reg = await authService.register(
        fullName: 'Ali Camp',
        email: 'ali@campsense.tn',
        password: 'Password123',
        role: 'organizer',
        experienceLevel: 'intermediate',
        organizerType: OrganizerTypes.association,
        organizationName: 'Asso Sud',
        yearsExperience: 2,
        presentation: 'Sorties dans le sud tunisien et désert.',
        proofPath: '/tmp/doc.pdf',
        acceptedSafetyCharter: true,
      );

      await adminProvider.loadPendingApplications();
      final app = adminProvider.pendingApplications.first;

      final ok = await adminProvider.rejectOrganizerApplication(
        adminUser: adminUser,
        application: app,
        reason: 'Justificatif illisible',
      );

      expect(ok, isTrue);
      final updatedUser = await repo.getUserById(reg.user!.id!);
      expect(updatedUser!.role, 'camper');
      final latestApp =
          await repo.getLatestOrganizerApplicationForUser(reg.user!.id!);
      expect(latestApp!.isRejected, isTrue);
      expect(latestApp.adminNote, 'Justificatif illisible');
      expect(
        emailService.sentLog,
        contains('rejected:ali@campsense.tn:Justificatif illisible'),
      );
    });

    test('organizer form validators enforce experience, presentation and social links', () {
      expect(Validators.validateYearsExperience(''), AppStrings.errFieldRequired);
      expect(Validators.validateYearsExperience('-1'), AppStrings.errInvalidYearsExp);
      expect(Validators.validateYearsExperience('5'), isNull);

      expect(Validators.validatePresentation('Trop court'), AppStrings.errPresentationTooShort);
      expect(
        Validators.validatePresentation('Organisation de sorties en montagne depuis 4 ans.'),
        isNull,
      );

      expect(Validators.validateSocialLink(''), isNull);
      expect(
        Validators.validateSocialLink('https://twitter.com/test'),
        AppStrings.errInvalidSocialLink,
      );
      expect(Validators.validateSocialLink('https://facebook.com/monclub'), isNull);
      expect(Validators.validateSocialLink('https://instagram.com/monclub'), isNull);
    });
  });
}
