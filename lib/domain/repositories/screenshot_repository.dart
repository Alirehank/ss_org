import '../entities/screenshot_entity.dart';

/// Contract for screenshot data operations.
/// The data layer provides the concrete implementation.
abstract class ScreenshotRepository {
  /// Scan device gallery, OCR each new screenshot, categorise & persist.
  Future<void> scanAndProcess({
    required void Function(int current, int total) onProgress,
    required void Function(String status) onStatus,
  });

  /// Return screenshots belonging to [category] (display-name string).
  Future<List<ScreenshotEntity>> getScreenshotsByCategory(String category);

  /// Return a map of { categoryDisplayName : count }.
  Future<Map<String, int>> getCategoryCounts();

  /// Remove a persisted screenshot by [id].
  Future<void> deleteScreenshot(int id);

  /// Change the category of screenshot [id] to [newCategory].
  Future<void> updateCategory(int id, String newCategory);
}