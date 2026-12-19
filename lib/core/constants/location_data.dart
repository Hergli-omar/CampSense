/// Normalizes text for accent- and case-insensitive search.
String normalizeSearchText(String input) {
  final lower = input.trim().toLowerCase();
  const accents = 'àáâãäåçèéêëìíîïñòóôõöùúûüýÿœæ';
  const plain = 'aaaaaaceeeeiiiinooooouuuuyyoa';
  final buffer = StringBuffer();
  for (var i = 0; i < lower.length; i++) {
    final ch = lower[i];
    final idx = accents.indexOf(ch);
    buffer.write(idx >= 0 ? plain[idx] : ch);
  }
  return buffer.toString();
}

/// Represents a country with its ISO 3166-1 alpha-2 code and French name.
class CountryOption {
  final String code;
  final String name;

  const CountryOption({required this.code, required this.name});
}

/// Represents one of the 24 Tunisian governorates with its stable identifier.
class GovernorateOption {
  final String id;
  final String name;

  const GovernorateOption({required this.id, required this.name});
}

/// Reference data for countries (ISO codes + French names) and Tunisia's 24 governorates.
class LocationData {
  LocationData._();

  static const String defaultCountryCode = 'TN';

  /// The 24 governorates of Tunisia with stable IDs (`id_gouvernorat`).
  static const List<GovernorateOption> tunisianGovernorates = [
    GovernorateOption(id: 'TN-11', name: 'Tunis'),
    GovernorateOption(id: 'TN-12', name: 'Ariana'),
    GovernorateOption(id: 'TN-13', name: 'Ben Arous'),
    GovernorateOption(id: 'TN-14', name: 'Manouba'),
    GovernorateOption(id: 'TN-23', name: 'Bizerte'),
    GovernorateOption(id: 'TN-31', name: 'Béja'),
    GovernorateOption(id: 'TN-32', name: 'Jendouba'),
    GovernorateOption(id: 'TN-33', name: 'Le Kef'),
    GovernorateOption(id: 'TN-34', name: 'Siliana'),
    GovernorateOption(id: 'TN-21', name: 'Nabeul'),
    GovernorateOption(id: 'TN-22', name: 'Zaghouan'),
    GovernorateOption(id: 'TN-51', name: 'Sousse'),
    GovernorateOption(id: 'TN-52', name: 'Monastir'),
    GovernorateOption(id: 'TN-53', name: 'Mahdia'),
    GovernorateOption(id: 'TN-41', name: 'Kairouan'),
    GovernorateOption(id: 'TN-42', name: 'Kasserine'),
    GovernorateOption(id: 'TN-43', name: 'Sidi Bouzid'),
    GovernorateOption(id: 'TN-61', name: 'Sfax'),
    GovernorateOption(id: 'TN-81', name: 'Gabès'),
    GovernorateOption(id: 'TN-82', name: 'Médenine'),
    GovernorateOption(id: 'TN-83', name: 'Tataouine'),
    GovernorateOption(id: 'TN-71', name: 'Gafsa'),
    GovernorateOption(id: 'TN-72', name: 'Tozeur'),
    GovernorateOption(id: 'TN-73', name: 'Kébili'),
  ];

