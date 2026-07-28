import '../repositories/screenshot_repository.dart';

/// Delete a screenshot record from the local store.
class DeleteScreenshotUseCase {
  final ScreenshotRepository _repository;
  const DeleteScreenshotUseCase(this._repository);

  Future<void> call(int id) => _repository.deleteScreenshot(id);
}