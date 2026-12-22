import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/date_format_fr.dart';
import '../../../core/utils/phone_helper.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/organizer_application.dart';
import '../models/user.dart';
import '../providers/auth_provider.dart';
import '../providers/user_provider.dart';
import '../widgets/country_picker_field.dart';
import '../widgets/edit_emergency_contact_sheet.dart';
import '../widgets/governorate_autocomplete_field.dart';
import '../widgets/international_phone_field.dart';
import '../widgets/organizer_application_section.dart';
import '../widgets/profile_cover_header.dart';

/// Edit Profile screen with cover & avatar header, collapsible field sections,
/// per-row bottom-sheet editors ("Enregistrer" / "Annuler"), account security
/// password update, and a "Devenir organisateur" flow for campers.
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  bool _basicExpanded = true;
  bool _locationExpanded = false;
  bool _emergencyExpanded = false;
  bool _securityExpanded = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final user = context.read<AuthProvider>().currentUser;
      if (user?.id != null) {
        context.read<UserProvider>().loadStays(user!.id!);
      }
    });
  }

  String? _formatBirthDate(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty) return null;
    try {
      return DateFormatFr.formatShort(DateFormatFr.parseIso(rawIso));
    } catch (_) {
      return null;
    }
  }

  void _openSheet(Widget child) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (_) => child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final userProvider = context.watch<UserProvider>();
    final user = authProvider.currentUser;
    final colors = context.colors;

    if (user == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final countryOption = LocationData.findCountryByCode(user.country);
    final isTunisia = (user.country ?? LocationData.defaultCountryCode) ==
        LocationData.defaultCountryCode;
    final govLabel = isTunisia
        ? AppStrings.governorateLabel
        : AppStrings.regionRequiredLabel;
    final govValue = isTunisia
        ? LocationData.findGovernorateById(user.governorateId)?.name
        : (user.region?.trim().isNotEmpty == true ? user.region!.trim() : null);

    final emergencyName = user.emergencyContactName?.trim() ?? '';
    final emergencyPhone = user.emergencyContactPhone?.trim() ?? '';
    final hasEmergencyContact =
        emergencyName.isNotEmpty && emergencyPhone.isNotEmpty;

    final latestApp = userProvider.latestOrganizerApplication;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: colors.background,
        foregroundColor: colors.title,
        elevation: 0,
        scrolledUnderElevation: 0,
        leading: IconButton(
          tooltip: CommonStrings.back,
          icon: const Icon(Icons.arrow_back_ios_new_rounded, size: 20),
          onPressed: () => Navigator.of(context).pop(),
        ),
        title: Text(
          AppStrings.editProfileScreenTitle,
          style: GoogleFonts.inter(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: colors.title,
          ),
        ),
      ),
      body: SafeArea(
        top: false,
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cover & Avatar Header with camera actions
              ProfileCoverHeader(user: user),
              const SizedBox(height: 20),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 1. Informations de base
                    _CollapsibleSectionCard(
                      icon: Icons.person_outline_rounded,
                      title: AppStrings.sectionBasicInfo,
                      isExpanded: _basicExpanded,
                      onToggle: () =>
                          setState(() => _basicExpanded = !_basicExpanded),
                      children: [
                        _EditFieldRow(
                          label: AppStrings.fullNameLabel,
                          value: user.fullName,
                          onTap: () => _openSheet(_EditFullNameSheet(user: user)),
                        ),
                        _divider(context),
                        _EditFieldRow(
                          label: AppStrings.emailLabel,
                          value: user.email,
                          onTap: () => _openSheet(_EditEmailSheet(user: user)),
                        ),
                        _divider(context),
                        _EditFieldRow(
                          label: AppStrings.phoneLabel,
                          value: user.phone,
                          onTap: () => _openSheet(_EditPhoneSheet(user: user)),
                        ),
                        _divider(context),
                        _EditFieldRow(
                          label: AppStrings.birthDateLabel,
                          value: _formatBirthDate(user.birthDate),
                          onTap: () =>
                              _openSheet(_EditBirthDateSheet(user: user)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 2. Localisation
                    _CollapsibleSectionCard(
                      icon: Icons.location_on_outlined,
                      title: AppStrings.sectionLocation,
                      isExpanded: _locationExpanded,
                      onToggle: () => setState(
                        () => _locationExpanded = !_locationExpanded,
                      ),
                      children: [
                        _EditFieldRow(
                          leading: countryOption != null
                              ? CountryFlag.fromCountryCode(
                                  countryOption.code,
                                  theme: const ImageTheme(
                                    width: 24,
                                    height: 16,
                                    shape: RoundedRectangle(3),
                                  ),
                                )
                              : null,
                          label: AppStrings.countryLabel,
                          value: countryOption?.name,
                          onTap: () => _openSheet(_EditCountrySheet(user: user)),
                        ),
                        _divider(context),
                        _EditFieldRow(
                          label: govLabel,
                          value: govValue,
                          onTap: () =>
                              _openSheet(_EditGovernorateSheet(user: user)),
                        ),
                        _divider(context),
                        _EditFieldRow(
                          label: AppStrings.cityLabel,
                          value: user.city,
                          onTap: () => _openSheet(_EditCitySheet(user: user)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 3. Contact d'urgence (section dédiée)
                    _CollapsibleSectionCard(
                      icon: Icons.contact_emergency_outlined,
                      title: AppStrings.emergencyContactTitle,
                      isExpanded: _emergencyExpanded,
                      onToggle: () => setState(
                        () => _emergencyExpanded = !_emergencyExpanded,
                      ),
                      children: [
                        if (!hasEmergencyContact)
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                AppStrings.notProvided,
                                style: GoogleFonts.inter(
                                  fontSize: 14,
                                  fontStyle: FontStyle.italic,
                                  color: colors.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 12),
                              OutlinedButton.icon(
                                onPressed: () =>
                                    showEditEmergencyContactSheet(context, user),
                                icon: const Icon(Icons.add_rounded, size: 18),
                                label: const Text(
                                  AppStrings.addEmergencyContactButton,
                                ),
                              ),
                            ],
                          )
                        else
                          _EditFieldRow(
                            label: emergencyName,
                            value: emergencyPhone,
                            onTap: () =>
                                showEditEmergencyContactSheet(context, user),
                          ),
                      ],
                    ),
                    const SizedBox(height: 14),

                    // 4. Sécurité du compte
                    _CollapsibleSectionCard(
                      icon: Icons.shield_outlined,
                      title: AppStrings.sectionAccountSecurity,
                      isExpanded: _securityExpanded,
                      onToggle: () => setState(
                        () => _securityExpanded = !_securityExpanded,
                      ),
                      children: [
                        _EditFieldRow(
                          label: AppStrings.changePasswordSection,
                          value: '••••••••',
                          onTap: () =>
                              _openSheet(_ChangePasswordSheet(user: user)),
                        ),
                      ],
                    ),

                    // Become Organizer CTA (only for campers; role cannot be switched directly)
                    if (user.role == 'camper') ...[
                      const SizedBox(height: 20),
                      if (latestApp != null && latestApp.isPending)
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: colors.amberBackground,
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(
                                Icons.hourglass_top_rounded,
                                color: colors.amberText,
                                size: 22,
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      AppStrings.orgPendingBannerTitle,
                                      style: GoogleFonts.inter(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: colors.amberText,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      AppStrings.orgPendingBannerBody,
                                      style: GoogleFonts.inter(
                                        fontSize: 13,
                                        color: colors.amberText,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        )
                      else
                        CsButtonSecondary(
                          label: AppStrings.becomeOrganizerButton,
                          icon: Icons.verified_outlined,
                          onPressed: () =>
                              _openSheet(_BecomeOrganizerSheet(user: user)),
                        ),
                    ],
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

  Widget _divider(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Divider(height: 1, color: context.colors.cardBorder),
    );
  }
}

class _CollapsibleSectionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final bool isExpanded;
  final VoidCallback onToggle;
  final List<Widget> children;

  const _CollapsibleSectionCard({
    required this.icon,
    required this.title,
    required this.isExpanded,
    required this.onToggle,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return CsCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: onToggle,
            borderRadius: BorderRadius.circular(24),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
              child: Row(
                children: [
                  Icon(icon, size: 22, color: colors.primary),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      title,
                      style: GoogleFonts.inter(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: colors.title,
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: const Duration(milliseconds: 220),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: isExpanded
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Divider(height: 1, color: colors.cardBorder),
                        const SizedBox(height: 14),
                        ...children,
                      ],
                    ),
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _EditFieldRow extends StatelessWidget {
  final Widget? leading;
  final String label;
  final String? value;
  final VoidCallback onTap;

  const _EditFieldRow({
    this.leading,
    required this.label,
    required this.value,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasValue = value != null && value!.trim().isNotEmpty;

    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: colors.textSecondary,
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  if (leading != null) ...[
                    leading!,
                    const SizedBox(width: 8),
                  ],
                  Expanded(
                    child: Text(
                      hasValue ? value! : AppStrings.notProvided,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.inter(
                        fontSize: 15,
                        fontWeight:
                            hasValue ? FontWeight.w600 : FontWeight.w400,
                        fontStyle:
                            hasValue ? FontStyle.normal : FontStyle.italic,
                        color: hasValue
                            ? colors.textPrimary
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        if (hasValue)
          IconButton(
            onPressed: onTap,
            tooltip: CommonStrings.edit,
            icon: Icon(Icons.edit_outlined, size: 20, color: colors.primary),
          )
        else
          IconButton(
            onPressed: onTap,
            tooltip: AppStrings.addButton,
            icon: Icon(Icons.add_circle_outline_rounded,
                size: 22, color: colors.primary),
          ),
      ],
    );
  }
}

class _SheetScaffold extends StatelessWidget {
  final String title;
  final Widget content;
  final String? errorMessage;
  final bool isSaving;
  final String saveLabel;
  final VoidCallback onSave;

  const _SheetScaffold({
    required this.title,
    required this.content,
    required this.errorMessage,
    required this.isSaving,
    this.saveLabel = CommonStrings.save,
    required this.onSave,
  });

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
              title,
              style: GoogleFonts.inter(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: colors.title,
              ),
            ),
            const SizedBox(height: 16),
            content,
            if (errorMessage != null && errorMessage!.trim().isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.dangerTile,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  errorMessage!,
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
              label: saveLabel,
              isLoading: isSaving,
              onPressed: onSave,
            ),
            const SizedBox(height: 10),
            CsButtonSecondary(
              label: CommonStrings.cancel,
              onPressed: isSaving ? null : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

void _showSavedSnackBar(BuildContext context, String message) {
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      backgroundColor: context.colors.primary,
    ),
  );
}

// --- 1. Full Name Sheet ---
class _EditFullNameSheet extends StatefulWidget {
  final User user;
  const _EditFullNameSheet({required this.user});

  @override
  State<_EditFullNameSheet> createState() => _EditFullNameSheetState();
}

class _EditFullNameSheetState extends State<_EditFullNameSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.user.fullName);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: _controller.text.trim(),
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.fullNameLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: CsTextField(
          controller: _controller,
          labelText: AppStrings.fullNameLabel,
          hintText: AppStrings.fullNameHint,
          prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
          textInputAction: TextInputAction.done,
          validator: Validators.validateFullName,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
    );
  }
}

// --- 2. Email Sheet ---
class _EditEmailSheet extends StatefulWidget {
  final User user;
  const _EditEmailSheet({required this.user});

  @override
  State<_EditEmailSheet> createState() => _EditEmailSheetState();
}

class _EditEmailSheetState extends State<_EditEmailSheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.user.email);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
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
        email: _controller.text.trim(),
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.emailLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: CsTextField(
          controller: _controller,
          labelText: AppStrings.emailLabel,
          hintText: AppStrings.emailHint,
          keyboardType: TextInputType.emailAddress,
          prefixIcon: const Icon(Icons.email_outlined, size: 20),
          textInputAction: TextInputAction.done,
          validator: Validators.validateEmail,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
    );
  }
}

// --- 3. Phone Sheet ---
class _EditPhoneSheet extends StatefulWidget {
  final User user;
  const _EditPhoneSheet({required this.user});

  @override
  State<_EditPhoneSheet> createState() => _EditPhoneSheetState();
}

class _EditPhoneSheetState extends State<_EditPhoneSheet> {
  final _formKey = GlobalKey<FormState>();
  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _controller;
  late String _phoneCountryCode;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final fallbackCountry =
        LocationData.findCountryByCode(widget.user.country)?.code ??
            LocationData.defaultCountryCode;
    final parsed = PhoneHelper.parseStoredE164(
      widget.user.phone,
      fallbackCountryCode: fallbackCountry,
    );
    _phoneCountryCode = parsed?.countryCode ?? fallbackCountry;
    _controller = TextEditingController(text: parsed?.nationalDigits ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final e164 = PhoneHelper.toE164(_controller.text, _phoneCountryCode);
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: widget.user.fullName,
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
        phone: e164,
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.phoneLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: InternationalPhoneField(
          controller: _controller,
          fieldKey: _phoneFieldKey,
          labelText: AppStrings.phoneLabel,
          hintText: AppStrings.phoneHint,
          countryCode: _phoneCountryCode,
          required: true,
          allowCountryChange: true,
          onCountryChanged: (code) => setState(() => _phoneCountryCode = code),
          textInputAction: TextInputAction.done,
          extraValidator: (val) {
            final phoneE164 = PhoneHelper.toE164(val, _phoneCountryCode);
            if (widget.user.emergencyContactPhone != null &&
                phoneE164 != null &&
                phoneE164 == widget.user.emergencyContactPhone) {
              return AppStrings.errEmergencyPhoneSameAsUser;
            }
            return null;
          },
        ),
      ),
    );
  }
}

// --- 4. Birth Date Sheet ---
class _EditBirthDateSheet extends StatefulWidget {
  final User user;
  const _EditBirthDateSheet({required this.user});

  @override
  State<_EditBirthDateSheet> createState() => _EditBirthDateSheetState();
}

class _EditBirthDateSheetState extends State<_EditBirthDateSheet> {
  final _formKey = GlobalKey<FormState>();
  DateTime? _birthDate;
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    if (widget.user.birthDate != null &&
        widget.user.birthDate!.trim().isNotEmpty) {
      try {
        _birthDate = DateFormatFr.parseIso(widget.user.birthDate!);
      } catch (_) {
        _birthDate = null;
      }
    }
    _controller = TextEditingController(
      text: _birthDate != null ? DateFormatFr.formatShort(_birthDate!) : '',
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _birthDate ?? DateTime(now.year - 20, now.month, now.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(1920),
      lastDate: now,
      locale: const Locale('fr', 'FR'),
    );
    if (picked != null && mounted) {
      setState(() {
        _birthDate = picked;
        _controller.text = DateFormatFr.formatShort(picked);
      });
    }
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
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
        birthDate: DateFormatFr.toIso(_birthDate!),
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.birthDateLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: CsTextField(
          controller: _controller,
          labelText: AppStrings.birthDateLabel,
          hintText: AppStrings.birthDateHint,
          readOnly: true,
          onTap: _pickDate,
          suffixIcon: const Icon(Icons.calendar_today_outlined, size: 18),
          validator: (_) => Validators.validateAdultBirthDate(_birthDate),
        ),
      ),
    );
  }
}

// --- 5. Country Sheet (clears governorate, region, and city on change) ---
class _EditCountrySheet extends StatefulWidget {
  final User user;
  const _EditCountrySheet({required this.user});

  @override
  State<_EditCountrySheet> createState() => _EditCountrySheetState();
}

class _EditCountrySheetState extends State<_EditCountrySheet> {
  final _formKey = GlobalKey<FormState>();
  late String _countryCode;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _countryCode = LocationData.findCountryByCode(widget.user.country)?.code ??
        LocationData.defaultCountryCode;
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final changed = _countryCode != widget.user.country;
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: widget.user.fullName,
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
        country: _countryCode,
        clearGovernorateId: changed,
        clearRegion: changed,
        clearCity: changed,
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.countryLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            CountryPickerField(
              selectedCountryCode: _countryCode,
              onCountrySelected: (code) => setState(() => _countryCode = code),
            ),
            const SizedBox(height: 10),
            Text(
              AppStrings.countryChangeClearsLocationHint,
              style: GoogleFonts.inter(
                fontSize: 12,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 6. Governorate / Region Sheet ---
class _EditGovernorateSheet extends StatefulWidget {
  final User user;
  const _EditGovernorateSheet({required this.user});

  @override
  State<_EditGovernorateSheet> createState() => _EditGovernorateSheetState();
}

class _EditGovernorateSheetState extends State<_EditGovernorateSheet> {
  final _formKey = GlobalKey<FormState>();
  late final String _countryCode;
  late final TextEditingController _regionController;
  String? _governorateId;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _countryCode = LocationData.findCountryByCode(widget.user.country)?.code ??
        LocationData.defaultCountryCode;
    _governorateId = widget.user.governorateId;
    _regionController = TextEditingController(text: widget.user.region ?? '');
  }

  @override
  void dispose() {
    _regionController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final isTunisia = _countryCode == LocationData.defaultCountryCode;
      final regionText = _regionController.text.trim();
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
      final updated = await userProvider.updateProfile(
        currentUser: widget.user,
        fullName: widget.user.fullName,
        email: widget.user.email,
        role: widget.user.role,
        experienceLevel: widget.user.experienceLevel,
        governorateId: isTunisia ? _governorateId : null,
        clearGovernorateId: !isTunisia || _governorateId == null,
        region: !isTunisia ? regionText : null,
        clearRegion: isTunisia || regionText.isEmpty,
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    final isTunisia = _countryCode == LocationData.defaultCountryCode;
    return _SheetScaffold(
      title: isTunisia
          ? AppStrings.governorateLabel
          : AppStrings.regionRequiredLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: GovernorateAutocompleteField(
          countryCode: _countryCode,
          role: widget.user.role,
          selectedGovernorateId: _governorateId,
          regionController: _regionController,
          onGovernorateChanged: (id) => setState(() => _governorateId = id),
        ),
      ),
    );
  }
}

// --- 7. City Sheet ---
class _EditCitySheet extends StatefulWidget {
  final User user;
  const _EditCitySheet({required this.user});

  @override
  State<_EditCitySheet> createState() => _EditCitySheetState();
}

class _EditCitySheetState extends State<_EditCitySheet> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _controller;
  bool _isSaving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.user.city ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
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
        city: _controller.text.trim(),
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.profileUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.cityLabel,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: CsTextField(
          controller: _controller,
          labelText: AppStrings.cityLabel,
          hintText: AppStrings.cityHint,
          prefixIcon: const Icon(Icons.location_city_outlined, size: 20),
          textInputAction: TextInputAction.done,
          validator: Validators.validateCity,
          onFieldSubmitted: (_) => _save(),
        ),
      ),
    );
  }
}

