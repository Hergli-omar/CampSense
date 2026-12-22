import 'package:flutter/foundation.dart';
import '../../../core/constants/strings.dart';
import '../../../core/utils/date_format_fr.dart';
import '../../../core/utils/password_hasher.dart';
import '../data/user_repository.dart';
import '../models/organizer_application.dart';
import '../models/stay.dart';
import '../models/user.dart';
import '../services/email_service.dart';
import '../services/identity_verifier.dart';

/// Provider handling user profile details, emergency contact display state,
/// organizer application status, and stays history management.
class UserProvider with ChangeNotifier {
  final UserRepository userRepository;
  final IdentityVerifier identityVerifier;
  final EmailService emailService;

  List<Stay> _stays = [];
  bool _isLoadingStays = false;
  bool _isEmergencyPhoneRevealed = false;
  OrganizerApplication? _latestOrganizerApplication;

  UserProvider({
    required this.userRepository,
    this.identityVerifier = const PasswordIdentityVerifier(),
    EmailService? emailService,
  }) : emailService = emailService ?? EmailJsService();

  List<Stay> get stays => _stays;
  bool get isLoadingStays => _isLoadingStays;
  bool get isEmergencyPhoneRevealed => _isEmergencyPhoneRevealed;
  OrganizerApplication? get latestOrganizerApplication =>
      _latestOrganizerApplication;

