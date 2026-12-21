/// Lieu connu (ville ou spot de camping) avec ses coordonnées GPS.
///
/// La liste est locale : l'application reste 100 % hors-ligne pour le calcul
/// des distances.
class Place {
  final String name;
  final double lat;
  final double lng;
  final bool isCampSpot;

  const Place(this.name, this.lat, this.lng, {this.isCampSpot = false});
}

class TransportPlaces {
  TransportPlaces._();

  static const List<Place> all = [
    // Villes de départ
    Place('Tunis', 36.8065, 10.1815),
    Place('Ariana', 36.8625, 10.1956),
    Place('Bizerte', 37.2744, 9.8739),
    Place('Nabeul', 36.4561, 10.7376),
    Place('Sousse', 35.8256, 10.6360),
    Place('Monastir', 35.7643, 10.8113),
    Place('Kairouan', 35.6781, 10.0963),
    Place('Sfax', 34.7406, 10.7603),
    Place('Gabès', 33.8815, 10.0982),
    // Spots de camping
    Place('Aïn Draham', 36.7797, 8.6878, isCampSpot: true),
    Place('Tabarka', 36.9544, 8.7580, isCampSpot: true),
    Place('Rafraf', 37.1897, 10.1844, isCampSpot: true),
    Place('Zaghouan', 36.4029, 10.1429, isCampSpot: true),
    Place('Korbous', 36.8167, 10.5667, isCampSpot: true),
    Place('El Haouaria', 37.0500, 11.0100, isCampSpot: true),
    Place('Kélibia', 36.8475, 11.0939, isCampSpot: true),
    Place('Hammamet', 36.4000, 10.6167, isCampSpot: true),
    Place('Jebel Chambi', 35.2167, 8.6667, isCampSpot: true),
    Place('Tozeur', 33.9197, 8.1335, isCampSpot: true),
    Place('Douz', 33.4667, 9.0167, isCampSpot: true),
    Place('Djerba', 33.8076, 10.8451, isCampSpot: true),
  ];

  static Place? byName(String name) {
    for (final p in all) {
      if (p.name == name) return p;
    }
    return null;
  }
}
