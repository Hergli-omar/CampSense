import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/date_format_fr.dart';
import '../../../core/utils/phone_helper.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import 'country_picker_field.dart';
import 'governorate_autocomplete_field.dart';
import 'international_phone_field.dart';

/// Profile card displaying "Informations & contact" (email, phone, birth date,
/// member since, country, governorate/region, city).
/// Empty editable fields show "Non renseigné" with a "+ Ajouter" button.
/// A pencil icon in the section header allows editing all fields inline via a bottom sheet.
class PersonalDetailsCard extends StatelessWidget {
  final User user;

  const PersonalDetailsCard({
    super.key,
    required this.user,
  });

  void _openEditSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => _EditPersonalDetailsSheet(user: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final secondaryColor =
        isDark ? AppColors.darkTextSecondary : AppColors.lightTextSecondary;
    final countryOption = LocationData.findCountryByCode(user.country);
    final isTunisia = (user.country ?? LocationData.defaultCountryCode) ==
        LocationData.defaultCountryCode;

    final govLabel =
        isTunisia ? AppStrings.governorateLabel : AppStrings.regionRequiredLabel;
    final govValue = isTunisia
        ? LocationData.findGovernorateById(user.governorateId)?.name
        : (user.region?.trim().isNotEmpty == true ? user.region!.trim() : null);
    final cityValue =
        user.city?.trim().isNotEmpty == true ? user.city!.trim() : null;
    final phoneValue =
        user.phone?.trim().isNotEmpty == true ? user.phone!.trim() : null;
    final birthDateValue = user.birthDate?.trim().isNotEmpty == true
        ? DateFormatFr.formatShort(DateFormatFr.parseIso(user.birthDate!))
        : null;
    final memberSince = DateFormatFr.parseIso(user.createdAt);

    return CsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const CsIconTile(
                icon: Icons.person_pin_circle_outlined,
                variant: CsTileVariant.standard,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.overtitleProfile,
                      style: AppTheme.overtitleStyle.copyWith(
                        color: secondaryColor,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.personalDetailsTitle,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: () => _openEditSheet(context),
                tooltip: CommonStrings.edit,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Email
          _DetailRow(
            leading: Icon(Icons.email_outlined, size: 18, color: secondaryColor),
            label: AppStrings.emailLabel,
            value: user.email,
          ),
          const SizedBox(height: 12),

          // 2. Téléphone
          _DetailRow(
            leading: Icon(Icons.phone_outlined, size: 18, color: secondaryColor),
            label: AppStrings.phoneLabel,
            value: phoneValue,
            onAddPressed: () => _openEditSheet(context),
          ),
          const SizedBox(height: 12),

          // 3. Date de naissance
          _DetailRow(
            leading: Icon(Icons.cake_outlined, size: 18, color: secondaryColor),
            label: AppStrings.birthDateLabel,
            value: birthDateValue,
            onAddPressed: () => _openEditSheet(context),
          ),
          const SizedBox(height: 12),

          // 4. Membre depuis
          _DetailRow(
            leading: Icon(
              Icons.calendar_month_outlined,
              size: 18,
              color: secondaryColor,
            ),
            label: AppStrings.registeredSince,
            value: DateFormatFr.formatMemberSince(memberSince),
          ),
          const SizedBox(height: 12),

          // 5. Pays
          _DetailRow(
            leading: countryOption != null
                ? CountryFlag.fromCountryCode(
                    countryOption.code,
                    theme: const ImageTheme(
                      width: 22,
                      height: 15,
                      shape: RoundedRectangle(3),
                    ),
                  )
                : Icon(Icons.public_outlined, size: 18, color: secondaryColor),
            label: AppStrings.countryLabel,
            value: countryOption?.name,
            onAddPressed: () => _openEditSheet(context),
          ),
          const SizedBox(height: 12),

          // 6. Gouvernorat / Région
          _DetailRow(
            leading: Icon(Icons.map_outlined, size: 18, color: secondaryColor),
            label: govLabel,
            value: govValue,
            onAddPressed: () => _openEditSheet(context),
          ),
          const SizedBox(height: 12),

          // 7. Ville
          _DetailRow(
            leading: Icon(
              Icons.location_city_outlined,
              size: 18,
              color: secondaryColor,
            ),
            label: AppStrings.cityLabel,
            value: cityValue,
            onAddPressed: () => _openEditSheet(context),
          ),
        ],
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final Widget leading;
  final String label;
  final String? value;
  final VoidCallback? onAddPressed;

  const _DetailRow({
    required this.leading,
    required this.label,
    required this.value,
    this.onAddPressed,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final hasValue = value != null && value!.trim().isNotEmpty;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return Row(
      children: [
        SizedBox(width: 24, child: Center(child: leading)),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: isDark
                      ? AppColors.darkTextSecondary
                      : AppColors.lightTextSecondary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                hasValue ? value! : AppStrings.notProvided,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: hasValue ? FontWeight.w600 : FontWeight.w400,
                  fontStyle: hasValue ? FontStyle.normal : FontStyle.italic,
                  color: hasValue
                      ? (isDark
                          ? AppColors.darkTextPrimary
                          : AppColors.lightTextPrimary)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
            ],
          ),
        ),
        if (!hasValue && onAddPressed != null)
          TextButton.icon(
            onPressed: onAddPressed,
            style: TextButton.styleFrom(
              foregroundColor: primary,
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              minimumSize: Size.zero,
              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
            ),
            icon: const Icon(Icons.add_rounded, size: 16),
            label: Text(
              AppStrings.addButton,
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

class _EditPersonalDetailsSheet extends StatefulWidget {
  final User user;

  const _EditPersonalDetailsSheet({required this.user});

  @override
  State<_EditPersonalDetailsSheet> createState() =>
      _EditPersonalDetailsSheetState();
}

class _EditPersonalDetailsSheetState extends State<_EditPersonalDetailsSheet> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();
  late String _countryCode;
  late String _phoneCountryCode;
  String? _governorateId;
  DateTime? _birthDate;
  late TextEditingController _phoneController;
  late TextEditingController _birthDateController;
  late TextEditingController _regionController;
  late TextEditingController _cityController;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _countryCode = LocationData.findCountryByCode(widget.user.country)?.code ??
        LocationData.defaultCountryCode;
    final parsedPhone = PhoneHelper.parseStoredE164(
      widget.user.phone,
      fallbackCountryCode: _countryCode,
    );
    _phoneCountryCode = parsedPhone?.countryCode ?? _countryCode;
    _phoneController = TextEditingController(
      text: parsedPhone?.nationalDigits ?? '',
    );
    _birthDate = widget.user.birthDate != null
        ? DateFormatFr.parseIso(widget.user.birthDate!)
        : null;
    _birthDateController = TextEditingController(
      text: _birthDate != null ? DateFormatFr.formatShort(_birthDate!) : '',
    );
    _governorateId = widget.user.governorateId;
    _regionController = TextEditingController(text: widget.user.region ?? '');
    _cityController = TextEditingController(text: widget.user.city ?? '');
  }

  @override
  void dispose() {
    _phoneController.dispose();
    _birthDateController.dispose();
    _regionController.dispose();
    _cityController.dispose();
    super.dispose();
  }

  Future<void> _pickBirthDate() async {
    final now = DateTime.now();
    final initial = _birthDate ?? DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: now,
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null) {
      setState(() {
        _birthDate = picked;
        _birthDateController.text = DateFormatFr.formatShort(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final userProvider = context.read<UserProvider>();
    final authProvider = context.read<AuthProvider>();
    setState(() => _isSaving = true);

    try {
      final isTunisia = _countryCode == LocationData.defaultCountryCode;
      final cityText = _cityController.text.trim();
      final regionText = _regionController.text.trim();
      final phoneE164 = _phoneController.text.trim().isNotEmpty
          ? PhoneHelper.toE164(_phoneController.text, _phoneCountryCode)
          : null;

      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: widget.user.fullName,
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
        phone: phoneE164,
        birthDate: _birthDate != null ? DateFormatFr.toIso(_birthDate!) : null,
        country: _countryCode,
        governorateId: isTunisia ? _governorateId : null,
        clearGovernorateId: !isTunisia || _governorateId == null,
        region: !isTunisia ? regionText : null,
        clearRegion: isTunisia || regionText.isEmpty,
        city: cityText,
        clearCity: cityText.isEmpty,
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
                AppStrings.editPersonalDetailsTitle,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: isDark ? AppColors.darkTitle : AppColors.lightTitle,
                ),
              ),
              const SizedBox(height: 16),
              InternationalPhoneField(
                controller: _phoneController,
                fieldKey: _phoneFieldKey,
                labelText: AppStrings.phoneLabel,
                hintText: AppStrings.phoneHint,
                countryCode: _phoneCountryCode,
                required: false,
                allowCountryChange: true,
                onCountryChanged: (code) {
                  setState(() => _phoneCountryCode = code);
                },
              ),
              const SizedBox(height: 16),
              CsTextField(
                controller: _birthDateController,
                labelText: AppStrings.birthDateLabel,
                hintText: AppStrings.birthDateHint,
                readOnly: true,
                onTap: _pickBirthDate,
                suffixIcon:
                    const Icon(Icons.calendar_today_outlined, size: 18),
                validator: (_) => _birthDate == null
                    ? null
                    : Validators.validateAdultBirthDate(_birthDate),
              ),
              const SizedBox(height: 16),
              CountryPickerField(
                selectedCountryCode: _countryCode,
                onCountrySelected: (code) {
                  setState(() {
                    if (code != _countryCode) {
                      _countryCode = code;
                      // Clear governorate/region and city when country changes
                      _governorateId = null;
                      _regionController.clear();
                      _cityController.clear();
                    }
                  });
                },
              ),
              const SizedBox(height: 16),
              GovernorateAutocompleteField(
                countryCode: _countryCode,
                role: widget.user.role,
                selectedGovernorateId: _governorateId,
                regionController: _regionController,
                onGovernorateChanged: (id) {
                  setState(() => _governorateId = id);
                },
              ),
              const SizedBox(height: 16),
              CsTextField(
                controller: _cityController,
                labelText: AppStrings.cityLabel,
                hintText: AppStrings.cityHint,
                prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
                validator: Validators.validateCity,
              ),
              const SizedBox(height: 20),
              CsButtonPrimary(
                label: CommonStrings.save,
                isLoading: _isSaving,
                onPressed: _save,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
