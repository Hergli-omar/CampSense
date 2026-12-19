import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';
import '../../../core/widgets/cs_text_field.dart';

/// Adaptive Governorate / Region field:
/// - For Tunisia ('TN'): searchable autocomplete over the 24 governorates,
///   storing `governorateId` and rejecting partial/invalid entries.
/// - For other countries: free-text "Région / État" field
///   (optional for campers, required for organizers).
class GovernorateAutocompleteField extends StatefulWidget {
  final String countryCode;
  final String role;
  final String? selectedGovernorateId;
  final TextEditingController regionController;
  final ValueChanged<String?> onGovernorateChanged;

  const GovernorateAutocompleteField({
    super.key,
    required this.countryCode,
    required this.role,
    required this.selectedGovernorateId,
    required this.regionController,
    required this.onGovernorateChanged,
  });

  @override
  State<GovernorateAutocompleteField> createState() =>
      _GovernorateAutocompleteFieldState();
}

class _GovernorateAutocompleteFieldState
    extends State<GovernorateAutocompleteField> {
  final _govController = TextEditingController();
  final _govFocus = FocusNode();
  bool _showSuggestions = false;

  bool get _isTunisia => widget.countryCode == LocationData.defaultCountryCode;

  @override
  void initState() {
    super.initState();
    _syncControllerFromId();
    _govFocus.addListener(_handleFocusChange);
  }

  @override
  void didUpdateWidget(covariant GovernorateAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryCode != widget.countryCode) {
      _govController.clear();
      _showSuggestions = false;
    } else if (oldWidget.selectedGovernorateId != widget.selectedGovernorateId) {
      _syncControllerFromId();
    }
  }

  void _syncControllerFromId() {
    final option = LocationData.findGovernorateById(widget.selectedGovernorateId);
    if (option != null && _govController.text != option.name) {
      _govController.text = option.name;
    } else if (widget.selectedGovernorateId == null &&
        _govController.text.isNotEmpty &&
        !_govFocus.hasFocus) {
      _govController.clear();
    }
  }

  void _handleFocusChange() {
    if (_govFocus.hasFocus) {
      setState(() => _showSuggestions = true);
    } else {
      _tryAutoResolveExactMatch();
      setState(() => _showSuggestions = false);
    }
  }

  void _tryAutoResolveExactMatch() {
    if (!_isTunisia) return;
    final exact = LocationData.findGovernorateByExactName(_govController.text);
    if (exact != null) {
      _govController.text = exact.name;
      widget.onGovernorateChanged(exact.id);
    } else {
      widget.onGovernorateChanged(null);
    }
  }

  void _selectGovernorate(GovernorateOption option) {
    _govController.text = option.name;
    _govController.selection = TextSelection.fromPosition(
      TextPosition(offset: option.name.length),
    );
    widget.onGovernorateChanged(option.id);
    setState(() => _showSuggestions = false);
    _govFocus.unfocus();
  }

  @override
  void dispose() {
    _govFocus.removeListener(_handleFocusChange);
    _govController.dispose();
    _govFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_isTunisia) {
      final isOrganizer = widget.role == 'organizer';
      return CsTextField(
        controller: widget.regionController,
        labelText: isOrganizer
            ? AppStrings.regionRequiredLabel
            : AppStrings.regionLabel,
        hintText: AppStrings.regionHint,
        prefixIcon: const Icon(Icons.map_outlined, size: 20),
        validator: (value) => Validators.validateGovernorateOrRegion(
          countryCode: widget.countryCode,
          role: widget.role,
          regionText: value,
        ),
      );
    }

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final suggestions = LocationData.searchGovernorates(_govController.text);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.governorateLabel,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          controller: _govController,
          focusNode: _govFocus,
          textInputAction: TextInputAction.next,
          style: GoogleFonts.inter(fontSize: 15),
          decoration: InputDecoration(
            hintText: AppStrings.governorateHint,
            errorMaxLines: 4,
            prefixIcon: const Icon(Icons.map_outlined, size: 20),
            suffixIcon: _govController.text.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear_rounded, size: 18),
                    onPressed: () {
                      _govController.clear();
                      widget.onGovernorateChanged(null);
                      setState(() => _showSuggestions = true);
                    },
                  )
                : const Icon(Icons.keyboard_arrow_down_rounded),
          ),
          onChanged: (text) {
            final exact = LocationData.findGovernorateByExactName(text);
            widget.onGovernorateChanged(exact?.id);
            setState(() => _showSuggestions = true);
          },
          onFieldSubmitted: (_) {
            _tryAutoResolveExactMatch();
            setState(() => _showSuggestions = false);
          },
          validator: (text) => Validators.validateGovernorateOrRegion(
            countryCode: widget.countryCode,
            role: widget.role,
            governorateId: widget.selectedGovernorateId,
            typedGovernorateText: text,
          ),
        ),
        if (_showSuggestions && suggestions.isNotEmpty) ...[
          const SizedBox(height: 6),
          Container(
            constraints: const BoxConstraints(maxHeight: 190),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkCard : AppColors.lightCard,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: isDark
                    ? AppColors.darkCardBorder
                    : AppColors.lightCardBorder,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.08),
                  blurRadius: 8,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: ListView.separated(
              shrinkWrap: true,
              padding: const EdgeInsets.symmetric(vertical: 4),
              itemCount: suggestions.length,
              separatorBuilder: (_, _) => Divider(
                height: 1,
                color: isDark
                    ? AppColors.darkCardBorder
                    : AppColors.lightCardBorder,
              ),
              itemBuilder: (context, index) {
                final item = suggestions[index];
                final isSelected = item.id == widget.selectedGovernorateId;
                return ListTile(
                  dense: true,
                  title: Text(
                    item.name,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight:
                          isSelected ? FontWeight.bold : FontWeight.w500,
                    ),
                  ),
                  trailing: isSelected
                      ? Icon(
                          Icons.check_rounded,
                          size: 18,
                          color: isDark
                              ? AppColors.darkPrimary
                              : AppColors.lightPrimary,
                        )
                      : null,
                  onTap: () => _selectGovernorate(item),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}
