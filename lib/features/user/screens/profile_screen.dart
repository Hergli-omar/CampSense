import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_fr.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/ambient_light_card.dart';
import '../widgets/circular_photo_cropper_dialog.dart';
import '../widgets/emergency_contact_card.dart';
import '../widgets/personal_details_card.dart';
import '../widgets/stay_tile.dart';
import '../widgets/user_avatar.dart';

/// Profile screen displaying identity, emergency contact, stays history,
/// ambient light settings, and account management actions.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final auth = context.read<AuthProvider>();
      if (auth.currentUser?.id != null) {
        context.read<UserProvider>().loadStays(auth.currentUser!.id!);
      }
    });
  }

  @override
  void deactivate() {
    // Automatically re-mask emergency contact phone when leaving this screen
    context.read<UserProvider>().hideEmergencyPhone();
    super.deactivate();
  }

  Future<void> _handleLogout() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => CsConfirmDialog(
        icon: Icons.logout_rounded,
        title: AppStrings.logoutConfirmTitle,
        message: AppStrings.logoutConfirmMessage,
        confirmLabel: AppStrings.logoutButton,
        cancelLabel: AppStrings.cancelButton,
        onConfirm: () => Navigator.of(ctx).pop(true),
      ),
    );

    if (confirmed == true && mounted) {
      await context.read<AuthProvider>().logout();
      if (mounted) {
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
      }
    }
  }

  Future<void> _handleDeleteAccount(User user, int staysCount) async {
    final passwordController = TextEditingController();
    var hasError = false;

    await showDialog(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (context, setDialogState) => CsConfirmDialog(
          icon: Icons.delete_forever_rounded,
          tileVariant: CsTileVariant.danger,
          title: AppStrings.deleteAccountDialogTitle,
          message: AppStrings.deleteAccountDialogBody(user.fullName, staysCount),
          confirmLabel: AppStrings.deleteAccountConfirmButton,
          cancelLabel: AppStrings.deleteAccountCancelButton,
          isDanger: true,
          extraContent: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CsTextField(
                controller: passwordController,
                labelText: AppStrings.passwordLabel,
                hintText: AppStrings.passwordHint,
                obscureText: true,
                textInputAction: TextInputAction.done,
                onFieldSubmitted: (_) => _confirmDelete(
                  dialogCtx,
                  passwordController.text,
                  setDialogState,
                  (err) => hasError = err,
                ),
              ),
              if (hasError) ...[
                const SizedBox(height: 8),
                Text(
                  AppStrings.incorrectPassword,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: AppColors.lightDanger,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ],
          ),
          onConfirm: () => _confirmDelete(
            dialogCtx,
            passwordController.text,
            setDialogState,
            (err) => hasError = err,
          ),
        ),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext dialogCtx,
    String password,
    void Function(void Function()) setDialogState,
    void Function(bool) setHasError,
  ) async {
    final authProvider = context.read<AuthProvider>();
    final isValid = await authProvider.verifyCurrentPassword(password);
    if (!isValid) {
      setDialogState(() {
        setHasError(true);
      });
      return;
    }

    if (dialogCtx.mounted) {
      Navigator.of(dialogCtx).pop();
    }

    await authProvider.deleteAccount();

    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(AppStrings.deleteAccountSuccessNotice),
          backgroundColor: AppColors.lightDanger,
        ),
      );
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
    }
  }

  void _showAddStayDialog(int userId) {
    final placeController = TextEditingController();
    final startController = TextEditingController(text: '2027-07-10');
    final endController = TextEditingController(text: '2027-07-14');
    final notesController = TextEditingController();

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          AppStrings.addStayDialogTitle,
          style: GoogleFonts.inter(fontWeight: FontWeight.bold),
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CsTextField(
                controller: placeController,
                labelText: AppStrings.stayPlaceLabel,
                hintText: AppStrings.stayPlaceHint,
              ),
              const SizedBox(height: 12),
              CsTextField(
                controller: startController,
                labelText: AppStrings.stayStartDateLabel,
                hintText: 'AAAA-MM-JJ',
              ),
              const SizedBox(height: 12),
              CsTextField(
                controller: endController,
                labelText: AppStrings.stayEndDateLabel,
                hintText: 'AAAA-MM-JJ',
              ),
              const SizedBox(height: 12),
              CsTextField(
                controller: notesController,
                labelText: AppStrings.stayNotesLabel,
                hintText: AppStrings.stayNotesHint,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text(AppStrings.cancelButton),
          ),
          ElevatedButton(
            onPressed: () async {
              if (placeController.text.trim().isEmpty) return;
              await context.read<UserProvider>().addStay(
                    userId: userId,
                    placeName: placeController.text.trim(),
                    startDate: '${startController.text.trim()}T00:00:00.000',
                    endDate: '${endController.text.trim()}T23:59:59.000',
                    notes: notesController.text.trim(),
                  );
              if (ctx.mounted) Navigator.of(ctx).pop();
            },
            child: const Text(AppStrings.saveStayButton),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = authProvider.currentUser;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final stays = userProvider.stays;
    final hasCover = user.coverPhotoPath != null &&
        user.coverPhotoPath!.trim().isNotEmpty &&
        File(user.coverPhotoPath!).existsSync();
    final colorScheme = Theme.of(context).colorScheme;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Screen Header with back button if opened as a pushed route
              CsScreenHeader(
                overtitle: AppStrings.overtitleProfile,
                title: AppStrings.profileTitle,
                trailing: Navigator.of(context).canPop()
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        tooltip: CommonStrings.back,
                        onPressed: () => Navigator.of(context).pop(),
                      )
                    : null,
              ),
              const SizedBox(height: 16),

              // 1. Cover Photo Banner + Overlapping Centered Profile Photo + Name + Organizer Badge
              CsCard(
                padding: EdgeInsets.zero,
                child: Column(
                  children: [
                    SizedBox(
                      height: 210,
                      child: Stack(
                        clipBehavior: Clip.none,
                        alignment: Alignment.topCenter,
                        children: [
                          // Cover Banner
                          GestureDetector(
                            onTap: () => _showCoverOptionsSheet(context, user),
                            child: ClipRRect(
                              borderRadius: const BorderRadius.vertical(
                                top: Radius.circular(20),
                              ),
                              child: SizedBox(
                                height: 160,
                                width: double.infinity,
                                child: hasCover
                                    ? Image.file(
                                        File(user.coverPhotoPath!),
                                        fit: BoxFit.cover,
                                      )
                                    : Container(
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            begin: Alignment.topLeft,
                                            end: Alignment.bottomRight,
                                            colors: [
                                              colorScheme.primary
                                                  .withValues(alpha: 0.25),
                                              isDark
                                                  ? AppColors.darkTile
                                                  : AppColors.lightTile,
                                            ],
                                          ),
                                        ),
                                      ),
                              ),
                            ),
                          ),

                          // Camera button in cover corner
                          Positioned(
                            right: 12,
                            top: 114,
                            child: Material(
                              color: isDark
                                  ? AppColors.darkCard
                                  : AppColors.lightCard,
                              shape: const CircleBorder(),
                              elevation: 2,
                              child: InkWell(
                                customBorder: const CircleBorder(),
                                onTap: () =>
                                    _showCoverOptionsSheet(context, user),
                                child: Padding(
                                  padding: const EdgeInsets.all(8),
                                  child: Icon(
                                    Icons.camera_alt_rounded,
                                    size: 18,
                                    color: isDark
                                        ? AppColors.darkTitle
                                        : AppColors.lightTitle,
                                  ),
                                ),
                              ),
                            ),
                          ),

                          // Overlapping Centered Profile Avatar
                          Positioned(
                            bottom: 0,
                            child: GestureDetector(
                              onTap: () => _showPhotoOptionsSheet(context, user),
                              child: Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkCard
                                      : AppColors.lightCard,
                                  shape: BoxShape.circle,
                                ),
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    UserAvatar(
                                      initials: user.initials,
                                      photoPath: user.profilePhotoPath,
                                      radius: 48,
                                      fontSize: 30,
                                    ),
                                    Positioned(
                                      right: -2,
                                      bottom: -2,
                                      child: Container(
                                        padding: const EdgeInsets.all(7),
                                        decoration: BoxDecoration(
                                          color: isDark
                                              ? AppColors.darkPrimary
                                              : AppColors.lightPrimary,
                                          shape: BoxShape.circle,
                                          border: Border.all(
                                            color: isDark
                                                ? AppColors.darkCard
                                                : AppColors.lightCard,
                                            width: 2.5,
                                          ),
                                        ),
                                        child: Icon(
                                          Icons.camera_alt_rounded,
                                          size: 16,
                                          color: colorScheme.onPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 20),
                      child: Column(
                        children: [
                          Text(
                            user.fullName,
                            textAlign: TextAlign.center,
                            style: GoogleFonts.inter(
                              fontSize: 21,
                              fontWeight: FontWeight.bold,
                              color: isDark
                                  ? AppColors.darkTitle
                                  : AppColors.lightTitle,
                            ),
                          ),
                          if (user.role == 'organizer') ...[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 5,
                              ),
                              decoration: BoxDecoration(
                                color: isDark
                                    ? AppColors.darkPrimary
                                        .withValues(alpha: 0.18)
                                    : AppColors.lightPrimary
                                        .withValues(alpha: 0.12),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    Icons.verified_rounded,
                                    size: 15,
                                    color: isDark
                                        ? AppColors.darkPrimary
                                        : AppColors.lightPrimary,
                                  ),
                                  const SizedBox(width: 6),
                                  Text(
                                    user.roleLabelFr,
                                    style: GoogleFonts.inter(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                      color: isDark
                                          ? AppColors.darkPrimary
                                          : AppColors.lightPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Organizer application status banner (if user is still camper with a pending/rejected request)
              if (user.role == 'camper' &&
                  userProvider.latestOrganizerApplication != null) ...[
                _buildOrganizerStatusBanner(
                  context,
                  isDark,
                  userProvider.latestOrganizerApplication!,
                ),
                const SizedBox(height: 18),
              ],

              // 2. Informations & contact (Email, Téléphone, Date de naissance, Membre depuis, Pays, Gouvernorat/Région, Ville)
              PersonalDetailsCard(user: user),
              const SizedBox(height: 18),

              // 3. Contact d'urgence
              EmergencyContactCard(user: user),
              const SizedBox(height: 18),

              // 3. Stays History (Temporary until Event module integration)
              CsCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.overtitleStays,
                                style: AppTheme.overtitleStyle.copyWith(
                                  color: isDark
                                      ? AppColors.darkTextSecondary
                                      : AppColors.lightTextSecondary,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                AppStrings.staysHistoryTitle,
                                style: GoogleFonts.inter(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.darkTitle
                                      : AppColors.lightTitle,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (kDebugMode && user.id != null)
                          IconButton(
                            tooltip: AppStrings.addStayDemoButton,
                            icon: Icon(
                              Icons.add_circle_outline_rounded,
                              color: isDark
                                  ? AppColors.darkPrimary
                                  : AppColors.lightPrimary,
                            ),
                            onPressed: () => _showAddStayDialog(user.id!),
                          ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      AppStrings.staysHistorySubtitle,
                      style: GoogleFonts.inter(
                        fontSize: 12,
                        fontStyle: FontStyle.italic,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (userProvider.isLoadingStays)
                      const Center(
                        child: Padding(
                          padding: EdgeInsets.all(16),
                          child: CircularProgressIndicator(),
                        ),
                      )
                    else if (stays.isEmpty)
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          AppStrings.noStaysYet,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      )
                    else
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: stays.length,
                        itemBuilder: (context, index) {
                          final stay = stays[index];
                          return StayTile(
                            stay: stay,
                            onDelete: kDebugMode
                                ? () async {
                                    if (stay.id != null) {
                                      await userProvider.deleteStay(stay.id!);
                                      if (context.mounted) {
                                        ScaffoldMessenger.of(context)
                                            .showSnackBar(
                                          const SnackBar(
                                            content: Text(
                                                AppStrings.stayDeletedNotice),
                                            duration: Duration(seconds: 2),
                                          ),
                                        );
                                      }
                                    }
                                  }
                                : null,
                          );
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 4. Appearance & Ambient Light Sensor Card
              const AmbientLightCard(),
              const SizedBox(height: 24),

              // 5. Actions: Edit Profile, Logout, Delete Account
              CsButtonPrimary(
                label: AppStrings.editProfileTitle,
                icon: Icons.edit_outlined,
                onPressed: () =>
                    Navigator.of(context).pushNamed('/edit_profile'),
              ),
              const SizedBox(height: 12),
              CsButtonSecondary(
                label: AppStrings.logoutButton,
                icon: Icons.logout_rounded,
                onPressed: _handleLogout,
              ),
              const SizedBox(height: 24),

              // Danger Zone Card
              CsCard(
                backgroundColor: isDark
                    ? AppColors.darkDangerTile.withAlpha(80)
                    : AppColors.lightDangerTile.withAlpha(120),
                borderColor: isDark
                    ? AppColors.darkDanger.withAlpha(100)
                    : AppColors.lightDanger.withAlpha(100),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const CsIconTile(
                          icon: Icons.warning_rounded,
                          variant: CsTileVariant.danger,
                          size: 38,
                          iconSize: 20,
                        ),
                        const SizedBox(width: 12),
                        Text(
                          AppStrings.deleteAccountDangerZone,
                          style: GoogleFonts.inter(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: isDark
                                ? AppColors.darkDanger
                                : AppColors.lightDanger,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Text(
                      "La suppression de votre compte efface définitivement toutes vos données locales.",
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 16),
                    CsButtonPrimary(
                      label: AppStrings.deleteAccountButton,
                      isDanger: true,
                      icon: Icons.delete_forever_rounded,
                      onPressed: () =>
                          _handleDeleteAccount(user, stays.length),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 32),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _showPhotoOptionsSheet(BuildContext context, User user) async {
    final hasPhoto = user.profilePhotoPath != null &&
        user.profilePhotoPath!.trim().isNotEmpty &&
        File(user.profilePhotoPath!).existsSync();

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasPhoto)
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: const Text(AppStrings.viewPhotoOption),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _openFullScreenPhoto(context, user.profilePhotoPath!);
                },
              ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.photoSourceCamera),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdatePhoto(context, user, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.chooseFromGalleryOption),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdatePhoto(context, user, ImageSource.gallery);
              },
            ),
            if (hasPhoto)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.lightDanger,
                ),
                title: const Text(
                  AppStrings.deletePhotoOption,
                  style: TextStyle(color: AppColors.lightDanger),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _saveProfilePhoto(context, user, clear: true);
                },
              ),
          ],
        ),
      ),
    );
  }

  void _openFullScreenPhoto(BuildContext context, String path) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        fullscreenDialog: true,
        builder: (viewerCtx) => Scaffold(
          backgroundColor: Colors.black,
          appBar: AppBar(
            backgroundColor: Colors.black,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.close_rounded),
              onPressed: () => Navigator.of(viewerCtx).pop(),
            ),
          ),
          body: Center(
            child: InteractiveViewer(
              minScale: 0.8,
              maxScale: 5.0,
              child: Image.file(
                File(path),
                fit: BoxFit.contain,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _pickAndUpdatePhoto(
    BuildContext context,
    User user,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1024,
      maxHeight: 1024,
      imageQuality: 90,
    );
    if (picked == null || !context.mounted) return;

    final croppedPath = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (_) => CircularPhotoCropperDialog(sourcePath: picked.path),
    );
    if (croppedPath == null || !context.mounted) return;

    await _saveProfilePhoto(context, user, photoPath: croppedPath);
  }

  Future<void> _saveProfilePhoto(
    BuildContext context,
    User user, {
    String? photoPath,
    bool clear = false,
  }) async {
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();

    final updated = await userProvider.updateProfile(
      currentUser: user,
      fullName: user.fullName,
      email: user.email,
      role: user.role,
      experienceLevel: user.experienceLevel,
      profilePhotoPath: photoPath,
      clearProfilePhoto: clear,
    );
    authProvider.refreshCurrentUser(updated);
  }

  Future<void> _showCoverOptionsSheet(BuildContext context, User user) async {
    final hasCover = user.coverPhotoPath != null &&
        user.coverPhotoPath!.trim().isNotEmpty &&
        File(user.coverPhotoPath!).existsSync();

    await showModalBottomSheet<void>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (hasCover)
              ListTile(
                leading: const Icon(Icons.visibility_outlined),
                title: const Text(AppStrings.viewPhotoOption),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _openFullScreenPhoto(context, user.coverPhotoPath!);
                },
              ),
            ListTile(
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text(AppStrings.photoSourceCamera),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdateCoverPhoto(context, user, ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text(AppStrings.chooseFromGalleryOption),
              onTap: () {
                Navigator.of(sheetCtx).pop();
                _pickAndUpdateCoverPhoto(context, user, ImageSource.gallery);
              },
            ),
            if (hasCover)
              ListTile(
                leading: const Icon(
                  Icons.delete_outline_rounded,
                  color: AppColors.lightDanger,
                ),
                title: const Text(
                  AppStrings.deleteCoverPhotoOption,
                  style: TextStyle(color: AppColors.lightDanger),
                ),
                onTap: () {
                  Navigator.of(sheetCtx).pop();
                  _saveCoverPhoto(context, user, clear: true);
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUpdateCoverPhoto(
    BuildContext context,
    User user,
    ImageSource source,
  ) async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(
      source: source,
      maxWidth: 1600,
      maxHeight: 900,
      imageQuality: 90,
    );
    if (picked == null || !context.mounted) return;

    await _saveCoverPhoto(context, user, coverPath: picked.path);
  }

  Future<void> _saveCoverPhoto(
    BuildContext context,
    User user, {
    String? coverPath,
    bool clear = false,
  }) async {
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();

    final updated = await userProvider.updateProfile(
      currentUser: user,
      fullName: user.fullName,
      email: user.email,
      role: user.role,
      experienceLevel: user.experienceLevel,
      coverPhotoPath: coverPath,
      clearCoverPhoto: clear,
    );
    authProvider.refreshCurrentUser(updated);
  }

  Widget _buildOrganizerStatusBanner(
    BuildContext context,
    bool isDark,
    dynamic app,
  ) {
    final isPending = app.isPending == true;
    final bgColor = isPending
        ? (isDark
            ? AppColors.darkAmberBackground
            : AppColors.lightAmberBackground)
        : (isDark ? AppColors.darkDangerTile : AppColors.lightDangerTile);
    final fgColor = isPending
        ? (isDark ? AppColors.darkAmberText : AppColors.lightAmberText)
        : (isDark ? AppColors.darkDanger : AppColors.lightDanger);

    final note = app.adminNote as String?;
    final bodyText = isPending
        ? AppStrings.orgPendingBannerBody
        : (note != null && note.isNotEmpty
            ? '${AppStrings.orgRejectedBannerBody}\n${AppStrings.adminRejectReasonLabel} : $note'
            : AppStrings.orgRejectedBannerBody);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            isPending
                ? Icons.hourglass_top_rounded
                : Icons.cancel_outlined,
            color: fgColor,
            size: 22,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isPending
                      ? AppStrings.orgPendingBannerTitle
                      : AppStrings.orgRejectedBannerTitle,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: fgColor,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  bodyText,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: fgColor,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
