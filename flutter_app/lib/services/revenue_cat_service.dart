import 'package:get/get.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'dart:io';

/// RevenueCat Service - Manages subscriptions and premium status
///
/// Handles all in-app purchases, subscription management, and premium feature access
/// through RevenueCat's cross-platform SDK.

class RevenueCatService extends GetxService {
  // Observable premium status
  final _isPremium = false.obs;
  final _customerInfo = Rxn<CustomerInfo>();
  final _offerings = Rxn<Offerings>();

  // Getters
  bool get isPremium => _isPremium.value;
  CustomerInfo? get customerInfo => _customerInfo.value;
  Offerings? get offerings => _offerings.value;

  // Stream
  Stream<bool> get premiumStream => _isPremium.stream;

  /// Initialize RevenueCat SDK
  Future<RevenueCatService> init() async {
    try {
      // Configure RevenueCat
      PurchasesConfiguration configuration;

      if (Platform.isIOS) {
        // iOS API Key - Replace with your RevenueCat iOS API key
        configuration = PurchasesConfiguration('appl_YOUR_IOS_API_KEY');
      } else if (Platform.isAndroid) {
        // Android API Key - Replace with your RevenueCat Android API key
        configuration = PurchasesConfiguration('goog_YOUR_ANDROID_API_KEY');
      } else {
        print('Unsupported platform for RevenueCat');
        return this;
      }

      // Initialize SDK
      await Purchases.configure(configuration);

      // Set debug logs (disable in production)
      await Purchases.setLogLevel(LogLevel.debug);

      // Listen to customer info updates
      Purchases.addCustomerInfoUpdateListener((customerInfo) {
        _updatePremiumStatus(customerInfo);
      });

      // Load initial data
      await _loadCustomerInfo();
      await _loadOfferings();

      print('RevenueCat initialized successfully');
    } catch (e) {
      print('RevenueCat initialization error: $e');
    }

    return this;
  }

  /// Load customer info and update premium status
  Future<void> _loadCustomerInfo() async {
    try {
      final info = await Purchases.getCustomerInfo();
      _updatePremiumStatus(info);
    } catch (e) {
      print('Failed to load customer info: $e');
    }
  }

  /// Load available offerings (subscription packages)
  Future<void> _loadOfferings() async {
    try {
      final offerings = await Purchases.getOfferings();
      _offerings.value = offerings;
      print('Loaded ${offerings.all.length} offerings');
    } catch (e) {
      print('Failed to load offerings: $e');
    }
  }

  /// Update premium status based on customer info
  void _updatePremiumStatus(CustomerInfo info) {
    _customerInfo.value = info;

    // Check if user has active premium entitlement
    // The entitlement identifier should match your RevenueCat dashboard setup
    final hasPremium = info.entitlements.active.containsKey('premium');

    _isPremium.value = hasPremium;
    print('Premium status updated: $hasPremium');
  }

  /// Identify user (optional - for analytics and account linking)
  Future<void> identifyUser(String userId) async {
    try {
      await Purchases.logIn(userId);
      print('User identified: $userId');
      await _loadCustomerInfo();
    } catch (e) {
      print('Failed to identify user: $e');
    }
  }

  /// Purchase a package
  Future<bool> purchasePackage(Package package) async {
    try {
      final purchaserInfo = await Purchases.purchasePackage(package);
      _updatePremiumStatus(purchaserInfo.customerInfo);

      return _isPremium.value;
    } on PlatformException catch (e) {
      final errorCode = PurchasesErrorHelper.getErrorCode(e);

      if (errorCode == PurchasesErrorCode.purchaseCancelledError) {
        print('User cancelled the purchase');
      } else if (errorCode == PurchasesErrorCode.purchaseNotAllowedError) {
        print('User is not allowed to purchase');
      } else {
        print('Purchase error: ${e.message}');
      }

      return false;
    } catch (e) {
      print('Unexpected purchase error: $e');
      return false;
    }
  }

  /// Restore purchases (for users who already purchased)
  Future<bool> restorePurchases() async {
    try {
      final info = await Purchases.restorePurchases();
      _updatePremiumStatus(info);

      return _isPremium.value;
    } catch (e) {
      print('Failed to restore purchases: $e');
      return false;
    }
  }

  /// Get current offering (usually the default offering)
  Package? getCurrentOffering() {
    final currentOffering = _offerings.value?.current;
    if (currentOffering == null) return null;

    // Try to get monthly package first, then annual, then any available
    return currentOffering.monthly ??
           currentOffering.annual ??
           currentOffering.availablePackages.firstOrNull;
  }

  /// Get all available packages from current offering
  List<Package> getAvailablePackages() {
    return _offerings.value?.current?.availablePackages ?? [];
  }

  /// Get subscription details
  String? getSubscriptionExpirationDate() {
    final entitlements = _customerInfo.value?.entitlements.active;
    if (entitlements == null || !entitlements.containsKey('premium')) {
      return null;
    }

    final expirationDate = entitlements['premium']?.expirationDate;
    return expirationDate;
  }

  /// Check if user is on trial
  bool isOnTrial() {
    final entitlements = _customerInfo.value?.entitlements.active;
    if (entitlements == null || !entitlements.containsKey('premium')) {
      return false;
    }

    final periodType = entitlements['premium']?.periodType;
    return periodType == PeriodType.trial;
  }

  /// Get management URL (for managing subscriptions)
  Future<String?> getManagementUrl() async {
    try {
      final url = await Purchases.getCustomerInfo();
      return url.managementURL;
    } catch (e) {
      print('Failed to get management URL: $e');
      return null;
    }
  }

  /// Logout user (clear RevenueCat identity)
  Future<void> logout() async {
    try {
      await Purchases.logOut();
      _isPremium.value = false;
      _customerInfo.value = null;
      print('User logged out from RevenueCat');
    } catch (e) {
      print('Logout error: $e');
    }
  }

  @override
  void onClose() {
    // Remove listener (if needed)
    super.onClose();
  }
}
