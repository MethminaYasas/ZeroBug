import 'dart:ui';

import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';

class OcrLine {
  final String text;
  final Rect boundingBox;

  OcrLine({
    required this.text,
    required this.boundingBox,
  });
}

class OcrService {
  Future<List<OcrLine>> recognizeText(String imagePath) async {
    final inputImage = InputImage.fromFilePath(imagePath);

    final textRecognizer = TextRecognizer(
      script: TextRecognitionScript.latin,
    );

    try {
      final RecognizedText recognizedText =
          await textRecognizer.processImage(inputImage);

      final List<OcrLine> lines = [];

      for (final block in recognizedText.blocks) {
        for (final line in block.lines) {
          lines.add(
            OcrLine(
              text: line.text,
              boundingBox: line.boundingBox,
            ),
          );
        }
      }

      return lines;
    } finally {
      await textRecognizer.close();
    }
  }
}
