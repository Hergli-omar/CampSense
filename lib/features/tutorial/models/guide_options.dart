/// String keys stored in the database for guide categories.
///
/// Values are in English, matching the convention used by the User module
/// for roles (e.g. 'camper', 'organizer'). French labels live in
/// [TutorialStrings].
class GuideCategory {
  static const String installation = 'installation';
  static const String safety = 'safety';
  static const String equipment = 'equipment';

  static const List<String> values = [installation, safety, equipment];
}

/// String keys stored in the database for guide difficulty levels.
class GuideDifficulty {
  static const String beginner = 'beginner';
  static const String intermediate = 'intermediate';
  static const String advanced = 'advanced';

  static const List<String> values = [beginner, intermediate, advanced];
}

/// String keys stored in the database for tools linked to a guide.
///
/// [linked_tool] is null when the guide has no tool.
class GuideTool {
  static const String bubbleLevel = 'bubble_level';

  static const List<String> values = [bubbleLevel];
}
