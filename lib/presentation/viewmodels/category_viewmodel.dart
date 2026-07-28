import 'package:flutter/foundation.dart';
import '../../domain/entities/screenshot_entity.dart';
import '../../domain/usecases/get_screenshots_by_category_usecase.dart';

class CategoryViewModel extends ChangeNotifier {
  final GetScreenshotsByCategoryUseCase _getByCategory;
  final String category;

  CategoryViewModel({
    required GetScreenshotsByCategoryUseCase getByCategory,
    required this.category,
  }) : _getByCategory = getByCategory;

  List<ScreenshotEntity> _screenshots = [];
  bool _isLoading = false;

  List<ScreenshotEntity> get screenshots => _screenshots;
  bool get isLoading => _isLoading;

  Future<void> loadScreenshots() async {
    _isLoading = true;
    notifyListeners();

    _screenshots = await _getByCategory(category);

    _isLoading = false;
    notifyListeners();
  }

  /// Pull-to-refresh reloads from database
  Future<void> refresh() async {
    _screenshots = await _getByCategory(category);
    notifyListeners();
  }
}