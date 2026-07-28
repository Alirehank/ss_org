import '../repositories/screenshot_repository.dart';

/// Returns { categoryName : screenshotCount }.
class GetCategoryCountsUseCase {
  final ScreenshotRepository _repository;
  const GetCategoryCountsUseCase(this._repository);

  Future<Map<String, int>> call() => _repository.getCategoryCounts();
}