import 'package:flutter/material.dart';
import 'screens/guide_detail_screen.dart';

/// Définition des routes propres au module Tutorial (Guides).
class TutorialRoutes {
  static const String detail = '/tutorial/detail';

  /// Map des routes déclarées par le module Tutorial.
  static final Map<String, WidgetBuilder> routes = {
    detail: (context) => GuideDetailScreen(
          guideId: ModalRoute.of(context)!.settings.arguments as int,
        ),
  };
}