// --- 8. Change Password Sheet ---
class _ChangePasswordSheet extends StatefulWidget {
  final User user;
  const _ChangePasswordSheet({required this.user});

  @override
  State<_ChangePasswordSheet> createState() => _ChangePasswordSheetState();
}

class _ChangePasswordSheetState extends State<_ChangePasswordSheet> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _isSaving = true;
      _error = null;
    });

    try {
      final userProvider = context.read<UserProvider>();
      final authProvider = context.read<AuthProvider>();
      final updated = await userProvider.changePassword(
        currentUser: widget.user,
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      authProvider.refreshCurrentUser(updated);
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(context, AppStrings.passwordUpdatedSuccess);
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
    return _SheetScaffold(
      title: AppStrings.changePasswordSection,
      errorMessage: _error,
      isSaving: _isSaving,
      onSave: _save,
      content: Form(
        key: _formKey,
        child: Column(
          children: [
            CsTextField(
              controller: _currentController,
              labelText: AppStrings.currentPasswordLabel,
              hintText: AppStrings.currentPasswordHint,
              obscureText: _obscureCurrent,
              prefixIcon: const Icon(Icons.lock_clock_outlined, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureCurrent
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureCurrent = !_obscureCurrent),
              ),
              validator: (v) =>
                  (v == null || v.isEmpty) ? AppStrings.errFieldRequired : null,
            ),
            const SizedBox(height: 14),
            CsTextField(
              controller: _newController,
              labelText: AppStrings.newPasswordLabel,
              hintText: AppStrings.newPasswordHint,
              obscureText: _obscureNew,
              prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureNew
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () => setState(() => _obscureNew = !_obscureNew),
              ),
              validator: Validators.validatePassword,
            ),
            const SizedBox(height: 14),
            CsTextField(
              controller: _confirmController,
              labelText: AppStrings.confirmPasswordLabel,
              hintText: AppStrings.confirmPasswordHint,
              obscureText: _obscureConfirm,
              prefixIcon: const Icon(Icons.lock_reset_rounded, size: 20),
              textInputAction: TextInputAction.done,
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 20,
                ),
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
              ),
              validator: (v) =>
                  Validators.validateConfirmPassword(v, _newController.text),
              onFieldSubmitted: (_) => _save(),
            ),
          ],
        ),
      ),
    );
  }
}

