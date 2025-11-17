/// API Request and Response Models

// ==================== Client Session API ====================

class CreateClientSessionRequest {
  final String? ipLocationCountryCode;
  final String? ipLocationIspAsnCode;
  final bool isPremium;
  final int noOfServerConfig;
  final String platform;
  final String protocol;
  final bool provideFallback;
  final int retryCount;
  final String? revcatId;
  final String serverCategory;
  final String targetVpnLocation;
  final String? telephonyLocation;

  CreateClientSessionRequest({
    this.ipLocationCountryCode,
    this.ipLocationIspAsnCode,
    required this.isPremium,
    this.noOfServerConfig = 2,
    required this.platform,
    required this.protocol,
    this.provideFallback = true,
    this.retryCount = 0,
    this.revcatId,
    required this.serverCategory,
    required this.targetVpnLocation,
    this.telephonyLocation,
  });

  Map<String, dynamic> toJson() {
    return {
      if (ipLocationCountryCode != null) 'ip_location_country_code': ipLocationCountryCode,
      if (ipLocationIspAsnCode != null) 'ip_location_isp_asn_code': ipLocationIspAsnCode,
      'is_premium': isPremium,
      'no_of_server_config': noOfServerConfig,
      'platform': platform,
      'protocol': protocol,
      'provide_fallback': provideFallback,
      'retry_count': retryCount,
      if (revcatId != null) 'revcat_id': revcatId,
      'server_category': serverCategory,
      'target_vpn_location': targetVpnLocation,
      if (telephonyLocation != null) 'telephony_location': telephonyLocation,
    };
  }
}

class ClientSessionResponse {
  final List<ServerConfigPayload> configs;
  final List<ServerConfigPayload> fallbackConfigs;

  ClientSessionResponse({
    required this.configs,
    required this.fallbackConfigs,
  });

