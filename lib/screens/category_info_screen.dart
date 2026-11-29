import 'package:flutter/material.dart';

import '../models/detected_item.dart';
import '../services/scan_results_store.dart';

import 'image_selection_screen.dart';
import 'pdf_selection_screen.dart' as pdf;
import 'text_scan_screen.dart';

class ProtectionCategory {
  final String id;
  final String title;
  final String description;
  final String explanation;
  final String detects;
  final String limitation;
  final IconData icon;
  final Color color;
  final Color lightColor;

  const ProtectionCategory({
    required this.id,
    required this.title,
    required this.description,
    required this.explanation,
    required this.detects,
    required this.limitation,
    required this.icon,
    required this.color,
    required this.lightColor,
  });

  static const nic = ProtectionCategory(
    id: 'nic',
    title: 'NIC & Passport',
    description: 'Identity information',
    explanation: 'Identity information can be used to identify a person. '
        'Sharing identity numbers publicly may expose you to identity theft.',
    detects: 'ZeroBug currently checks for Sri Lankan old NIC numbers '
        'and possible 12-digit new NIC numbers.',
    limitation: 'Passport-number detection is not currently implemented. '
        'Passport protection can be added in a future update.',
    icon: Icons.badge_outlined,
    color: Color(0xFF176B87),
    lightColor: Color(0xFFE3F2FD),
  );

  static const bank = ProtectionCategory(
    id: 'bank',
    title: 'Bank Details',
    description: 'Financial information',
    explanation: 'Bank and payment information should be kept private. '
        'Exposing account or card numbers can increase the risk of financial fraud.',
    detects:
        'ZeroBug checks for possible bank account numbers and payment card numbers '
        'when relevant labels such as account number, credit card or debit card are present.',
    limitation:
        'These are pattern-based detections. Always verify the results manually.',
    icon: Icons.account_balance_outlined,
    color: Color(0xFF087E65),
    lightColor: Color(0xFFE5F5EF),
  );

  static const passwords = ProtectionCategory(
    id: 'passwords',
    title: 'Passwords & OTPs',
    description: 'Login and verification information',
    explanation:
        'Passwords, PINs and one-time verification codes can give others access '
        'to your accounts. Never share them publicly.',
    detects:
        'ZeroBug checks for password and PIN labels, and OTP or verification-code '
        'labels with nearby number sequences.',
    limitation:
        'Detection depends on recognizable words and patterns in the scanned content.',
    icon: Icons.lock_outline,
    color: Color(0xFF7952A5),
    lightColor: Color(0xFFF1EAF8),
  );

  static const addresses = ProtectionCategory(
    id: 'addresses',
    title: 'Addresses',
    description: 'Residential and personal locations',
    explanation: 'A home or residential address can reveal where you live. '
        'Be careful when sharing documents containing personal location details.',
    detects: 'ZeroBug checks for lines containing labels such as address, '
        'residential address or home address.',
    limitation:
        'An address written without one of these labels may not be detected.',
    icon: Icons.location_on_outlined,
    color: Color(0xFFC07824),
    lightColor: Color(0xFFFFF2E1),
  );
}

class CategoryInfoScreen extends StatelessWidget {
  final ProtectionCategory category;

  const CategoryInfoScreen({
    super.key,
    required this.category,
  });

