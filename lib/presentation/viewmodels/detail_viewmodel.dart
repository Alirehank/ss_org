import 'package:flutter/foundation.dart';
import '../../domain/entities/screenshot_entity.dart';
import '../../domain/usecases/delete_screenshot_usecase.dart';
import '../../domain/usecases/move_screenshot_usecase.dart';

class DetailViewModel extends ChangeNotifier {
  final DeleteScreenshotUseCase _delete;
  final MoveScreenshotUseCase _move;

  DetailViewModel({
    required List<ScreenshotEntity> screenshots,
    required int initialIndex,
    required DeleteScreenshotUseCase delete,
    required MoveScreenshotUseCase move,
  })  : _screenshots = List.from(screenshots),
        _currentIndex = initialIndex,
        _delete = delete,
        _move = move;

  // ── State ──
  final List<ScreenshotEntity> _screenshots;
  int _currentIndex;
  bool _isProcessing = false;

  // ── Getters ──
  List<ScreenshotEntity> get screenshots => _screenshots;
  int get currentIndex => _currentIndex;
  int get totalCount => _screenshots.length;
  bool get isProcessing => _isProcessing;
  bool get isEmpty => _screenshots.isEmpty;

  ScreenshotEntity get currentScreenshot => _screenshots[_currentIndex];

  String get pageLabel => '${_currentIndex + 1} / $totalCount';

  void onPageChanged(int index) {
    if (index == _currentIndex) return;
    _currentIndex = index;
    notifyListeners();
  }

  Future<bool> deleteScreenshot() async {
    final id = currentScreenshot.id;
    if (id == null) return false;

    _isProcessing = true;
    notifyListeners();

    try {
      await _delete(id);
      _screenshots.removeAt(_currentIndex);

      if (_screenshots.isNotEmpty) {
        if (_currentIndex >= _screenshots.length) {
          _currentIndex = _screenshots.length - 1;
        }
      }

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }

  Future<bool> moveToCategory(String newCategory) async {
    final id = currentScreenshot.id;
    if (id == null) return false;

    _isProcessing = true;
    notifyListeners();

    try {
      await _move(id, newCategory);
      _screenshots[_currentIndex] =
          currentScreenshot.copyWith(category: newCategory);

      _isProcessing = false;
      notifyListeners();
      return true;
    } catch (_) {
      _isProcessing = false;
      notifyListeners();
      return false;
    }
  }
}