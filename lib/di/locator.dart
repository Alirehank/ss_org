import '../data/datasources/gallery_datasource.dart';
import '../data/datasources/local_database.dart';
import '../data/datasources/ocr_datasource.dart';
import '../data/repositories/screenshot_repository_impl.dart';
import '../domain/usecases/delete_screenshot_usecase.dart';
import '../domain/usecases/get_category_counts_usecase.dart';
import '../domain/usecases/get_screenshots_by_category_usecase.dart';
import '../domain/usecases/move_screenshot_usecase.dart';
import '../domain/usecases/scan_screenshots_usecase.dart';

/// Poor-man's service-locator.
/// Call [Locator.setup] once at app start, then access
/// use-cases via [Locator.instance].
class Locator {
  Locator._();
  static final Locator instance = Locator._();

  // ── Use-cases (public) ──
  late final ScanScreenshotsUseCase scanScreenshots;
  late final GetCategoryCountsUseCase getCategoryCounts;
  late final GetScreenshotsByCategoryUseCase getScreenshotsByCategory;
  late final DeleteScreenshotUseCase deleteScreenshot;
  late final MoveScreenshotUseCase moveScreenshot;

  // ── Datasources (private, for disposal) ──
  late final OcrDatasource _ocr;

  /// Wire up all dependencies (synchronous — DB is lazy-initialised).
  void setup() {
    final localDb = LocalDatabase();
    final gallery = GalleryDatasource();
    _ocr = OcrDatasource();

    final repository = ScreenshotRepositoryImpl(
      localDb: localDb,
      gallery: gallery,
      ocr: _ocr,
    );

    scanScreenshots = ScanScreenshotsUseCase(repository);
    getCategoryCounts = GetCategoryCountsUseCase(repository);
    getScreenshotsByCategory = GetScreenshotsByCategoryUseCase(repository);
    deleteScreenshot = DeleteScreenshotUseCase(repository);
    moveScreenshot = MoveScreenshotUseCase(repository);
  }

  void dispose() => _ocr.dispose();
}