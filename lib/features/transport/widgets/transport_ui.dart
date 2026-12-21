import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/theme_x.dart';
import '../transport_strings.dart';

/// Petits composants visuels du module Transport, fidèles à la maquette Figma.

/// En-tête : marque CampSense (option), fil d'Ariane « ← 04 / TRAJETS · GPS »
/// et grand titre.
class TransportHeader extends StatelessWidget {
  final String title;
  final bool showBrand;
  final bool showBack;

  const TransportHeader({
    super.key,
    required this.title,
    this.showBrand = true,
    this.showBack = true,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (showBrand) ...[
          Row(
            children: [
              Icon(Icons.terrain_outlined, size: 20, color: c.primary),
              const SizedBox(width: 8),
              Text(
                'CampSense',
                style: GoogleFonts.inter(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: c.primary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
        InkWell(
          onTap: showBack ? () => Navigator.of(context).maybePop() : null,
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (showBack) ...[
                  Icon(Icons.arrow_back_rounded, size: 15, color: c.textSecondary),
                  const SizedBox(width: 6),
                ],
                Text(
                  TransportStrings.breadcrumb.toUpperCase(),
                  style: GoogleFonts.inter(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    letterSpacing: 1.1,
                    color: c.textSecondary,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 6),
        Text(
          title,
          style: GoogleFonts.inter(
            fontSize: 30,
            height: 1.15,
            fontWeight: FontWeight.w800,
            color: c.title,
          ),
        ),
      ],
    );
  }
}

/// Libellé discret au-dessus d'un champ.
class FieldLabel extends StatelessWidget {
  final String text;
  const FieldLabel(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(
          text,
          style: GoogleFonts.inter(fontSize: 12.5, color: context.colors.textSecondary),
        ),
      );
}

/// Boîte de champ (fond carte, bordure fine) pour la saisie ou un sélecteur.
BoxDecoration fieldDecoration(BuildContext context, {bool error = false}) =>
    BoxDecoration(
      color: context.colors.card,
      borderRadius: BorderRadius.circular(12),
      border: Border.all(
        color: error ? context.colors.danger : context.colors.cardBorder,
      ),
    );

/// Champ texte au style maquette : libellé au-dessus, boîte blanche arrondie.
class TField extends StatelessWidget {
  final String label;
  final TextEditingController controller;
  final String? hint;
  final String? suffix;
  final TextInputType keyboardType;
  final int maxLines;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onChanged;
  final Widget? trailing;

  const TField({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.suffix,
    this.keyboardType = TextInputType.text,
    this.maxLines = 1,
    this.validator,
    this.onChanged,
    this.trailing,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    OutlineInputBorder b(Color col) => OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: col),
        );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        TextFormField(
          controller: controller,
          keyboardType: keyboardType,
          maxLines: maxLines,
          validator: validator,
          onChanged: onChanged,
          style: GoogleFonts.inter(fontSize: 15, color: c.textPrimary, height: 1.35),
          decoration: InputDecoration(
            isDense: true,
            filled: true,
            fillColor: c.card,
            hintText: hint,
            hintStyle: GoogleFonts.inter(fontSize: 15, color: c.textSecondary),
            suffixText: suffix,
            suffixStyle: GoogleFonts.inter(fontSize: 15, color: c.textSecondary),
            suffixIcon: trailing,
            contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
            enabledBorder: b(c.cardBorder),
            focusedBorder: b(c.primary),
            errorBorder: b(c.danger),
            focusedErrorBorder: b(c.danger),
            border: b(c.cardBorder),
          ),
        ),
      ],
    );
  }
}

/// Sélecteur au style champ (date, heure, lieu, sortie…).
class TPicker extends StatelessWidget {
  final String label;
  final String? value;
  final String placeholder;
  final VoidCallback onTap;
  final IconData? trailingIcon;
  final Widget? trailing;
  final String? errorText;

  const TPicker({
    super.key,
    required this.label,
    required this.value,
    required this.onTap,
    this.placeholder = '',
    this.trailingIcon,
    this.trailing,
    this.errorText,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        FieldLabel(label),
        InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 48,
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: fieldDecoration(context, error: errorText != null),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    value ?? placeholder,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 15,
                      color: value == null ? c.textSecondary : c.textPrimary,
                    ),
                  ),
                ),
                trailing ??
                    (trailingIcon == null
                        ? const SizedBox(width: 8)
                        : Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: Icon(trailingIcon, size: 18, color: c.textSecondary),
                          )),
              ],
            ),
          ),
        ),
        if (errorText != null)
          Padding(
            padding: const EdgeInsets.only(top: 6, left: 4),
            child: Text(
              errorText!,
              style: GoogleFonts.inter(fontSize: 12, color: c.danger),
            ),
          ),
      ],
    );
  }
}

/// Encart d'information (icône ⓘ, titre en gras, texte secondaire).
class InfoNote extends StatelessWidget {
  final String title;
  final String body;
  final IconData icon;

  const InfoNote({
    super.key,
    required this.title,
    required this.body,
    this.icon = Icons.info_outline_rounded,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: c.tile,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 18, color: c.primary),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: GoogleFonts.inter(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  body,
                  style: GoogleFonts.inter(fontSize: 12.5, height: 1.4, color: c.textSecondary),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Étiquette en capitales (« CONDUCTEUR · NOÉ BERNARD », « SUIVI GPS »).
class TagChip extends StatelessWidget {
  final String text;
  const TagChip(this.text, {super.key});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: c.tile,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        text.toUpperCase(),
        style: GoogleFonts.inter(
          fontSize: 10.5,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.9,
          color: c.primary,
        ),
      ),
    );
  }
}

/// Tuile carrée avec icône (voiture, navigation…).
class IconSquare extends StatelessWidget {
  final IconData icon;
  final double size;
  const IconSquare(this.icon, {super.key, this.size = 40});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: c.tile,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Icon(icon, size: size * 0.5, color: c.primary),
    );
  }
}

/// Conteneur carte blanche à bordure fine (rayon 16, comme la maquette).
class TCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  const TCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return Material(
      color: c.card,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          width: double.infinity,
          padding: padding,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: c.cardBorder),
          ),
          child: child,
        ),
      ),
    );
  }
}
