import '../models/guide.dart';

/// Permissions for the Tutorial (Guides) module.
///
/// Only the owner of a user-created guide can modify or delete it.
/// Official guides (userId == null) can never be modified or deleted.
class TutorialPermissions {
  TutorialPermissions._();

  /// Whether [currentUserId] is allowed to modify [guide].
  ///
  /// Returns true only if the guide belongs to the user
  /// (guide.userId != null && guide.userId == currentUserId).
  static bool canModify(Guide guide, int? currentUserId) {
    if (currentUserId == null) return false;
    if (guide.userId == null) return false;
    return guide.userId == currentUserId;
  }
}
