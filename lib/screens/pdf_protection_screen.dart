import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' as pdf;
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../models/detected_item.dart';

class PdfProtectionScreen extends StatefulWidget {
  final List<String> pageImagePaths;
  final List<DetectedItem> selectedItems;

  const PdfProtectionScreen({
    super.key,
    required this.pageImagePaths,
    required this.selectedItems,
  });

  @override
  State<PdfProtectionScreen> createState() => _PdfProtectionScreenState();
}

class _PdfProtectionScreenState extends State<PdfProtectionScreen> {
  int currentPage = 0;

  bool blurMode = false;
  bool isLoading = true;
  bool isSaving = false;

  List<ui.Size> pageSizes = [];
  List<List<ui.Rect>> protectionAreas = [];

  ui.Offset? drawingStart;
  ui.Rect? drawingRect;

  @override
  void initState() {
    super.initState();

    pageSizes = List.generate(
      widget.pageImagePaths.length,
      (_) => const ui.Size(1, 1),
    );

    protectionAreas = List.generate(
      widget.pageImagePaths.length,
      (_) => <ui.Rect>[],
    );

    loadPageSizes();
  }

  Future<void> loadPageSizes() async {
    try {
      for (int i = 0; i < widget.pageImagePaths.length; i++) {
        final bytes = await File(widget.pageImagePaths[i]).readAsBytes();

        final codec = await ui.instantiateImageCodec(bytes);
        final frame = await codec.getNextFrame();

        final image = frame.image;

        pageSizes[i] = ui.Size(
          image.width.toDouble(),
          image.height.toDouble(),
        );

        image.dispose();
        codec.dispose();
      }

      // Convert selected OCR bounding boxes into normalized areas.
      for (final item in widget.selectedItems) {
        final page = item.pageIndex ?? 0;
        final box = item.boundingBox;

        if (box == null || page < 0 || page >= pageSizes.length) {
          continue;
        }

        final size = pageSizes[page];

        // Add a small margin around the detected text.
        final expanded = box.inflate(6);

        final left = (expanded.left / size.width).clamp(0.0, 1.0);
        final top = (expanded.top / size.height).clamp(0.0, 1.0);
        final right = (expanded.right / size.width).clamp(0.0, 1.0);
        final bottom = (expanded.bottom / size.height).clamp(0.0, 1.0);

        if (right > left && bottom > top) {
          protectionAreas[page].add(
            ui.Rect.fromLTRB(left, top, right, bottom),
          );
        }
      }

      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          isLoading = false;
        });

