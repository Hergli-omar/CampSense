import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'app.dart';
import 'features/user/data/sqlite_user_repository.dart';
import 'features/transport/data/sqlite_transport_repository.dart';
import 'features/transport/services/transport_seeder.dart';
import 'features/user/services/admin_seeder.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Instantiate data layer and idempotently seed the unique Administrator
  // as well as initial demo users in debug mode.
  final userRepository = SqliteUserRepository();
  await AdminSeeder.seedAll(userRepository);

  // Trajets de démonstration (module Transport), conduits par Noé Bernard.
  final transportRepository = SqliteTransportRepository();
  if (kDebugMode) {
    final noe = await userRepository.getUserByEmail('noe.bernard@example.com');
    if (noe?.id != null) {
      await TransportSeeder.seedIfEmpty(
        transportRepository,
        driverId: noe!.id!,
        driverName: noe.fullName,
      );
    }
  }

  runApp(CampSenseApp(
    userRepository: userRepository,
    transportRepository: transportRepository,
  ));
}
