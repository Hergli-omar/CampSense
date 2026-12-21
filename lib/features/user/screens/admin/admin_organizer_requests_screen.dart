import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../../core/constants/strings.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/widgets/cs_button_primary.dart';
import '../../../../core/widgets/cs_button_secondary.dart';
import '../../../../core/widgets/cs_card.dart';
import '../../../../core/widgets/cs_confirm_dialog.dart';
import '../../../../core/widgets/cs_icon_tile.dart';
import '../../../../core/widgets/cs_screen_header.dart';
import '../../../../core/widgets/cs_text_field.dart';
import '../../models/organizer_application.dart';
import '../../providers/admin_users_provider.dart';
import '../../providers/auth_provider.dart';

/// Admin screen displaying pending Organizer upgrade requests
/// with full details, proof file inspection, and Approve/Reject actions.
class AdminOrganizerRequestsScreen extends StatelessWidget {
  const AdminOrganizerRequestsScreen({super.key});

  Future<void> _handleApprove(
    BuildContext context,
    AdminUsersProvider provider,
    OrganizerApplication app,
  ) async {
    final admin = context.read<AuthProvider>().currentUser;
    if (admin == null) return;

    final ok = await provider.approveOrganizerApplication(
      adminUser: admin,
      application: app,
    );
    if (ok && context.mounted) {
      final emailErr = provider.lastEmailError;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            emailErr == null
                ? AppStrings.adminRequestApprovedNotice
                : '${AppStrings.adminRequestApprovedNotice} (EmailJS: $emailErr)',
          ),
          backgroundColor:
              emailErr == null ? AppColors.lightPrimary : AppColors.lightDanger,
        ),
      );
    }
  }

  Future<void> _handleReject(
    BuildContext context,
    AdminUsersProvider provider,
    OrganizerApplication app,
  ) async {
    final admin = context.read<AuthProvider>().currentUser;
    if (admin == null) return;

    final reasonController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogCtx) => CsConfirmDialog(
        icon: Icons.cancel_outlined,
        tileVariant: CsTileVariant.danger,
        title: AppStrings.adminRejectRequest,
        message: AppStrings.orgRejectedBannerBody,
        confirmLabel: AppStrings.adminRejectRequest,
        cancelLabel: AppStrings.cancelButton,
        isDanger: true,
        extraContent: CsTextField(
          controller: reasonController,
          labelText: AppStrings.adminRejectReasonLabel,
          hintText: AppStrings.adminRejectReasonHint,
          maxLines: 2,
        ),
        onConfirm: () => Navigator.of(dialogCtx).pop(true),
      ),
    );

    if (confirmed == true && context.mounted) {
      final ok = await provider.rejectOrganizerApplication(
        adminUser: admin,
        application: app,
        reason: reasonController.text,
      );
      if (ok && context.mounted) {
        final emailErr = provider.lastEmailError;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              emailErr == null
                  ? AppStrings.adminRequestRejectedNotice
                  : '${AppStrings.adminRequestRejectedNotice} (EmailJS: $emailErr)',
            ),
            backgroundColor: emailErr == null ? null : AppColors.lightDanger,
          ),
        );
      }
    }
    reasonController.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdminUsersProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final applications = provider.pendingApplications;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
              child: CsScreenHeader(
                overtitle: AppStrings.overtitleAdmin,
                title: AppStrings.adminOrganizerRequestsTitle,
                trailing: IconButton(
                  icon: const Icon(Icons.arrow_back_rounded),
                  tooltip: CommonStrings.back,
                  onPressed: () => Navigator.of(context).pop(),
                ),
              ),
            ),
            Expanded(
              child: applications.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(24),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.inbox_outlined,
                              size: 48,
                              color: isDark
                                  ? AppColors.darkTextSecondary
                                  : AppColors.lightTextSecondary,
                            ),
                            const SizedBox(height: 12),
                            Text(
                              AppStrings.adminOrganizerRequestsEmpty,
                              textAlign: TextAlign.center,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                color: isDark
                                    ? AppColors.darkTextSecondary
                                    : AppColors.lightTextSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.all(20),
                      itemCount: applications.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 14),
                      itemBuilder: (context, index) {
                        final app = applications[index];
                        final applicant = provider.applicantFor(app.userId);
                        final proofName = app.proofPath
                            .split(Platform.pathSeparator)
                            .last
                            .split('/')
                            .last;
                        final isPdf = proofName.toLowerCase().endsWith('.pdf');
                        final hasImageFile = !isPdf &&
                            File(app.proofPath).existsSync();

                        return CsCard(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                applicant?.fullName ?? 'Utilisateur #${app.userId}',
                                style: GoogleFonts.inter(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                  color: isDark
                                      ? AppColors.darkTitle
                                      : AppColors.lightTitle,
                                ),
                              ),
                              if (applicant != null) ...[
                                const SizedBox(height: 2),
                                Text(
                                  applicant.email,
                                  style: GoogleFonts.inter(
                                    fontSize: 13,
                                    color: isDark
                                        ? AppColors.darkTextSecondary
                                        : AppColors.lightTextSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 12),
                              _buildInfoRow(
                                AppStrings.orgTypeLabel,
                                app.organizationName != null &&
                                        app.organizationName!.isNotEmpty
                                    ? '${app.organizerTypeLabelFr} · ${app.organizationName}'
                                    : app.organizerTypeLabelFr,
                                isDark,
                              ),
                              const SizedBox(height: 6),
                              _buildInfoRow(
                                AppStrings.orgYearsExpLabel,
                                '${app.yearsExperience} ans',
                                isDark,
                              ),
                              const SizedBox(height: 8),
                              Text(
                                app.presentation,
                                style: GoogleFonts.inter(
                                  fontSize: 13,
                                  color: isDark
                                      ? AppColors.darkTextPrimary
                                      : AppColors.lightTextPrimary,
                                ),
                              ),
                              if (app.socialLink != null &&
                                  app.socialLink!.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Row(
                                  children: [
                                    const Icon(Icons.link_rounded, size: 16),
                                    const SizedBox(width: 6),
                                    Expanded(
                                      child: Text(
                                        app.socialLink!,
                                        overflow: TextOverflow.ellipsis,
                                        style: GoogleFonts.inter(
                                          fontSize: 12,
                                          color: isDark
                                              ? AppColors.darkPrimary
                                              : AppColors.lightPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                              const SizedBox(height: 10),
                              Container(
                                padding: const EdgeInsets.all(10),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? AppColors.darkTile
                                      : AppColors.lightTile,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          isPdf
                                              ? Icons.picture_as_pdf_rounded
                                              : Icons.image_rounded,
                                          size: 18,
                                          color: isDark
                                              ? AppColors.darkPrimary
                                              : AppColors.lightPrimary,
                                        ),
                                        const SizedBox(width: 8),
                                        Expanded(
                                          child: Text(
                                            proofName,
                                            overflow: TextOverflow.ellipsis,
                                            style: GoogleFonts.inter(
                                              fontSize: 13,
                                              fontWeight: FontWeight.w600,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (hasImageFile) ...[
                                      const SizedBox(height: 8),
                                      ClipRRect(
                                        borderRadius: BorderRadius.circular(8),
                                        child: Image.file(
                                          File(app.proofPath),
                                          height: 120,
                                          width: double.infinity,
                                          fit: BoxFit.cover,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: CsButtonSecondary(
                                      label: AppStrings.adminRejectRequest,
                                      onPressed: () =>
                                          _handleReject(context, provider, app),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: CsButtonPrimary(
                                      label: AppStrings.adminApproveRequest,
                                      onPressed: () =>
                                          _handleApprove(context, provider, app),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, bool isDark) {
    return Row(
      children: [
        Text(
          '$label : ',
          style: GoogleFonts.inter(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: isDark
                ? AppColors.darkTextSecondary
                : AppColors.lightTextSecondary,
          ),
        ),
        Expanded(
          child: Text(
            value,
            overflow: TextOverflow.ellipsis,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
