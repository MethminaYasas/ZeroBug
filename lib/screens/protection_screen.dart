import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:path_provider/path_provider.dart';

import '../models/detected_item.dart';
import 'preview_screen.dart';

class ProtectionArea {
  // Coordinates are stored as fractions of the image size (0 to 1).
  final Rect rect;
  final bool isBlur;

  ProtectionArea({
    required this.rect,
    required this.isBlur,
  });

  ProtectionArea copyWith({bool? isBlur}) {
    return ProtectionArea(
      rect: rect,
      isBlur: isBlur ?? this.isBlur,
    );
  }
}

class ProtectionScreen extends StatefulWidget {
  final List<DetectedItem> items;
  final String imagePath;

  const ProtectionScreen({
    super.key,
    required this.items,
    required this.imagePath,
  });

  @override
  State<ProtectionScreen> createState() => _ProtectionScreenState();
}

class _ProtectionScreenState extends State<ProtectionScreen> {
  final GlobalKey _imageKey = GlobalKey();

  String selectedMethod = 'Cover';

  final List<ProtectionArea> areas = [];

  Rect? currentRect;
  Offset? dragStart;

  double? imageAspectRatio;
  int imageWidth = 0;
  int imageHeight = 0;

  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    loadImageSize();
  }

  Future<void> loadImageSize() async {
    try {
      final bytes = await File(widget.imagePath).readAsBytes();
      final codec = await ui.instantiateImageCodec(bytes);
      final frame = await codec.getNextFrame();

      final width = frame.image.width;
      final height = frame.image.height;

      frame.image.dispose();
      codec.dispose();

      if (!mounted) return;

      final automaticAreas = <ProtectionArea>[];

      for (final item in widget.items) {
        final box = item.boundingBox;

        if (box == null) continue;

        // Convert original image coordinates into 0-to-1 coordinates.
        final left = (box.left / width - 0.01).clamp(0.0, 1.0).toDouble();
        final top = (box.top / height - 0.01).clamp(0.0, 1.0).toDouble();
        final right = (box.right / width + 0.01).clamp(0.0, 1.0).toDouble();
        final bottom = (box.bottom / height + 0.01).clamp(0.0, 1.0).toDouble();

        if (right <= left || bottom <= top) continue;

        automaticAreas.add(
          ProtectionArea(
            rect: Rect.fromLTRB(left, top, right, bottom),
            isBlur: selectedMethod == 'Blur',
          ),
        );
      }

      setState(() {
        imageWidth = width;
        imageHeight = height;
        imageAspectRatio = width / height;
        areas.addAll(automaticAreas);
      });
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not load the selected image.'),
        ),
      );
    }
  }

  Rect scaleRect(Rect rect, Size size) {
    return Rect.fromLTRB(
      rect.left * size.width,
      rect.top * size.height,
      rect.right * size.width,
      rect.bottom * size.height,
    );
  }

  Rect makeRect(Offset first, Offset second) {
    return Rect.fromLTRB(
      first.dx < second.dx ? first.dx : second.dx,
      first.dy < second.dy ? first.dy : second.dy,
      first.dx > second.dx ? first.dx : second.dx,
      first.dy > second.dy ? first.dy : second.dy,
    );
  }

  Offset normalizePosition(Offset position, Size size) {
    return Offset(
      (position.dx / size.width).clamp(0.0, 1.0).toDouble(),
      (position.dy / size.height).clamp(0.0, 1.0).toDouble(),
    );
  }

  void finishDrawing() {
    if (currentRect != null &&
        currentRect!.width > 0.005 &&
        currentRect!.height > 0.005) {
      setState(() {
        areas.add(
          ProtectionArea(
            rect: currentRect!,
            isBlur: selectedMethod == 'Blur',
          ),
        );

        currentRect = null;
        dragStart = null;
      });
    } else {
      setState(() {
        currentRect = null;
        dragStart = null;
      });
    }
  }

  void changeProtectionMethod(String method) {
    setState(() {
      selectedMethod = method;

      // Apply the selected method to all automatic and manual areas.
      for (int i = 0; i < areas.length; i++) {
        areas[i] = areas[i].copyWith(
          isBlur: method == 'Blur',
        );
      }
    });
  }

  Widget buildBlurArea(Rect rect, Size size) {
    return Positioned.fromRect(
      rect: scaleRect(rect, size),
      child: ClipRect(
        child: BackdropFilter(
          filter: ui.ImageFilter.blur(
            sigmaX: 9,
            sigmaY: 9,
          ),
          child: Container(
            color: Colors.transparent,
          ),
        ),
      ),
    );
  }

  Future<void> saveProtectedImage() async {
    if (areas.isEmpty || isSaving) return;

    setState(() {
      isSaving = true;
    });

    try {
      final boundary =
          _imageKey.currentContext!.findRenderObject() as RenderRepaintBoundary;

      // Export at the original image width, not just screen resolution.
      final pixelRatio = imageWidth / boundary.size.width;

      final image = await boundary.toImage(
        pixelRatio: pixelRatio,
      );

      final byteData = await image.toByteData(
        format: ui.ImageByteFormat.png,
      );

      image.dispose();

      if (byteData == null) {
        throw Exception('Could not create the protected image.');
      }

      final pngBytes = byteData.buffer.asUint8List();

      final directory = await getApplicationDocumentsDirectory();

      final fileName =
          'zerobug_protected_${DateTime.now().millisecondsSinceEpoch}.png';

      final outputFile = File('${directory.path}/$fileName');

      await outputFile.writeAsBytes(pngBytes);

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => PreviewScreen(
            imagePath: outputFile.path,
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not save image: $error'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Protect Image'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172554),
        elevation: 0,
      ),
      body: imageAspectRatio == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 15, 16, 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Review protection areas',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF172554),
                        ),
                      ),
                      const SizedBox(height: 6),
                      const Text(
                        'ZeroBug has automatically marked detected information. You can also draw additional areas.',
                        style: TextStyle(
                          fontSize: 14,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Black Cover'),
                              selected: selectedMethod == 'Cover',
                              onSelected: (selected) {
                                if (selected) {
                                  changeProtectionMethod('Cover');
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChoiceChip(
                              label: const Text('Blur'),
                              selected: selectedMethod == 'Blur',
                              onSelected: (selected) {
                                if (selected) {
                                  changeProtectionMethod('Blur');
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 5),
                      Text(
                        '${areas.length} protection area(s) detected or added',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(12),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final size = Size(
                          constraints.maxWidth,
                          constraints.maxWidth / imageAspectRatio!,
                        );

                        return RepaintBoundary(
                          key: _imageKey,
                          child: SizedBox(
                            width: size.width,
                            height: size.height,
                            child: Stack(
                              fit: StackFit.expand,
                              children: [
                                Image.file(
                                  File(widget.imagePath),
                                  fit: BoxFit.fill,
                                ),
                                ...areas.where((area) => area.isBlur).map(
                                      (area) => buildBlurArea(
                                        area.rect,
                                        size,
                                      ),
                                    ),
                                if (currentRect != null &&
                                    selectedMethod == 'Blur')
                                  buildBlurArea(currentRect!, size),
                                Positioned.fill(
                                  child: GestureDetector(
                                    behavior: HitTestBehavior.opaque,
                                    onPanStart: (details) {
                                      final position = normalizePosition(
                                        details.localPosition,
                                        size,
                                      );

                                      setState(() {
                                        dragStart = position;
                                        currentRect = Rect.fromPoints(
                                          position,
                                          position,
                                        );
                                      });
                                    },
                                    onPanUpdate: (details) {
                                      if (dragStart == null) return;

                                      final position = normalizePosition(
                                        details.localPosition,
                                        size,
                                      );

                                      setState(() {
                                        currentRect = makeRect(
                                          dragStart!,
                                          position,
                                        );
                                      });
                                    },
                                    onPanEnd: (_) {
                                      finishDrawing();
                                    },
                                    child: CustomPaint(
                                      painter: ProtectionPainter(
                                        areas: areas,
                                        currentRect: currentRect,
                                        currentIsBlur: selectedMethod == 'Blur',
                                      ),
                                    ),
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
                Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: areas.isEmpty
                                  ? null
                                  : () {
                                      setState(() {
                                        areas.removeLast();
                                      });
                                    },
                              icon: const Icon(Icons.undo),
                              label: const Text('Undo'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: areas.isEmpty
                                  ? null
                                  : () {
                                      setState(() {
                                        areas.clear();
                                        currentRect = null;
                                        dragStart = null;
                                      });
                                    },
                              icon: const Icon(Icons.delete_outline),
                              label: const Text('Clear All'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        height: 52,
                        child: ElevatedButton(
                          onPressed: areas.isEmpty || isSaving
                              ? null
                              : saveProtectedImage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFF2563EB),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: isSaving
                              ? const CircularProgressIndicator(
                                  color: Colors.white,
                                )
                              : const Text(
                                  'Create Protected Preview',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}

class ProtectionPainter extends CustomPainter {
  final List<ProtectionArea> areas;
  final Rect? currentRect;
  final bool currentIsBlur;

  ProtectionPainter({
    required this.areas,
    required this.currentRect,
    required this.currentIsBlur,
  });

  Rect scaleRect(Rect rect, Size size) {
    return Rect.fromLTRB(
      rect.left * size.width,
      rect.top * size.height,
      rect.right * size.width,
      rect.bottom * size.height,
    );
  }

  @override
  void paint(Canvas canvas, Size size) {
    final coverPaint = Paint()
      ..color = Colors.black
      ..style = PaintingStyle.fill;

    final borderPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;

    for (final area in areas) {
      final scaledRect = scaleRect(area.rect, size);

      if (!area.isBlur) {
        canvas.drawRect(scaledRect, coverPaint);
      }

      canvas.drawRect(scaledRect, borderPaint);
    }

    if (currentRect != null) {
      final scaledRect = scaleRect(currentRect!, size);

      if (!currentIsBlur) {
        canvas.drawRect(scaledRect, coverPaint);
      }

      canvas.drawRect(scaledRect, borderPaint);
    }
  }

  @override
  bool shouldRepaint(covariant ProtectionPainter oldDelegate) {
    return true;
  }
}
