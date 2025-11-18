import 'package:get/get.dart';
import '../models/vpn_server.dart';
import '../models/connection_status.dart';
import '../services/vpn_service.dart';
import '../services/ad_service.dart';
import '../services/storage_service.dart';
import '../app/constants/api_constants.dart';
import 'auth_controller.dart';
import 'server_controller.dart';

class VpnController extends GetxController {
  final VpnService _vpnService = Get.put(VpnService());
  final AdService _adService = Get.put(AdService());
  final StorageService _storage = Get.find<StorageService>();
  final AuthController _authController = Get.find<AuthController>();

  final Rx<ConnectionStatus> _status = ConnectionStatus.disconnected.obs;
  final Rx<VpnServer?> _currentServer = Rx<VpnServer?>(null);
  final Rx<ConnectionStats> _stats = ConnectionStats().obs;
  final RxBool _isLoading = false.obs;
  final RxString _currentCategory = ApiConstants.categoryAutomatic.obs;

  ConnectionStatus get status => _status.value;
  VpnServer? get currentServer => _currentServer.value;
  ConnectionStats get stats => _stats.value;
  bool get isLoading => _isLoading.value;
  bool get isConnected => _status.value.isConnected;
  String get currentCategory => _currentCategory.value;

  @override
  void onInit() {
    super.onInit();
    _loadSavedServer();
    _listenToVpnStatus();
  }

  /// Load previously selected server
  void _loadSavedServer() {
    _currentServer.value = _storage.selectedServer;
  }

  /// Listen to VPN status changes
  void _listenToVpnStatus() {
    _vpnService.statusStream.listen((status) {
      _status.value = status;
    });

    _vpnService.statsStream.listen((stats) {
      _stats.value = stats;
    });
  }

  /// Toggle VPN connection (connect/disconnect)
  Future<void> toggleConnection() async {
    if (_status.value.canDisconnect) {
      await disconnect();
    } else if (_status.value.canConnect) {
      await connect();
    }
  }

  /// Set current server category
  void setCategory(String category) {
    _currentCategory.value = category;
  }

  /// Connect to VPN
  Future<void> connect() async {
    if (_currentServer.value == null) {
      Get.snackbar(
        'No Server Selected',
        'Please select a server first',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Check if user is premium
    final isPremium = _authController.currentUser?.isPremium ?? false;

    // Non-premium users must watch ad
    if (!isPremium) {
      _isLoading.value = true;
      final adWatched = await _adService.showRewardedAd();
      _isLoading.value = false;

      if (!adWatched) {
        Get.snackbar(
          'Ad Required',
          'Please watch the ad to connect to VPN',
          snackPosition: SnackPosition.BOTTOM,
        );
        return;
      }
    }

    // Get best protocol for the selected server
    final protocol = _getBestProtocol();

    if (protocol == null) {
      Get.snackbar(
        'Error',
        'No compatible protocol found for this server',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    // Connect to VPN with API session
    _isLoading.value = true;
    try {
      final success = await _vpnService.connect(
        _currentServer.value!,
        isPremium: isPremium,
        protocol: protocol,
        category: _currentCategory.value,
        // TODO: Add user location detection
        // ipLocationCountryCode: userCountryCode,
        // ipLocationIspAsnCode: userIspAsn,
        // telephonyLocation: telephonyCountry,
      );

      _isLoading.value = false;

      if (success) {
        Get.snackbar(
          'Connected',
          'Connected to ${_currentServer.value!.displayName}',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: const Color(0xFF00b59c),
          colorText: Colors.white,
        );
      } else {
        Get.snackbar(
          'Connection Failed',
          'Failed to connect to VPN server. Please try again.',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red,
          colorText: Colors.white,
        );
      }
    } catch (e) {
      _isLoading.value = false;
      Get.snackbar(
        'Connection Error',
        'An error occurred: ${e.toString()}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red,
        colorText: Colors.white,
      );
    }
  }

  /// Get best protocol for current server
  String? _getBestProtocol() {
    try {
      final serverController = Get.find<ServerController>();
      final countryCode = _currentServer.value!.id;

      // Try to get best protocol from server controller
      final protocol = serverController.getBestProtocolForCountry(countryCode);

      if (protocol != null) {
        return protocol;
      }

      // Fallback to default protocol if not found
      print('No protocol found for $countryCode, using default');
      return ApiConstants.protocolPingNetworkVlessV1;
    } catch (e) {
      print('Error getting protocol: $e');
      // Ultimate fallback
      return ApiConstants.protocolPingNetworkVlessV1;
    }
  }

  /// Disconnect from VPN
  Future<void> disconnect() async {
    _isLoading.value = true;
    await _vpnService.disconnect();
    _isLoading.value = false;

    Get.snackbar(
      'Disconnected',
      'Disconnected from VPN',
      snackPosition: SnackPosition.BOTTOM,
    );
  }

  /// Select a server and optionally reconnect
  Future<void> selectServer(VpnServer server, {bool reconnect = false}) async {
    // Check if server is premium and user is not premium
    final isPremium = _authController.currentUser?.isPremium ?? false;
    if (server.isPremium && !isPremium) {
      Get.snackbar(
        'Premium Required',
        'This server is only available for premium users',
        snackPosition: SnackPosition.BOTTOM,
      );
      return;
    }

    _currentServer.value = server;
    await _storage.saveSelectedServer(server);

    // Reconnect if requested and currently connected
    if (reconnect && _status.value.isConnected) {
      await disconnect();
      await Future.delayed(const Duration(milliseconds: 500));
      await connect();
    }
  }

  /// Ping a server to test latency
  Future<int> pingServer(VpnServer server) async {
    return await _vpnService.pingServer(server);
  }
}
