import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../controllers/auth_controller.dart';
import '../../app/constants/app_constants.dart';
import '../../app/routes/app_routes.dart';

class UpgradeScreen extends StatefulWidget {
  const UpgradeScreen({super.key});

  @override
  State<UpgradeScreen> createState() => _UpgradeScreenState();
}

class _UpgradeScreenState extends State<UpgradeScreen> {
  @override
  void initState() {
    super.initState();
    // Redirect to new RevenueCat paywall
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Get.offNamed(AppRoutes.paywall);
    });
  }

  @override
  Widget build(BuildContext context) {
    // Temporary loading screen while redirecting
    final authController = Get.find<AuthController>();

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF00b59c), Color(0xFF00907c)],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.all(16.0),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.close, color: Colors.white),
                      onPressed: () => Get.back(),
                    ),
                    const Text(
                      'Go Premium',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 48), // Balance the close button
                  ],
                ),
              ),

              // Content
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      const SizedBox(height: 32),

                      // Crown icon
                      Image.asset(
                        'assets/images/crown.png',
                        width: 100,
                        height: 100,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(
                            Icons.star,
                            size: 100,
                            color: Colors.amber,
                          );
                        },
                      ),

                      const SizedBox(height: 24),

                      const Text(
                        'Unlock Premium Features',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),

                      const SizedBox(height: 32),

                      // Features list
                      ...AppConstants.premiumFeatures.map((feature) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 32,
                            vertical: 8,
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.check_circle,
                                color: Colors.white,
                                size: 24,
                              ),
                              const SizedBox(width: 16),
                              Text(
                                feature,
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),

                      const SizedBox(height: 48),

                      // Pricing options
                      _buildPricingCard(
                        duration: '1 Month',
                        price: '\$12.99',
                        label: null,
                        onTap: () => _handlePurchase(authController, '1_month'),
                      ),

                      _buildPricingCard(
                        duration: '6 Month',
                        price: '\$8.99/month',
                        label: 'Better Value',
                        onTap: () => _handlePurchase(authController, '6_month'),
                      ),

                      _buildPricingCard(
                        duration: '12 Month',
                        price: '\$4.99/month',
                        label: 'Best Value',
                        isRecommended: true,
                        onTap: () => _handlePurchase(authController, '12_month'),
                      ),

                      const SizedBox(height: 32),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPricingCard({
    required String duration,
    required String price,
    String? label,
    bool isRecommended = false,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: isRecommended
              ? Border.all(color: Colors.amber, width: 3)
              : null,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (label != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: isRecommended
                            ? Colors.amber.shade100
                            : Colors.grey.shade200,
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isRecommended ? Colors.amber.shade900 : Colors.grey.shade700,
                        ),
                      ),
                    ),
                  const SizedBox(height: 8),
                  Text(
                    duration,
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    price,
                    style: TextStyle(
                      fontSize: 16,
                      color: Colors.grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: isRecommended ? Colors.amber : Colors.grey,
            ),
          ],
        ),
      ),
    );
  }

  void _handlePurchase(AuthController authController, String plan) {
    // TODO: Implement actual payment/subscription logic
    // For now, just upgrade to premium
    Get.dialog(
      AlertDialog(
        title: const Text('Upgrade to Premium'),
        content: const Text(
          'Payment integration is pending. For demo purposes, you will be upgraded to premium.',
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              authController.upgradeToPremium();
              Get.back();
              Get.back();
            },
            child: const Text('Upgrade'),
          ),
        ],
      ),
    );
  }
}
