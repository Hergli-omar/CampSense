import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/utils/validators.dart';

/// Searchable country combobox displaying real flag images (`country_flags`)
/// and storing the selected country's ISO 3166-1 alpha-2 code (e.g. 'TN', 'FR').
class CountryPickerField extends StatelessWidget {
  final String? selectedCountryCode;
  final ValueChanged<String> onCountrySelected;

  const CountryPickerField({
    super.key,
    required this.selectedCountryCode,
    required this.onCountrySelected,
  });

  Future<void> _openCountrySearch(
    BuildContext context,
    FormFieldState<String> fieldState,
  ) async {
    final selected = await showModalBottomSheet<CountryOption>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (sheetCtx) => _CountrySearchSheet(
        selectedCode: selectedCountryCode,
      ),
    );

    if (selected != null) {
      fieldState.didChange(selected.code);
      onCountrySelected(selected.code);
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = LocationData.findCountryByCode(selectedCountryCode);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return FormField<String>(
      initialValue: selectedCountryCode,
      validator: (_) => Validators.validateCountryCode(selectedCountryCode),
      builder: (fieldState) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              AppStrings.countryLabel,
              style: GoogleFonts.inter(
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () => _openCountrySearch(context, fieldState),
              borderRadius: BorderRadius.circular(16),
              child: InputDecorator(
                decoration: InputDecoration(
                  errorText: fieldState.errorText,
                  errorMaxLines: 4,
                  prefixIcon: selected != null
                      ? Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          child: CountryFlag.fromCountryCode(
                            selected.code,
                            theme: const ImageTheme(
                              width: 28,
                              height: 20,
                              shape: RoundedRectangle(4),
                            ),
                          ),
                        )
                      : const Icon(Icons.public_outlined, size: 20),
                  prefixIconConstraints: const BoxConstraints(
                    minWidth: 48,
                    minHeight: 24,
                  ),
                  suffixIcon: const Icon(Icons.keyboard_arrow_down_rounded),
                ),
                child: Text(
                  selected != null
                      ? selected.name
                      : AppStrings.countryHint,
                  overflow: TextOverflow.ellipsis,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    color: selected != null
                        ? (isDark
                            ? AppColors.darkTextPrimary
                            : AppColors.lightTextPrimary)
                        : (isDark
                            ? AppColors.darkTextSecondary
                            : AppColors.lightTextSecondary),
                  ),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _CountrySearchSheet extends StatefulWidget {
  final String? selectedCode;

  const _CountrySearchSheet({this.selectedCode});

  @override
  State<_CountrySearchSheet> createState() => _CountrySearchSheetState();
}

class _CountrySearchSheetState extends State<_CountrySearchSheet> {
  final _searchController = TextEditingController();
  List<CountryOption> _filtered = LocationData.countries;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _filtered = LocationData.searchCountries(_searchController.text);
      });
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final primary = isDark ? AppColors.darkPrimary : AppColors.lightPrimary;

    return DraggableScrollableSheet(
      initialChildSize: 0.78,
      minChildSize: 0.5,
      maxChildSize: 0.95,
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
                AppStrings.countryLabel,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _searchController,
                autofocus: true,
                decoration: const InputDecoration(
                  hintText: AppStrings.countryHint,
                  prefixIcon: Icon(Icons.search_rounded, size: 20),
                ),
              ),
              const SizedBox(height: 12),
              Expanded(
                child: _filtered.isEmpty
                    ? Center(
                        child: Text(
                          AppStrings.errInvalidCountry,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            color: isDark
                                ? AppColors.darkTextSecondary
                                : AppColors.lightTextSecondary,
                          ),
                        ),
                      )
                    : ListView.builder(
                        controller: scrollController,
                        itemCount: _filtered.length,
                        itemBuilder: (context, index) {
                          final country = _filtered[index];
                          final isSelected = country.code == widget.selectedCode;

                          return ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            leading: CountryFlag.fromCountryCode(
                              country.code,
                              theme: const ImageTheme(
                                width: 30,
                                height: 21,
                                shape: RoundedRectangle(4),
                              ),
                            ),
                            title: Text(
                              country.name,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: isSelected
                                    ? FontWeight.bold
                                    : FontWeight.w500,
                              ),
                            ),
                            trailing: isSelected
                                ? Icon(Icons.check_circle_rounded, color: primary)
                                : Text(
                                    country.code,
                                    style: GoogleFonts.inter(
                                      fontSize: 12,
                                      color: isDark
                                          ? AppColors.darkTextSecondary
                                          : AppColors.lightTextSecondary,
                                    ),
                                  ),
                            onTap: () => Navigator.of(context).pop(country),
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
