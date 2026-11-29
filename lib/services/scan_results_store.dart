import '../models/detected_item.dart';

class ScanActivity {
  final String source;
  final int detectedCount;
  final DateTime scannedAt;

  ScanActivity({
    required this.source,
    required this.detectedCount,
    required this.scannedAt,
  });
}

class ScanResultsStore {
  ScanResultsStore._();

  static final ScanResultsStore instance = ScanResultsStore._();

  // Latest scan details, used by the category results screens.
  List<DetectedItem> _items = [];
  String _source = '';
  DateTime? _scannedAt;

  // Recent scan history.
  final List<ScanActivity> _recentScans = [];

  List<DetectedItem> get items => List.unmodifiable(_items);

  String get source => _source;

  DateTime? get scannedAt => _scannedAt;

  List<ScanActivity> get recentScans => List.unmodifiable(_recentScans);

  void recordScan(
    List<DetectedItem> items, {
    required String source,
  }) {
    final now = DateTime.now();

    // Update the latest scan.
    _items = List<DetectedItem>.from(items);
    _source = source;
    _scannedAt = now;

    // Add this scan to recent activity.
    _recentScans.insert(
      0,
      ScanActivity(
        source: source,
        detectedCount: items.length,
        scannedAt: now,
      ),
    );

    // Keep only the latest 10 scans.
    if (_recentScans.length > 10) {
      _recentScans.removeRange(10, _recentScans.length);
    }
  }
}
