import 'dart:io';

import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdfx/pdfx.dart';

import '../models/detected_item.dart';
import '../services/ocr_service.dart';
import '../services/detection_service.dart';
import 'pdf_scan_results_screen.dart';

class PdfSelectionScreen extends StatefulWidget {
  const PdfSelectionScreen({super.key});

  @override
  State<PdfSelectionScreen> createState() => _PdfSelectionScreenState();
}

class _PdfSelectionScreenState extends State<PdfSelectionScreen> {
  String? selectedPdfPath;
  String? selectedPdfName;

  bool isScanning = false;
  int currentPage = 0;
  int totalPages = 0;

  final OcrService ocrService = OcrService();
  final DetectionService detectionService = DetectionService();

  Future<void> selectPdf() async {
    try {
      final result = await FilePicker.platform.pickFiles(
        type: FileType.custom,
        allowedExtensions: ['pdf'],
        withData: false,
      );

      if (result == null || result.files.isEmpty) return;

      final file = result.files.first;

      if (file.path == null) {
        showMessage('Could not access the selected PDF.');
        return;
      }

      setState(() {
        selectedPdfPath = file.path;
        selectedPdfName = file.name;
      });
    } catch (e) {
      showMessage('Unable to select PDF: $e');
    }
  }

  Future<void> scanPdf() async {
    if (selectedPdfPath == null || isScanning) return;

    setState(() {
      isScanning = true;
      currentPage = 0;
      totalPages = 0;
    });

    PdfDocument? document;

    try {
      document = await PdfDocument.openFile(selectedPdfPath!);

      final pageCount = document.pagesCount;

      if (pageCount == 0) {
        throw Exception('This PDF does not contain any pages.');
      }

      setState(() {
        totalPages = pageCount;
      });

      final temporaryDirectory = await getTemporaryDirectory();

      final scanDirectory = Directory(
        '${temporaryDirectory.path}/zerobug_pdf_${DateTime.now().millisecondsSinceEpoch}',
      );

      await scanDirectory.create(recursive: true);

      final List<String> pageImagePaths = [];
      final List<DetectedItem> allDetectedItems = [];

      // Process pages one at a time to reduce memory usage.
      for (int pageNumber = 1; pageNumber <= pageCount; pageNumber++) {
        if (!mounted) return;

        setState(() {
          currentPage = pageNumber;
        });

        final page = await document.getPage(pageNumber);

        try {
          final renderedPage = await page.render(
            width: page.width * 1.5,
            height: page.height * 1.5,
            format: PdfPageImageFormat.png,
            backgroundColor: '#FFFFFF',
          );

          if (renderedPage == null) {
            throw Exception('Could not render page $pageNumber.');
          }

          final imagePath = '${scanDirectory.path}/page_$pageNumber.png';

          final imageFile = File(imagePath);

          await imageFile.writeAsBytes(renderedPage.bytes);

          pageImagePaths.add(imagePath);

          // Run the existing OCR service on this rendered page.
          final lines = await ocrService.recognizeText(imagePath);

          // Run the existing sensitive-data detection service.
          final detectedItems = detectionService.detectSensitiveData(lines);

          // Add the PDF page index to every detected item.
          for (final item in detectedItems) {
            allDetectedItems.add(
              DetectedItem(
                category: item.category,
                value: item.value,
                explanation: item.explanation,
                boundingBox: item.boundingBox,
                pageIndex: pageNumber - 1,
                isSelected: item.isSelected,
              ),
            );
          }
        } finally {
          await page.close();
        }
      }

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => PdfScanResultsScreen(
            pdfPath: selectedPdfPath!,
            pageImagePaths: pageImagePaths,
            items: allDetectedItems,
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        showMessage('PDF scanning failed: $e');
      }
    } finally {
      if (document != null) {
        await document.close();
      }

      if (mounted) {
        setState(() {
          isScanning = false;
        });
      }
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('PDF Protection'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SizedBox(height: 25),
            Icon(
              Icons.picture_as_pdf,
              size: 90,
              color: Colors.red.shade600,
            ),
            const SizedBox(height: 20),
            const Text(
              'Scan a PDF Document',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 23,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'ZeroBug will scan every page and identify sensitive information such as NIC numbers, phone numbers, email addresses and bank details.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 15,
                color: Colors.grey.shade700,
              ),
            ),
            const SizedBox(height: 35),
            OutlinedButton.icon(
              onPressed: isScanning ? null : selectPdf,
              icon: const Icon(Icons.upload_file),
              label: const Text('Choose PDF File'),
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 16),
              ),
            ),
            if (selectedPdfName != null) ...[
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(15),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.picture_as_pdf,
                        color: Colors.red,
                        size: 35,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          selectedPdfName!,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                      Icon(
                        Icons.check_circle,
                        color: Colors.green.shade600,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const Spacer(),
            if (isScanning) ...[
              LinearProgressIndicator(
                value: totalPages == 0 ? null : currentPage / totalPages,
              ),
              const SizedBox(height: 12),
              Text(
                totalPages == 0
                    ? 'Opening PDF...'
                    : 'Scanning page $currentPage of $totalPages',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 20),
            ],
            ElevatedButton.icon(
              onPressed: selectedPdfPath == null || isScanning ? null : scanPdf,
              icon: const Icon(Icons.security),
              label: Text(
                isScanning ? 'Scanning...' : 'Scan PDF',
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.blue.shade700,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 17),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
