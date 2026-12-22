import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../../core/constants/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../constants/emergency_numbers.dart';
import '../models/user.dart';
import '../services/phone_call_helper.dart';
import 'edit_emergency_contact_sheet.dart';

/// Collapsible "Numéros d'urgence" card displayed on [ProfileScreen].
/// Always starts collapsed on screen load, showing only:
/// 1. The user's personal emergency contact (or "+ Ajouter un contact d'urgence")
/// 2. Ambulance (SAMU) — 190
/// Expanding reveals Police, Garde nationale, Protection civile, and Maritime guard.
/// All numbers are stored offline and tapping any number prompts for confirmation
/// before initiating a direct call (`ACTION_CALL` with dialer fallback).
class EmergencyNumbersCard extends StatefulWidget {
  final User user;

  const EmergencyNumbersCard({
    super.key,
    required this.user,
  });

  @override
  State<EmergencyNumbersCard> createState() => _EmergencyNumbersCardState();
}

class _EmergencyNumbersCardState extends State<EmergencyNumbersCard> {
  bool _isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final user = widget.user;
    final emergencyName = user.emergencyContactName?.trim() ?? '';
    final emergencyPhone = user.emergencyContactPhone?.trim() ?? '';
    final hasContact = emergencyName.isNotEmpty && emergencyPhone.isNotEmpty;

    final primaryServices = EmergencyNumbers.defaultVisible;
    final extraServices = EmergencyNumbers.expandable;

    return CsCard(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Header
          Row(
            children: [
              const CsIconTile(
                icon: Icons.emergency_outlined,
                variant: CsTileVariant.danger,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      AppStrings.overtitleEmergency,
                      style: AppTheme.overtitleStyle.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      AppStrings.emergencyNumbersTitle,
                      style: GoogleFonts.inter(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: colors.title,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),

          // 1. Personal Emergency Contact
          if (hasContact)
            _EmergencyContactRow(
              name: emergencyName,
              phone: emergencyPhone,
              onCall: () => PhoneCallHelper.confirmAndCall(
                context,
                label: emergencyName,
                phoneNumber: emergencyPhone,
              ),
              onEdit: () => showEditEmergencyContactSheet(context, user),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppStrings.emergencyContactTitle,
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: () =>
                        showEditEmergencyContactSheet(context, user),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: colors.primary,
                      side: BorderSide(color: colors.cardBorder),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                    ),
                    icon: const Icon(Icons.add_rounded, size: 18),
                    label: Text(
                      AppStrings.addEmergencyContactButton,
                      style: GoogleFonts.inter(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ],
            ),

          // 2. Always-visible primary emergency service(s) (Ambulance / SAMU 190)
          for (final service in primaryServices) ...[
            const SizedBox(height: 12),
            Divider(height: 1, color: colors.cardBorder),
            const SizedBox(height: 4),
            _EmergencyServiceRow(
              service: service,
              onTap: () => PhoneCallHelper.confirmAndCall(
                context,
                label: service.label,
                phoneNumber: service.phone,
              ),
            ),
          ],

          // Expandable section: additional services (197, 193, 198, 194)
          AnimatedSize(
            duration: const Duration(milliseconds: 240),
            curve: Curves.easeInOut,
            alignment: Alignment.topCenter,
            child: _isExpanded
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final service in extraServices) ...[
                        Divider(height: 1, color: colors.cardBorder),
                        _EmergencyServiceRow(
                          service: service,
                          onTap: () => PhoneCallHelper.confirmAndCall(
                            context,
                            label: service.label,
                            phoneNumber: service.phone,
                          ),
                        ),
                      ],
                    ],
                  )
                : const SizedBox(width: double.infinity),
          ),

          const SizedBox(height: 4),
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

class _EmergencyContactRow extends StatelessWidget {
  final String name;
  final String phone;
  final VoidCallback onCall;
  final VoidCallback onEdit;

  const _EmergencyContactRow({
    required this.name,
    required this.phone,
    required this.onCall,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Row(
      children: [
        Expanded(
          child: InkWell(
            onTap: onCall,
            borderRadius: BorderRadius.circular(12),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
              child: Row(
                children: [
                  Container(
                    width: 36,
                    height: 36,
                    decoration: BoxDecoration(
                      color: colors.tile,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Icon(
                      Icons.contact_emergency_outlined,
                      size: 19,
                      color: colors.primary,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          name,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: colors.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          phone,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: colors.primary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.phone_in_talk_rounded,
                    size: 18,
                    color: colors.primary,
                  ),
                ],
              ),
            ),
          ),
        ),
        IconButton(
          onPressed: onEdit,
          tooltip: CommonStrings.edit,
          icon: Icon(
            Icons.edit_outlined,
            size: 20,
            color: colors.primary,
          ),
        ),
      ],
    );
  }
}

class _EmergencyServiceRow extends StatelessWidget {
  final EmergencyServiceNumber service;
  final VoidCallback onTap;

  const _EmergencyServiceRow({
    required this.service,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: colors.dangerTile,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(
                service.icon,
                size: 19,
                color: colors.danger,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                service.label,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.inter(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: colors.textPrimary,
                ),
              ),
            ),
            const SizedBox(width: 8),
            Text(
              service.phone,
              style: GoogleFonts.inter(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: colors.danger,
              ),
            ),
            const SizedBox(width: 8),
            Icon(
              Icons.phone_in_talk_rounded,
              size: 18,
              color: colors.danger,
            ),
          ],
        ),
      ),
    );
  }
}
