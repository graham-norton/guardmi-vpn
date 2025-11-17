import 'dart:io';
import 'package:get/get.dart';
import 'package:device_info_plus/device_info_plus.dart';
import '../models/api_models.dart';
import '../app/constants/api_constants.dart';
import 'api_service.dart';

/// Service for client-facing API endpoints
class ClientApiService extends GetxService {
  final ApiService _apiService = Get.find<ApiService>();

  String? _deviceModel;
  String? _deviceVendor;
  String? _osVersion;

  Future<ClientApiService> init() async {
    await _getDeviceInfo();
    return this;
  }

  /// Get device information
  Future<void> _getDeviceInfo() async {
    try {
      final deviceInfo = DeviceInfoPlugin();

      if (Platform.isAndroid) {
        final androidInfo = await deviceInfo.androidInfo;
        _deviceModel = androidInfo.model;
        _deviceVendor = androidInfo.manufacturer;
        _osVersion = 'Android ${androidInfo.version.release}';
      } else if (Platform.isIOS) {
        final iosInfo = await deviceInfo.iosInfo;
        _deviceModel = iosInfo.model;
        _deviceVendor = 'Apple';
        _osVersion = 'iOS ${iosInfo.systemVersion}';
      }
    } catch (e) {
      print('Error getting device info: $e');
    }
  }

  String get platform => Platform.isIOS ? 'ios' : 'android';
  String? get deviceModel => _deviceModel;
  String? get deviceVendor => _deviceVendor;
  String? get osVersion => _osVersion;

  /// Fetch available countries by category
  Future<ServerCategories> getCountries({
    required bool isPremium,
    String? ipLocationCountryCode,
    String? ipLocationIspAsnCode,
    String? telephonyLocation,
    String? appVersion,
  }) async {
    try {
      final response = await _apiService.get(
        ApiConstants.clientCountries,
        queryParameters: {
          'is_premium': isPremium,
          'platform': platform,
          if (ipLocationCountryCode != null) 'ip_location_country_code': ipLocationCountryCode,
          if (ipLocationIspAsnCode != null) 'ip_location_isp_asn_code': ipLocationIspAsnCode,
          if (telephonyLocation != null) 'telephony_location': telephonyLocation,
          if (appVersion != null) 'app_version': appVersion,
        },
      );

      final countriesResp = ListClientCountriesResponse.fromJson(response.data);
      return countriesResp.serverCategories;
    } catch (e) {
      print('Error fetching countries: $e');
      rethrow;
    }
  }

  /// Fetch available protocols
  Future<List<ProtocolSort>> getProtocols({
    required bool isPremium,
    String? ipLocationCountryCode,
    String? ipLocationIspAsnCode,
    String? telephonyLocation,
  }) async {
    try {
      final response = await _apiService.get(
        ApiConstants.clientProtocols,
        queryParameters: {
          'is_premium': isPremium,
          'platform': platform,
          if (ipLocationCountryCode != null) 'ip_location_country_code': ipLocationCountryCode,
          if (ipLocationIspAsnCode != null) 'ip_location_isp_asn_code': ipLocationIspAsnCode,
          if (telephonyLocation != null) 'telephony_location': telephonyLocation,
        },
      );

      final protocolsResp = ListClientProtocolsResponse.fromJson(response.data);
      return protocolsResp.protocols;
    } catch (e) {
      print('Error fetching protocols: $e');
      rethrow;
    }
  }

  /// Create VPN session and get server configs
  Future<ClientSessionResponse> createSession({
    required bool isPremium,
    required String targetVpnLocation,
    required String protocol,
    String serverCategory = ApiConstants.categoryAutomatic,
    String? ipLocationCountryCode,
    String? ipLocationIspAsnCode,
    String? telephonyLocation,
    String? revcatId,
    int noOfServerConfig = ApiConstants.defaultServerConfigCount,
    bool provideFallback = ApiConstants.defaultProvideFallback,
    int retryCount = ApiConstants.defaultRetryCount,
  }) async {
    try {
      final request = CreateClientSessionRequest(
        isPremium: isPremium,
        targetVpnLocation: targetVpnLocation,
        protocol: protocol,
        platform: platform,
        serverCategory: serverCategory,
        ipLocationCountryCode: ipLocationCountryCode,
        ipLocationIspAsnCode: ipLocationIspAsnCode,
        telephonyLocation: telephonyLocation,
        revcatId: revcatId,
        noOfServerConfig: noOfServerConfig,
        provideFallback: provideFallback,
        retryCount: retryCount,
      );

      final response = await _apiService.post(
        ApiConstants.clientSession,
        data: request.toJson(),
      );

      return ClientSessionResponse.fromJson(response.data);
    } catch (e) {
      print('Error creating session: $e');
      rethrow;
    }
  }

  /// Submit connection log
  Future<void> submitConnectionLog({
    required bool isConnected,
    String? ipInfoLocation,
    String? asnCode,
    String? telephonyLocation,
    String? serverCategory,
    String? targetVpnLocation,
    int? connectionDuration,
    int? connectionSpeedUplink,
    int? connectionSpeedDownlink,
    List<ConnectionLogServer>? serverConnOrder,
    String? rawLog,
  }) async {
    try {
      final request = CreateConnectionLogRequest(
        platform: platform,
        deviceVendor: _deviceVendor,
        deviceModel: _deviceModel,
        osVersion: _osVersion,
        androidVersion: Platform.isAndroid ? _osVersion : null,
        iosVersion: Platform.isIOS ? _osVersion : null,
        ipInfoLocation: ipInfoLocation,
        asnCode: asnCode,
        telephonyLocation: telephonyLocation,
        serverCategory: serverCategory,
        targetVpnLocation: targetVpnLocation,
        isConnected: isConnected,
        connectionDuration: connectionDuration,
        connectionSpeedUplink: connectionSpeedUplink,
        connectionSpeedDownlink: connectionSpeedDownlink,
        serverConnOrder: serverConnOrder,
        rawLog: rawLog,
      );

      await _apiService.post(
        ApiConstants.clientLogsSubmit,
        data: request.toJson(),
      );

      print('Connection log submitted successfully');
    } catch (e) {
      print('Error submitting connection log: $e');
      // Don't rethrow - logging should not break the app
    }
  }
}
