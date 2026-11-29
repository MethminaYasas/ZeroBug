import 'package:flutter/material.dart';

import '../models/detected_item.dart';
import '../services/scan_results_store.dart';
import 'review_screen.dart';

class ScanResultsScreen extends StatelessWidget {
  final List<DetectedItem> items;
  final String imagePath;

  ScanResultsScreen({
    super.key,
    required this.items,
    required this.imagePath,
  }) {
    // Save the latest image scan results.
    ScanResultsStore.instance.recordScan(
      items,
      source: 'Image Scan',
    );
  }

  String maskValue(String value) {
    if (value.length <= 4) {
      return '••••';
    }

    final visibleStart = value.substring(0, 2);
    final visibleEnd = value.substring(value.length - 2);

    return '$visibleStart${'•' * (value.length - 4)}$visibleEnd';
  }

  IconData getIcon(String category) {
    final lower = category.toLowerCase();

    if (lower.contains('nic')) return Icons.badge_outlined;
    if (lower.contains('bank')) return Icons.account_balance;
    if (lower.contains('phone')) return Icons.phone;
    if (lower.contains('email')) return Icons.email_outlined;
    if (lower.contains('otp')) return Icons.lock_clock;
    if (lower.contains('password')) return Icons.lock_outline;
    if (lower.contains('address')) return Icons.home_outlined;
    if (lower.contains('card')) return Icons.credit_card;

    return Icons.warning_amber_rounded;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: const Text('Scan Results'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172554),
        elevation: 0,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                const Icon(
                  Icons.shield_outlined,
                  size: 65,
                  color: Color(0xFF2563EB),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Scan Completed',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 25,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF172554),
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${items.length} possible sensitive item(s) detected',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    fontSize: 16,
                    color: Colors.black54,
                  ),
                ),
                const SizedBox(height: 24),
                if (items.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.check_circle_outline,
                          color: Colors.green,
                          size: 45,
                        ),
                        SizedBox(height: 12),
                        Text(
                          'No possible sensitive information was detected.',
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 16),
                        ),
                      ],
                    ),
                  ),
                ...items.map(
                  (item) => Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    color: Colors.white,
                    elevation: 1,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      contentPadding: const EdgeInsets.all(14),
                      leading: CircleAvatar(
                        backgroundColor: Colors.red.shade50,
                        child: Icon(
                          getIcon(item.category),
                          color: Colors.red.shade700,
                        ),
                      ),
                      title: Text(
                        item.category,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(
                          maskValue(item.value),
                          style: const TextStyle(
                            fontSize: 15,
                            color: Colors.red,
                            letterSpacing: 1,
                          ),
                        ),
                      ),
                      trailing: const Icon(
                        Icons.warning_amber_rounded,
                        color: Colors.orange,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Please review the detected information. Some results may need manual verification.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.black54,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            color: Colors.white,
            child: SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton(
                onPressed: items.isEmpty
                    ? null
                    : () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ReviewScreen(
                              items: items,
                              imagePath: imagePath,
                            ),
                          ),
                        );
                      },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  disabledBackgroundColor: Colors.grey.shade300,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Review Detected Information',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
