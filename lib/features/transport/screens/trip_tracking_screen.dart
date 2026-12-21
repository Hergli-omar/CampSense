import 'dart:async';

import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../../../core/theme/theme_x.dart';
import '../../../core/widgets/cs_button_secondary.dart';
import '../../user/user_api.dart';
import '../models/trip.dart';
import '../providers/transport_provider.dart';
import '../services/geo_utils.dart';
import '../services/gps_service.dart';
import '../services/trip_format.dart';
import '../transport_strings.dart';
import '../widgets/transport_ui.dart';
import '../widgets/trip_map.dart';

/// Maquette « Transport · suivi cartographique » : carte, distance restante
/// jusqu'au camping, prochaine étape et rappel de sécurité.
///
/// Le conducteur voit sa propre position GPS en direct ; les passagers voient
/// la dernière position partagée (rafraîchie toutes les 10 s).
class TripTrackingScreen extends StatefulWidget {
  final int tripId;
  const TripTrackingScreen({super.key, required this.tripId});

  @override
  State<TripTrackingScreen> createState() => _TripTrackingScreenState();
}

class _TripTrackingScreenState extends State<TripTrackingScreen> {
  Trip? _trip;
  Timer? _refresh;

  @override
  void initState() {
    super.initState();
    _load();
    _refresh = Timer.periodic(const Duration(seconds: 10), (_) => _load());
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    if (!mounted) return;
    final t = await context.read<TransportProvider>().getTrip(widget.tripId);
    if (mounted) setState(() => _trip = t);
  }

  Future<void> _stop() async {
    await context.read<TransportProvider>().stopTracking();
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text(TransportStrings.trackingStopped)),
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final p = context.watch<TransportProvider>();
    final userId = context.currentUserId;
    final t = _trip;

    if (t == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final isTracking = p.trackingTripId == t.id;
    final isOwner = t.isOwnedBy(userId);

    // Position suivie : la mienne si je conduis, sinon celle du conducteur.
    final GeoPoint? pos = isTracking
        ? p.myPosition
        : (t.hasDriverPosition ? GeoPoint(t.driverLat!, t.driverLng!) : null);
    final String? fixAt = isTracking ? p.lastFixAt : t.driverUpdatedAt;
    final double? accuracy = isTracking ? p.myPosition?.accuracy : null;

    final double? remainingKm =
        pos == null ? null : GeoUtils.roadKm(pos.lat, pos.lng, t.toLat, t.toLng);
    final Duration? eta =
        remainingKm == null ? null : GeoUtils.estimatedDuration(remainingKm);

    return Scaffold(
      backgroundColor: c.background,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          children: [
            const TransportHeader(title: TransportStrings.trackingTitle),
            const SizedBox(height: 12),
            const Align(
              alignment: Alignment.centerLeft,
              child: TagChip(TransportStrings.trackingChip),
            ),
            const SizedBox(height: 14),
            TripMap(
              from: GeoPoint(t.fromLat, t.fromLng),
              to: GeoPoint(t.toLat, t.toLng),
              driver: pos,
              height: 270,
            ),
            const SizedBox(height: 14),

            // Carte verte : distance restante
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: c.primary,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${TransportStrings.distanceTo} ${t.toName}'.toUpperCase(),
                    style: GoogleFonts.inter(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.1,
                      color: c.primaryText.withAlpha(200),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text(
                        remainingKm == null ? '—' : _bigNumber(remainingKm),
                        style: GoogleFonts.jetBrainsMono(
                          fontSize: 46,
                          fontWeight: FontWeight.w500,
                          color: c.primaryText,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        TransportStrings.km,
                        style: GoogleFonts.inter(fontSize: 16, color: c.primaryText.withAlpha(210)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    eta == null
                        ? (isOwner ? TransportStrings.waitingSignal : TransportStrings.driverNotSharing)
                        : '${remainingKm! < 2 ? TransportStrings.lastApproach : TransportStrings.onTheWay}'
                            ' · ${TransportStrings.arrivalIn} ${GeoUtils.formatDuration(eta)}'
                            ' · ${TripFormat.time(DateTime.now().add(eta))}',
                    style: GoogleFonts.inter(fontSize: 13, color: c.primaryText.withAlpha(210)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 12),

            // Prochaine étape
            TCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const IconSquare(Icons.navigation_outlined),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              t.toName,
                              style: GoogleFonts.inter(fontSize: 15, fontWeight: FontWeight.w600, color: c.textPrimary),
                            ),
                            Text(
                              TransportStrings.followRoad,
                              style: GoogleFonts.inter(fontSize: 12.5, color: c.textSecondary),
                            ),
                          ],
                        ),
                      ),
                      Icon(Icons.chevron_right_rounded, color: c.textSecondary),
                    ],
                  ),
                  if (fixAt != null) ...[
                    const SizedBox(height: 12),
                    Text(
                      [
                        if (accuracy != null) '${TransportStrings.precision}${accuracy.round()} m',
                        '${TransportStrings.updatedAt} ${TripFormat.time(DateTime.parse(fixAt))}',
                      ].join(' · '),
                      style: GoogleFonts.inter(fontSize: 12, color: c.textSecondary),
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),
            const InfoNote(
              title: TransportStrings.eyesTitle,
              body: TransportStrings.eyesBody,
            ),
            const SizedBox(height: 20),
            CsButtonSecondary(
              label: isTracking ? TransportStrings.stopTracking : TransportStrings.close,
              onPressed: isTracking ? _stop : () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }

  /// « 0,85 » sous 10 km, « 54 » au-delà.
  static String _bigNumber(double km) => km < 10
      ? km.toStringAsFixed(2).replaceAll('.', ',')
      : km.round().toString();
}
