import 'guide_step.dart';

/// Model representing a camping guide with its steps.
///
/// [userId] is null for official guides shipped with the app.
/// [steps] and [stepCount] are not part of the SQLite map (steps are stored
/// in the `guides_etapes` table; [stepCount] is filled by list queries).
class Guide {
  final int? id;
  final int? userId; // null = official guide shipped with the app
  final String authorName;
  final String title;
  final String category;
  final String difficulty;
  final int durationMinutes;
  final String? linkedTool;
  final String createdAt; // ISO 8601
  final String updatedAt; // ISO 8601
  final List<GuideStep> steps;
  final int stepCount;

  const Guide({
    this.id,
    this.userId,
    required this.authorName,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.durationMinutes,
    this.linkedTool,
    required this.createdAt,
    required this.updatedAt,
    this.steps = const [],
    this.stepCount = 0,
  });

  /// Converts Guide object to a Map for SQLite storage.
  /// steps and stepCount are NOT included in the map.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'author_name': authorName,
      'title': title,
      'category': category,
      'difficulty': difficulty,
      'duration_minutes': durationMinutes,
      'linked_tool': linkedTool,
      'created_at': createdAt,
      'updated_at': updatedAt,
    };
    if (id != null) {
      map['id'] = id;
    }
    if (userId != null) {
      map['user_id'] = userId;
    }
    return map;
  }

  /// Creates a Guide object from a SQLite row map.
  ///
  /// Reads an optional [step_count] column when present (list queries).
  factory Guide.fromMap(Map<String, dynamic> map, {List<GuideStep> steps = const []}) {
    return Guide(
      id: map['id'] as int?,
      userId: map['user_id'] as int?,
      authorName: map['author_name'] as String,
      title: map['title'] as String,
      category: map['category'] as String,
      difficulty: map['difficulty'] as String,
      durationMinutes: map['duration_minutes'] as int,
      linkedTool: map['linked_tool'] as String?,
      createdAt: map['created_at'] as String,
      updatedAt: map['updated_at'] as String,
      steps: steps,
      stepCount: (map['step_count'] as int?) ?? 0,
    );
  }

  /// Creates a copy of this Guide with optional field overrides.
  Guide copyWith({
    int? id,
    int? userId,
    String? authorName,
    String? title,
    String? category,
    String? difficulty,
    int? durationMinutes,
    String? linkedTool,
    String? createdAt,
    String? updatedAt,
    List<GuideStep>? steps,
    int? stepCount,
  }) {
    return Guide(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      authorName: authorName ?? this.authorName,
      title: title ?? this.title,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      linkedTool: linkedTool ?? this.linkedTool,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      steps: steps ?? this.steps,
      stepCount: stepCount ?? this.stepCount,
    );
  }
}
