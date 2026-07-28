import '../../core/enums/screenshot_category.dart';
import '../../domain/entities/screenshot_entity.dart';
import '../../domain/repositories/screenshot_repository.dart';
import '../datasources/gallery_datasource.dart';
import '../datasources/local_database.dart';
import '../datasources/ocr_datasource.dart';
import '../models/screenshot_model.dart';

class ScreenshotRepositoryImpl implements ScreenshotRepository {
  final LocalDatabase _localDb;
  final GalleryDatasource _gallery;
  final OcrDatasource _ocr;

  ScreenshotRepositoryImpl({
    required LocalDatabase localDb,
    required GalleryDatasource gallery,
    required OcrDatasource ocr,
  })  : _localDb = localDb,
        _gallery = gallery,
        _ocr = ocr;

  @override
  Future<void> scanAndProcess({
    required void Function(int current, int total) onProgress,
    required void Function(String status) onStatus,
  }) async {
    onStatus('Finding images…');

    // ← Uses the FIXED method that scans all albums
    final assets = await _gallery.fetchAllImages();
    final total = assets.length;

    if (total == 0) {
      onStatus('No images found on device.');
      return;
    }

    onStatus('Found $total images. Checking for new ones…');
    int processed = 0;
    int newCount = 0;
    int skipped = 0;

    for (final asset in assets) {
      // Skip already-scanned images (avoids repeated OCR)
      final exists = await _localDb.existsByAssetId(asset.id);
      if (exists) {
        skipped++;
        processed++;
        onProgress(processed, total);
        continue;
      }

      // Get the actual file from the gallery
      final file = await asset.file;
      if (file == null) {
        processed++;
        onProgress(processed, total);
        continue;
      }

      // Run OCR
      onStatus('Processing ${processed + 1} of $total…');
      final text = await _ocr.extractText(file.path);

      // Categorize based on extracted text
      final category = ScreenshotCategory.categorize(text);

      // Save to database
      final model = ScreenshotModel(
        imagePath: file.path,
        extractedText: text,
        category: category.displayName,
        dateScanned: DateTime.now().toIso8601String(),
        assetId: asset.id,
      );

      await _localDb.insert(model);
      newCount++;
      processed++;
      onProgress(processed, total);
    }

    onStatus(
      newCount > 0
          ? '✓ Added $newCount new screenshots ($skipped already existed)'
          : '✓ All screenshots up to date',
    );
  }

  @override
  Future<List<ScreenshotEntity>> getScreenshotsByCategory(
      String category) async {
    final models = await _localDb.queryByCategory(category);
    return models.map((m) => m.toEntity()).toList();
  }

  @override
  Future<Map<String, int>> getCategoryCounts() => _localDb.categoryCounts();

  @override
  Future<void> deleteScreenshot(int id) => _localDb.deleteById(id);

  @override
  Future<void> updateCategory(int id, String newCategory) =>
      _localDb.updateCategory(id, newCategory);
}