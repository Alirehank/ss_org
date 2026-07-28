import '../entities/screenshot_entity.dart';
import '../repositories/screenshot_repository.dart';

/// Fetch all screenshots that belong to a given category.
class GetScreenshotsByCategoryUseCase {
  final ScreenshotRepository _repository;
  const GetScreenshotsByCategoryUseCase(this._repository);

  Future<List<ScreenshotEntity>> call(String category) =>
      _repository.getScreenshotsByCategory(category);
}