  void _openScanner(BuildContext context, int option) {
    Widget screen;

    if (option == 0) {
      screen = ImageSelectionScreen();
    } else if (option == 1) {
      screen = const pdf.PdfSelectionScreen();
    } else {
      screen = const TextScanScreen();
    }

    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  void _showScanOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(22),
        ),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Choose Scan Method',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Choose how you want to check for ${category.title.toLowerCase()}.',
                  style: const TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 18),
                _scanOption(
                  context: sheetContext,
                  icon: Icons.image_outlined,
                  title: 'Scan an Image',
                  subtitle: 'Choose a photo or screenshot',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openScanner(context, 0);
                  },
                ),
                _scanOption(
                  context: sheetContext,
                  icon: Icons.picture_as_pdf_outlined,
                  title: 'Scan a PDF',
                  subtitle: 'Check every page of a PDF',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openScanner(context, 1);
                  },
                ),
                _scanOption(
                  context: sheetContext,
                  icon: Icons.text_snippet_outlined,
                  title: 'Scan Text',
                  subtitle: 'Paste or type your text',
                  onTap: () {
                    Navigator.pop(sheetContext);
                    _openScanner(context, 2);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _scanOption({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
  }) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(vertical: 5),
      leading: CircleAvatar(
        backgroundColor: category.lightColor,
        child: Icon(icon, color: category.color),
      ),
      title: Text(
        title,
        style: const TextStyle(fontWeight: FontWeight.bold),
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    );
  }

  @override
  Widget build(BuildContext context) {
    final matchingCount = ScanResultsStore.instance.items
        .where((item) => _matchesCategory(item, category))
        .length;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text(category.title),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172554),
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: category.lightColor,
                borderRadius: BorderRadius.circular(18),
              ),
              child: Column(
                children: [
                  Icon(
                    category.icon,
                    size: 60,
                    color: category.color,
                  ),
                  const SizedBox(height: 12),
                  Text(
                    category.title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 23,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF172554),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    category.description,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.black54),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),
            _sectionTitle('Why is this information sensitive?'),
            const SizedBox(height: 8),
            _infoCard(category.explanation),
            const SizedBox(height: 20),
            _sectionTitle('What ZeroBug detects'),
            const SizedBox(height: 8),
            _infoCard(category.detects),
            const SizedBox(height: 12),
            _infoCard(
              category.limitation,
              icon: Icons.info_outline,
              iconColor: Colors.orange,
            ),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: ElevatedButton.icon(
                onPressed: () => _showScanOptions(context),
                icon: const Icon(Icons.document_scanner_outlined),
                label: const Text(
                  'Scan Now',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF176B87),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              height: 54,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => CategoryResultsScreen(
                        category: category,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.list_alt),
                label: Text(
                  'View Matching Results ($matchingCount)',
                  style: const TextStyle(fontSize: 15),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFF176B87),
                  side: const BorderSide(
                    color: Color(0xFF176B87),
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _sectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: Color(0xFF172554),
      ),
    );
  }

  Widget _infoCard(
    String text, {
    IconData icon = Icons.shield_outlined,
    Color iconColor = const Color(0xFF176B87),
  }) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(13),
        border: Border.all(color: Colors.black12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: iconColor, size: 22),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 14,
                height: 1.5,
                color: Colors.black87,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CategoryResultsScreen extends StatelessWidget {
  final ProtectionCategory category;

  const CategoryResultsScreen({
    super.key,
    required this.category,
  });

  List<DetectedItem> get matchingItems {
    return ScanResultsStore.instance.items
        .where((item) => _matchesCategory(item, category))
        .toList();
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
    final items = matchingItems;
    final store = ScanResultsStore.instance;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FB),
      appBar: AppBar(
        title: Text('${category.title} Results'),
        backgroundColor: Colors.white,
        foregroundColor: const Color(0xFF172554),
        elevation: 0,
      ),
      body: items.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(25),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.search_off,
                      size: 65,
                      color: Colors.grey.shade400,
                    ),
                    const SizedBox(height: 15),
                    const Text(
                      'No Matching Results',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Scan an image, PDF or text first. '
                      'Matching detections from your latest scan will appear here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.black54,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : Column(
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  color: category.lightColor,
                  child: Column(
                    children: [
                      Text(
                        '${items.length} matching item(s)',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      Text(
                        'Latest scan: ${store.source}',
                        style: const TextStyle(color: Colors.black54),
                      ),
                      if (store.scannedAt != null)
                        Text(
                          _formatDate(store.scannedAt!),
                          style: const TextStyle(
                            color: Colors.black54,
                            fontSize: 12,
                          ),
                        ),
                    ],
                  ),
                ),
                Expanded(
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: items.length,
                    itemBuilder: (context, index) {
                      final item = items[index];

                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: category.lightColor,
                            child: Icon(
                              category.icon,
                              color: category.color,
                            ),
                          ),
                          title: Text(
                            item.category,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Text(
                              '${_maskValue(item.value)}\n'
                              '${item.explanation}'
                              '${item.pageIndex == null ? '' : '\nPage: ${item.pageIndex! + 1}'}',
                            ),
                          ),
                          isThreeLine: true,
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }

  String _formatDate(DateTime date) {
    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');
    final hour = date.hour.toString().padLeft(2, '0');
    final minute = date.minute.toString().padLeft(2, '0');

    return '$day/$month/${date.year} at $hour:$minute';
  }
}

bool _matchesCategory(
  DetectedItem item,
  ProtectionCategory category,
) {
  final value = item.category.toLowerCase();

  switch (category.id) {
    case 'nic':
      return value.contains('nic');

    case 'bank':
      return value.contains('bank') || value.contains('card');

    case 'passwords':
      return value.contains('password') ||
          value.contains('pin') ||
          value.contains('otp') ||
          value.contains('verification');

    case 'addresses':
      return value.contains('address');

    default:
      return false;
  }
}
