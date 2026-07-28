import '../../domain/entities/screenshot_entity.dart';

/// Data-layer model that maps between the SQLite row
/// and the domain [ScreenshotEntity].
class ScreenshotModel {
  final int? id;
  final String imagePath;
  final String extractedText;
  final String category;
  final String dateScanned; // ISO-8601 string for DB storage
  final String assetId;

  const ScreenshotModel({
    this.id,
    required this.imagePath,
    required this.extractedText,
    required this.category,
    required this.dateScanned,
    required this.assetId,
  });

  // ── SQLite mapping ──

  Map<String, dynamic> toMap() {
    final map = <String, dynamic>{
      'imagePath': imagePath,
      'extractedText': extractedText,
      'category': category,
      'dateScanned': dateScanned,
      'assetId': assetId,
    };
    if (id != null) map['id'] = id; // let DB auto-increment on insert
    return map;
  }

  factory ScreenshotModel.fromMap(Map<String, dynamic> map) {
    return ScreenshotModel(
      id: map['id'] as int?,
      imagePath: map['imagePath'] as String,
      extractedText: map['extractedText'] as String,
      category: map['category'] as String,
      dateScanned: map['dateScanned'] as String,
      assetId: map['assetId'] as String,
    );
  }

  // ── Entity conversion ──

  ScreenshotEntity toEntity() {
    return ScreenshotEntity(
      id: id,
      imagePath: imagePath,
      extractedText: extractedText,
      category: category,
      dateScanned: DateTime.parse(dateScanned),
      assetId: assetId,
    );
  }

  factory ScreenshotModel.fromEntity(ScreenshotEntity entity) {
    return ScreenshotModel(
      id: entity.id,
      imagePath: entity.imagePath,
      extractedText: entity.extractedText,
      category: entity.category,
      dateScanned: entity.dateScanned.toIso8601String(),
      assetId: entity.assetId,
    );
  }
}