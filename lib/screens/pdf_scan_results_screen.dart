import 'dart:io';

import 'package:flutter/material.dart';

import '../models/detected_item.dart';
import '../services/scan_results_store.dart';
import 'pdf_review_screen.dart';

class PdfScanResultsScreen extends StatelessWidget {
  final String pdfPath;
  final List<String> pageImagePaths;
  final List<DetectedItem> items;

  PdfScanResultsScreen({
    super.key,
    required this.pdfPath,
    required this.pageImagePaths,
    required this.items,
  }) {
    // Save the latest PDF scan results.
    ScanResultsStore.instance.recordScan(
      items,
      source: 'PDF Scan',
    );
  }

  String maskValue(String value) {
    if (value.length <= 4) {
      return '*' * value.length;
    }

    return '${value.substring(0, 2)}'
        '${'*' * (value.length - 4)}'
        '${value.substring(value.length - 2)}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Scan Results'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(18),
            color: Colors.blue.shade50,
            child: Column(
              children: [
                const Icon(
                  Icons.verified_user,
                  color: Colors.blue,
                  size: 45,
                ),
                const SizedBox(height: 10),
                const Text(
                  'PDF Scan Completed',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text('${pageImagePaths.length} pages scanned'),
                const SizedBox(height: 5),
                Text(
                  '${items.length} sensitive items detected',
                  style: TextStyle(
                    color: items.isEmpty
                        ? Colors.green.shade700
                        : Colors.red.shade700,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          if (pageImagePaths.isNotEmpty) ...[
            const Padding(
              padding: EdgeInsets.all(12),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  'First page preview',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(pageImagePaths.first),
                  height: 140,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          ],
          const Padding(
            padding: EdgeInsets.all(12),
            child: Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Detected Information',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          Expanded(
            child: items.isEmpty
                ? const Center(
                    child: Text(
                      'No sensitive information detected.',
                      style: TextStyle(fontSize: 16),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return Card(
                        child: ListTile(
                          leading: const Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.red,
                          ),
                          title: Text(
                            item.category,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            'Value: ${maskValue(item.value)}\n'
                            'Page: ${(item.pageIndex ?? 0) + 1}\n'
                            '${item.explanation}',
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PdfReviewScreen(
                        pdfPath: pdfPath,
                        pageImagePaths: pageImagePaths,
                        items: items,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.arrow_forward),
                label: const Text('Review & Protect PDF'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue.shade700,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 15),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
