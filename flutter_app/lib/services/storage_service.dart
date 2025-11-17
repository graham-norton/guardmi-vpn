import 'dart:convert';
import 'package:get/get.dart';
import 'package:get_storage/get_storage.dart';
import '../app/constants/app_constants.dart';
import '../models/user.dart';
import '../models/vpn_server.dart';

class StorageService extends GetxService {
  final _storage = GetStorage();

  Future<StorageService> init() async {
    await GetStorage.init();
    return this;
  }

  // Auth storage
  bool get isLoggedIn => _storage.read(AppConstants.keyIsLoggedIn) ?? false;

  Future<void> setLoggedIn(bool value) async {
    await _storage.write(AppConstants.keyIsLoggedIn, value);
  }

  User? get currentUser {
    final userData = _storage.read(AppConstants.keyUserData);
    if (userData == null) return null;
    return User.fromJson(jsonDecode(userData));
  }

  Future<void> saveUser(User user) async {
    await _storage.write(AppConstants.keyUserData, jsonEncode(user.toJson()));
  }

  Future<void> clearUser() async {
    await _storage.remove(AppConstants.keyUserData);
    await _storage.write(AppConstants.keyIsLoggedIn, false);
  }

  // Server storage
  VpnServer? get selectedServer {
    final serverData = _storage.read(AppConstants.keySelectedServer);
    if (serverData == null) return null;
    return VpnServer.fromJson(jsonDecode(serverData));
  }

  Future<void> saveSelectedServer(VpnServer server) async {
    await _storage.write(AppConstants.keySelectedServer, jsonEncode(server.toJson()));
  }

  Future<void> clearSelectedServer() async {
    await _storage.remove(AppConstants.keySelectedServer);
  }

  // Onboarding storage
  bool get hasCompletedOnboarding => _storage.read(AppConstants.keyOnboardingComplete) ?? false;

  Future<void> setOnboardingComplete(bool value) async {
    await _storage.write(AppConstants.keyOnboardingComplete, value);
  }

  // First launch detection
  bool get isFirstLaunch => _storage.read(AppConstants.keyFirstLaunch) ?? true;

  Future<void> setFirstLaunch(bool value) async {
    await _storage.write(AppConstants.keyFirstLaunch, value);
  }

  // Clear all data
  Future<void> clearAll() async {
    await _storage.erase();
  }
}
