import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:introduction_screen/introduction_screen.dart';
import '../../services/storage_service.dart';
import '../routes/app_routes.dart';

/// Onboarding Screen - First-time user introduction
///
/// Shows key features and benefits of Guardmi VPN on first launch.
/// After completion, marks onboarding as done and navigates to main app.

class OnboardingScreen extends StatelessWidget {
  OnboardingScreen({super.key});

  final StorageService _storage = Get.find<StorageService>();

  /// Complete onboarding and navigate to home
  void _onDone() {
    _storage.setOnboardingComplete(true);
    Get.offAllNamed(AppRoutes.home);
  }

  /// Skip onboarding
  void _onSkip() {
    _onDone();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final primaryColor = theme.primaryColor;

    return IntroductionScreen(
      pages: [
        // Page 1: Welcome & Security
        PageViewModel(
          title: "Welcome to Guardmi",
          body: "Your privacy companion. Secure your internet connection with military-grade encryption and browse anonymously.",
          image: _buildImage('assets/images/onboarding_1.png', context),
          decoration: _getPageDecoration(context),
        ),

        // Page 2: Global Servers
        PageViewModel(
          title: "Connect to Global Servers",
          body: "Access servers in multiple countries. Optimized for streaming, gaming, torrenting, and general browsing.",
          image: _buildImage('assets/images/onboarding_2.png', context),
          decoration: _getPageDecoration(context),
        ),

        // Page 3: Multiple Protocols
        PageViewModel(
          title: "Advanced VPN Protocols",
          body: "Powered by V2Ray/Xray technology. Support for VLESS, VMess, WireGuard, and more for maximum compatibility.",
          image: _buildImage('assets/images/onboarding_3.png', context),
          decoration: _getPageDecoration(context),
        ),

        // Page 4: Fast & Reliable
        PageViewModel(
          title: "Fast & Reliable Connection",
          body: "High-speed servers with automatic fallback. Monitor your connection stats in real-time.",
          image: _buildImage('assets/images/onboarding_4.png', context),
          decoration: _getPageDecoration(context),
        ),

        // Page 5: Premium Features
        PageViewModel(
          title: "Go Premium for More",
          body: "Ad-free experience, unlimited bandwidth, priority servers, and 24/7 support. Try free servers first!",
          image: _buildImage('assets/images/onboarding_5.png', context),
          decoration: _getPageDecoration(context),
        ),
      ],

      // Configuration
      onDone: _onDone,
      onSkip: _onSkip,
      showSkipButton: true,
      showBackButton: false,
      showNextButton: true,
      showDoneButton: true,

      // Button text
      skip: Text('Skip', style: TextStyle(color: primaryColor)),
      next: Icon(Icons.arrow_forward, color: primaryColor),
      done: Text('Get Started', style: TextStyle(fontWeight: FontWeight.w600, color: primaryColor)),

      // Dots indicator
      dotsDecorator: DotsDecorator(
        size: const Size.square(10.0),
        activeSize: const Size(22.0, 10.0),
        activeColor: primaryColor,
        color: Colors.grey,
        spacing: const EdgeInsets.symmetric(horizontal: 3.0),
        activeShape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(25.0),
        ),
      ),

      // Control buttons position
      controlsPosition: const Position(bottom: 80),

      // Global page decoration
      globalBackgroundColor: theme.scaffoldBackgroundColor,
    );
  }

  /// Build image widget with fallback to icon
  Widget _buildImage(String assetPath, BuildContext context) {
    final theme = Theme.of(context);

    // Try to load image, fallback to icon if not found
    return FutureBuilder(
      future: _imageExists(assetPath),
      builder: (context, snapshot) {
        if (snapshot.data == true) {
          return Center(
            child: Image.asset(
              assetPath,
              width: 300,
              height: 300,
              fit: BoxFit.contain,
            ),
          );
        }

        // Fallback to icon-based illustration
        return Center(
          child: Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              color: theme.primaryColor.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(
              _getIconForPath(assetPath),
              size: 100,
              color: theme.primaryColor,
            ),
          ),
        );
      },
    );
  }

  /// Check if image exists
  Future<bool> _imageExists(String path) async {
    try {
      // This is a simplified check
      // In production, you'd want to properly check if the asset exists
      return false; // For now, use icons
    } catch (e) {
      return false;
    }
  }

  /// Get appropriate icon based on page
  IconData _getIconForPath(String path) {
    if (path.contains('onboarding_1')) {
      return Icons.shield_outlined;
    } else if (path.contains('onboarding_2')) {
      return Icons.public;
    } else if (path.contains('onboarding_3')) {
      return Icons.settings_ethernet;
    } else if (path.contains('onboarding_4')) {
      return Icons.speed;
    } else if (path.contains('onboarding_5')) {
      return Icons.workspace_premium;
    }
    return Icons.vpn_key;
  }

  /// Page decoration
  PageDecoration _getPageDecoration(BuildContext context) {
    final theme = Theme.of(context);

    return PageDecoration(
      titleTextStyle: theme.textTheme.headlineMedium!.copyWith(
        fontWeight: FontWeight.bold,
        color: theme.textTheme.headlineMedium!.color,
      ),
      bodyTextStyle: theme.textTheme.bodyLarge!.copyWith(
        color: theme.textTheme.bodyLarge!.color?.withOpacity(0.7),
      ),
      imagePadding: const EdgeInsets.only(top: 60),
      pageColor: theme.scaffoldBackgroundColor,
      contentMargin: const EdgeInsets.symmetric(horizontal: 16),
      titlePadding: const EdgeInsets.only(top: 40, bottom: 16),
      bodyPadding: const EdgeInsets.symmetric(horizontal: 16),
    );
  }
}
