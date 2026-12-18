import 'package:flutter/material.dart';
import 'screens/bubble_level_screen.dart';
import 'screens/guide_detail_screen.dart';
import 'screens/guide_form_screen.dart';
import 'models/guide.dart';

/// Définition des routes propres au module Tutorial (Guides).
class TutorialRoutes {
  static const String detail = '/tutorial/detail';
  static const String form = '/tutorial/form';
  static const String bubbleLevel = '/tutorial/bubble-level';

  /// Map des routes déclarées par le module Tutorial.
  static final Map<String, WidgetBuilder> routes = {
    detail: (context) => GuideDetailScreen(
          guideId: ModalRoute.of(context)!.settings.arguments as int,
        ),
    form: (context) => GuideFormScreen(
          guide: ModalRoute.of(context)!.settings.arguments as Guide?,
        ),
    bubbleLevel: (context) => BubbleLevelScreen(
          guideTitle:
              ModalRoute.of(context)!.settings.arguments as String?,
        ),
  };
}
