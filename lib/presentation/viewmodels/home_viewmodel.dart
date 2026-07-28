import 'package:flutter/foundation.dart';
import '../../core/enums/screenshot_category.dart';
import '../../domain/usecases/get_category_counts_usecase.dart';
import '../../domain/usecases/scan_screenshots_usecase.dart';

class HomeViewModel extends ChangeNotifier {
  final GetCategoryCountsUseCase _getCounts;
  final ScanScreenshotsUseCase _scan;

  HomeViewModel({
    required GetCategoryCountsUseCase getCounts,
    required ScanScreenshotsUseCase scan,
  })  : _getCounts = getCounts,
        _scan = scan;

  // ── State ──
  Map<String, int> _categoryCounts = {};
  bool _isScanning = false;
  double _progress = 0.0;
  String _status = '';
  bool _isLoaded = false;
  DateTime? _lastScanTime;

  // ── Getters ──
  Map<String, int> get categoryCounts => _categoryCounts;
  bool get isScanning => _isScanning;
  double get progress => _progress;
  String get status => _status;
  bool get isLoaded => _isLoaded;
  DateTime? get lastScanTime => _lastScanTime;

  int get totalCount =>
      _categoryCounts.values.fold<int>(0, (a, b) => a + b);

  int countFor(ScreenshotCategory cat) =>
      _categoryCounts[cat.displayName] ?? 0;

  // ── Called once when app opens ──
  Future<void> initialize() async {
    await loadCounts();
    // Auto-scan on app launch
    await scanScreenshots();
  }

  // ── Load counts from database ──
  Future<void> loadCounts() async {
    _categoryCounts = await _getCounts();
    _isLoaded = true;
    notifyListeners();
  }

  // ── Pull-to-refresh / FAB scan ──
  Future<void> scanScreenshots() async {
    if (_isScanning) return;
    _isScanning = true;
    _progress = 0;
    _status = 'Starting scan…';
    notifyListeners();

    try {
      await _scan(
        onProgress: (current, total) {
          _progress = total > 0 ? current / total : 0;
          notifyListeners();
        },
        onStatus: (s) {
          _status = s;
          notifyListeners();
        },
      );
      _lastScanTime = DateTime.now();
    } catch (e) {
      _status = 'Error: $e';
    }

    _isScanning = false;
    await loadCounts();
  }

  // ── Convenience for pull-to-refresh ──
  Future<void> refresh() async {
    await scanScreenshots();
  }
}