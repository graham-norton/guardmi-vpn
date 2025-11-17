import 'package:get/get.dart';
import '../models/vpn_server.dart';
import '../models/connection_status.dart';
import '../models/api_models.dart';
import 'client_api_service.dart';

/// VPN Service - V2Ray/Xray Integration with API
///
/// This service wraps the VPN engine (vpnclient_engine_flutter or flutter_v2ray)
/// and integrates with the backend API for server configurations
///
/// For vpnclient_engine_flutter:
/// - import 'package:vpnclient_engine_flutter/vpnclient_engine_flutter.dart';
///
/// For flutter_v2ray:
/// - import 'package:flutter_v2ray/flutter_v2ray.dart';

class VpnService extends GetxService {
  final ClientApiService _clientApi = Get.find<ClientApiService>();

  // VPN engine instance (uncomment based on chosen package)
  // final VpnClientEngine _engine = VpnClientEngine();
  // final FlutterV2ray _v2ray = FlutterV2ray();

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
    // TODO: Initialize VPN engine when package is integrated
    // Example for vpnclient_engine_flutter:
    // await _engine.initialize(
    //   appGroup: 'group.com.guardmi.vpn',
    // );

    // Example for flutter_v2ray:
    // await _v2ray.initializeV2Ray();

    print('VPN Service initialized');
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

      // TODO: Implement actual V2Ray connection based on chosen package
      // Example for flutter_v2ray:
      // if (config.configLink != null) {
      //   await _v2ray.importConfig(config.configLink!);
      //   await _v2ray.connect();
      //   return true;
      // } else if (config.configStr != null) {
      //   await _v2ray.importConfigFromString(config.configStr!);
      //   await _v2ray.connect();
      //   return true;
      // }

      // Simulate connection for now
      await Future.delayed(const Duration(seconds: 2));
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

      // TODO: Implement actual disconnection
      // Example for vpnclient_engine_flutter:
      // await _engine.disconnect();

      // Example for flutter_v2ray:
      // await _v2ray.disconnect();

      // Simulate disconnection
      await Future.delayed(const Duration(seconds: 1));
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
    // TODO: Implement actual ping
    // Example for vpnclient_engine_flutter:
    // final latency = await _engine.ping(server.host ?? '', server.port ?? 443);
    // return latency;

    // Simulate ping based on signal strength
    await Future.delayed(const Duration(milliseconds: 500));
    return (100 / server.signalStrength).round();
  }

  /// Start monitoring connection stats
  void _startStatsMonitoring() {
    // TODO: Implement real-time stats monitoring
    // Example:
    // _engine.statsStream.listen((stats) {
    //   _stats.value = ConnectionStats(
    //     uploadSpeed: stats.uploadSpeed,
    //     downloadSpeed: stats.downloadSpeed,
    //     totalUpload: stats.totalUpload,
    //     totalDownload: stats.totalDownload,
    //     connectionDuration: stats.duration,
    //   );
    // });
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
    // TODO: Implement config parsing
    // Example for flutter_v2ray:
    // final config = await _v2ray.parseUrl(url);
    // return VpnServer.fromJson(config);
    return null;
  }

  @override
  void onInit() {
    super.onInit();
    initialize();
  }

  @override
  void onClose() {
    disconnect();
    super.onClose();
  }
}
