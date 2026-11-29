
import 'package:flutter/material.dart';

import '../services/scan_results_store.dart';

import 'quick_scan_screen.dart';
import 'image_selection_screen.dart';
import 'pdf_selection_screen.dart' as pdf;
import 'text_scan_screen.dart';
import 'history_screen.dart';
import 'settings_screen.dart';
import 'category_info_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Future<void> _openPage(Widget page) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => page,
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  IconData _activityIcon(String source) {
    switch (source) {
      case 'Image Scan':
        return Icons.image_outlined;
      case 'PDF Scan':
        return Icons.picture_as_pdf_outlined;
      case 'Text Scan':
        return Icons.text_snippet_outlined;
      default:
        return Icons.document_scanner_outlined;
    }
  }

  Color _activityColor(String source) {
    switch (source) {
      case 'Image Scan':
        return Colors.blue;
      case 'PDF Scan':
        return Colors.red;
      case 'Text Scan':
        return Colors.green;
      default:
        return const Color(0xFF176B87);
    }
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year}  $hour:$minute';
  }

  Widget _recentActivitySection() {
    final recentScans = ScanResultsStore.instance.recentScans;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Recent Activity',
          style: TextStyle(
            fontSize: 21,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),

        if (recentScans.isEmpty)
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(25),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Column(
              children: [
                Icon(
                  Icons.history,
                  size: 40,
                  color: Colors.grey,
                ),
                SizedBox(height: 10),
                Text(
                  'No recent activity',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 5),
                Text(
                  'Your recent scans will appear here.',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        else
          ...recentScans.map((scan) {
            final color = _activityColor(scan.source);

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: Colors.black12),
              ),
              child: Row(
                children: [
                  Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: color.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      _activityIcon(scan.source),
                      color: color,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 13),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          scan.source,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '${scan.detectedCount} sensitive item(s) detected',
                          style: const TextStyle(
                            fontSize: 12,
                            color: Colors.black54,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _formatDate(scan.scannedAt),
                          style: const TextStyle(
                            fontSize: 11,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    scan.detectedCount == 0
                        ? Icons.check_circle_outline
                        : Icons.warning_amber_rounded,
                    color: scan.detectedCount == 0
                        ? Colors.green
                        : Colors.orange,
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.white,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(9),
              decoration: BoxDecoration(
                color: const Color.fromARGB(0, 255, 255, 255),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Image.asset(
                'assets/icon/app_icon.png',
                width: 32,
                height: 32,
                fit: BoxFit.contain,
              ),
            ),
            const SizedBox(width: 10),
            const Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Zer🐞Bug',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Your Personal Data Protector',
                  style: TextStyle(
                    fontSize: 11,
                    color: Colors.grey,
                  ),
                ),
              ],
            ),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () {
              _openPage(const SettingsScreen());
            },
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 10),
              const Text(
                'Hello!',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF172B4D),
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Keep your personal information safe.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 25),

              // WELCOME BANNER
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(22),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [
                      Color(0xFF176B87),
                      Color(0xFF064663),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.security_rounded,
                      color: Colors.white,
                      size: 40,
                    ),
                    SizedBox(height: 15),
                    Text(
                      'Protect Before You Share',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Scan images, PDFs and text to find '
                      'sensitive personal information before sharing.',
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 14,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              // START PROTECTING
              const Text(
                'Start Protecting',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 15),

              // QUICK SCAN
              _actionCard(
                context,
                icon: Icons.camera_alt_rounded,
                title: 'Quick Scan',
                description:
                    'Open your camera and scan a photo instantly.',
                color: const Color(0xFFE0F2F1),
                iconColor: const Color(0xFF008577),
                onTap: () {
                  _openPage(const QuickScanScreen());
                },
              ),

              const SizedBox(height: 14),

              // SELECT IMAGE
              _actionCard(
                context,
                icon: Icons.image_rounded,
                title: 'Select an Image',
                description: 'Choose a photo or screenshot to scan.',
                color: const Color(0xFFE3F2FD),
                iconColor: Colors.blue,
                onTap: () {
                  _openPage(ImageSelectionScreen());
                },
              ),

              const SizedBox(height: 14),

              // PDF SCAN
              _actionCard(
                context,
                icon: Icons.picture_as_pdf_rounded,
                title: 'Scan a PDF',
                description:
                    'Scan all PDF pages and find sensitive information.',
                color: const Color(0xFFFFEBEE),
                iconColor: Colors.red,
                onTap: () {
                  _openPage(const pdf.PdfSelectionScreen());
                },
              ),

              const SizedBox(height: 14),

              // TEXT SCAN
              _actionCard(
                context,
                icon: Icons.text_snippet_rounded,
                title: 'Paste Text to Scan',
                description:
                    'Type or paste text to detect sensitive information.',
                color: const Color(0xFFE8F5E9),
                iconColor: Colors.green,
                onTap: () {
                  _openPage(const TextScanScreen());
                },
              ),

              const SizedBox(height: 30),

              // PROTECTION CATEGORIES
              const Text(
                'What ZeroBug Protects',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Tap a category to learn more and view matching scan results.',
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.black54,
                ),
              ),
              const SizedBox(height: 15),

              Row(
                children: [
                  Expanded(
                    child: _protectionItem(
                      context,
                      ProtectionCategory.nic,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _protectionItem(
                      context,
                      ProtectionCategory.bank,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 10),

              Row(
                children: [
                  Expanded(
                    child: _protectionItem(
                      context,
                      ProtectionCategory.passwords,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _protectionItem(
                      context,
                      ProtectionCategory.addresses,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 30),

              // RECENT ACTIVITY
              _recentActivitySection(),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 0,
        selectedItemColor: const Color(0xFF176B87),
        unselectedItemColor: Colors.grey,
        type: BottomNavigationBarType.fixed,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.history),
            label: 'History',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
        onTap: (index) {
          if (index == 1) {
            _openPage(const HistoryScreen());
          }

          if (index == 2) {
            _openPage(const SettingsScreen());
          }
        },
      ),
    );
  }

  // ACTION CARD
  Widget _actionCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String description,
    required Color color,
    required Color iconColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.black12),
        ),
        child: Row(
          children: [
            Container(
              height: 55,
              width: 55,
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(
                icon,
                color: iconColor,
                size: 29,
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    description,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.arrow_forward_ios, size: 17),
          ],
        ),
      ),
    );
  }

  // PROTECTION CATEGORY CARD
  Widget _protectionItem(
    BuildContext context,
    ProtectionCategory category,
  ) {
    return InkWell(
      onTap: () {
        _openPage(
          CategoryInfoScreen(
            category: category,
          ),
        );
      },
      borderRadius: BorderRadius.circular(14),
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: Colors.black12),
        ),
        child: Column(
          children: [
            Icon(
              category.icon,
              size: 29,
              color: category.color,
            ),
            const SizedBox(height: 8),
            Text(
              category.title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 5),
            Icon(
              Icons.arrow_forward,
              size: 15,
              color: category.color,
            ),
          ],
        ),
      ),
    );
  }
}
