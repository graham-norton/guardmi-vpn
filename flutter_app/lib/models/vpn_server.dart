class VpnServer {
  final String id;
  final String country;
  final String city;
  final String flagIcon;
  final int signalStrength; // 1-4 bars
  final bool isPremium;

  // V2Ray/Xray configuration
  final String? protocol; // vmess, vless, reality, shadowsocks, trojan
  final String? host;
  final int? port;
  final String? uuid;
  final String? alterId;
  final String? security;
  final String? network; // tcp, ws, h2, quic
  final String? path;
  final String? tls;

  // Or full config string
  final String? configUrl; // vmess://, vless://, etc.

  VpnServer({
    required this.id,
    required this.country,
    required this.city,
    required this.flagIcon,
    this.signalStrength = 4,
    this.isPremium = false,
    this.protocol,
    this.host,
    this.port,
    this.uuid,
    this.alterId,
    this.security,
    this.network,
    this.path,
    this.tls,
    this.configUrl,
  });

  // Display name for UI
  String get displayName => '$country - $city';

  // Convert to JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'country': country,
      'city': city,
      'flagIcon': flagIcon,
      'signalStrength': signalStrength,
      'isPremium': isPremium,
      'protocol': protocol,
      'host': host,
      'port': port,
      'uuid': uuid,
      'alterId': alterId,
      'security': security,
      'network': network,
      'path': path,
      'tls': tls,
      'configUrl': configUrl,
    };
  }

  // Create from JSON
  factory VpnServer.fromJson(Map<String, dynamic> json) {
    return VpnServer(
      id: json['id'] ?? '',
      country: json['country'] ?? '',
      city: json['city'] ?? '',
      flagIcon: json['flagIcon'] ?? '',
      signalStrength: json['signalStrength'] ?? 4,
      isPremium: json['isPremium'] ?? false,
      protocol: json['protocol'],
      host: json['host'],
      port: json['port'],
      uuid: json['uuid'],
      alterId: json['alterId'],
      security: json['security'],
      network: json['network'],
      path: json['path'],
      tls: json['tls'],
      configUrl: json['configUrl'],
    );
  }

  // Create from API CountryCategoryMeta
  factory VpnServer.fromCountryMeta(dynamic countryMeta, String category) {
    return VpnServer(
      id: countryMeta.countryCode ?? '',
      country: countryMeta.countryName ?? '',
      city: '', // API doesn't provide city
      flagIcon: (countryMeta.countryCode as String?)?.toLowerCase() ?? '',
      signalStrength: 4,
      isPremium: countryMeta.isPremium ?? false,
    );
  }

  // Create from API ServerConfigPayload
  factory VpnServer.fromServerConfig(dynamic config) {
    return VpnServer(
      id: config.clientId ?? '',
      country: config.targetVpnLocationName ?? '',
      city: '',
      flagIcon: (config.targetVpnLocationCode as String?)?.toLowerCase() ?? '',
      signalStrength: 4,
      isPremium: false,
      protocol: config.protocol,
      host: config.ip,
      port: config.port,
      configUrl: config.configLink ?? config.configStr,
    );
  }

  // Copy with
  VpnServer copyWith({
    String? id,
    String? country,
    String? city,
    String? flagIcon,
    int? signalStrength,
    bool? isPremium,
    String? protocol,
    String? host,
    int? port,
    String? uuid,
    String? alterId,
    String? security,
    String? network,
    String? path,
    String? tls,
    String? configUrl,
  }) {
    return VpnServer(
      id: id ?? this.id,
      country: country ?? this.country,
      city: city ?? this.city,
      flagIcon: flagIcon ?? this.flagIcon,
      signalStrength: signalStrength ?? this.signalStrength,
      isPremium: isPremium ?? this.isPremium,
      protocol: protocol ?? this.protocol,
      host: host ?? this.host,
      port: port ?? this.port,
      uuid: uuid ?? this.uuid,
      alterId: alterId ?? this.alterId,
      security: security ?? this.security,
      network: network ?? this.network,
      path: path ?? this.path,
      tls: tls ?? this.tls,
      configUrl: configUrl ?? this.configUrl,
    );
  }
}
