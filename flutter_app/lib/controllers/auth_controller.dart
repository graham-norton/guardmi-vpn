import 'package:get/get.dart';
import '../models/user.dart';
import '../services/storage_service.dart';
import '../app/routes/app_routes.dart';

class AuthController extends GetxController {
  final StorageService _storage = Get.find<StorageService>();

  final Rx<User?> _currentUser = Rx<User?>(null);
  final RxBool _isLoggedIn = false.obs;

  User? get currentUser => _currentUser.value;
  bool get isLoggedIn => _isLoggedIn.value;

  @override
  void onInit() {
    super.onInit();
    _checkAuthStatus();
  }

  /// Check if user is already logged in
  void _checkAuthStatus() {
    _isLoggedIn.value = _storage.isLoggedIn;
    _currentUser.value = _storage.currentUser;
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
          isPremium: false,
        );

        await _storage.saveUser(user);
        await _storage.setLoggedIn(true);

        _currentUser.value = user;
        _isLoggedIn.value = true;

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

      _currentUser.value = user;
      _isLoggedIn.value = true;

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

      _currentUser.value = null;
      _isLoggedIn.value = false;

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

  /// Upgrade to premium
  Future<void> upgradeToPremium() async {
    if (_currentUser.value == null) return;

    // TODO: Implement actual payment/subscription logic
    final updatedUser = _currentUser.value!.copyWith(isPremium: true);
    await _storage.saveUser(updatedUser);
    _currentUser.value = updatedUser;

    Get.snackbar(
      'Premium Activated',
      'You are now a premium user!',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
