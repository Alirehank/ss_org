import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

/// Wraps ML Kit to extract text from an image file.
class OcrDatasource {
  final TextRecognizer _recognizer = TextRecognizer(
    script: TextRecognitionScript.latin,
  );

  Future<String> extractText(String imagePath) async {
    try {
      final input = InputImage.fromFilePath(imagePath);
      final result = await _recognizer.processImage(input);
      return result.text;
    } catch (_) {
      return '';
    }
  }

  void dispose() => _recognizer.close();
}