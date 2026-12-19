import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/phone_helper.dart';

/// Adaptive international phone input field:
/// - Displays non-editable flag image + dial code prefix (+216, +33...)
/// - Uses `AsYouTypeFormatter` for country-aware spacing
/// - Detects pasted international numbers (+33... / 0033...) and switches country
/// - Validates using custom Tunisia rules or `libphonenumber` (`isValidNumberForRegion`)
class InternationalPhoneField extends StatefulWidget {
  final TextEditingController controller;
  final FocusNode? focusNode;
  final GlobalKey<FormFieldState<String>>? fieldKey;
  final String labelText;
  final String hintText;
  final String countryCode;
  final bool required;
  final bool allowCountryChange;
  final ValueChanged<String>? onCountryChanged;
  final String? Function(String? nationalValue)? extraValidator;
  final TextInputAction textInputAction;
  final ValueChanged<String>? onFieldSubmitted;

  const InternationalPhoneField({
    super.key,
    required this.controller,
    this.focusNode,
    this.fieldKey,
    required this.labelText,
    required this.hintText,
    required this.countryCode,
    this.required = false,
    this.allowCountryChange = false,
    this.onCountryChanged,
    this.extraValidator,
    this.textInputAction = TextInputAction.next,
    this.onFieldSubmitted,
  });

  @override
  State<InternationalPhoneField> createState() =>
      _InternationalPhoneFieldState();
}

class _InternationalPhoneFieldState extends State<InternationalPhoneField> {
  @override
  void didUpdateWidget(covariant InternationalPhoneField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.countryCode != widget.countryCode) {
      // Re-format existing digits for the new country and re-validate without clearing
      final digits = widget.controller.text.replaceAll(RegExp(r'\D'), '');
      if (digits.isNotEmpty) {
        final formatted =
            PhoneHelper.formatAsYouType(digits, widget.countryCode);
        if (formatted != widget.controller.text) {
          widget.controller.value = TextEditingValue(
            text: formatted,
            selection: TextSelection.collapsed(offset: formatted.length),
          );
        }
        WidgetsBinding.instance.addPostFrameCallback((_) {
          widget.fieldKey?.currentState?.validate();
        });
      }
    }
  }

  void _handleTextChanged(String raw) {
    // 1. Detect pasted full international numbers (+33... or 0033...)
    final pasted = PhoneHelper.detectPastedInternational(raw);
    if (pasted != null) {
      if (pasted.countryCode != widget.countryCode &&
          widget.onCountryChanged != null) {
        widget.onCountryChanged!(pasted.countryCode);
      }
      final formatted = PhoneHelper.formatAsYouType(
        pasted.nationalDigits,
        pasted.countryCode,
      );
      widget.controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
      return;
    }

    // 2. Normal typing: keep digits only and apply AsYouTypeFormatter
    final digits = raw.replaceAll(RegExp(r'\D'), '');
    final formatted = PhoneHelper.formatAsYouType(digits, widget.countryCode);
    if (formatted != raw) {
      widget.controller.value = TextEditingValue(
        text: formatted,
        selection: TextSelection.collapsed(offset: formatted.length),
      );
    }
  }

  Future<void> _pickEmergencyCountry() async {
    if (!widget.allowCountryChange || widget.onCountryChanged == null) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => _EmergencyCountrySheet(
        selectedCode: widget.countryCode,
        onSelected: (code) {
          Navigator.of(sheetCtx).pop();
          widget.onCountryChanged!(code);
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final country = LocationData.findCountryByCode(widget.countryCode);
    final countryName = country?.name ?? widget.countryCode;
    final dialCode = PhoneHelper.getDialCode(widget.countryCode);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.labelText,
          style: GoogleFonts.inter(
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 8),
        TextFormField(
          key: widget.fieldKey,
          controller: widget.controller,
          focusNode: widget.focusNode,
          keyboardType: TextInputType.phone,
          textInputAction: widget.textInputAction,
          onFieldSubmitted: widget.onFieldSubmitted,
          inputFormatters: [
            // Allow digits, spaces, dashes, and '+' so pasted international numbers are detected
            FilteringTextInputFormatter.allow(RegExp(r'[\d\s\-+]')),
          ],
          onChanged: _handleTextChanged,
          style: GoogleFonts.inter(fontSize: 15),
          validator: (value) {
            final baseError = PhoneHelper.validateForCountry(
              input: value,
              countryCode: widget.countryCode,
              countryName: countryName,
              required: widget.required,
            );
            if (baseError != null) return baseError;
            return widget.extraValidator?.call(value);
          },
          decoration: InputDecoration(
            hintText: widget.hintText,
            errorMaxLines: 4,
            prefixIcon: InkWell(
              onTap: widget.allowCountryChange ? _pickEmergencyCountry : null,
              borderRadius: BorderRadius.circular(12),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                margin: const EdgeInsets.only(right: 8),
                decoration: BoxDecoration(
                  border: Border(
                    right: BorderSide(
                      color: isDark
                          ? AppColors.darkCardBorder
                          : AppColors.lightCardBorder,
                    ),
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CountryFlag.fromCountryCode(
                      widget.countryCode,
                      theme: const ImageTheme(
                        width: 24,
                        height: 17,
                        shape: RoundedRectangle(3),
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      dialCode,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary,
                      ),
                    ),
                    if (widget.allowCountryChange) ...[
                      const SizedBox(width: 2),
                      const Icon(Icons.arrow_drop_down_rounded, size: 18),
                    ],
                  ],
                ),
              ),
            ),
            prefixIconConstraints: const BoxConstraints(
              minWidth: 0,
              minHeight: 40,
            ),
          ),
        ),
      ],
    );
  }
}

class _EmergencyCountrySheet extends StatefulWidget {
  final String selectedCode;
  final ValueChanged<String> onSelected;

  const _EmergencyCountrySheet({
    required this.selectedCode,
    required this.onSelected,
  });

  @override
  State<_EmergencyCountrySheet> createState() => _EmergencyCountrySheetState();
}

class _EmergencyCountrySheetState extends State<_EmergencyCountrySheet> {
  final _search = TextEditingController();
  List<CountryOption> _items = LocationData.countries;

  @override
  void initState() {
    super.initState();
    _search.addListener(() {
      setState(() {
        _items = LocationData.searchCountries(_search.text);
      });
    });
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DraggableScrollableSheet(
      initialChildSize: 0.72,
      minChildSize: 0.5,
      maxChildSize: 0.92,
      expand: false,
      builder: (context, scrollController) {
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(context).viewInsets.bottom + 16,
          ),
          child: Column(
            children: [
              TextField(
                controller: _search,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: 'Rechercher un indicatif pays...',
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: ListView.builder(
                  controller: scrollController,
                  itemCount: _items.length,
                  itemBuilder: (context, index) {
                    final c = _items[index];
                    final dial = PhoneHelper.getDialCode(c.code);
                    return ListTile(
                      leading: CountryFlag.fromCountryCode(
                        c.code,
                        theme: const ImageTheme(
                          width: 28,
                          height: 20,
                          shape: RoundedRectangle(3),
                        ),
                      ),
                      title: Text(c.name),
                      trailing: Text(
                        dial,
                        style: GoogleFonts.inter(fontWeight: FontWeight.w600),
                      ),
                      onTap: () => widget.onSelected(c.code),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