  /// World countries in French with ISO 3166-1 alpha-2 codes.
  static const List<CountryOption> countries = [
    CountryOption(code: 'AF', name: 'Afghanistan'),
    CountryOption(code: 'ZA', name: 'Afrique du Sud'),
    CountryOption(code: 'AL', name: 'Albanie'),
    CountryOption(code: 'DZ', name: 'Algérie'),
    CountryOption(code: 'DE', name: 'Allemagne'),
    CountryOption(code: 'AD', name: 'Andorre'),
    CountryOption(code: 'AO', name: 'Angola'),
    CountryOption(code: 'AG', name: 'Antigua-et-Barbuda'),
    CountryOption(code: 'SA', name: 'Arabie saoudite'),
    CountryOption(code: 'AR', name: 'Argentine'),
    CountryOption(code: 'AM', name: 'Arménie'),
    CountryOption(code: 'AU', name: 'Australie'),
    CountryOption(code: 'AT', name: 'Autriche'),
    CountryOption(code: 'AZ', name: 'Azerbaïdjan'),
    CountryOption(code: 'BS', name: 'Bahamas'),
    CountryOption(code: 'BH', name: 'Bahreïn'),
    CountryOption(code: 'BD', name: 'Bangladesh'),
    CountryOption(code: 'BB', name: 'Barbade'),
    CountryOption(code: 'BE', name: 'Belgique'),
    CountryOption(code: 'BZ', name: 'Belize'),
    CountryOption(code: 'BJ', name: 'Bénin'),
    CountryOption(code: 'BT', name: 'Bhoutan'),
    CountryOption(code: 'BY', name: 'Biélorussie'),
    CountryOption(code: 'MM', name: 'Birmanie'),
    CountryOption(code: 'BO', name: 'Bolivie'),
    CountryOption(code: 'BA', name: 'Bosnie-Herzégovine'),
    CountryOption(code: 'BW', name: 'Botswana'),
    CountryOption(code: 'BR', name: 'Brésil'),
    CountryOption(code: 'BN', name: 'Brunei'),
    CountryOption(code: 'BG', name: 'Bulgarie'),
    CountryOption(code: 'BF', name: 'Burkina Faso'),
    CountryOption(code: 'BI', name: 'Burundi'),
    CountryOption(code: 'KH', name: 'Cambodge'),
    CountryOption(code: 'CM', name: 'Cameroun'),
    CountryOption(code: 'CA', name: 'Canada'),
    CountryOption(code: 'CV', name: 'Cap-Vert'),
    CountryOption(code: 'CL', name: 'Chili'),
    CountryOption(code: 'CN', name: 'Chine'),
    CountryOption(code: 'CY', name: 'Chypre'),
    CountryOption(code: 'CO', name: 'Colombie'),
    CountryOption(code: 'KM', name: 'Comores'),
    CountryOption(code: 'CG', name: 'Congo'),
    CountryOption(code: 'CD', name: 'Congo (RDC)'),
    CountryOption(code: 'KP', name: 'Corée du Nord'),
    CountryOption(code: 'KR', name: 'Corée du Sud'),
    CountryOption(code: 'CR', name: 'Costa Rica'),
    CountryOption(code: 'CI', name: "Côte d'Ivoire"),
    CountryOption(code: 'HR', name: 'Croatie'),
    CountryOption(code: 'CU', name: 'Cuba'),
    CountryOption(code: 'DK', name: 'Danemark'),
    CountryOption(code: 'DJ', name: 'Djibouti'),
    CountryOption(code: 'DM', name: 'Dominique'),
    CountryOption(code: 'EG', name: 'Égypte'),
    CountryOption(code: 'AE', name: 'Émirats arabes unis'),
    CountryOption(code: 'EC', name: 'Équateur'),
    CountryOption(code: 'ER', name: 'Érythrée'),
    CountryOption(code: 'ES', name: 'Espagne'),
    CountryOption(code: 'EE', name: 'Estonie'),
    CountryOption(code: 'SZ', name: 'Eswatini'),
    CountryOption(code: 'US', name: 'États-Unis'),
    CountryOption(code: 'ET', name: 'Éthiopie'),
    CountryOption(code: 'FJ', name: 'Fidji'),
    CountryOption(code: 'FI', name: 'Finlande'),
    CountryOption(code: 'FR', name: 'France'),
    CountryOption(code: 'GA', name: 'Gabon'),
    CountryOption(code: 'GM', name: 'Gambie'),
    CountryOption(code: 'GE', name: 'Géorgie'),
    CountryOption(code: 'GH', name: 'Ghana'),
    CountryOption(code: 'GR', name: 'Grèce'),
    CountryOption(code: 'GD', name: 'Grenade'),
    CountryOption(code: 'GT', name: 'Guatemala'),
    CountryOption(code: 'GN', name: 'Guinée'),
    CountryOption(code: 'GQ', name: 'Guinée équatoriale'),
    CountryOption(code: 'GW', name: 'Guinée-Bissau'),
    CountryOption(code: 'GY', name: 'Guyana'),
    CountryOption(code: 'HT', name: 'Haïti'),
    CountryOption(code: 'HN', name: 'Honduras'),
    CountryOption(code: 'HU', name: 'Hongrie'),
    CountryOption(code: 'IN', name: 'Inde'),
    CountryOption(code: 'ID', name: 'Indonésie'),
    CountryOption(code: 'IQ', name: 'Irak'),
    CountryOption(code: 'IR', name: 'Iran'),
    CountryOption(code: 'IE', name: 'Irlande'),
    CountryOption(code: 'IS', name: 'Islande'),
    CountryOption(code: 'IL', name: 'Israël'),
    CountryOption(code: 'IT', name: 'Italie'),
    CountryOption(code: 'JM', name: 'Jamaïque'),
    CountryOption(code: 'JP', name: 'Japon'),
    CountryOption(code: 'JO', name: 'Jordanie'),
    CountryOption(code: 'KZ', name: 'Kazakhstan'),
    CountryOption(code: 'KE', name: 'Kenya'),
    CountryOption(code: 'KG', name: 'Kirghizistan'),
    CountryOption(code: 'KI', name: 'Kiribati'),
    CountryOption(code: 'KW', name: 'Koweït'),
    CountryOption(code: 'LA', name: 'Laos'),
    CountryOption(code: 'LS', name: 'Lesotho'),
    CountryOption(code: 'LV', name: 'Lettonie'),
    CountryOption(code: 'LB', name: 'Liban'),
    CountryOption(code: 'LR', name: 'Liberia'),
    CountryOption(code: 'LY', name: 'Libye'),
    CountryOption(code: 'LI', name: 'Liechtenstein'),
    CountryOption(code: 'LT', name: 'Lituanie'),
    CountryOption(code: 'LU', name: 'Luxembourg'),
    CountryOption(code: 'MK', name: 'Macédoine du Nord'),
    CountryOption(code: 'MG', name: 'Madagascar'),
    CountryOption(code: 'MY', name: 'Malaisie'),
    CountryOption(code: 'MW', name: 'Malawi'),
    CountryOption(code: 'MV', name: 'Maldives'),
    CountryOption(code: 'ML', name: 'Mali'),
    CountryOption(code: 'MT', name: 'Malte'),
    CountryOption(code: 'MA', name: 'Maroc'),
    CountryOption(code: 'MH', name: 'Îles Marshall'),
    CountryOption(code: 'MU', name: 'Maurice'),
    CountryOption(code: 'MR', name: 'Mauritanie'),
    CountryOption(code: 'MX', name: 'Mexique'),
    CountryOption(code: 'FM', name: 'Micronésie'),
    CountryOption(code: 'MD', name: 'Moldavie'),
    CountryOption(code: 'MC', name: 'Monaco'),
    CountryOption(code: 'MN', name: 'Mongolie'),
    CountryOption(code: 'ME', name: 'Monténégro'),
    CountryOption(code: 'MZ', name: 'Mozambique'),
    CountryOption(code: 'NA', name: 'Namibie'),
    CountryOption(code: 'NR', name: 'Nauru'),
    CountryOption(code: 'NP', name: 'Népal'),
    CountryOption(code: 'NI', name: 'Nicaragua'),
    CountryOption(code: 'NE', name: 'Niger'),
    CountryOption(code: 'NG', name: 'Nigeria'),
    CountryOption(code: 'NO', name: 'Norvège'),
    CountryOption(code: 'NZ', name: 'Nouvelle-Zélande'),
    CountryOption(code: 'OM', name: 'Oman'),
    CountryOption(code: 'UG', name: 'Ouganda'),
    CountryOption(code: 'UZ', name: 'Ouzbékistan'),
    CountryOption(code: 'PK', name: 'Pakistan'),
    CountryOption(code: 'PW', name: 'Palaos'),
    CountryOption(code: 'PS', name: 'Palestine'),
    CountryOption(code: 'PA', name: 'Panama'),
    CountryOption(code: 'PG', name: 'Papouasie-Nouvelle-Guinée'),
    CountryOption(code: 'PY', name: 'Paraguay'),
    CountryOption(code: 'NL', name: 'Pays-Bas'),
    CountryOption(code: 'PE', name: 'Pérou'),
    CountryOption(code: 'PH', name: 'Philippines'),
    CountryOption(code: 'PL', name: 'Pologne'),
    CountryOption(code: 'PT', name: 'Portugal'),
    CountryOption(code: 'QA', name: 'Qatar'),
    CountryOption(code: 'CF', name: 'République centrafricaine'),
    CountryOption(code: 'DO', name: 'République dominicaine'),
    CountryOption(code: 'CZ', name: 'Tchéquie'),
    CountryOption(code: 'RO', name: 'Roumanie'),
    CountryOption(code: 'GB', name: 'Royaume-Uni'),
    CountryOption(code: 'RU', name: 'Russie'),
    CountryOption(code: 'RW', name: 'Rwanda'),
    CountryOption(code: 'KN', name: 'Saint-Christophe-et-Niévès'),
    CountryOption(code: 'LC', name: 'Sainte-Lucie'),
    CountryOption(code: 'SM', name: 'Saint-Marin'),
    CountryOption(code: 'VC', name: 'Saint-Vincent-et-les-Grenadines'),
    CountryOption(code: 'SB', name: 'Îles Salomon'),
    CountryOption(code: 'SV', name: 'Salvador'),
    CountryOption(code: 'WS', name: 'Samoa'),
    CountryOption(code: 'ST', name: 'Sao Tomé-et-Principe'),
    CountryOption(code: 'SN', name: 'Sénégal'),
    CountryOption(code: 'RS', name: 'Serbie'),
    CountryOption(code: 'SC', name: 'Seychelles'),
    CountryOption(code: 'SL', name: 'Sierra Leone'),
    CountryOption(code: 'SG', name: 'Singapour'),
    CountryOption(code: 'SK', name: 'Slovaquie'),
    CountryOption(code: 'SI', name: 'Slovénie'),
    CountryOption(code: 'SO', name: 'Somalie'),
    CountryOption(code: 'SD', name: 'Soudan'),
    CountryOption(code: 'SS', name: 'Soudan du Sud'),
    CountryOption(code: 'LK', name: 'Sri Lanka'),
    CountryOption(code: 'SE', name: 'Suède'),
    CountryOption(code: 'CH', name: 'Suisse'),
    CountryOption(code: 'SR', name: 'Suriname'),
    CountryOption(code: 'SY', name: 'Syrie'),
    CountryOption(code: 'TJ', name: 'Tadjikistan'),
    CountryOption(code: 'TZ', name: 'Tanzanie'),
    CountryOption(code: 'TD', name: 'Tchad'),
    CountryOption(code: 'TH', name: 'Thaïlande'),
    CountryOption(code: 'TL', name: 'Timor oriental'),
    CountryOption(code: 'TG', name: 'Togo'),
    CountryOption(code: 'TO', name: 'Tonga'),
    CountryOption(code: 'TT', name: 'Trinité-et-Tobago'),
    CountryOption(code: 'TN', name: 'Tunisie'),
    CountryOption(code: 'TM', name: 'Turkménistan'),
    CountryOption(code: 'TR', name: 'Turquie'),
    CountryOption(code: 'TV', name: 'Tuvalu'),
    CountryOption(code: 'UA', name: 'Ukraine'),
    CountryOption(code: 'UY', name: 'Uruguay'),
    CountryOption(code: 'VU', name: 'Vanuatu'),
    CountryOption(code: 'VA', name: 'Vatican'),
    CountryOption(code: 'VE', name: 'Venezuela'),
    CountryOption(code: 'VN', name: 'Viêt Nam'),
    CountryOption(code: 'YE', name: 'Yémen'),
    CountryOption(code: 'ZM', name: 'Zambie'),
    CountryOption(code: 'ZW', name: 'Zimbabwe'),
  ];

