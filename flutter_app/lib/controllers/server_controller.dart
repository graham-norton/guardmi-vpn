import 'package:get/get.dart';
import '../models/vpn_server.dart';
import '../models/api_models.dart';
import '../services/client_api_service.dart';
import '../app/constants/api_constants.dart';
import 'auth_controller.dart';

class ServerController extends GetxController {
  final ClientApiService _clientApi = Get.find<ClientApiService>();
  final AuthController _authController = Get.find<AuthController>();

  final RxList<VpnServer> _automaticServers = <VpnServer>[].obs;
  final RxList<VpnServer> _generalServers = <VpnServer>[].obs;
  final RxList<VpnServer> _streamingServers = <VpnServer>[].obs;
  final RxList<VpnServer> _gamingServers = <VpnServer>[].obs;
  final RxList<VpnServer> _torrentServers = <VpnServer>[].obs;

  final RxList<VpnServer> _freeServers = <VpnServer>[].obs;
  final RxList<VpnServer> _premiumServers = <VpnServer>[].obs;
  final RxBool _isLoading = false.obs;

  final RxString _selectedCategory = ApiConstants.categoryAutomatic.obs;
  ServerCategories? _serverCategories;

  // Getters
  List<VpnServer> get automaticServers => _automaticServers;
  List<VpnServer> get generalServers => _generalServers;
  List<VpnServer> get streamingServers => _streamingServers;
  List<VpnServer> get gamingServers => _gamingServers;
  List<VpnServer> get torrentServers => _torrentServers;

  List<VpnServer> get freeServers => _freeServers;
  List<VpnServer> get premiumServers => _premiumServers;
  List<VpnServer> get allServers => [..._freeServers, ..._premiumServers];
  bool get isLoading => _isLoading.value;
  String get selectedCategory => _selectedCategory.value;

  /// Get servers for current category
  List<VpnServer> get currentCategoryServers {
    switch (_selectedCategory.value) {
      case ApiConstants.categoryGeneral:
        return _generalServers;
      case ApiConstants.categoryStreaming:
        return _streamingServers;
      case ApiConstants.categoryGaming:
        return _gamingServers;
      case ApiConstants.categoryTorrent:
        return _torrentServers;
      case ApiConstants.categoryAutomatic:
      default:
        return _automaticServers;
    }
  }

  @override
  void onInit() {
    super.onInit();
    loadServers();
  }

  /// Load servers from API
  Future<void> loadServers() async {
    _isLoading.value = true;

    try {
      final isPremium = _authController.currentUser?.isPremium ?? false;

      // Fetch server categories from API
      _serverCategories = await _clientApi.getCountries(
        isPremium: isPremium,
        // TODO: Add user location detection
        // ipLocationCountryCode: userCountryCode,
        // ipLocationIspAsnCode: userIspAsn,
        // telephonyLocation: telephonyCountry,
      );

      // Convert API response to VpnServer objects
      _automaticServers.value = _serverCategories!.automatic
          .map((country) => VpnServer.fromCountryMeta(country, ApiConstants.categoryAutomatic))
          .toList();

      _generalServers.value = _serverCategories!.general
          .map((country) => VpnServer.fromCountryMeta(country, ApiConstants.categoryGeneral))
          .toList();

      _streamingServers.value = _serverCategories!.streaming
          .map((country) => VpnServer.fromCountryMeta(country, ApiConstants.categoryStreaming))
          .toList();

      _gamingServers.value = _serverCategories!.gaming
          .map((country) => VpnServer.fromCountryMeta(country, ApiConstants.categoryGaming))
          .toList();

      _torrentServers.value = _serverCategories!.torrent
          .map((country) => VpnServer.fromCountryMeta(country, ApiConstants.categoryTorrent))
          .toList();

      // Separate free and premium servers from automatic category
      _freeServers.value = _automaticServers.where((s) => !s.isPremium).toList();
      _premiumServers.value = _automaticServers.where((s) => s.isPremium).toList();

      print('Loaded ${allServers.length} servers (${_freeServers.length} free, ${_premiumServers.length} premium)');
    } catch (e) {
      print('Error loading servers: $e');
      Get.snackbar(
        'Error',
        'Failed to load servers. Please check your internet connection.',
        snackPosition: SnackPosition.BOTTOM,
      );

      // Fallback to empty lists on error
      _automaticServers.clear();
      _generalServers.clear();
      _streamingServers.clear();
      _gamingServers.clear();
      _torrentServers.clear();
      _freeServers.clear();
      _premiumServers.clear();
    } finally {
      _isLoading.value = false;
    }
  }

  /// Refresh servers list
  Future<void> refreshServers() async {
    await loadServers();
  }

  /// Change server category
  void setCategory(String category) {
    _selectedCategory.value = category;
  }

  /// Get top free servers (for home screen)
  List<VpnServer> getTopFreeServers({int limit = 3}) {
    return _freeServers.take(limit).toList();
  }

  /// Get protocols for a specific country
  List<String> getProtocolsForCountry(String countryCode) {
    if (_serverCategories == null) return [];

    final category = _serverCategories!.getByCategory(_selectedCategory.value);
    final country = category.firstWhereOrNull(
      (c) => c.countryCode == countryCode,
    );

    if (country == null) return [];

    return country.protocols.map((p) => p.protocol).toList();
  }

  /// Get best protocol for a country (highest sort order)
  String? getBestProtocolForCountry(String countryCode) {
    if (_serverCategories == null) return null;

    final category = _serverCategories!.getByCategory(_selectedCategory.value);
    final country = category.firstWhereOrNull(
      (c) => c.countryCode == countryCode,
    );

    if (country == null || country.protocols.isEmpty) return null;

    // Sort by sort_order and get first (highest priority)
    final sorted = country.protocols.toList()
      ..sort((a, b) => a.sortOrder.compareTo(b.sortOrder));

    return sorted.first.protocol;
  }

  /// Search servers by country or city
  List<VpnServer> searchServers(String query) {
    final lowerQuery = query.toLowerCase();
    return currentCategoryServers.where((server) {
      return server.country.toLowerCase().contains(lowerQuery) ||
          server.city.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
