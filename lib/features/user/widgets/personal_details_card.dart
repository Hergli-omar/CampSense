import 'package:country_flags/country_flags.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/location_data.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/utils/date_format_fr.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../models/user.dart';

/// Collapsible "Informations & contact" card shown on [ProfileScreen].
/// Always starts collapsed on screen load, showing only email and phone number.
/// Clicking the full-width "Voir plus" / "Voir moins" row animates birth date,
/// country, governorate/region, and city open or closed.
class PersonalDetailsCard extends StatefulWidget {
  final User user;
  final VoidCallback onEditPressed;

  const PersonalDetailsCard({
    super.key,
    required this.user,
    required this.onEditPressed,
  });

  @override
  State<PersonalDetailsCard> createState() => _PersonalDetailsCardState();
}

class _PersonalDetailsCardState extends State<PersonalDetailsCard> {
  bool _isExpanded = false;

  String? _formatBirthDate(String? rawIso) {
    if (rawIso == null || rawIso.trim().isEmpty) return null;
    try {
      return DateFormatFr.formatShort(DateFormatFr.parseIso(rawIso));
    } catch (_) {
      return null;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = widget.user;
    final countryOption = LocationData.findCountryByCode(user.country);
    final isTunisia = (user.country ?? LocationData.defaultCountryCode) ==
        LocationData.defaultCountryCode;

    final govLabel = isTunisia
        ? AppStrings.governorateLabel
        : AppStrings.regionRequiredLabel;
    final govValue = isTunisia
        ? LocationData.findGovernorateById(user.governorateId)?.name
        : (user.region?.trim().isNotEmpty == true ? user.region!.trim() : null);
    final cityValue =
        user.city?.trim().isNotEmpty == true ? user.city!.trim() : null;
    final phoneValue =
        user.phone?.trim().isNotEmpty == true ? user.phone!.trim() : null;
    final birthDateValue = _formatBirthDate(user.birthDate);

    return CsCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header with title and pencil opening EditProfileScreen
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
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.personalDetailsTitle,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.title,
                      ),
                    ),
                  ],
                ),
              ),
              IconButton(
                onPressed: widget.onEditPressed,
                tooltip: CommonStrings.edit,
                icon: Icon(
                  Icons.edit_outlined,
                  size: 20,
                  color: colors.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // Always visible: Email & Phone
          _DetailRow(
            leading: Icon(
              Icons.email_outlined,
              size: 18,
              color: colors.textSecondary,
            ),
            label: AppStrings.emailLabel,
            value: user.email,
          ),
          const SizedBox(height: 12),
          _DetailRow(
            leading: Icon(
              Icons.phone_outlined,
              size: 18,
              color: colors.textSecondary,
            ),
            label: AppStrings.phoneLabel,
            value: phoneValue,
          ),

          // Animated expandable section
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 12),
                      _DetailRow(
                        leading: Icon(
                          Icons.calendar_today_outlined,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                        label: AppStrings.birthDateLabel,
                        value: birthDateValue,
                      ),
                      const SizedBox(height: 12),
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
                            : Icon(
                                Icons.public_outlined,
                                size: 18,
                                color: colors.textSecondary,
                              ),
                        label: AppStrings.countryLabel,
                        value: countryOption?.name,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        leading: Icon(
                          Icons.map_outlined,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                        label: govLabel,
                        value: govValue,
                      ),
                      const SizedBox(height: 12),
                      _DetailRow(
                        leading: Icon(
                          Icons.location_city_outlined,
                          size: 18,
                          color: colors.textSecondary,
                        ),
                        label: AppStrings.cityLabel,
                        value: cityValue,
                      ),
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),

          const SizedBox(height: 12),
          Divider(height: 1, color: colors.cardBorder),
          // Full-width clickable "Voir plus" / "Voir moins" row
          InkWell(
            onTap: () => setState(() => _isExpanded = !_isExpanded),
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    _isExpanded
                        ? AppStrings.seeLessInfo
                        : AppStrings.seeMoreInfo,
                    style: GoogleFonts.inter(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 6),
                  AnimatedRotation(
                    turns: _isExpanded ? 0.5 : 0.0,
                    duration: const Duration(milliseconds: 220),
                    child: Icon(
                      Icons.keyboard_arrow_down_rounded,
                      size: 20,
                      color: colors.primary,
                    ),
                  ),
                ],
              ),
            ),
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

  const _DetailRow({
    required this.leading,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final hasValue = value != null && value!.trim().isNotEmpty;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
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
                  color: colors.textSecondary,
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
                  color: hasValue ? colors.textPrimary : colors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