  /// Loads stays and organizer application status for a given user ID.
  Future<void> loadStays(int userId) async {
    _isLoadingStays = true;
    notifyListeners();

    try {
      _stays = await userRepository.getStaysForUser(userId);
      _latestOrganizerApplication =
          await userRepository.getLatestOrganizerApplicationForUser(userId);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error loading stays: $e');
      }
    } finally {
      _isLoadingStays = false;
      notifyListeners();
    }
  }

  /// Adds a new stay for demo testing.
  Future<Stay?> addStay({
    required int userId,
    required String placeName,
    required String startDate,
    required String endDate,
    String? notes,
  }) async {
    try {
      final newStay = Stay(
        userId: userId,
        placeName: placeName.trim(),
        startDate: startDate,
        endDate: endDate,
        notes: notes?.trim().isNotEmpty == true ? notes!.trim() : null,
      );
      final created = await userRepository.addStay(newStay);
      _stays.insert(0, created);
      // Keep sorted by date
      _stays.sort((a, b) => b.startDate.compareTo(a.startDate));
      notifyListeners();
      return created;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error adding stay: $e');
      }
      return null;
    }
  }

  /// Deletes a stay by ID.
  Future<bool> deleteStay(int stayId) async {
    try {
      await userRepository.deleteStay(stayId);
      _stays.removeWhere((s) => s.id == stayId);
      notifyListeners();
      return true;
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Error deleting stay: $e');
      }
      return false;
    }
  }

  /// Reveals emergency contact phone number after successful identity verification.
  void revealEmergencyPhone() {
    _isEmergencyPhoneRevealed = true;
    notifyListeners();
  }

  /// Hides emergency phone number (default safe state, or on screen exit).
  void hideEmergencyPhone() {
    _isEmergencyPhoneRevealed = false;
    notifyListeners();
  }

  /// Updates profile details (name, email, role, experience, contact, location, photo).
  Future<User> updateProfile({
    required User currentUser,
    required String fullName,
    required String email,
    required String role,
    required String experienceLevel,
    String? phone,
    String? birthDate,
    String? country,
    String? governorateId,
    bool clearGovernorateId = false,
    String? region,
    bool clearRegion = false,
    String? city,
    bool clearCity = false,
    String? profilePhotoPath,
    bool clearProfilePhoto = false,
    String? coverPhotoPath,
    bool clearCoverPhoto = false,
    String? emergencyContactName,
    String? emergencyContactPhone,
    bool clearEmergencyContact = false,
  }) async {
    final emailLower = email.trim().toLowerCase();
    final exists = await userRepository.emailExists(emailLower, excludeUserId: currentUser.id);
    if (exists) {
      throw Exception(AppStrings.emailAlreadyExists);
    }

    if (phone != null && phone.trim().isNotEmpty) {
      final phoneUsed = await userRepository.phoneExists(
        phone.trim(),
        excludeUserId: currentUser.id,
      );
      if (phoneUsed) {
        throw Exception(AppStrings.phoneAlreadyExists);
      }
    }

    final updated = currentUser.copyWith(
      fullName: fullName.trim(),
      email: emailLower,
      role: role,
      experienceLevel: experienceLevel,
      phone: phone?.trim().isNotEmpty == true ? phone!.trim() : null,
      birthDate: birthDate?.trim().isNotEmpty == true ? birthDate!.trim() : null,
      country: country?.trim().isNotEmpty == true
          ? country!.trim().toUpperCase()
          : null,
      governorateId: governorateId?.trim().isNotEmpty == true
          ? governorateId!.trim()
          : null,
      clearGovernorateId: clearGovernorateId,
      region: region?.trim().isNotEmpty == true ? region!.trim() : null,
      clearRegion: clearRegion,
      city: city?.trim().isNotEmpty == true ? city!.trim() : null,
      clearCity: clearCity,
      profilePhotoPath: profilePhotoPath,
      clearProfilePhoto: clearProfilePhoto,
      coverPhotoPath: coverPhotoPath,
      clearCoverPhoto: clearCoverPhoto,
      emergencyContactName: emergencyContactName?.trim().isNotEmpty == true
          ? emergencyContactName!.trim()
          : null,
      emergencyContactPhone: emergencyContactPhone?.trim().isNotEmpty == true
          ? emergencyContactPhone!.trim()
          : null,
      clearEmergencyContact: clearEmergencyContact,
      updatedAt: DateFormatFr.toIso(DateTime.now()),
    );

    await userRepository.updateUser(updated);
    notifyListeners();
    return updated;
  }

  /// Changes password after verifying the current password through [IdentityVerifier].
  Future<User> changePassword({
    required User currentUser,
    required String currentPassword,
    required String newPassword,
  }) async {
    final isOldPasswordValid =
        await identityVerifier.verify(currentUser, currentPassword);
    if (!isOldPasswordValid) {
      throw Exception(AppStrings.incorrectPassword);
    }

    final newSalt = PasswordHasher.generateSalt();
    final newPasswordHash = PasswordHasher.hashPassword(newPassword, newSalt);

    final updated = currentUser.copyWith(
      passwordHash: newPasswordHash,
      salt: newSalt,
      updatedAt: DateFormatFr.toIso(DateTime.now()),
    );

    await userRepository.updateUser(updated);
    notifyListeners();
    return updated;
  }

  /// Submits an organizer upgrade application for an existing camper user.
  Future<OrganizerApplication> submitOrganizerApplication({
    required User user,
    required String organizerType,
    String? organizationName,
    required int yearsExperience,
    required String presentation,
    required String proofPath,
    required bool acceptedSafetyCharter,
    String? socialLink,
  }) async {
    final nowIso = DateFormatFr.toIso(DateTime.now());
    final created = await userRepository.createOrganizerApplication(
      OrganizerApplication(
        userId: user.id!,
        organizerType: organizerType,
        organizationName: organizationName?.trim().isNotEmpty == true
            ? organizationName!.trim()
            : null,
        yearsExperience: yearsExperience,
        presentation: presentation.trim(),
        proofPath: proofPath.trim(),
        acceptedSafetyCharter: acceptedSafetyCharter,
        socialLink:
            socialLink?.trim().isNotEmpty == true ? socialLink!.trim() : null,
        status: OrganizerApplicationStatus.pending,
        createdAt: nowIso,
      ),
    );
    _latestOrganizerApplication = created;
    await emailService.sendAccountConfirmation(
      toEmail: user.email,
      toName: user.fullName,
      requestedOrganizer: true,
    );
    notifyListeners();
    return created;
  }
}
