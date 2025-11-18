import 'package:get/get.dart';
import '../models/vpn_server.dart';

class ServerController extends GetxController {
  final RxList<VpnServer> _freeServers = <VpnServer>[].obs;
  final RxList<VpnServer> _premiumServers = <VpnServer>[].obs;
  final RxBool _isLoading = false.obs;

  List<VpnServer> get freeServers => _freeServers;
  List<VpnServer> get premiumServers => _premiumServers;
  List<VpnServer> get allServers => [..._freeServers, ..._premiumServers];
  bool get isLoading => _isLoading.value;

  @override
  void onInit() {
    super.onInit();
    loadServers();
  }

  /// Load servers (from API in production)
  Future<void> loadServers() async {
    _isLoading.value = true;

    // TODO: Replace with actual API call
    // For now, using mock data similar to React Native version
    await Future.delayed(const Duration(seconds: 1));

    _freeServers.value = [
      VpnServer(
        id: '1',
        country: 'United States',
        city: 'New York',
        flagIcon: 'united-states',
        signalStrength: 4,
        isPremium: false,
        // TODO: Add real V2Ray config when API is ready
        protocol: 'vmess',
        host: 'us.example.com',
        port: 443,
      ),
      VpnServer(
        id: '2',
        country: 'Canada',
        city: 'Toronto',
        flagIcon: 'canada',
        signalStrength: 3,
        isPremium: false,
        protocol: 'vmess',
        host: 'ca.example.com',
        port: 443,
      ),
      VpnServer(
        id: '3',
        country: 'France',
        city: 'Paris',
        flagIcon: 'france',
        signalStrength: 3,
        isPremium: false,
        protocol: 'vmess',
        host: 'fr.example.com',
        port: 443,
      ),
      VpnServer(
        id: '4',
        country: 'Germany',
        city: 'Berlin',
        flagIcon: 'germany',
        signalStrength: 4,
        isPremium: false,
        protocol: 'vmess',
        host: 'de.example.com',
        port: 443,
      ),
    ];

    _premiumServers.value = [
      VpnServer(
        id: '101',
        country: 'United Kingdom',
        city: 'London',
        flagIcon: 'united-kingdom',
        signalStrength: 4,
        isPremium: true,
      ),
      VpnServer(
        id: '102',
        country: 'Japan',
        city: 'Tokyo',
        flagIcon: 'japan',
        signalStrength: 4,
        isPremium: true,
      ),
      VpnServer(
        id: '103',
        country: 'Singapore',
        city: 'Singapore',
        flagIcon: 'singapore',
        signalStrength: 4,
        isPremium: true,
      ),
      VpnServer(
        id: '104',
        country: 'Australia',
        city: 'Sydney',
        flagIcon: 'australia',
        signalStrength: 3,
        isPremium: true,
      ),
      VpnServer(
        id: '105',
        country: 'Netherlands',
        city: 'Amsterdam',
        flagIcon: 'netherlands',
        signalStrength: 4,
        isPremium: true,
      ),
      VpnServer(
        id: '106',
        country: 'Switzerland',
        city: 'Zurich',
        flagIcon: 'switzerland',
        signalStrength: 4,
        isPremium: true,
      ),
      VpnServer(
        id: '107',
        country: 'India',
        city: 'Mumbai',
        flagIcon: 'india',
        signalStrength: 3,
        isPremium: true,
      ),
      VpnServer(
        id: '108',
        country: 'South Korea',
        city: 'Seoul',
        flagIcon: 'south-korea',
        signalStrength: 4,
        isPremium: true,
      ),
      // Add more premium servers as needed
    ];

    _isLoading.value = false;
  }

  /// Refresh servers list
  Future<void> refreshServers() async {
    await loadServers();
  }

  /// Get top free servers (for home screen)
  List<VpnServer> getTopFreeServers({int limit = 3}) {
    return _freeServers.take(limit).toList();
  }

  /// Search servers by country or city
  List<VpnServer> searchServers(String query) {
    final lowerQuery = query.toLowerCase();
    return allServers.where((server) {
      return server.country.toLowerCase().contains(lowerQuery) ||
          server.city.toLowerCase().contains(lowerQuery);
    }).toList();
  }

  /// Import server from config URL (vmess://, vless://, etc.)
  Future<void> importServerFromUrl(String url) async {
    // TODO: Implement config URL parsing
    // This will use VpnService.parseConfigUrl() once implemented
    Get.snackbar(
      'Import Server',
      'Config import will be available once V2Ray engine is integrated',
      snackPosition: SnackPosition.BOTTOM,
    );
  }
}
