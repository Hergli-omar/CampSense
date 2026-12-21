import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/phone_helper.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import 'international_phone_field.dart';

/// Card displaying emergency contact details directly in clear text
/// with a one-tap "Appeler" action, plus inline "+ Ajouter" / edit / delete.
class EmergencyContactCard extends StatelessWidget {
  final User user;

  const EmergencyContactCard({
    super.key,
    required this.user,
  });

  Future<void> _callEmergencyContact(BuildContext context, String phone) async {
    final cleaned = phone.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.isEmpty) return;

    final uri = Uri(scheme: 'tel', path: cleaned);
    final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
    if (!launched && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text(AppStrings.callEmergencyFailed)),
      );
    }
  }

  void _openEditSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditEmergencyContactSheet(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasName = user.emergencyContactName != null &&
        user.emergencyContactName!.trim().isNotEmpty;
    final phone = user.emergencyContactPhone?.trim() ?? '';
    final hasContact = hasName && phone.isNotEmpty;

    return CsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CsIconTile(
                icon: Icons.contact_emergency_rounded,
                variant: CsTileVariant.standard,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.overtitleSecurity,
                      style: AppTheme.overtitleStyle.copyWith(
                        color: isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.emergencyContactTitle,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
                      ),
                    ),
                  ],
                ),
              ),
              if (hasContact)
                IconButton(
                  onPressed: () => _openEditSheet(context),
                  tooltip: CommonStrings.edit,
                  icon: Icon(
                    Icons.edit_outlined,
                    size: 20,
                    color:
                        isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          if (!hasContact) ...[
            Text(
              AppStrings.noEmergencyContact,
              style: GoogleFonts.inter(
                fontSize: 14,
                color: isDark
                    ? AppColors.darkTextSecondary
                    : AppColors.lightTextSecondary,
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _openEditSheet(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text(AppStrings.addEmergencyContactButton),
              ),
            ),
          ] else ...[
            // Contact Name
            Row(
              children: [
                Icon(
                  Icons.person_outline_rounded,
                  size: 18,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    user.emergencyContactName!,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            // Contact Phone + direct Call button
            Row(
              children: [
                Icon(
                  Icons.phone_outlined,
                  size: 18,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    phone,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                FilledButton.tonalIcon(
                  onPressed: () => _callEmergencyContact(context, phone),
                  style: FilledButton.styleFrom(
                    backgroundColor:
                        isDark ? AppColors.darkTile : AppColors.lightTile,
                    foregroundColor:
                        isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 8,
                    ),
                    minimumSize: Size.zero,
                    tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  icon: const Icon(Icons.phone_in_talk_rounded, size: 16),
                  label: Text(
                    AppStrings.callEmergencyButton,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _EditEmergencyContactSheet extends StatefulWidget {
  final User user;

  const _EditEmergencyContactSheet({required this.user});

  @override
  State<_EditEmergencyContactSheet> createState() =>
      _EditEmergencyContactSheetState();
}

class _EditEmergencyContactSheetState
    extends State<_EditEmergencyContactSheet> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late String _countryCode;
  bool _isSaving = false;

  bool get _hasExisting =>
      (widget.user.emergencyContactName?.trim().isNotEmpty == true) &&
      (widget.user.emergencyContactPhone?.trim().isNotEmpty == true);

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.user.emergencyContactName ?? '',
    );
    final parsed = PhoneHelper.parseStoredE164(
      widget.user.emergencyContactPhone,
      fallbackCountryCode:
          widget.user.country ?? LocationData.defaultCountryCode,
    );
    _countryCode = parsed?.countryCode ?? LocationData.defaultCountryCode;
    _phoneController = TextEditingController(
      text: parsed?.nationalDigits ?? '',
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();
    setState(() => _isSaving = true);

    try {
      final phoneE164 =
          PhoneHelper.toE164(_phoneController.text, _countryCode);
      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: widget.user.fullName,
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
        emergencyContactName: _nameController.text.trim(),
        emergencyContactPhone: phoneE164,
      );

      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.profileUpdatedSuccess),
            backgroundColor: AppColors.lightPrimary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(e.toString().replaceAll('Exception: ', '')),
            backgroundColor: AppColors.lightDanger,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();
    setState(() => _isSaving = true);

    try {
      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: widget.user.fullName,
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
        clearEmergencyContact: true,
      );

      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(AppStrings.profileUpdatedSuccess),
            backgroundColor: AppColors.lightPrimary,
          ),
        );
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 16,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkCardBorder
                        : AppColors.lightCardBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Text(
                _hasExisting
                    ? AppStrings.editEmergencyContactTitle
                    : AppStrings.addEmergencyContactButton,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
                ),
              ),
              const SizedBox(height: 16),
              CsTextField(
                controller: _nameController,
                labelText: AppStrings.emergencyContactNameLabel,
                hintText: AppStrings.emergencyContactNameHint,
                prefixIcon: const Icon(Icons.person_add_outlined, size: 20),
                validator: (val) {
                  if (val == null || val.trim().isEmpty) {
                    return AppStrings.errEmergencyContactBothRequired;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              InternationalPhoneField(
                controller: _phoneController,
                fieldKey: _phoneFieldKey,
                labelText: AppStrings.emergencyContactPhoneLabel,
                hintText: AppStrings.emergencyContactPhoneHint,
                countryCode: _countryCode,
                required: true,
                allowCountryChange: true,
                onCountryChanged: (code) {
                  setState(() => _countryCode = code);
                },
                textInputAction: TextInputAction.done,
                extraValidator: (val) {
                  final emergencyE164 =
                      PhoneHelper.toE164(val, _countryCode);
                  if (widget.user.phone != null &&
                      emergencyE164 != null &&
                      widget.user.phone == emergencyE164) {
                    return AppStrings.errEmergencyPhoneSameAsUser;
                  }
                  return null;
                },
              ),
              const SizedBox(height: 20),
              CsButtonPrimary(
                label: CommonStrings.save,
                isLoading: _isSaving,
                onPressed: _save,
              ),
              if (_hasExisting) ...[
                const SizedBox(height: 10),
                CsButtonSecondary(
                  label: AppStrings.deleteEmergencyContactButton,
                  onPressed: _isSaving ? null : _delete,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
