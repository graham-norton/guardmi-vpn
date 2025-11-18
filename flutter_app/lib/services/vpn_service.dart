import 'package:get/get.dart';
import 'package:vpnclient_engine_flutter/vpnclient_engine_flutter.dart';
import '../models/vpn_server.dart';
import '../models/connection_status.dart';
import '../models/api_models.dart';
import 'client_api_service.dart';
import 'dart:async';

/// VPN Service - V2Ray/Xray Integration with API
///
/// This service wraps vpnclient_engine_flutter and integrates with
/// the backend API for server configurations.
/// Supports VLESS, VMess, WireGuard, and other V2Ray protocols.

class VpnService extends GetxService {
  final ClientApiService _clientApi = Get.find<ClientApiService>();

  // VPN engine instance
  final VpnClientEngine _engine = VpnClientEngine();

  // Stats monitoring timer
  Timer? _statsTimer;

  final _status = ConnectionStatus.disconnected.obs;
  final _stats = ConnectionStats().obs;

  // Store current configs
  List<ServerConfigPayload>? _currentConfigs;
  List<ServerConfigPayload>? _fallbackConfigs;
  int _currentConfigIndex = 0;

  ConnectionStatus get status => _status.value;
  ConnectionStats get stats => _stats.value;

  Stream<ConnectionStatus> get statusStream => _status.stream;
  Stream<ConnectionStats> get statsStream => _stats.stream;

  /// Initialize VPN engine
  Future<void> initialize() async {
    try {
      await _engine.initialize(
        appGroup: 'group.com.guardmi.vpn', // iOS app group for VPN extension
      );

      // Listen to engine status changes
      _engine.statusStream.listen((status) {
        _updateStatus(status);
      });

      print('VPN Service initialized successfully');
    } catch (e) {
      print('VPN Service initialization error: $e');
      // Continue anyway - some platforms may not need full init
    }
  }

  /// Update connection status based on engine status
  void _updateStatus(String engineStatus) {
    switch (engineStatus.toLowerCase()) {
      case 'connected':
        _status.value = ConnectionStatus.connected;
        break;
      case 'connecting':
        _status.value = ConnectionStatus.connecting;
        break;
      case 'disconnecting':
        _status.value = ConnectionStatus.disconnecting;
        break;
      case 'disconnected':
        _status.value = ConnectionStatus.disconnected;
        _stopStatsMonitoring();
        break;
      default:
        print('Unknown engine status: $engineStatus');
    }
  }

  /// Connect to VPN server using API session
  Future<bool> connect(
    VpnServer server, {
    required bool isPremium,
    required String protocol,
    required String category,
    String? ipLocationCountryCode,
    String? ipLocationIspAsnCode,
    String? telephonyLocation,
  }) async {
    try {
      _status.value = ConnectionStatus.connecting;

      // Create VPN session through API
      print('Creating VPN session for ${server.country} ($category) with protocol: $protocol');
      final sessionResponse = await _clientApi.createSession(
        isPremium: isPremium,
        targetVpnLocation: server.id, // country code
        protocol: protocol,
        serverCategory: category,
        ipLocationCountryCode: ipLocationCountryCode,
        ipLocationIspAsnCode: ipLocationIspAsnCode,
        telephonyLocation: telephonyLocation,
      );

      // Store configs for potential fallback
      _currentConfigs = sessionResponse.configs;
      _fallbackConfigs = sessionResponse.fallbackConfigs;
      _currentConfigIndex = 0;

      if (_currentConfigs == null || _currentConfigs!.isEmpty) {
        throw Exception('No server configurations received from API');
      }

      print('Received ${_currentConfigs!.length} configs, ${_fallbackConfigs?.length ?? 0} fallback configs');

      // Try to connect with the first config
      final success = await _connectWithConfig(_currentConfigs![0]);

      if (success) {
        print('Successfully connected to ${server.displayName}');
        _status.value = ConnectionStatus.connected;
        _startStatsMonitoring();

        // Submit connection log
        await _submitConnectionLog(
          isConnected: true,
          server: server,
          category: category,
        );

        return true;
      } else {
        // Try fallback configs if primary fails
        return await _tryFallbackConfigs();
      }
    } catch (e) {
      print('Connection error: $e');
      _status.value = ConnectionStatus.error;

      // Submit failed connection log
      await _submitConnectionLog(
        isConnected: false,
        server: server,
        category: category,
      );

      return false;
    }
  }

