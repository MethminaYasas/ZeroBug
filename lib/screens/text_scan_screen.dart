import 'dart:ui' show Rect;

import 'package:flutter/material.dart';

import '../models/detected_item.dart';
import '../services/ocr_service.dart';
import '../services/detection_service.dart';
import '../services/scan_results_store.dart';

class TextScanScreen extends StatefulWidget {
  const TextScanScreen({super.key});

  @override
  State<TextScanScreen> createState() => _TextScanScreenState();
}

class _TextScanScreenState extends State<TextScanScreen> {
  final TextEditingController _textController = TextEditingController();

  bool _isScanning = false;

  void _scanText() {
    final String inputText = _textController.text.trim();

    if (inputText.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter or paste some text first.'),
        ),
      );
      return;
    }

    setState(() {
      _isScanning = true;
    });

    try {
      // Convert pasted text into OCR lines.
      final List<OcrLine> lines = inputText
          .split(RegExp(r'[\r\n]+'))
          .where((line) => line.trim().isNotEmpty)
          .map(
            (line) => OcrLine(
              text: line.trim(),
              boundingBox: Rect.zero,
            ),
          )
          .toList();

      // Use existing ZeroBug detection engine.
      final List<DetectedItem> detectedItems =
          DetectionService().detectSensitiveData(lines);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => TextScanResultsScreen(
            items: detectedItems,
          ),
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Scan failed: $e'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isScanning = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Scan'),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.text_snippet_outlined,
                size: 55,
                color: Colors.blue,
              ),
              const SizedBox(height: 16),
              const Text(
                'Scan Your Text',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Paste or type your text below. '
                'ZeroBug will check it for sensitive information.',
                style: TextStyle(
                  fontSize: 15,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 22),
              TextField(
                controller: _textController,
                maxLines: 12,
                minLines: 8,
                keyboardType: TextInputType.multiline,
                decoration: InputDecoration(
                  hintText: 'Paste or type your text here...',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  filled: true,
                  contentPadding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () {
                    _textController.clear();
                  },
                  icon: const Icon(Icons.delete_outline),
                  label: const Text('Clear Text'),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: _isScanning ? null : _scanText,
                  icon: _isScanning
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                          ),
                        )
                      : const Icon(Icons.document_scanner),
                  label: Text(
                    _isScanning ? 'Scanning...' : 'Scan Text',
                    style: const TextStyle(fontSize: 16),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// TEXT SCAN RESULTS SCREEN

class TextScanResultsScreen extends StatelessWidget {
  final List<DetectedItem> items;

  TextScanResultsScreen({
    super.key,
    required this.items,
  }) {
    // Save the latest text scan results.
    ScanResultsStore.instance.recordScan(
      items,
      source: 'Text Scan',
    );
  }

  String _maskValue(String value) {
    if (value.length <= 4) {
      return '*' * value.length;
    }

    return '${'*' * (value.length - 4)}'
        '${value.substring(value.length - 4)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Text Scan Results'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${items.length} sensitive item(s) detected',
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            if (items.isEmpty)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.verified_user,
                        size: 65,
                        color: Colors.green,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No sensitive information found!',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: ListView.builder(
                  itemCount: items.length,
                  itemBuilder: (context, index) {
                    final item = items[index];

                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(
                            Icons.warning_amber,
                          ),
                        ),
                        title: Text(
                          item.category,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 5),
                            Text(_maskValue(item.value)),
                            const SizedBox(height: 4),
                            Text(item.explanation),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: const Text('Back to Text Scan'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
