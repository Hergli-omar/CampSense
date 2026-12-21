import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import '../../../core/theme/theme_x.dart';
import '../models/trip.dart';
import '../services/geo_utils.dart';
import '../services/trip_format.dart';
import '../transport_strings.dart';
import 'transport_ui.dart';

/// Ligne d'un trajet (maquette « rechercher un trajet ») :
/// [🚗]  Noé Bernard                       8 €
///       Grenoble gare → Lac des Arolles
///  07 h 45 · 1 place libre · 54 km
class TripRow extends StatelessWidget {
  final Trip trip;
  final bool isMine;
  final bool isBooked;
  final VoidCallback onTap;

  const TripRow({
    super.key,
    required this.trip,
    required this.onTap,
    this.isMine = false,
    this.isBooked = false,
  });

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final km = GeoUtils.roadKm(trip.fromLat, trip.fromLng, trip.toLat, trip.toLng);
    final name = isMine ? TransportStrings.yourTrip : trip.ownerName;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                IconSquare(
                  trip.isOffer
                      ? Icons.directions_car_outlined
                      : Icons.emoji_people_outlined,
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: GoogleFonts.inter(
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: c.textPrimary,
                              ),
                            ),
                          ),
                          if (!trip.isOffer) ...[
                            const SizedBox(width: 6),
                            _MiniBadge(TransportStrings.request, color: c.amberText, bg: c.amberBackground),
                          ],
                          if (isBooked) ...[
                            const SizedBox(width: 6),
                            _MiniBadge(TransportStrings.booked, color: c.success, bg: c.tile),
                          ],
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(
                        '${trip.fromName} → ${trip.toName}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: GoogleFonts.inter(fontSize: 12.5, color: c.textSecondary),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  GeoUtils.formatPrice(trip.price),
                  style: GoogleFonts.inter(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: c.textPrimary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              TripFormat.summary(
                departure: trip.departure,
                seatsLeft: trip.seatsLeft,
                seats: trip.seats,
                isOffer: trip.isOffer,
                km: km,
                withDate: true,
              ),
              style: GoogleFonts.inter(fontSize: 12.5, color: c.textSecondary),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniBadge extends StatelessWidget {
  final String text;
  final Color color;
  final Color bg;
  const _MiniBadge(this.text, {required this.color, required this.bg});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
        decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(5)),
        child: Text(
          text,
          style: GoogleFonts.inter(fontSize: 10.5, fontWeight: FontWeight.w700, color: color),
        ),
      );
}

/// Carte « mise en avant » : trajet lié à une sortie, avec étiquette
/// « LIÉ AU BIVOUAC … ».
class FeaturedTripCard extends StatelessWidget {
  final TripRow row;
  final String outing;
  const FeaturedTripCard({super.key, required this.row, required this.outing});

  @override
  Widget build(BuildContext context) {
    return TCard(
      onTap: row.onTap,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TagChip('${TransportStrings.linkedTo} $outing'),
          const SizedBox(height: 14),
          row,
        ],
      ),
    );
  }
}

/// Plusieurs trajets regroupés dans une seule carte, séparés par un trait.
class TripGroupCard extends StatelessWidget {
  final List<TripRow> rows;
  const TripGroupCard({super.key, required this.rows});

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return TCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: c.cardBorder),
              ),
            rows[i],
          ],
        ],
      ),
    );
  }
}
