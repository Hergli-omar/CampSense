import 'package:flutter/material.dart';
import '../user_strings.dart';

/// Offline definition of an emergency telephone service.
class EmergencyServiceNumber {
  final String id;
  final String label;
  final String phone;
  final IconData icon;
  final bool visibleByDefault;

  const EmergencyServiceNumber({
    required this.id,
    required this.label,
    required this.phone,
    required this.icon,
    this.visibleByDefault = false,
  });
}

/// Single offline source of truth for Tunisian emergency numbers.
/// To add a new service, append an [EmergencyServiceNumber] entry to [services]
/// and add its localized label in `UserStrings`.
class EmergencyNumbers {
  EmergencyNumbers._();

  static const List<EmergencyServiceNumber> services = [
    EmergencyServiceNumber(
      id: 'samu',
      label: UserStrings.emergencySamuLabel,
      phone: '190',
      icon: Icons.local_hospital_outlined,
      visibleByDefault: true,
    ),
    EmergencyServiceNumber(
      id: 'police',
      label: UserStrings.emergencyPoliceLabel,
      phone: '197',
      icon: Icons.local_police_outlined,
    ),
    EmergencyServiceNumber(
      id: 'national_guard',
      label: UserStrings.emergencyNationalGuardLabel,
      phone: '193',
      icon: Icons.shield_outlined,
    ),
    EmergencyServiceNumber(
      id: 'civil_protection',
      label: UserStrings.emergencyCivilProtectionLabel,
      phone: '198',
      icon: Icons.local_fire_department_outlined,
    ),
    EmergencyServiceNumber(
      id: 'maritime_guard',
      label: UserStrings.emergencyMaritimeGuardLabel,
      phone: '194',
      icon: Icons.directions_boat_outlined,
    ),
  ];

  static List<EmergencyServiceNumber> get defaultVisible =>
      services.where((s) => s.visibleByDefault).toList(growable: false);

  static List<EmergencyServiceNumber> get expandable =>
      services.where((s) => !s.visibleByDefault).toList(growable: false);
}
