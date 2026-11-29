import 'package:flutter/material.dart';

import '../app_settings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final settings = AppSettings.instance;

        return Scaffold(
          appBar: AppBar(
            title: const Text(
              'Settings',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          body: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              // App information
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Row(
                    children: [
                      CircleAvatar(
                        radius: 32,
                        backgroundColor:
                            const Color.fromARGB(24, 128, 133, 134),
                        child: Image.asset(
                          'assets/icon/app_icon.png',
                          width: 42,
                          height: 42,
                          fit: BoxFit.contain,
                        ),
                      ),
                      const SizedBox(width: 16),
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Zer🐞Bug',
                              style: TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: 5),
                            Text('Your Personal Data Protector'),
                            SizedBox(height: 4),
                            Text(
                              'Version 1.0.0',
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Accessibility',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // Text size options
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const ListTile(
                        leading: Icon(
                          Icons.text_fields,
                          color: Color(0xFF176B87),
                        ),
                        title: Text(
                          'Text Size',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Text(
                          'Choose a comfortable reading size.',
                        ),
                      ),
                      RadioListTile<double>(
                        title: const Text('Small'),
                        subtitle: const Text('Standard text size'),
                        value: 1.0,
                        groupValue: settings.textScale,
                        onChanged: (value) {
                          if (value != null) {
                            settings.setTextScale(value);
                          }
                        },
                      ),
                      RadioListTile<double>(
                        title: const Text('Medium'),
                        subtitle: const Text('Slightly larger text'),
                        value: 1.15,
                        groupValue: settings.textScale,
                        onChanged: (value) {
                          if (value != null) {
                            settings.setTextScale(value);
                          }
                        },
                      ),
                      RadioListTile<double>(
                        title: const Text('Large'),
                        subtitle: const Text('Larger text for easier reading'),
                        value: 1.3,
                        groupValue: settings.textScale,
                        onChanged: (value) {
                          if (value != null) {
                            settings.setTextScale(value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // High contrast option
              Card(
                child: SwitchListTile(
                  secondary: const Icon(
                    Icons.contrast,
                    color: Color(0xFF176B87),
                  ),
                  title: const Text(
                    'High Contrast',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Use stronger colours for easier reading.',
                  ),
                  value: settings.highContrast,
                  onChanged: settings.setHighContrast,
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'Privacy and Security',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              const Card(
                child: ExpansionTile(
                  leading: Icon(
                    Icons.lock_outline,
                    color: Color(0xFF176B87),
                  ),
                  title: Text(
                    'How ZeroBug protects you',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    'Learn about protecting personal information.',
                  ),
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(16, 0, 16, 18),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'ZeroBug scans selected images to identify '
                            'possible sensitive information.',
                          ),
                          SizedBox(height: 10),
                          Text(
                            'You can review detected information and cover '
                            'or blur areas before exporting a protected copy.',
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Always check the preview carefully before '
                            'sharing. Automatic detection may not find every '
                            'sensitive detail.',
                          ),
                          SizedBox(height: 10),
                          Text(
                            'Keep your original image private and share '
                            'the protected copy only after checking it.',
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 22),

              const Text(
                'About',
                style: TextStyle(
                  fontSize: 19,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              Card(
                child: ListTile(
                  leading: const Icon(
                    Icons.info_outline,
                    color: Color(0xFF176B87),
                  ),
                  title: const Text(
                    'About ZeroBug',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: const Text(
                    'Learn about the application.',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () {
                    showAboutDialog(
                      context: context,
                      applicationName: 'ZeroBug',
                      applicationVersion: '1.0.0',
                      applicationIcon: const Icon(
                        Icons.shield_outlined,
                        color: Color(0xFF176B87),
                        size: 40,
                      ),
                      children: const [
                        Text(
                          'ZeroBug is a senior-friendly personal '
                          'information protection application. It helps '
                          'users identify sensitive information in images '
                          'and protect it before sharing.',
                        ),
                      ],
                    );
                  },
                ),
              ),

              const SizedBox(height: 20),

              const Center(
                child: Text(
                  'Made with care by Team ZeroBug',
                  style: TextStyle(color: Colors.grey),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }
}
