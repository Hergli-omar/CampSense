import '../../../core/utils/date_format_fr.dart';
import '../transport_strings.dart';
import 'geo_utils.dart';

/// Formatage français des trajets, au style de la maquette
/// (« 07 h 45 », « 18 juin 2027 », « 07 h 45 · 1 place libre · 54 km »).
class TripFormat {
  TripFormat._();

  /// « 07 h 45 »
  static String time(DateTime d) =>
      '${d.hour.toString().padLeft(2, '0')} h ${d.minute.toString().padLeft(2, '0')}';

  /// « 18 juin 2027 »
  static String date(DateTime d) => DateFormatFr.formatSingleDate(d);

  /// « 1 place libre » / « 2 places libres » / « Complet »
  static String seats(int left, {required bool isOffer, required int total}) {
    if (!isOffer) {
      return '$total ${total > 1 ? TransportStrings.placesWanted : TransportStrings.placeWanted}';
    }
    if (left <= 0) return TransportStrings.full;
    return '$left ${left > 1 ? TransportStrings.placesLeft : TransportStrings.placeLeft}';
  }

  /// « 18 juin 2027 · 07 h 45 · 1 place libre · 54 km »
  static String summary({
    required DateTime departure,
    required int seatsLeft,
    required int seats,
    required bool isOffer,
    required double km,
    bool withDate = false,
  }) {
    final parts = [
      if (withDate) date(departure),
      time(departure),
      TripFormat.seats(seatsLeft, isOffer: isOffer, total: seats),
      GeoUtils.formatKm(km),
    ];
    return parts.join(' · ');
  }

  /// « Camille Martin et Léa Petit »
  static String names(List<String> names) {
    if (names.isEmpty) return '';
    if (names.length == 1) return names.first;
    return '${names.sublist(0, names.length - 1).join(', ')} ${TransportStrings.and} ${names.last}';
  }
}
