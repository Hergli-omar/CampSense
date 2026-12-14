import 'dart:math';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../../core/widgets/cs_card.dart';
import '../../../core/widgets/cs_chip.dart';
import '../../../core/widgets/cs_icon_tile.dart';
import '../../../core/widgets/cs_screen_header.dart';
import '../providers/bubble_level_provider.dart';
import '../services/accelerometer_service.dart';
import '../services/tilt_calculator.dart';
import '../tutorial_strings.dart';

/// Écran du niveau à bulle (accéléromètre).
///
/// Crée son propre [ChangeNotifierProvider] avec un
/// [SensorsPlusAccelerometerService] et le démarre.
class BubbleLevelScreen extends StatefulWidget {
  final String? guideTitle;

  /// Service injectable (utilisé par les tests). Par défaut, un service
  /// basé sur sensors_plus est créé.
  final AccelerometerService? service;

  const BubbleLevelScreen({super.key, this.guideTitle, this.service});

  @override
  State<BubbleLevelScreen> createState() => _BubbleLevelScreenState();
}

class _BubbleLevelScreenState extends State<BubbleLevelScreen> {
  late BubbleLevelProvider _provider;

  @override
  void initState() {
    super.initState();
    _provider = BubbleLevelProvider(
      widget.service ?? SensorsPlusAccelerometerService(),
    )..start();
  }

