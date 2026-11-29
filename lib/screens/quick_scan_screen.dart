import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../services/ocr_service.dart';
import '../services/detection_service.dart';
import 'scan_results_screen.dart';

class QuickScanScreen extends StatefulWidget {
  const QuickScanScreen({super.key});

  @override
  State<QuickScanScreen> createState() => _QuickScanScreenState();
}

class _QuickScanScreenState extends State<QuickScanScreen> {
  bool _isScanning = false;
  String _status = 'Opening camera...';
  String? _error;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _captureAndScan();
    });
  }

  Future<void> _captureAndScan() async {
    if (_isScanning) return;

    setState(() {
      _isScanning = true;
      _error = null;
      _status = 'Opening camera...';
    });

    try {
      final ImagePicker picker = ImagePicker();

      // Open the phone camera.
      final XFile? photo = await picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 95,
      );

      if (!mounted) return;

      // User cancelled the camera.
      if (photo == null) {
        Navigator.pop(context);
        return;
      }

      setState(() {
        _status = 'Reading text from your photo...';
      });

      // Recognize text using the existing OCR service.
      final ocrService = OcrService();
      final recognizedLines = await ocrService.recognizeText(photo.path);

      if (!mounted) return;

      setState(() {
        _status = 'Checking for sensitive information...';
      });

      // Detect sensitive information.
      final detectionService = DetectionService();
      final results = detectionService.detectSensitiveData(recognizedLines);

      if (!mounted) return;

      // Open the existing image scan results screen.
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => ScanResultsScreen(
            items: results,
            imagePath: photo.path,
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _isScanning = false;
        _error = 'Quick Scan failed: $e';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Quick Scan'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172554),
        elevation: 0,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                height: 115,
                width: 115,
                decoration: BoxDecoration(
                  color: const Color(0xFFE3F2FD),
                  borderRadius: BorderRadius.circular(30),
                ),
                child: const Icon(
                  Icons.camera_alt_rounded,
                  size: 65,
                  color: Color(0xFF176B87),
                ),
              ),
              const SizedBox(height: 28),
              const Text(
                'ZeroBug Quick Scan',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 25,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172554),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _error ?? _status,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: Colors.black54,
                  height: 1.5,
                ),
              ),
              const SizedBox(height: 25),
              if (_isScanning)
                const CircularProgressIndicator(
                  color: Color(0xFF176B87),
                ),
              if (_error != null) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton.icon(
                    onPressed: _captureAndScan,
                    icon: const Icon(Icons.refresh),
                    label: const Text('Try Again'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF176B87),
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 15),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
