import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../services/revenue_cat_service.dart';
import '../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();
  final RevenueCatService _revenueCat = Get.find<RevenueCatService>();

  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoggedIn = false.obs;
  final RxBool _isPremium = false.obs;

  User? get currentUser => _currentUser.value;
  bool get isLoggedIn => _isLoggedIn.value;
  bool get isPremium => _isPremium.value;

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
    _listenToPremiumStatus();
  }

  /// Check if user is already logged in
  void _checkAuthStatus() {
    _isLoggedIn.value = _storage.isLoggedIn;
    _currentUser.value = _storage.currentUser;

    // Check RevenueCat premium status
    _isPremium.value = _revenueCat.isPremium;
  }

  /// Listen to premium status changes from RevenueCat
  void _listenToPremiumStatus() {
    _revenueCat.premiumStream.listen((isPremium) {
      _isPremium.value = isPremium;

      // Update user model if needed
      if (_currentUser.value != null && _currentUser.value!.isPremium != isPremium) {
        final updatedUser = _currentUser.value!.copyWith(isPremium: isPremium);
        _currentUser.value = updatedUser;
        _storage.saveUser(updatedUser);
      }
    });
  }

  /// Sign in with email and password
  Future<bool> signIn(String email, String password) async {
    try {
      // TODO: Replace with actual API call
      // For now, using mock authentication like the React Native version
      if (email == 'ponmilerapheal@gmail.com' && password == '12345') {
        final user = User(
          id: '1',
          email: email,
          name: 'Demo User',
          isPremium: _revenueCat.isPremium, // Use RevenueCat status
        );

        await _storage.saveUser(user);
        await _storage.setLoggedIn(true);

        // Identify user in RevenueCat
        await _revenueCat.identifyUser(user.id);

        _currentUser.value = user;
        _isLoggedIn.value = true;
        _isPremium.value = _revenueCat.isPremium;

        Get.offAllNamed(AppRoutes.home);
        return true;
      } else {
        Get.snackbar(
          'Login Failed',
          'Invalid email or password',
          snackPosition: SnackPosition.BOTTOM,
        );
        return false;
      }
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred during sign in',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Sign up with name, email and password
  Future<bool> signUp(String name, String email, String password) async {
    try {
      // TODO: Replace with actual API call
      // For now, using mock registration
      final user = User(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        email: email,
        name: name,
        isPremium: false,
      );

      await _storage.saveUser(user);
      await _storage.setLoggedIn(true);

      // Identify user in RevenueCat
      await _revenueCat.identifyUser(user.id);

      _currentUser.value = user;
      _isLoggedIn.value = true;
      _isPremium.value = false;

      Get.offAllNamed(AppRoutes.home);
      Get.snackbar(
        'Success',
        'Account created successfully!',
        snackPosition: SnackPosition.BOTTOM,
      );
      return true;
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred during sign up',
        snackPosition: SnackPosition.BOTTOM,
      );
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    try {
      await _storage.clearUser();
      await _storage.clearSelectedServer();

      // Logout from RevenueCat
      await _revenueCat.logout();

      _currentUser.value = null;
      _isLoggedIn.value = false;
      _isPremium.value = false;

      Get.offAllNamed(AppRoutes.signIn);
      Get.snackbar(
        'Signed Out',
        'You have been signed out successfully',
        snackPosition: SnackPosition.BOTTOM,
      );
    } catch (e) {
      Get.snackbar(
        'Error',
        'An error occurred during sign out',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }

  /// Show paywall to upgrade to premium
  Future<void> showPaywall() async {
    Get.toNamed(AppRoutes.paywall);
  }

  /// Restore previous purchases
  Future<void> restorePurchases() async {
    final restored = await _revenueCat.restorePurchases();

    if (restored) {
      Get.snackbar(
        'Success',
        'Purchases restored successfully!',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.theme.primaryColor,
        colorText: Colors.white,
      );
    } else {
      Get.snackbar(
        'No Purchases',
        'No previous purchases found',
        snackPosition: SnackPosition.BOTTOM,
      );
    }
  }
}
