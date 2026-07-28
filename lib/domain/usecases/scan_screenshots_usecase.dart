import '../repositories/screenshot_repository.dart';

/// Orchestrates the full gallery-scan + OCR + categorise pipeline.
class ScanScreenshotsUseCase {
  final ScreenshotRepository _repository;
  const ScanScreenshotsUseCase(this._repository);

  Future<void> call({
    required void Function(int current, int total) onProgress,
    required void Function(String status) onStatus,
  }) {
    return _repository.scanAndProcess(
      onProgress: onProgress,
      onStatus: onStatus,
    );
  }
}