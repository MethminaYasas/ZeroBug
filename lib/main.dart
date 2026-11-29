import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import 'app_settings.dart';
import 'screens/home_screen.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const ZeroBugApp());
}

class ZeroBugApp extends StatelessWidget {
  const ZeroBugApp({super.key});

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: AppSettings.instance,
      builder: (context, child) {
        final settings = AppSettings.instance;

        const primaryColor = Color(0xFF176B87);

        final ColorScheme colorScheme = settings.highContrast
            ? const ColorScheme.light(
                primary: Color(0xFF00465D),
                onPrimary: Colors.white,
                secondary: Colors.black,
                onSecondary: Colors.white,
                surface: Colors.white,
                onSurface: Colors.black,
                error: Color(0xFFB00020),
                onError: Colors.white,
              )
            : ColorScheme.fromSeed(
                seedColor: primaryColor,
                primary: primaryColor,
              );

        return MaterialApp(
          title: 'Zer🐞Bug',
          debugShowCheckedModeBanner: false,

          // Localization configuration
          localizationsDelegates: const [
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],

          supportedLocales: const [
            Locale('en'),
          ],

          // App theme
          theme: ThemeData(
            useMaterial3: true,
            scaffoldBackgroundColor:
                settings.highContrast ? Colors.white : const Color(0xFFF5F7FB),
            colorScheme: colorScheme,
            appBarTheme: AppBarTheme(
              backgroundColor: settings.highContrast
                  ? Colors.white
                  : const Color(0xFFF5F7FB),
              foregroundColor:
                  settings.highContrast ? Colors.black : primaryColor,
            ),
          ),

          // Text size settings
          builder: (context, child) {
            final mediaQuery = MediaQuery.of(context);

            return MediaQuery(
              data: mediaQuery.copyWith(
                textScaler: TextScaler.linear(settings.textScale),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },

          // Start with splash screen
          home: const SplashScreen(),
        );
      },
    );
  }
}

// ==========================================
// ZEROBUG SPLASH SCREEN
// ==========================================

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();

    // Logo animation controller
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    // Pop-up scale animation
    _scaleAnimation = Tween<double>(
      begin: 0.3,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.elasticOut,
      ),
    );

    // Fade-in animation
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: Curves.easeIn,
      ),
    );

    // Start animation
    _controller.forward();

    // Navigate to Home Screen after 2 seconds
    Future.delayed(const Duration(seconds: 2), () {
      if (!mounted) return;

      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (context) => const HomeScreen(),
        ),
      );
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF050B18),
      body: Container(
        width: double.infinity,
        height: double.infinity,
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF101D36),
              Color(0xFF050B18),
              Color(0xFF02050B),
            ],
          ),
        ),
        child: Center(
          child: AnimatedBuilder(
            animation: _controller,
            builder: (context, child) {
              return FadeTransition(
                opacity: _fadeAnimation,
                child: ScaleTransition(
                  scale: _scaleAnimation,
                  child: child,
                ),
              );
            },
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                // ZeroBug Logo
                Image.asset(
                  'assets/icon/app_icon.png',
                  width: 175,
                  height: 175,
                  fit: BoxFit.contain,
                ),

                const SizedBox(height: 25),

                // App Name
                const Text(
                  'Zer🐞Bug',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 36,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                    letterSpacing: 1.2,
                  ),
                ),

                const SizedBox(height: 10),

                // Tagline
                const Text(
                  'Your Personal Data Protector',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    color: Color(0xFF9DB9D8),
                    letterSpacing: 1.0,
                  ),
                ),

                const SizedBox(height: 35),

                // Loading indicator
                const SizedBox(
                  width: 25,
                  height: 25,
                  child: CircularProgressIndicator(
                    strokeWidth: 2.5,
                    color: Color(0xFF258BFF),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
