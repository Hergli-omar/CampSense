/// Model representing a single step of a camping guide.
class GuideStep {
  final int? id;
  final int? guideId;
  final int position;
  final String title;
  final String content;

  const GuideStep({
    this.id,
    this.guideId,
    required this.position,
    required this.title,
    required this.content,
  });

  /// Converts GuideStep object to a Map for SQLite storage.
  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'guide_id': guideId,
      'position': position,
      'title': title,
      'content': content,
    };
    if (id != null) {
      map['id'] = id;
    }
    return map;
  }

  /// Creates a GuideStep object from a SQLite row map.
  factory GuideStep.fromMap(Map<String, dynamic> map) {
    return GuideStep(
      id: map['id'] as int?,
      guideId: map['guide_id'] as int?,
      position: map['position'] as int,
      title: map['title'] as String,
      content: map['content'] as String,
    );
  }

  /// Creates a copy of this GuideStep with optional field overrides.
  GuideStep copyWith({
    int? id,
    int? guideId,
    int? position,
    String? title,
    String? content,
  }) {
    return GuideStep(
      id: id ?? this.id,
      guideId: guideId ?? this.guideId,
      position: position ?? this.position,
      title: title ?? this.title,
      content: content ?? this.content,
    );
  }
}