  factory ClientSessionResponse.fromJson(Map<String, dynamic> json) {
    return ClientSessionResponse(
      configs: (json['configs'] as List<dynamic>?)
              ?.map((e) => ServerConfigPayload.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      fallbackConfigs: (json['fallback_configs'] as List<dynamic>?)
              ?.map((e) => ServerConfigPayload.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

class ServerConfigPayload {
  final String clientId;
  final String? configLink;
  final String? configStr;
  final String ip;
  final int port;
  final String protocol;
  final String targetVpnLocationCode;
  final String targetVpnLocationName;

  ServerConfigPayload({
    required this.clientId,
    this.configLink,
    this.configStr,
    required this.ip,
    required this.port,
    required this.protocol,
    required this.targetVpnLocationCode,
    required this.targetVpnLocationName,
  });

  factory ServerConfigPayload.fromJson(Map<String, dynamic> json) {
    return ServerConfigPayload(
      clientId: json['client_id'] as String? ?? '',
      configLink: json['config_link'] as String?,
      configStr: json['config_str'] as String?,
      ip: json['ip'] as String? ?? '',
      port: json['port'] as int? ?? 443,
      protocol: json['protocol'] as String? ?? '',
      targetVpnLocationCode: json['target_vpn_location_code'] as String? ?? '',
      targetVpnLocationName: json['target_vpn_location_name'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'client_id': clientId,
      if (configLink != null) 'config_link': configLink,
      if (configStr != null) 'config_str': configStr,
      'ip': ip,
      'port': port,
      'protocol': protocol,
      'target_vpn_location_code': targetVpnLocationCode,
      'target_vpn_location_name': targetVpnLocationName,
    };
  }
}

// ==================== Client Countries API ====================

class CountryCategoryMeta {
  final String countryCode;
  final String countryName;
  final bool isPremium;
  final List<ProtocolSort> protocols;
  final List<String> supportedApps;

  CountryCategoryMeta({
    required this.countryCode,
    required this.countryName,
    required this.isPremium,
    required this.protocols,
    required this.supportedApps,
  });

  factory CountryCategoryMeta.fromJson(Map<String, dynamic> json) {
    return CountryCategoryMeta(
      countryCode: json['country_code'] as String? ?? '',
      countryName: json['country_name'] as String? ?? '',
      isPremium: json['is_premium'] as bool? ?? false,
      protocols: (json['protocols'] as List<dynamic>?)
              ?.map((e) => ProtocolSort.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      supportedApps: (json['supported_apps'] as List<dynamic>?)
              ?.map((e) => e as String)
              .toList() ??
          [],
    );
  }
}

class ProtocolSort {
  final String protocol;
  final int sortOrder;

  ProtocolSort({
    required this.protocol,
    required this.sortOrder,
  });

  factory ProtocolSort.fromJson(Map<String, dynamic> json) {
    return ProtocolSort(
      protocol: json['protocol'] as String? ?? '',
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }
}

class ServerCategories {
  final List<CountryCategoryMeta> automatic;
  final List<CountryCategoryMeta> general;
  final List<CountryCategoryMeta> streaming;
  final List<CountryCategoryMeta> gaming;
  final List<CountryCategoryMeta> torrent;

  ServerCategories({
    required this.automatic,
    required this.general,
    required this.streaming,
    required this.gaming,
    required this.torrent,
  });

  factory ServerCategories.fromJson(Map<String, dynamic> json) {
    return ServerCategories(
      automatic: (json['automatic'] as List<dynamic>?)
              ?.map((e) => CountryCategoryMeta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      general: (json['general'] as List<dynamic>?)
              ?.map((e) => CountryCategoryMeta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      streaming: (json['streaming'] as List<dynamic>?)
              ?.map((e) => CountryCategoryMeta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      gaming: (json['gaming'] as List<dynamic>?)
              ?.map((e) => CountryCategoryMeta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
      torrent: (json['torrent'] as List<dynamic>?)
              ?.map((e) => CountryCategoryMeta.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }

  List<CountryCategoryMeta> getByCategory(String category) {
    switch (category) {
      case 'automatic':
        return automatic;
      case 'general':
        return general;
      case 'streaming':
        return streaming;
      case 'gaming':
        return gaming;
      case 'torrent':
        return torrent;
      default:
        return automatic;
    }
  }
}

class ListClientCountriesResponse {
  final ServerCategories serverCategories;

  ListClientCountriesResponse({required this.serverCategories});

  factory ListClientCountriesResponse.fromJson(Map<String, dynamic> json) {
    return ListClientCountriesResponse(
      serverCategories: ServerCategories.fromJson(
        json['server_categories'] as Map<String, dynamic>? ?? {},
      ),
    );
  }
}

// ==================== Client Protocols API ====================

class ListClientProtocolsResponse {
  final List<ProtocolSort> protocols;

  ListClientProtocolsResponse({required this.protocols});

  factory ListClientProtocolsResponse.fromJson(Map<String, dynamic> json) {
    return ListClientProtocolsResponse(
      protocols: (json['protocols'] as List<dynamic>?)
              ?.map((e) => ProtocolSort.fromJson(e as Map<String, dynamic>))
              .toList() ??
          [],
    );
  }
}

// ==================== Connection Logs API ====================

class ConnectionLogServer {
  final String id;
  final String name;
  final String ip;
  final int port;
  final String protocol;
  final String uuid;
  final int configId;
  final int sortOrder;
  final int retryCount;

  ConnectionLogServer({
    required this.id,
    required this.name,
    required this.ip,
    required this.port,
    required this.protocol,
    required this.uuid,
    required this.configId,
    required this.sortOrder,
    required this.retryCount,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'ip': ip,
      'port': port,
      'protocol': protocol,
      'uuid': uuid,
      'config_id': configId,
      'sort_order': sortOrder,
      'retry_count': retryCount,
    };
  }
}

class CreateConnectionLogRequest {
  final String platform;
  final String? deviceVendor;
  final String? deviceModel;
  final String? osVersion;
  final String? androidVersion;
  final String? iosVersion;
  final String? ipInfoLocation;
  final String? asnCode;
  final String? telephonyLocation;
  final String? serverCategory;
  final String? targetVpnLocation;
  final bool isConnected;
  final int? connectionDuration;
  final int? connectionSpeedUplink;
  final int? connectionSpeedDownlink;
  final List<ConnectionLogServer>? serverConnOrder;
  final String? rawLog;

  CreateConnectionLogRequest({
    required this.platform,
    this.deviceVendor,
    this.deviceModel,
    this.osVersion,
    this.androidVersion,
    this.iosVersion,
    this.ipInfoLocation,
    this.asnCode,
    this.telephonyLocation,
    this.serverCategory,
    this.targetVpnLocation,
    required this.isConnected,
    this.connectionDuration,
    this.connectionSpeedUplink,
    this.connectionSpeedDownlink,
    this.serverConnOrder,
    this.rawLog,
  });

  Map<String, dynamic> toJson() {
    return {
      'platform': platform,
      if (deviceVendor != null) 'device_vendor': deviceVendor,
      if (deviceModel != null) 'device_model': deviceModel,
      if (osVersion != null) 'os_version': osVersion,
      if (androidVersion != null) 'android_version': androidVersion,
      if (iosVersion != null) 'ios_version': iosVersion,
      if (ipInfoLocation != null) 'ip_info_location': ipInfoLocation,
      if (asnCode != null) 'asn_code': asnCode,
      if (telephonyLocation != null) 'telephony_location': telephonyLocation,
      if (serverCategory != null) 'server_category': serverCategory,
      if (targetVpnLocation != null) 'target_vpn_location': targetVpnLocation,
      'is_connected': isConnected,
      if (connectionDuration != null) 'connection_duration': connectionDuration,
      if (connectionSpeedUplink != null) 'connection_speed_uplink': connectionSpeedUplink,
      if (connectionSpeedDownlink != null) 'connection_speed_downlink': connectionSpeedDownlink,
      if (serverConnOrder != null) 'server_conn_order': serverConnOrder!.map((s) => s.toJson()).toList(),
      if (rawLog != null) 'raw_log': rawLog,
    };
  }
}
