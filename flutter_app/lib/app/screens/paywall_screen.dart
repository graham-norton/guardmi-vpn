import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import '../../services/revenue_cat_service.dart';
import '../constants/app_constants.dart';

/// Paywall Screen - Premium subscription purchase
///
/// Displays available subscription packages and allows users to purchase
/// premium features through RevenueCat.

class PaywallScreen extends StatefulWidget {
  const PaywallScreen({super.key});

  @override
  State<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends State<PaywallScreen> {
  final RevenueCatService _revenueCat = Get.find<RevenueCatService>();
  final _isLoading = false.obs;
  final _selectedPackage = Rxn<Package>();
  final _packages = <Package>[].obs;

  @override
  void initState() {
    super.initState();
    _loadPackages();
  }

  /// Load available packages
  Future<void> _loadPackages() async {
    try {
      final packages = _revenueCat.getAvailablePackages();
      if (packages.isNotEmpty) {
        _packages.value = packages;
        // Select the first package by default
        _selectedPackage.value = packages.first;
      }
    } catch (e) {
      print('Failed to load packages: $e');
    }
  }

  /// Handle purchase
  Future<void> _handlePurchase() async {
    if (_selectedPackage.value == null) {
      Get.snackbar(
        'Error',
        'Please select a subscription package',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
      return;
    }

    _isLoading.value = true;

    try {
      final success = await _revenueCat.purchasePackage(_selectedPackage.value!);

      if (success) {
        Get.back(); // Close paywall
        Get.snackbar(
          'Success',
          'Welcome to Premium! 🎉',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Purchase Cancelled',
          'You can upgrade anytime from settings',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to complete purchase',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  /// Handle restore purchases
  Future<void> _handleRestore() async {
    _isLoading.value = true;

    try {
      final success = await _revenueCat.restorePurchases();

      if (success) {
        Get.back(); // Close paywall
        Get.snackbar(
          'Restored',
          'Your premium subscription has been restored! 🎉',
          backgroundColor: Colors.green,
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'No Purchases Found',
          'No previous purchases found on this account',
          backgroundColor: Colors.orange,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'Failed to restore purchases',
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    } finally {
      _isLoading.value = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Go Premium'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Maybe Later'),
          ),
        ],
      ),
      body: SafeArea(
        child: Obx(() => _isLoading.value
            ? const Center(child: CircularProgressIndicator())
            : _buildContent(theme)),
      ),
    );
  }

  Widget _buildContent(ThemeData theme) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Premium icon
          Icon(
            Icons.workspace_premium,
            size: 80,
            color: theme.primaryColor,
          ),
          const SizedBox(height: 24),

          // Title
          Text(
            'Upgrade to Premium',
            style: theme.textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 12),

          // Subtitle
          Text(
            'Unlock all features and enjoy an ad-free experience',
            style: theme.textTheme.bodyLarge?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 32),

          // Features list
          ...AppConstants.premiumFeatures.map((feature) => _buildFeature(
            feature,
            theme,
          )),
          const SizedBox(height: 32),

          // Packages
          Obx(() => _packages.isEmpty
              ? _buildPlaceholderPackages(theme)
              : _buildPackagesList(theme)),

          const SizedBox(height: 24),

          // Purchase button
          Obx(() => ElevatedButton(
            onPressed: _isLoading.value ? null : _handlePurchase,
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.primaryColor,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              _isLoading.value ? 'Processing...' : 'Continue',
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          )),

          const SizedBox(height: 16),

          // Restore button
          TextButton(
            onPressed: _isLoading.value ? null : _handleRestore,
            child: const Text('Restore Purchases'),
          ),

          const SizedBox(height: 24),

          // Terms
          Text(
            'By continuing, you agree to our Terms of Service and Privacy Policy. '
            'Subscription will auto-renew unless cancelled 24 hours before period ends.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildFeature(String feature, ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Icon(
            Icons.check_circle,
            color: theme.primaryColor,
            size: 24,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              feature,
              style: theme.textTheme.bodyLarge,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPackagesList(ThemeData theme) {
    return Column(
      children: _packages.map((package) {
        final isSelected = _selectedPackage.value?.identifier == package.identifier;

        return GestureDetector(
          onTap: () => _selectedPackage.value = package,
          child: Container(
            margin: const EdgeInsets.only(bottom: 12),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              border: Border.all(
                color: isSelected ? theme.primaryColor : Colors.grey[300]!,
                width: isSelected ? 2 : 1,
              ),
              borderRadius: BorderRadius.circular(12),
              color: isSelected
                  ? theme.primaryColor.withOpacity(0.1)
                  : Colors.transparent,
            ),
            child: Row(
              children: [
                // Radio indicator
                Container(
                  width: 24,
                  height: 24,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? theme.primaryColor : Colors.grey[400]!,
                      width: 2,
                    ),
                    color: isSelected ? theme.primaryColor : Colors.transparent,
                  ),
                  child: isSelected
                      ? const Icon(Icons.check, size: 16, color: Colors.white)
                      : null,
                ),
                const SizedBox(width: 12),

                // Package info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        package.storeProduct.title,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        package.storeProduct.description,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ),

                // Price
                Text(
                  package.storeProduct.priceString,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: theme.primaryColor,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildPlaceholderPackages(ThemeData theme) {
    // Fallback UI when RevenueCat packages aren't loaded
    return Column(
      children: AppConstants.pricingPlans.entries.map((entry) {
        final plan = entry.value;
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      plan['duration'],
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    if (plan['label'] != null)
                      Text(
                        plan['label'],
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.primaryColor,
                        ),
                      ),
                  ],
                ),
              ),
              Text(
                plan['price'],
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: theme.primaryColor,
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }
}
