import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/date_format_fr.dart';
import '../../../core/utils/phone_helper.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/cs_button_primary.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_confirm_dialog.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../../../core/widgets/cs_text_field.dart';
import '../models/organizer_application.dart';
import '../providers/auth_provider.dart';
import '../widgets/country_picker_field.dart';
import '../widgets/international_phone_field.dart';
import '../widgets/organizer_application_section.dart';

/// Two-step registration screen:
/// - Step 1 (all users): role selector, full name, email, phone, birth date (18+),
///   country, password + confirmation, and terms acceptance.
/// - Step 2 (organizers only): "Dossier Organisateur" with a "Plus tard" option
///   to create a standard camper account without submitting the dossier yet.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _step1FormKey = GlobalKey<FormState>();
  final _step2FormKey = GlobalKey<FormState>();
  final _scrollController = ScrollController();

  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _birthDateController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // Organizer application controllers (Step 2)
  final _orgNameController = TextEditingController();
  final _orgYearsExpController = TextEditingController();
  final _orgPresentationController = TextEditingController();
  final _orgSocialLinkController = TextEditingController();

  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();
  final _passwordFocus = FocusNode();
  final _confirmFocus = FocusNode();

  final _phoneFieldKey = GlobalKey<FormFieldState<String>>();

  int _currentStep = 1; // 1 = Basic info, 2 = Organizer dossier
  String _role = 'camper'; // 'camper' | 'organizer'
  String _countryCode = LocationData.defaultCountryCode;
  String _phoneCountryCode = LocationData.defaultCountryCode;
  bool _hasManuallyChangedCountry = false;
  bool _hasSyncedCountryFromPhone = false;
  DateTime? _birthDate;
  bool _acceptedTerms = false;
  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _termsError = false;

  // Organizer application state (Step 2)
  String _organizerType = OrganizerTypes.individual;
  String? _orgProofPath;
  bool _orgProofError = false;
  bool _acceptedSafetyCharter = false;
  bool _orgSafetyCharterError = false;

  PasswordStrength _passwordStrength = PasswordStrength.weak;

  @override
  void initState() {
    super.initState();
    _passwordController.addListener(_updatePasswordStrength);
  }

  void _updatePasswordStrength() {
    setState(() {
      _passwordStrength =
          Validators.evaluatePasswordStrength(_passwordController.text);
    });
  }

  @override
  void dispose() {
    _passwordController.removeListener(_updatePasswordStrength);
    _scrollController.dispose();
    _fullNameController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    _birthDateController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _orgNameController.dispose();
    _orgYearsExpController.dispose();
    _orgPresentationController.dispose();
    _orgSocialLinkController.dispose();
    _emailFocus.dispose();
    _phoneFocus.dispose();
    _passwordFocus.dispose();
    _confirmFocus.dispose();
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

  Future<void> _handleStep1Submit() async {
    setState(() {
      _termsError = !_acceptedTerms;
    });

    final isFormValid = _step1FormKey.currentState!.validate();
    if (!isFormValid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToFirstInvalidField(_step1FormKey);
      });
      return;
    }
    if (!_acceptedTerms) {
      return;
    }

    if (_role == 'organizer') {
      setState(() => _currentStep = 2);
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_scrollController.hasClients) {
          _scrollController.animateTo(
            0,
            duration: const Duration(milliseconds: 250),
            curve: Curves.easeOut,
          );
        }
      });
      return;
    }

    await _completeRegistration(submitOrganizerDossier: false);
  }

  Future<void> _handleStep2Submit() async {
    final missingProof =
        _orgProofPath == null || _orgProofPath!.trim().isEmpty;
    final missingCharter = !_acceptedSafetyCharter;

    setState(() {
      _orgProofError = missingProof;
      _orgSafetyCharterError = missingCharter;
    });

    final isFormValid = _step2FormKey.currentState!.validate();
    if (!isFormValid) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollToFirstInvalidField(_step2FormKey);
      });
      return;
    }
    if (missingProof || missingCharter) {
      return;
    }

    await _completeRegistration(submitOrganizerDossier: true);
  }

  Future<void> _completeRegistration({
    required bool submitOrganizerDossier,
  }) async {
    final userPhoneE164 =
        PhoneHelper.toE164(_phoneController.text, _phoneCountryCode);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.register(
      fullName: _fullNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
      role: submitOrganizerDossier ? 'organizer' : 'camper',
      experienceLevel: 'beginner',
      phone: userPhoneE164,
      birthDate: _birthDate != null ? DateFormatFr.toIso(_birthDate!) : null,
      country: _countryCode,
      organizerType: submitOrganizerDossier ? _organizerType : null,
      organizationName: submitOrganizerDossier &&
              _organizerType != OrganizerTypes.individual
          ? _orgNameController.text
          : null,
      yearsExperience: submitOrganizerDossier
          ? int.tryParse(_orgYearsExpController.text.trim())
          : null,
      presentation:
          submitOrganizerDossier ? _orgPresentationController.text : null,
      proofPath: submitOrganizerDossier ? _orgProofPath : null,
      acceptedSafetyCharter:
          submitOrganizerDossier ? _acceptedSafetyCharter : false,
      socialLink:
          submitOrganizerDossier ? _orgSocialLinkController.text : null,
    );

    if (!mounted) return;

    if (!success) {
      // If an email/phone conflict happened on Step 2, return to Step 1 so user sees the error banner.
      if (_currentStep == 2) {
        setState(() => _currentStep = 1);
      }
      return;
    }

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogCtx) => CsConfirmDialog(
        icon: submitOrganizerDossier
            ? Icons.hourglass_top_rounded
            : Icons.mark_email_read_outlined,
        tileVariant: CsTileVariant.standard,
        title: AppStrings.orgConfirmationDialogTitle,
        message: submitOrganizerDossier
            ? AppStrings.orgConfirmationPendingMessage
            : AppStrings.camperConfirmationMessage,
        confirmLabel: CommonStrings.confirm,
        onConfirm: () => Navigator.of(dialogCtx).pop(),
      ),
    );

    if (!mounted) return;
    Navigator.of(context).pushNamedAndRemoveUntil('/shell', (route) => false);
  }

  /// Automatically scrolls up to the first form field that has a validation error.
  void _scrollToFirstInvalidField(GlobalKey<FormState> formKey) {
    final formContext = formKey.currentContext;
    if (formContext == null) return;

    Element? firstInvalid;
    void visitor(Element element) {
      if (firstInvalid != null) return;
      if (element is StatefulElement && element.state is FormFieldState) {
        final state = element.state as FormFieldState;
        if (state.hasError) {
          firstInvalid = element;
          return;
        }
      }
      element.visitChildren(visitor);
    }

    formContext.visitChildElements(visitor);
    if (firstInvalid != null) {
      Scrollable.ensureVisible(
        firstInvalid!,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeInOut,
        alignment: 0.2,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final authProvider = context.watch<AuthProvider>();
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isLoading = authProvider.status == AuthStatus.authenticating;

    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          controller: _scrollController,
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CsScreenHeader(
                overtitle: AppStrings.overtitleAccount,
                title: AppStrings.registerTitle,
                trailing: _currentStep == 2
                    ? IconButton(
                        icon: const Icon(Icons.arrow_back_rounded),
                        tooltip: CommonStrings.back,
                        onPressed: isLoading
                            ? null
                            : () => setState(() => _currentStep = 1),
                      )
                    : null,
              ),
              if (_role == 'organizer') ...[
                const SizedBox(height: 6),
                Text(
                  _currentStep == 1
                      ? AppStrings.registerStep1Subtitle
                      : AppStrings.registerStep2Subtitle,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Error Banner
              if (authProvider.errorMessage != null) ...[
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkDangerTile
                        : AppColors.lightDangerTile,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.error_outline_rounded,
                        color: isDark
                            ? AppColors.darkDanger
                            : AppColors.lightDanger,
                        size: 20,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          authProvider.errorMessage!,
                          style: GoogleFonts.inter(
                            color: isDark
                                ? AppColors.darkDanger
                                : AppColors.lightDanger,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
              ],

              if (_currentStep == 1)
                _buildStep1Form(context, isDark, isLoading)
              else
                _buildStep2OrganizerForm(context, isLoading),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStep1Form(BuildContext context, bool isDark, bool isLoading) {
    return Form(
      key: _step1FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Role Segmented Selector
          Text(
            AppStrings.roleLabel,
            style: GoogleFonts.inter(fontSize: 14, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          Container(
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkTile : AppColors.lightTile,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              children: [
                _buildRoleOption(
                  label: AppStrings.roleCamper,
                  roleValue: 'camper',
                  icon: Icons.backpack_outlined,
                ),
                _buildRoleOption(
                  label: AppStrings.roleOrganizer,
                  roleValue: 'organizer',
                  icon: Icons.map_outlined,
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Main Info Card (Short common form)
          CsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CsTextField(
                  controller: _fullNameController,
                  labelText: AppStrings.fullNameLabel,
                  hintText: AppStrings.fullNameHint,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.person_outline_rounded, size: 20),
                  validator: Validators.validateFullName,
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_emailFocus),
                ),
                const SizedBox(height: 16),
                CsTextField(
                  controller: _emailController,
                  focusNode: _emailFocus,
                  labelText: AppStrings.emailLabel,
                  hintText: AppStrings.emailHint,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.email_outlined, size: 20),
                  validator: Validators.validateEmail,
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_phoneFocus),
                ),
                const SizedBox(height: 16),
                InternationalPhoneField(
                  controller: _phoneController,
                  focusNode: _phoneFocus,
                  fieldKey: _phoneFieldKey,
                  labelText: AppStrings.phoneLabel,
                  hintText: AppStrings.phoneHint,
                  countryCode: _phoneCountryCode,
                  required: true,
                  allowCountryChange: true,
                  onCountryChanged: (code) {
                    setState(() {
                      _phoneCountryCode = code;
                      if (!_hasManuallyChangedCountry &&
                          !_hasSyncedCountryFromPhone) {
                        _countryCode = code;
                        _hasSyncedCountryFromPhone = true;
                      }
                    });
                  },
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_passwordFocus),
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
                  validator: (_) =>
                      Validators.validateAdultBirthDate(_birthDate),
                ),
                const SizedBox(height: 16),
                CountryPickerField(
                  selectedCountryCode: _countryCode,
                  onCountrySelected: (code) {
                    setState(() {
                      _countryCode = code;
                      _hasManuallyChangedCountry = true;
                    });
                  },
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),

          // Password Card
          CsCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                CsTextField(
                  controller: _passwordController,
                  focusNode: _passwordFocus,
                  labelText: AppStrings.passwordLabel,
                  hintText: AppStrings.passwordHint,
                  obscureText: _obscurePassword,
                  textInputAction: TextInputAction.next,
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () =>
                        setState(() => _obscurePassword = !_obscurePassword),
                  ),
                  validator: Validators.validatePassword,
                  onFieldSubmitted: (_) =>
                      FocusScope.of(context).requestFocus(_confirmFocus),
                ),
                const SizedBox(height: 10),
                _buildStrengthIndicator(),
                const SizedBox(height: 16),
                CsTextField(
                  controller: _confirmPasswordController,
                  focusNode: _confirmFocus,
                  labelText: AppStrings.confirmPasswordLabel,
                  hintText: AppStrings.confirmPasswordHint,
                  obscureText: _obscureConfirm,
                  textInputAction: TextInputAction.done,
                  prefixIcon: const Icon(Icons.lock_reset_rounded, size: 20),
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
                  validator: (v) => Validators.validateConfirmPassword(
                    v,
                    _passwordController.text,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Terms Checkbox
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Checkbox(
                value: _acceptedTerms,
                activeColor:
                    isDark ? AppColors.darkPrimary : AppColors.lightPrimary,
                onChanged: (val) {
                  setState(() {
                    _acceptedTerms = val ?? false;
                    if (_acceptedTerms) _termsError = false;
                  });
                },
              ),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _acceptedTerms = !_acceptedTerms;
                      if (_acceptedTerms) _termsError = false;
                    });
                  },
                  child: Padding(
                    padding: const EdgeInsets.only(top: 12),
                    child: Text(
                      AppStrings.termsAcceptance,
                      style: GoogleFonts.inter(
                        fontSize: 13,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_termsError) ...[
            Padding(
              padding: const EdgeInsets.only(left: 12, top: 4),
              child: Text(
                AppStrings.termsRequiredError,
                style: GoogleFonts.inter(
                  fontSize: 12,
                  color: AppColors.lightDanger,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),

          // Primary Button (Register directly for Camper, Continue to Step 2 for Organizer)
          CsButtonPrimary(
            label: _role == 'organizer'
                ? AppStrings.registerNextStepButton
                : AppStrings.registerButton,
            isLoading: isLoading,
            onPressed: _handleStep1Submit,
          ),
          const SizedBox(height: 20),

          // Switch to Login Link
          Center(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  AppStrings.alreadyAccountPrompt,
                  style: GoogleFonts.inter(
                    fontSize: 14,
                    color: isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary,
                  ),
                ),
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: Text(
                    AppStrings.loginLink,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.darkPrimary
                          : AppColors.lightPrimary,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStep2OrganizerForm(BuildContext context, bool isLoading) {
    return Form(
      key: _step2FormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          OrganizerApplicationSection(
            organizerType: _organizerType,
            onOrganizerTypeChanged: (val) =>
                setState(() => _organizerType = val),
            organizationNameController: _orgNameController,
            yearsExperienceController: _orgYearsExpController,
            presentationController: _orgPresentationController,
            socialLinkController: _orgSocialLinkController,
            proofPath: _orgProofPath,
            onProofChanged: (path) => setState(() {
              _orgProofPath = path;
              if (path != null) _orgProofError = false;
            }),
            proofError: _orgProofError,
            acceptedSafetyCharter: _acceptedSafetyCharter,
            onSafetyCharterChanged: (val) => setState(() {
              _acceptedSafetyCharter = val;
              if (val) _orgSafetyCharterError = false;
            }),
            safetyCharterError: _orgSafetyCharterError,
          ),
          const SizedBox(height: 24),
          CsButtonPrimary(
            label: AppStrings.registerSubmitOrganizerButton,
            isLoading: isLoading,
            onPressed: _handleStep2Submit,
          ),
          const SizedBox(height: 12),
          CsButtonSecondary(
            label: AppStrings.registerLaterButton,
            onPressed: isLoading
                ? null
                : () => _completeRegistration(submitOrganizerDossier: false),
          ),
        ],
      ),
    );
  }

  Widget _buildRoleOption({
    required String label,
    required String roleValue,
    required IconData icon,
  }) {
    final isSelected = _role == roleValue;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _role = roleValue),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: isSelected
                ? (isDark ? AppColors.darkPrimary : AppColors.lightPrimary)
                : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 18,
                color: isSelected
                    ? (isDark ? AppColors.darkPrimaryText : Colors.white)
                    : (isDark
                        ? AppColors.darkTextSecondary
                        : AppColors.lightTextSecondary),
              ),
              const SizedBox(width: 8),
              Text(
                label,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                  color: isSelected
                      ? (isDark ? AppColors.darkPrimaryText : Colors.white)
                      : (isDark
                          ? AppColors.darkTextSecondary
                          : AppColors.lightTextSecondary),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildStrengthIndicator() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    Color color;
    String label;
    double progress;

    switch (_passwordStrength) {
      case PasswordStrength.strong:
        color = const Color(0xFF2E7D32);
        label = AppStrings.passwordStrengthStrong;
        progress = 1.0;
        break;
      case PasswordStrength.medium:
        color = const Color(0xFFF57C00);
        label = AppStrings.passwordStrengthMedium;
        progress = 0.66;
        break;
      case PasswordStrength.weak:
        color = AppColors.lightDanger;
        label = AppStrings.passwordStrengthWeak;
        progress = 0.33;
        break;
    }

    if (_passwordController.text.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: LinearProgressIndicator(
            value: progress,
            backgroundColor: isDark ? AppColors.darkTile : AppColors.lightTile,
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 4,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          label,
          style: GoogleFonts.inter(
            fontSize: 12,
            fontWeight: FontWeight.w500,
            color: color,
          ),
        ),
      ],
    );
  }
}
