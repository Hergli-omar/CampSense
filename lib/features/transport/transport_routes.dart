import 'package:flutter/material.dart';

import 'models/trip.dart';
import 'screens/trip_detail_screen.dart';
import 'screens/trip_form_screen.dart';
import 'screens/trip_tracking_screen.dart';

/// Routes du module Transport (Trajets).
class TransportRoutes {
  TransportRoutes._();

  static const String detail = '/transport/detail';
  static const String form = '/transport/form';
  static const String tracking = '/transport/tracking';

  static final Map<String, WidgetBuilder> routes = {
    detail: (context) => TripDetailScreen(
          tripId: ModalRoute.of(context)!.settings.arguments as int,
        ),
    form: (context) => TripFormScreen(
          trip: ModalRoute.of(context)!.settings.arguments as Trip?,
        ),
    tracking: (context) => TripTrackingScreen(
          tripId: ModalRoute.of(context)!.settings.arguments as int,
        ),
  };
}
