import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../data/user_repository.dart';
import '../models/organizer_application.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/ambient_light_card.dart';
import '../widgets/emergency_numbers_card.dart';
import '../widgets/personal_details_card.dart';
import '../widgets/profile_cover_header.dart';
import '../widgets/stay_tile.dart';

/// Simplified consultation Profile screen with edge-to-edge cover photo,
/// overlay actions ('<', edit pencil, '...' menu), overlapping avatar,
/// name, role badge, collapsible "Informations & contact" card,
/// stays history, and ambient light settings.
class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const String _menuLogout = 'logout';
  static const String _menuDeleteAccount = 'delete_account';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final auth = context.read<AuthProvider>();
      if (auth.currentUser?.id != null) {
        context.read<UserProvider>().loadStays(auth.currentUser!.id!);
      }
    });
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
    final fullMessage =
        '${AppStrings.deleteAccountPermanentExplanation}\n\n'
        '${AppStrings.deleteAccountDialogBody(user.fullName, staysCount)}';

    await showDialog<void>(
      context: context,
      builder: (dialogCtx) => StatefulBuilder(
        builder: (builderCtx, setDialogState) {
          final errorColor = Theme.of(builderCtx).colorScheme.error;
          return CsConfirmDialog(
            icon: Icons.delete_forever_rounded,
            tileVariant: CsTileVariant.danger,
            title: AppStrings.deleteAccountDialogTitle,
            message: fullMessage,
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
                      color: errorColor,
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
          );
        },
      ),
    );
    passwordController.dispose();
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

    try {
      await authProvider.deleteAccount();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(AppStrings.deleteAccountSuccessNotice),
            backgroundColor: context.colors.danger,
          ),
        );
        Navigator.of(context).pushNamedAndRemoveUntil('/login', (r) => false);
      }
    } on SecurityException catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.message),
            backgroundColor: context.colors.danger,
          ),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text(CommonStrings.errorGeneric),
            backgroundColor: context.colors.danger,
          ),
        );
      }
    }
  }

  void _showAddStayDialog(int userId) {
    final placeController = TextEditingController();
    final startController = TextEditingController(text: '2027-07-10');
    final endController = TextEditingController(text: '2027-07-14');
    final notesController = TextEditingController();

    showDialog<void>(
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
            style: ElevatedButton.styleFrom(minimumSize: Size.zero),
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
    ).then((_) {
      placeController.dispose();
      startController.dispose();
      endController.dispose();
      notesController.dispose();
    });
  }

  void _openEditProfile() {
    Navigator.of(context).pushNamed('/edit_profile');
  }

  IconData _roleBadgeIcon(String role) {
    switch (role) {
      case 'organizer':
        return Icons.verified_rounded;
      case 'admin':
        return Icons.shield_outlined;
      case 'camper':
      default:
        return Icons.terrain_rounded;
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = authProvider.currentUser;
    final colors = context.colors;
    final errorColor = Theme.of(context).colorScheme.error;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final stays = userProvider.stays;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // 1. Edge-to-edge cover photo with overlay buttons and overlapping avatar
              ProfileCoverHeader(
                user: user,
                topLeftAction: ProfileCoverOverlayButton(
                  icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 18),
                  tooltip: CommonStrings.back,
                  onPressed: () {
                    if (Navigator.of(context).canPop()) {
                      Navigator.of(context).pop();
                    }
                  },
                ),
                topRightActions: [
                  ProfileCoverOverlayButton(
                    icon: const Icon(Icons.edit_outlined),
                    tooltip: CommonStrings.edit,
                    onPressed: _openEditProfile,
                  ),
                  SizedBox(
                    width: 40,
                    height: 40,
                    child: Material(
                      color: colors.card.withValues(alpha: 0.78),
                      shape: const CircleBorder(),
                      child: PopupMenuButton<String>(
                        icon: Icon(
                          Icons.more_horiz_rounded,
                          color: colors.title,
                          size: 20,
                        ),
                        padding: EdgeInsets.zero,
                        constraints:
                            const BoxConstraints.tightFor(width: 220),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        onSelected: (value) {
                          if (value == _menuLogout) {
                            _handleLogout();
                          } else if (value == _menuDeleteAccount) {
                            _handleDeleteAccount(user, stays.length);
                          }
                        },
                        itemBuilder: (_) => [
                          PopupMenuItem<String>(
                            value: _menuLogout,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.logout_rounded,
                                  size: 20,
                                  color: colors.textPrimary,
                                ),
                                const SizedBox(width: 12),
                                Text(
                                  AppStrings.logoutButton,
                                  style: GoogleFonts.inter(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w500,
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          PopupMenuItem<String>(
                            value: _menuDeleteAccount,
                            child: Row(
                              children: [
                                Icon(
                                  Icons.delete_forever_rounded,
                                  size: 20,
                                  color: errorColor,
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Text(
                                    AppStrings.deleteAccountMenuLabel,
                                    style: GoogleFonts.inter(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: errorColor,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),

              // Centered Name + Role Badge
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  children: [
                    Text(
                      user.fullName,
                      textAlign: TextAlign.center,
                      style: GoogleFonts.inter(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: colors.title,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: colors.primary.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            _roleBadgeIcon(user.role),
                            size: 15,
                            color: colors.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            user.roleLabelFr,
                            style: GoogleFonts.inter(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: colors.primary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Content Sections
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Organizer application status banner
                    if (user.role == 'camper' &&
                        userProvider.latestOrganizerApplication != null) ...[
                      _buildOrganizerStatusBanner(
                        context,
                        userProvider.latestOrganizerApplication!,
                      ),
                      const SizedBox(height: 18),
                    ],

                    // 2. Collapsible "Informations & contact" card
                    PersonalDetailsCard(
                      user: user,
                      onEditPressed: _openEditProfile,
                    ),
                    const SizedBox(height: 18),

                    // 3. Collapsible "Numéros d'urgence" card (offline)
                    EmergencyNumbersCard(user: user),
                    const SizedBox(height: 18),

                    // 4. Stays History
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
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      AppStrings.staysHistoryTitle,
                                      style: GoogleFonts.inter(
                                        fontSize: 18,
                                        fontWeight: FontWeight.bold,
                                        color: colors.title,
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
                                    color: colors.primary,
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
                              color: colors.textSecondary,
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
                                  color: colors.textSecondary,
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
                                            await userProvider
                                                .deleteStay(stay.id!);
                                            if (context.mounted) {
                                              ScaffoldMessenger.of(context)
                                                  .showSnackBar(
                                                const SnackBar(
                                                  content: Text(AppStrings
                                                      .stayDeletedNotice),
                                                  duration:
                                                      Duration(seconds: 2),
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
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOrganizerStatusBanner(
    BuildContext context,
    OrganizerApplication app,
  ) {
    final colors = context.colors;
    final isPending = app.isPending;
    final bgColor = isPending ? colors.amberBackground : colors.dangerTile;
    final fgColor = isPending ? colors.amberText : colors.danger;
    final note = app.adminNote;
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
            isPending ? Icons.hourglass_top_rounded : Icons.cancel_outlined,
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