  static CountryOption? findCountryByCode(String? code) {
    if (code == null || code.trim().isEmpty) return null;
    final upper = code.trim().toUpperCase();
    for (final c in countries) {
      if (c.code == upper) return c;
    }
    return null;
  }

  static List<CountryOption> searchCountries(String query) {
    final norm = normalizeSearchText(query);
    if (norm.isEmpty) return countries;
    return countries
        .where((c) => normalizeSearchText(c.name).contains(norm))
        .toList();
  }

  static GovernorateOption? findGovernorateById(String? id) {
    if (id == null || id.trim().isEmpty) return null;
    for (final g in tunisianGovernorates) {
      if (g.id == id.trim()) return g;
    }
    return null;
  }

  static GovernorateOption? findGovernorateByExactName(String input) {
    final norm = normalizeSearchText(input);
    if (norm.isEmpty) return null;
    for (final g in tunisianGovernorates) {
      if (normalizeSearchText(g.name) == norm) return g;
    }
    return null;
  }

  static List<GovernorateOption> searchGovernorates(String query) {
    final norm = normalizeSearchText(query);
    if (norm.isEmpty) return tunisianGovernorates;
    return tunisianGovernorates
        .where((g) => normalizeSearchText(g.name).contains(norm))
        .toList();
  }
}