  /// Connect using a specific config
  Future<bool> _connectWithConfig(ServerConfigPayload config) async {
    try {
      print('Attempting connection to ${config.ip}:${config.port} using ${config.protocol}');

      // Prefer config_link (standard V2Ray URL format: vless://, vmess://, etc.)
      String? configToUse = config.configLink ?? config.configStr;

      if (configToUse == null || configToUse.isEmpty) {
        print('No valid config available for connection');
        return false;
      }

      // Import config into V2Ray engine
      final importSuccess = await _engine.importConfig(configToUse);
      if (!importSuccess) {
        print('Failed to import config');
        return false;
      }

      // Connect using the imported config
      final connectSuccess = await _engine.connect();
      if (!connectSuccess) {
        print('Failed to establish VPN connection');
        return false;
      }

      print('Successfully connected to ${config.targetVpnLocationName}');
      return true;
    } catch (e) {
      print('Config connection failed: $e');
      return false;
    }
  }

  /// Try fallback configs if primary connection fails
  Future<bool> _tryFallbackConfigs() async {
    if (_fallbackConfigs == null || _fallbackConfigs!.isEmpty) {
      print('No fallback configs available');
      _status.value = ConnectionStatus.error;
      return false;
    }

    print('Trying ${_fallbackConfigs!.length} fallback configs...');

    for (var i = 0; i < _fallbackConfigs!.length; i++) {
      final config = _fallbackConfigs![i];
      print('Trying fallback config ${i + 1}/${_fallbackConfigs!.length}');

      final success = await _connectWithConfig(config);
      if (success) {
        print('Connected successfully with fallback config $i');
        _status.value = ConnectionStatus.connected;
        _startStatsMonitoring();
        return true;
      }
    }

    print('All fallback configs failed');
    _status.value = ConnectionStatus.error;
    return false;
  }

  /// Disconnect from VPN
  Future<void> disconnect() async {
    try {
      _status.value = ConnectionStatus.disconnecting;

      // Stop stats monitoring
      _stopStatsMonitoring();

      // Disconnect from V2Ray engine
      await _engine.disconnect();

      _status.value = ConnectionStatus.disconnected;

      // Reset stats
      _stats.value = ConnectionStats();

      // Clear configs
      _currentConfigs = null;
      _fallbackConfigs = null;
      _currentConfigIndex = 0;

      print('Disconnected from VPN');
    } catch (e) {
      print('Disconnection error: $e');
      _status.value = ConnectionStatus.error;
    }
  }

  /// Test server latency (ping)
  Future<int> pingServer(VpnServer server) async {
    try {
      if (server.host != null && server.port != null) {
        // Use engine's ping if available
        final latency = await _engine.ping(server.host!, server.port!);
        return latency;
      }
    } catch (e) {
      print('Ping error: $e');
    }

    // Fallback: estimate based on signal strength
    return (100 / server.signalStrength).round();
  }

  /// Start monitoring connection stats
  void _startStatsMonitoring() {
    // Cancel any existing timer
    _stopStatsMonitoring();

    // Poll stats every 2 seconds
    _statsTimer = Timer.periodic(const Duration(seconds: 2), (_) async {
      try {
        final engineStats = await _engine.getStats();
        if (engineStats != null) {
          _stats.value = ConnectionStats(
            uploadSpeed: engineStats['uploadSpeed'] as int? ?? 0,
            downloadSpeed: engineStats['downloadSpeed'] as int? ?? 0,
            totalUpload: engineStats['totalUpload'] as int? ?? 0,
            totalDownload: engineStats['totalDownload'] as int? ?? 0,
            connectionDuration: engineStats['duration'] as int? ?? 0,
          );
        }
      } catch (e) {
        print('Stats monitoring error: $e');
      }
    });
  }

  /// Stop monitoring connection stats
  void _stopStatsMonitoring() {
    _statsTimer?.cancel();
    _statsTimer = null;
  }

  /// Submit connection log to API
  Future<void> _submitConnectionLog({
    required bool isConnected,
    required VpnServer server,
    required String category,
  }) async {
    try {
      await _clientApi.submitConnectionLog(
        isConnected: isConnected,
        serverCategory: category,
        targetVpnLocation: server.id,
        // TODO: Add more metrics when available
        // connectionDuration: stats.connectionDuration.inSeconds,
        // connectionSpeedUplink: stats.uploadSpeed,
        // connectionSpeedDownlink: stats.downloadSpeed,
      );
    } catch (e) {
      print('Failed to submit connection log: $e');
    }
  }

  /// Parse V2Ray config URL (vmess://, vless://, etc.)
  Future<VpnServer?> parseConfigUrl(String url) async {
    try {
      final config = await _engine.parseConfig(url);
      if (config != null) {
        return VpnServer(
          id: config['id'] as String? ?? '',
          country: config['country'] as String? ?? 'Unknown',
          city: config['city'] as String? ?? '',
          host: config['host'] as String?,
          port: config['port'] as int?,
          protocol: config['protocol'] as String?,
          configUrl: url,
        );
      }
    } catch (e) {
      print('Config parsing error: $e');
    }
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    _stopStatsMonitoring();
    disconnect();
    super.onClose();
  }
}
