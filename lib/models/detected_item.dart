import 'dart:ui';

class DetectedItem {
  final String category;
  final String value;
  final String explanation;

  // Position of detected text.
  final Rect? boundingBox;

  // PDF page number (zero-based).
  // Null for ordinary image scans.
  final int? pageIndex;

  bool isSelected;

  DetectedItem({
    required this.category,
    required this.value,
    required this.explanation,
    this.boundingBox,
    this.pageIndex,
    this.isSelected = true,
  });
}
