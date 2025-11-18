import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:purchases_ui_flutter/purchases_ui_flutter.dart';
import '../../services/revenue_cat_service.dart';

/// Paywall Screen - RevenueCat Paywall
///
/// Uses RevenueCat's built-in Paywall UI for displaying subscription packages.
/// Configured remotely from the RevenueCat dashboard with no code changes needed.
///
/// Features:
/// - Remote configuration from dashboard
/// - Pre-built templates
/// - A/B testing capability
/// - Automatic package display
/// - Built-in analytics

class PaywallScreen extends StatelessWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: PaywallView(
          offering: null, // Uses default offering

          // Callbacks
          onPurchaseCompleted: (customerInfo) {
            // Purchase successful
            print('Purchase completed! Premium status: ${customerInfo.entitlements.active.containsKey("pro")}');

            Get.back(); // Close paywall
            Get.snackbar(
              'Success',
              'Welcome to Premium! 🎉',
              backgroundColor: Colors.green,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
          },

          onRestoreCompleted: (customerInfo) {
            // Restore successful
            final hasPremium = customerInfo.entitlements.active.containsKey("pro");
            print('Restore completed! Premium status: $hasPremium');

            if (hasPremium) {
              Get.back(); // Close paywall
              Get.snackbar(
                'Restored',
                'Your premium subscription has been restored! 🎉',
                backgroundColor: Colors.green,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            } else {
              Get.snackbar(
                'No Purchases Found',
                'No previous purchases found on this account',
                backgroundColor: Colors.orange,
                colorText: Colors.white,
                snackPosition: SnackPosition.BOTTOM,
              );
            }
          },

          onDismiss: () {
            // User dismissed the paywall
            print('Paywall dismissed');
            Get.back();
          },

          onPurchaseError: (error) {
            // Purchase error occurred
            print('Purchase error: ${error.message}');

            // Don't close paywall on error, let user try again
            Get.snackbar(
              'Purchase Failed',
              error.message,
              backgroundColor: Colors.red,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
          },

          onRestoreError: (error) {
            // Restore error occurred
            print('Restore error: ${error.message}');

            Get.snackbar(
              'Restore Failed',
              error.message,
              backgroundColor: Colors.red,
              colorText: Colors.white,
              snackPosition: SnackPosition.BOTTOM,
            );
          },
        ),
      ),
    );
  }
}