  @override
  void dispose() {
    _provider.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final guideTitle = widget.guideTitle;
    final hasGuide = guideTitle != null && guideTitle.isNotEmpty;
    final String chipLabel = hasGuide ? guideTitle : TutorialStrings.bubbleLevelFreeMeasure;

    return ChangeNotifierProvider.value(
      value: _provider,
      child: Consumer<BubbleLevelProvider>(
        builder: (context, provider, child) {
          final statusLabel = _statusLabel(provider.status);
          final lateralText = _formatAngle(provider.lateral);
          final longitudinalText = _formatAngle(provider.longitudinal);

          return Scaffold(
            appBar: AppBar(
              leading: const BackButton(),
              title: Text(
                TutorialStrings.bubbleLevelTitle,
                style: GoogleFonts.inter(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: context.colors.title,
                ),
              ),
              elevation: 0,
              scrolledUnderElevation: 0,
              backgroundColor: context.colors.background,
            ),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Header avec surtitre, titre et chip guide
                    CsScreenHeader(
                      overtitle: TutorialStrings.bubbleLevelOvertitle,
                      title: TutorialStrings.bubbleLevelTitle,
                      showBrand: false,
                      trailing: CsChip(
                        label: chipLabel,
                        isSelected: false,
                      ),
                    ),
                    const SizedBox(height: 20),

                    // Carte cible du niveau à bulle
                    _buildTargetCard(context, provider, isDark),
                    const SizedBox(height: 16),

                    // Angle total et statut
                    _buildTotalAndStatus(
                      context,
                      provider,
                      statusLabel,
                      isDark,
                    ),
                    const SizedBox(height: 16),

                    // Deux cartes latéral / longitudinal
                    _buildAxisCards(
                      context,
                      provider,
                      lateralText,
                      longitudinalText,
                      isDark,
                    ),
                    const SizedBox(height: 16),

                    // Carte info de départ
                    _buildInfoCard(context, isDark),
                    const SizedBox(height: 16),

                    // Carte point précédent (si existe)
                    if (provider.previousPoint != null) ...[
                      _buildPreviousPointCard(context, provider, isDark),
                      const SizedBox(height: 16),
                    ],

                    // Bouton recalibrer
                    _buildRecalibrateButton(context, provider),
                    const SizedBox(height: 24),

                    // Footer
                    _buildFooter(context, provider, isDark),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTargetCard(
    BuildContext context,
    BubbleLevelProvider provider,
    bool isDark,
  ) {
    return CsCard(
      padding: const EdgeInsets.all(24),
      backgroundColor: context.colors.primary,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Label du capteur
          Text(
            TutorialStrings.bubbleLevelSensorLabel,
            style: GoogleFonts.inter(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: context.colors.primaryText.withAlpha(180),
            ),
          ),
          const SizedBox(height: 20),
          // Dessin du niveau avec CustomPainter
          AspectRatio(
            aspectRatio: 1,
            child: CustomPaint(
              painter: BubbleLevelPainter(
                bubbleOffset: Offset(
                  provider.bubbleOffset.dx,
                  provider.bubbleOffset.dy,
                ),
                toleranceRadius: _toleranceRadiusPx,
                cardColor: context.colors.primary,
                textColor: context.colors.primaryText,
                bubbleColor: context.colors.amberText,
                targetRadius: _targetRadiusPx,
              ),
            ),
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
  }

  // Rayon cible du cercle (en pixels) pour le dessin
  static const double _targetRadiusPx = 110.0;

  // Rayon du cercle de tolérance (2° sur 10° max → 20% du rayon cible)
  static const double _toleranceRadiusPx = _targetRadiusPx * 0.2;

  Widget _buildTotalAndStatus(
    BuildContext context,
    BubbleLevelProvider provider,
    String statusLabel,
    bool isDark,
  ) {
    // Trois états distincts :
    // - en attente : aucune lecture reçue et aucune erreur
    // - indisponible : erreur du capteur
    // - normal : au moins une lecture reçue
    final waiting = !provider.hasReading && !provider.hasError;
    final unavailable = provider.hasError;
    final showValue = !waiting && !unavailable;

    final displayAngle = showValue ? _formatAngle(provider.total) : '—';
    final displayStatus = waiting
        ? TutorialStrings.bubbleLevelWaiting
        : unavailable
            ? TutorialStrings.bubbleLevelFooterUnavailable
            : statusLabel;
    final valueColor =
        showValue ? context.colors.textPrimary : context.colors.textSecondary;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            // Angle total en grand, monospace, virgule française
            Text(
              displayAngle,
              style: GoogleFonts.inter(
                fontSize: 48,
                fontWeight: FontWeight.bold,
                fontFeatures: const [FontFeature.tabularFigures()],
                color: valueColor,
              ),
            ),
            const SizedBox(width: 8),
            Text(
              '°',
              style: GoogleFonts.inter(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: valueColor,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        // Statut
        Text(
          displayStatus,
          style: GoogleFonts.inter(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: context.colors.textPrimary,
          ),
        ),
        const SizedBox(height: 6),
        // Ligne de tolérance
        Text(
          TutorialStrings.bubbleLevelToleranceLine,
          style: GoogleFonts.inter(
            fontSize: 13,
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }

  Widget _buildAxisCards(
    BuildContext context,
    BubbleLevelProvider provider,
    String lateralText,
    String longitudinalText,
    bool isDark,
  ) {
    final waiting = !provider.hasReading && !provider.hasError;
    final unavailable = provider.hasError;
    final showValue = !waiting && !unavailable;
    final lat = showValue ? lateralText : '—';
    final lon = showValue ? longitudinalText : '—';

    return Row(
      children: [
        Expanded(
          child: _buildAxisCard(
            context,
            TutorialStrings.bubbleLevelLateral,
            lat,
            isDark,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildAxisCard(
            context,
            TutorialStrings.bubbleLevelLongitudinal,
            lon,
            isDark,
          ),
        ),
      ],
    );
  }

  Widget _buildAxisCard(
    BuildContext context,
    String label,
    String value,
    bool isDark,
  ) {
    return CsCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: GoogleFonts.inter(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: context.colors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: GoogleFonts.inter(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              fontFeatures: const [FontFeature.tabularFigures()],
              color: context.colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard(BuildContext context, bool isDark) {
    return CsCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const CsIconTile(
            icon: Icons.info_outline,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  TutorialStrings.bubbleLevelInfoStart,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  TutorialStrings.bubbleLevelInfoDesc,
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: context.colors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPreviousPointCard(
    BuildContext context,
    BubbleLevelProvider provider,
    bool isDark,
  ) {
    final point = provider.previousPoint!;
    final isInclined = point.status == TiltStatus.inclined;
    final angleText = _formatAngle(point.totalAngle);

    return CsCard(
      padding: const EdgeInsets.all(16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CsIconTile(
            icon: isInclined ? Icons.warning : Icons.check_circle,
            variant: isInclined ? CsTileVariant.danger : CsTileVariant.standard,
            size: 40,
            iconSize: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  angleText,
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: context.colors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isInclined
                      ? 'Terrain incliné · choisir un autre point'
                      : 'Bon point de départ · ce point convient',
                  style: GoogleFonts.inter(
                    fontSize: 13,
                    color: isInclined
                        ? context.colors.danger
                        : context.colors.success,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          CsChip(
            label: isInclined
                ? TutorialStrings.bubbleLevelTagAvoid
                : TutorialStrings.bubbleLevelTagOk,
            isSelected: isInclined,
          ),
        ],
      ),
    );
  }

  Widget _buildRecalibrateButton(
    BuildContext context,
    BubbleLevelProvider provider,
  ) {
    return CsButtonSecondary(
      label: TutorialStrings.bubbleLevelRecalibrate,
      onPressed: () {
        provider.recalibrate();
      },
    );
  }

  Widget _buildFooter(
    BuildContext context,
    BubbleLevelProvider provider,
    bool isDark,
  ) {
    final waiting = !provider.hasReading && !provider.hasError;
    final unavailable = provider.hasError;
    final footerText = waiting
        ? TutorialStrings.bubbleLevelWaiting
        : unavailable
            ? TutorialStrings.bubbleLevelFooterUnavailable
            : TutorialStrings.bubbleLevelFooterLive;
    return Row(
      children: [
        Text(
          footerText,
          style: GoogleFonts.inter(
            fontSize: 12,
            color: context.colors.textSecondary,
          ),
        ),
      ],
    );
  }

  /// Formate un angle avec une décimale et une virgule française.
  String _formatAngle(double value) {
    final abs = value.abs();
    final sign = value < 0 ? '-' : '';
    return '$sign${abs.toStringAsFixed(1).replaceAll('.', ',')}';
  }

  /// Libellé du statut d'inclinaison.
  String _statusLabel(TiltStatus status) {
    switch (status) {
      case TiltStatus.flat:
        return TutorialStrings.bubbleLevelStatusFlat;
      case TiltStatus.slight:
        return TutorialStrings.bubbleLevelStatusSlight;
      case TiltStatus.inclined:
        return TutorialStrings.bubbleLevelStatusInclined;
    }
  }
}

/// CustomPainter du niveau à bulle.
///
/// Reçoit ses couleurs via le constructeur (issues de context.colors).
class BubbleLevelPainter extends CustomPainter {
  final Offset bubbleOffset; // en degrés normalisés [-1, 1]
  final double toleranceRadius; // en pixels
  final Color cardColor;
  final Color textColor;
  final Color bubbleColor;
  final double targetRadius; // en pixels

  BubbleLevelPainter({
    required this.bubbleOffset,
    required this.toleranceRadius,
    required this.cardColor,
    required this.textColor,
    required this.bubbleColor,
    required this.targetRadius,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);

    // Cercle extérieur (contour du niveau)
    final outerPaint = Paint()
      ..color = textColor.withAlpha(50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5;
    canvas.drawCircle(center, targetRadius, outerPaint);

    // Demi-anneau intérieur (radius / 2)
    final ringPaint = Paint()
      ..color = textColor.withAlpha(30)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    canvas.drawCircle(center, targetRadius / 2, ringPaint);

    // Croix (crosshair)
    final crossPaint = Paint()
      ..color = textColor.withAlpha(70)
      ..strokeWidth = 1;
    canvas.drawLine(
      Offset(center.dx, center.dy - targetRadius),
      Offset(center.dx, center.dy + targetRadius),
      crossPaint,
    );
    canvas.drawLine(
      Offset(center.dx - targetRadius, center.dy),
      Offset(center.dx + targetRadius, center.dy),
      crossPaint,
    );

    // Cercle de tolérance (dashed, 2° sur 10° max → 20% du rayon)
    final tolerancePaint = Paint()
      ..color = textColor.withAlpha(50)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    _drawDashedCircle(canvas, center, toleranceRadius, tolerancePaint);

    // Bulle (positionnée selon le décalage, converti en pixels)
    final bubbleCenter = Offset(
      center.dx + bubbleOffset.dx * targetRadius,
      center.dy + bubbleOffset.dy * targetRadius,
    );
    final bubblePaint = Paint()
      ..color = bubbleColor
      ..style = PaintingStyle.fill;
    canvas.drawCircle(bubbleCenter, 10, bubblePaint);
  }

  void _drawDashedCircle(
    Canvas canvas,
    Offset center,
    double radius,
    Paint paint,
  ) {
    const dashDegrees = 8;
    const gapDegrees = 8;
    final dashRad = dashDegrees * pi / 180;
    final gapRad = gapDegrees * pi / 180;
    var angle = 0.0;
    while (angle < 2 * pi) {
      final endAngle = (angle + dashRad).clamp(0, 2 * pi);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        angle,
        endAngle - angle,
        false,
        paint,
      );
      angle = endAngle + gapRad;
    }
  }

  @override
  bool shouldRepaint(covariant BubbleLevelPainter old) =>
      old.bubbleOffset != bubbleOffset ||
      old.toleranceRadius != toleranceRadius ||
      old.cardColor != cardColor ||
      old.textColor != textColor ||
      old.targetRadius != targetRadius;
}