// --- 11. Become Organizer Sheet ---
class _BecomeOrganizerSheet extends StatefulWidget {
  final User user;
  const _BecomeOrganizerSheet({required this.user});

  @override
  State<_BecomeOrganizerSheet> createState() => _BecomeOrganizerSheetState();
}

class _BecomeOrganizerSheetState extends State<_BecomeOrganizerSheet> {
  final _formKey = GlobalKey<FormState>();
  final _orgNameController = TextEditingController();
  final _yearsController = TextEditingController();
  final _presentationController = TextEditingController();
  final _socialLinkController = TextEditingController();
  String _organizerType = OrganizerTypes.individual;
  String? _proofPath;
  bool _proofError = false;
  bool _acceptedSafetyCharter = false;
  bool _safetyCharterError = false;
  bool _isSaving = false;
  String? _error;

  @override
  void dispose() {
    _orgNameController.dispose();
    _yearsController.dispose();
    _presentationController.dispose();
    _socialLinkController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final formValid = _formKey.currentState!.validate();
    final hasProof = _proofPath != null && _proofPath!.trim().isNotEmpty;
    setState(() {
      _proofError = !hasProof;
      _safetyCharterError = !_acceptedSafetyCharter;
      _error = null;
    });
    if (!formValid || !hasProof || !_acceptedSafetyCharter) return;

    setState(() => _isSaving = true);
    try {
      await context.read<UserProvider>().submitOrganizerApplication(
            user: widget.user,
            organizerType: _organizerType,
            organizationName: _organizerType != OrganizerTypes.individual
                ? _orgNameController.text
                : null,
            yearsExperience: int.parse(_yearsController.text.trim()),
            presentation: _presentationController.text,
            proofPath: _proofPath!,
            acceptedSafetyCharter: _acceptedSafetyCharter,
            socialLink: _socialLinkController.text,
          );
      if (mounted) {
        Navigator.of(context).pop();
        _showSavedSnackBar(
          context,
          AppStrings.becomeOrganizerSubmittedNotice,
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
    return _SheetScaffold(
      title: AppStrings.becomeOrganizerButton,
      errorMessage: _error,
      isSaving: _isSaving,
      saveLabel: AppStrings.registerSubmitOrganizerButton,
      onSave: _submit,
      content: Form(
        key: _formKey,
        child: OrganizerApplicationSection(
          organizerType: _organizerType,
          onOrganizerTypeChanged: (type) =>
              setState(() => _organizerType = type),
          organizationNameController: _orgNameController,
          yearsExperienceController: _yearsController,
          presentationController: _presentationController,
          socialLinkController: _socialLinkController,
          proofPath: _proofPath,
          onProofChanged: (path) => setState(() {
            _proofPath = path;
            if (path != null && path.trim().isNotEmpty) {
              _proofError = false;
            }
          }),
          proofError: _proofError,
          acceptedSafetyCharter: _acceptedSafetyCharter,
          onSafetyCharterChanged: (accepted) => setState(() {
            _acceptedSafetyCharter = accepted;
            if (accepted) _safetyCharterError = false;
          }),
          safetyCharterError: _safetyCharterError,
        ),
      ),
    );
  }
}
