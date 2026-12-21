import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../../../core/theme/theme_x.dart';
import '../services/gps_service.dart';

/// Carte OpenStreetMap du trajet : départ, arrivée, voiture du conducteur
/// (GPS en direct) et position de l'utilisateur.
class TripMap extends StatelessWidget {
  final GeoPoint from;
  final GeoPoint to;
  final GeoPoint? driver;
  final GeoPoint? me;
  final double height;

  const TripMap({
    super.key,
    required this.from,
    required this.to,
    this.driver,
    this.me,
    this.height = 260,
  });


  static LatLng _ll(GeoPoint p) => LatLng(p.lat, p.lng);

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final points = <LatLng>[_ll(from), _ll(to), if (driver != null) _ll(driver!)];

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: height,
        child: Stack(
          children: [
            Positioned.fill(
              child: FlutterMap(
          // La clé force le recadrage quand le conducteur bouge.
          key: ValueKey('${driver?.lat},${driver?.lng}'),
          options: MapOptions(
            initialCameraFit: CameraFit.bounds(
              bounds: LatLngBounds.fromPoints(points),
              padding: const EdgeInsets.all(48),
            ),
            interactionOptions: const InteractionOptions(
              flags: InteractiveFlag.all & ~InteractiveFlag.rotate,
            ),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.example.campsense',
            ),
            PolylineLayer(
              polylines: [
                Polyline(
                  points: [_ll(from), _ll(to)],
                  strokeWidth: 4,
                  color: c.primary,
                  pattern: StrokePattern.dashed(segments: const [12, 8]),
                ),
                if (driver != null)
                  Polyline(
                    points: [_ll(driver!), _ll(to)],
                    strokeWidth: 5,
                    color: c.accent.withAlpha(200),
                  ),
              ],
            ),
            MarkerLayer(
              markers: [
                Marker(
                  point: _ll(from),
                  width: 30,
                  height: 30,
                  child: _Dot(color: c.primary, icon: Icons.trip_origin_rounded),
                ),
                Marker(
                  point: _ll(to),
                  width: 40,
                  height: 40,
                  alignment: Alignment.topCenter,
                  child: Icon(Icons.location_on_rounded, size: 40, color: c.accent),
                ),
                if (me != null)
                  Marker(
                    point: _ll(me!),
                    width: 22,
                    height: 22,
                    child: Container(
                      decoration: BoxDecoration(
                        color: c.success,
                        shape: BoxShape.circle,
                        border: Border.all(color: c.card, width: 3),
                        boxShadow: [
                          BoxShadow(color: c.success.withAlpha(90), blurRadius: 10, spreadRadius: 4),
                        ],
                      ),
                    ),
                  ),
                if (driver != null)
                  Marker(
                    point: _ll(driver!),
                    width: 44,
                    height: 44,
                    child: _Dot(
                      color: c.amberText,
                      icon: Icons.directions_car_filled_rounded,
                      size: 44,
                    ),
                  ),
              ],
            ),
            const RichAttributionWidget(
              attributions: [TextSourceAttribution('OpenStreetMap')],
            ),
          ],
        ),
            ),
            // Boussole « N ↑ » de la maquette
            Positioned(
              right: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 6),
                decoration: BoxDecoration(
                  color: c.card,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: c.cardBorder),
                ),
                child: Text(
                  'N ↑',
                  style: GoogleFonts.inter(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: c.textPrimary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  final Color color;
  final IconData icon;
  final double size;
  const _Dot({required this.color, required this.icon, this.size = 30});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(color: context.colors.card, width: 3),
        boxShadow: [BoxShadow(color: color.withAlpha(90), blurRadius: 10)],
      ),
      child: Icon(icon, size: size * 0.5, color: context.colors.card),
    );
  }
}
