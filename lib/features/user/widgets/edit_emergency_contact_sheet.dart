import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/phone_helper.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import 'international_phone_field.dart';

/// Opens the modal bottom sheet allowing the user to add, edit, or delete
/// their personal emergency contact. Both name and phone must be provided.
Future<void> showEditEmergencyContactSheet(BuildContext context, User user) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => EditEmergencyContactSheet(user: user),
  );
}

class EditEmergencyContactSheet extends StatefulWidget {
  final User user;

  const EditEmergencyContactSheet({
    super.key,
    required this.user,
  });

  @override
  State<EditEmergencyContactSheet> createState() =>
      _EditEmergencyContactSheetState();
}

class _EditEmergencyContactSheetState extends State<EditEmergencyContactSheet> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _nameController;
  late final TextEditingController _phoneController;
  late String _countryCode;
  bool _isSaving = false;
  String? _error;

  bool get _hasExisting =>
      (widget.user.emergencyContactName?.trim().isNotEmpty == true) &&
      (widget.user.emergencyContactPhone?.trim().isNotEmpty == true);

  @override
  void initState() {
    super.initState();
    _nameController =
        TextEditingController(text: widget.user.emergencyContactName ?? '');
    final parsed = PhoneHelper.parseStoredE164(
      widget.user.emergencyContactPhone,
      fallbackCountryCode:
          widget.user.country ?? LocationData.defaultCountryCode,
    );
    _countryCode = parsed?.countryCode ?? LocationData.defaultCountryCode;
    _phoneController =
        TextEditingController(text: parsed?.nationalDigits ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final phoneE164 = PhoneHelper.toE164(_phoneController.text, _countryCode);
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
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
          SnackBar(
            content: const Text(AppStrings.profileUpdatedSuccess),
            backgroundColor: context.colors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _delete() async {
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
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
          SnackBar(
            content: const Text(AppStrings.profileUpdatedSuccess),
            backgroundColor: context.colors.primary,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _error = e.toString().replaceFirst('Exception: ', ''));
      }
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Padding(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.cardBorder,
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
                  color: colors.title,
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
                onCountryChanged: (code) => setState(() => _countryCode = code),
                textInputAction: TextInputAction.done,
                extraValidator: (val) {
                  final emergencyE164 = PhoneHelper.toE164(val, _countryCode);
                  if (widget.user.phone != null &&
                      emergencyE164 != null &&
                      widget.user.phone == emergencyE164) {
                    return AppStrings.errEmergencyPhoneSameAsUser;
                  }
                  return null;
                },
              ),
              if (_error != null && _error!.trim().isNotEmpty) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: colors.dangerTile,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _error!,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: colors.danger,
                    ),
                  ),
                ),
              ],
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
                  isDanger: true,
                  onPressed: _isSaving ? null : _delete,
                ),
              ],
              const SizedBox(height: 10),
              CsButtonSecondary(
                label: CommonStrings.cancel,
                onPressed: _isSaving ? null : () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