        showMessage('Could not prepare PDF pages: $e');
      }
    }
  }

  ui.Offset normalizedPosition(
    ui.Offset position,
    double width,
    double height,
  ) {
    return ui.Offset(
      (position.dx / width).clamp(0.0, 1.0),
      (position.dy / height).clamp(0.0, 1.0),
    );
  }

  void startDrawing(DragStartDetails details, double width, double height) {
    final point = normalizedPosition(
      details.localPosition,
      width,
      height,
    );

    setState(() {
      drawingStart = point;
      drawingRect = ui.Rect.fromPoints(point, point);
    });
  }

  void updateDrawing(DragUpdateDetails details, double width, double height) {
    if (drawingStart == null) return;

    final point = normalizedPosition(
      details.localPosition,
      width,
      height,
    );

    setState(() {
      drawingRect = ui.Rect.fromPoints(drawingStart!, point);
    });
  }

  void finishDrawing() {
    if (drawingRect != null &&
        drawingRect!.width > 0.005 &&
        drawingRect!.height > 0.005) {
      protectionAreas[currentPage].add(drawingRect!);
    }

    setState(() {
      drawingStart = null;
      drawingRect = null;
    });
  }

  void undoArea() {
    if (protectionAreas[currentPage].isEmpty) return;

    setState(() {
      protectionAreas[currentPage].removeLast();
    });
  }

  void clearPageAreas() {
    setState(() {
      protectionAreas[currentPage].clear();
      drawingStart = null;
      drawingRect = null;
    });
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<Uint8List> createProtectedPage(int pageIndex) async {
    final bytes = await File(
      widget.pageImagePaths[pageIndex],
    ).readAsBytes();

    final codec = await ui.instantiateImageCodec(bytes);
    final frame = await codec.getNextFrame();
    final originalImage = frame.image;

    final width = originalImage.width.toDouble();
    final height = originalImage.height.toDouble();

    final recorder = ui.PictureRecorder();
    final canvas = ui.Canvas(recorder);

    final pageRect = ui.Rect.fromLTWH(0, 0, width, height);

    canvas.drawImageRect(
      originalImage,
      pageRect,
      pageRect,
      ui.Paint(),
    );

    for (final normalizedRect in protectionAreas[pageIndex]) {
      final rect = ui.Rect.fromLTRB(
        normalizedRect.left * width,
        normalizedRect.top * height,
        normalizedRect.right * width,
        normalizedRect.bottom * height,
      );

      if (blurMode) {
        // Blur only the protected rectangle.
        canvas.save();
        canvas.clipRect(rect);

        canvas.drawImage(
          originalImage,
          ui.Offset.zero,
          ui.Paint()
            ..filterQuality = ui.FilterQuality.high
            ..imageFilter = ui.ImageFilter.blur(
              sigmaX: 12,
              sigmaY: 12,
            ),
        );

        canvas.restore();
      } else {
        // Draw a solid black rectangle.
        canvas.drawRect(
          rect,
          ui.Paint()..color = const ui.Color(0xFF000000),
        );
      }
    }

    final picture = recorder.endRecording();
    final protectedImage = await picture.toImage(
      originalImage.width,
      originalImage.height,
    );

    final byteData = await protectedImage.toByteData(
      format: ui.ImageByteFormat.png,
    );

    if (byteData == null) {
      throw Exception('Could not create protected page image.');
    }

    final result = byteData.buffer.asUint8List();

    originalImage.dispose();
    protectedImage.dispose();
    picture.dispose();
    codec.dispose();

    return result;
  }

  Future<void> exportProtectedPdf() async {
    if (isSaving || isLoading) return;

    setState(() {
      isSaving = true;
    });

    try {
      final outputPdf = pw.Document();

      for (int i = 0; i < widget.pageImagePaths.length; i++) {
        if (!mounted) return;

        final protectedBytes = await createProtectedPage(i);

        final codec = await ui.instantiateImageCodec(protectedBytes);
        final frame = await codec.getNextFrame();

        final width = frame.image.width.toDouble();
        final height = frame.image.height.toDouble();

        frame.image.dispose();
        codec.dispose();

        outputPdf.addPage(
          pw.Page(
            pageFormat: pdf.PdfPageFormat(width, height),
            margin: pw.EdgeInsets.zero,
            build: (context) {
              return pw.Image(
                pw.MemoryImage(protectedBytes),
                fit: pw.BoxFit.fill,
              );
            },
          ),
        );
      }

      final directory = await getApplicationDocumentsDirectory();

      final outputFile = File(
        '${directory.path}/zerobug_protected_'
        '${DateTime.now().millisecondsSinceEpoch}.pdf',
      );

      await outputFile.writeAsBytes(
        await outputPdf.save(),
        flush: true,
      );

      if (!mounted) return;

      setState(() {
        isSaving = false;
      });

      showDialog(
        context: context,
        builder: (dialogContext) {
          return AlertDialog(
            title: const Row(
              children: [
                Icon(Icons.check_circle, color: Colors.green),
                SizedBox(width: 10),
                Expanded(child: Text('PDF Protected Successfully')),
              ],
            ),
            content: const Text(
              'Your new protected PDF has been created. '
              'Use the button below to share it or save it '
              'to another location.',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(dialogContext);
                },
                child: const Text('Close'),
              ),
              ElevatedButton.icon(
                onPressed: () async {
                  await Share.shareXFiles(
                    [XFile(outputFile.path)],
                    text: 'Protected PDF created with ZeroBug',
                  );
                },
                icon: const Icon(Icons.share),
                label: const Text('Share / Save PDF'),
              ),
            ],
          );
        },
      );
    } catch (e) {
      if (mounted) {
        setState(() {
          isSaving = false;
        });

        showMessage('Could not export PDF: $e');
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.pageImagePaths.isEmpty) {
      return Scaffold(
        appBar: AppBar(title: const Text('PDF Protection')),
        body: const Center(
          child: Text('No PDF pages are available.'),
        ),
      );
    }

    final pageSize = pageSizes[currentPage];

    return Scaffold(
      appBar: AppBar(
        title: const Text('Protect PDF'),
        backgroundColor: Colors.blue.shade700,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      const Text(
                        'Page:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: DropdownButton<int>(
                          value: currentPage,
                          isExpanded: true,
                          items: List.generate(
                            widget.pageImagePaths.length,
                            (index) => DropdownMenuItem(
                              value: index,
                              child: Text('Page ${index + 1}'),
                            ),
                          ),
                          onChanged: (value) {
                            if (value == null) return;

                            setState(() {
                              currentPage = value;
                              drawingStart = null;
                              drawingRect = null;
                            });
                          },
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  child: Row(
                    children: [
                      const Text(
                        'Protection:',
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ChoiceChip(
                        label: const Text('Black Cover'),
                        selected: !blurMode,
                        onSelected: (_) {
                          setState(() {
                            blurMode = false;
                          });
                        },
                      ),
                      const SizedBox(width: 8),
                      ChoiceChip(
                        label: const Text('Blur'),
                        selected: blurMode,
                        onSelected: (_) {
                          setState(() {
                            blurMode = true;
                          });
                        },
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    '${protectionAreas[currentPage].length} protection areas on this page. '
                    'Drag on the page to add another area.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.grey.shade700,
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    child: Center(
                      child: LayoutBuilder(
                        builder: (context, constraints) {
                          final width = constraints.maxWidth;
                          final aspectRatio = pageSize.width / pageSize.height;
                          final height = width / aspectRatio;

                          return SizedBox(
                            width: width,
                            height: height,
                            child: GestureDetector(
                              onPanStart: (details) {
                                startDrawing(
                                  details,
                                  width,
                                  height,
                                );
                              },
                              onPanUpdate: (details) {
                                updateDrawing(
                                  details,
                                  width,
                                  height,
                                );
                              },
                              onPanEnd: (_) {
                                finishDrawing();
                              },
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  Image.file(
                                    File(widget.pageImagePaths[currentPage]),
                                    fit: BoxFit.fill,
                                  ),
                                  CustomPaint(
                                    painter: ProtectionPainter(
                                      areas: protectionAreas[currentPage],
                                      drawingRect: drawingRect,
                                      blurMode: blurMode,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(12),
                  child: Row(
                    children: [
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: undoArea,
                          icon: const Icon(Icons.undo),
                          label: const Text('Undo'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          onPressed: clearPageAreas,
                          icon: const Icon(Icons.delete_outline),
                          label: const Text('Clear Page'),
                        ),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 16),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: isSaving ? null : exportProtectedPdf,
                      icon: isSaving
                          ? const SizedBox(
                              width: 18,
                              height: 18,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(Icons.picture_as_pdf),
                      label: Text(
                        isSaving
                            ? 'Creating Protected PDF...'
                            : 'Save Protected PDF',
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue.shade700,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}

class ProtectionPainter extends CustomPainter {
  final List<ui.Rect> areas;
  final ui.Rect? drawingRect;
  final bool blurMode;

  ProtectionPainter({
    required this.areas,
    required this.drawingRect,
    required this.blurMode,
  });

  @override
  void paint(ui.Canvas canvas, ui.Size size) {
    final fillPaint = ui.Paint()
      ..color =
          blurMode ? const ui.Color(0x8842A5F5) : const ui.Color(0xCC000000);

    final borderPaint = ui.Paint()
      ..color = blurMode ? Colors.blue : Colors.red
      ..style = ui.PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final area in areas) {
      final rect = ui.Rect.fromLTRB(
        area.left * size.width,
        area.top * size.height,
        area.right * size.width,
        area.bottom * size.height,
      );

      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, borderPaint);
    }

    if (drawingRect != null) {
      final rect = ui.Rect.fromLTRB(
        drawingRect!.left * size.width,
        drawingRect!.top * size.height,
        drawingRect!.right * size.width,
        drawingRect!.bottom * size.height,
      );

      canvas.drawRect(rect, fillPaint);
      canvas.drawRect(rect, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ProtectionPainter oldDelegate) {
    return oldDelegate.areas != areas ||
        oldDelegate.drawingRect != drawingRect ||
        oldDelegate.blurMode != blurMode;
  }
}
