import '../repositories/screenshot_repository.dart';

/// Move a screenshot to a different category.
class MoveScreenshotUseCase {
  final ScreenshotRepository _repository;
  const MoveScreenshotUseCase(this._repository);

  Future<void> call(int id, String newCategory) =>
      _repository.updateCategory(id, newCategory);
}