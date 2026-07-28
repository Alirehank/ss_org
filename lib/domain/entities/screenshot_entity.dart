/// Pure domain entity — no framework dependencies.
class ScreenshotEntity {
  final int? id;
  final String imagePath;
  final String extractedText;
  final String category;
  final DateTime dateScanned;
  final String assetId;

  const ScreenshotEntity({
    this.id,
    required this.imagePath,
    required this.extractedText,
    required this.category,
    required this.dateScanned,
    required this.assetId,
  });

  ScreenshotEntity copyWith({
    int? id,
    String? imagePath,
    String? extractedText,
    String? category,
    DateTime? dateScanned,
    String? assetId,
  }) {
    return ScreenshotEntity(
      id: id ?? this.id,
      imagePath: imagePath ?? this.imagePath,
      extractedText: extractedText ?? this.extractedText,
      category: category ?? this.category,
      dateScanned: dateScanned ?? this.dateScanned,
      assetId: assetId ?? this.assetId,
    );
  }

  @override
  String toString() =>
      'ScreenshotEntity(id: $id, category: $category, path: $imagePath)';
}