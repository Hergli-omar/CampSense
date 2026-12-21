import '../models/guide.dart';

/// Abstract contract for guide data operations.
///
/// Completely decouples data persistence from UI and state management.
abstract class TutorialRepository {
  /// Fetches guides matching optional [query] (title), [category] and [userId].
  ///
  /// Returns guides WITHOUT steps but with [stepCount] (computed via a
  /// subquery COUNT), ordered by created_at DESC.
  Future<List<Guide>> getGuides({
    String? query,
    String? category,
    int? userId,
  });

  /// Fetches a single guide by its primary ID, WITH steps ordered by position.
  Future<Guide?> getGuideById(int id);

  /// Creates a guide and its steps in ONE transaction.
  /// Returns the guide with its id set.
  Future<Guide> createGuide(Guide guide);

  /// Updates a guide row, deletes its old steps, re-inserts the new ones.
  /// All in ONE transaction. Returns the number of rows affected.
  Future<int> updateGuide(Guide guide);

  /// Deletes a guide. Its steps are removed by ON DELETE CASCADE.
  Future<int> deleteGuide(int id);
}
