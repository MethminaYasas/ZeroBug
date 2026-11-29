import 'dart:io';

import 'package:flutter/material.dart';

import '../models/detected_item.dart';
import 'pdf_protection_screen.dart';

class PdfReviewScreen extends StatefulWidget {
  final String pdfPath;
  final List<String> pageImagePaths;
  final List<DetectedItem> items;

  const PdfReviewScreen({
    super.key,
    required this.pdfPath,
    required this.pageImagePaths,
    required this.items,
  });

  @override
  State<PdfReviewScreen> createState() => _PdfReviewScreenState();
}

class _PdfReviewScreenState extends State<PdfReviewScreen> {
  int selectedCount = 0;

  @override
  void initState() {
    super.initState();
    selectedCount = widget.items.where((item) => item.isSelected).length;
  }

  void updateSelection(int index, bool selected) {
    setState(() {
      widget.items[index].isSelected = selected;
      selectedCount = widget.items.where((item) => item.isSelected).length;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Review PDF'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(16),
            color: Colors.blue.shade50,
            child: Column(
              children: [
                Text(
                  '$selectedCount of ${widget.items.length} items selected',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
                  ),
                ),
                const SizedBox(height: 5),
                const Text(
                  'Select the information you want ZeroBug to protect.',
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          if (widget.pageImagePaths.isNotEmpty)
            Padding(
              padding: const EdgeInsets.all(12),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.file(
                  File(widget.pageImagePaths.first),
                  height: 150,
                  width: double.infinity,
                  fit: BoxFit.contain,
                ),
              ),
            ),
          Expanded(
            child: widget.items.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'No detected information to select.\n'
                        'You can still add protection areas manually.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    itemCount: widget.items.length,
                    itemBuilder: (context, index) {
                      final item = widget.items[index];

                      return CheckboxListTile(
                        value: item.isSelected,
                        onChanged: (value) {
                          updateSelection(index, value ?? false);
                        },
                        secondary: const Icon(
                          Icons.security,
                          color: Colors.blue,
                        ),
                        title: Text(
                          item.category,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        subtitle: Text(
                          'Page ${(item.pageIndex ?? 0) + 1}\n'
                          '${item.explanation}',
                        ),
                        controlAffinity: ListTileControlAffinity.trailing,
                      );
                    },
                  ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: widget.pageImagePaths.isEmpty
                    ? null
                    : () {
                        final selectedItems = widget.items
                            .where((item) => item.isSelected)
                            .toList();

                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => PdfProtectionScreen(
                              pageImagePaths: widget.pageImagePaths,
                              selectedItems: selectedItems,
                            ),
                          ),
                        );
                      },
                icon: const Icon(Icons.brush),
                label: const Text('Continue to Protection'),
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
