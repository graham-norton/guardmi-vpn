class ApiConstants {
  // Base URL
  static const String baseUrl = 'https://ryn-api-v3.kalagato.co';

  // Client API endpoints
  static const String clientCountries = '/api/client/v1/countries';
  static const String clientProtocols = '/api/client/v1/protocols';
  static const String clientSession = '/api/client/v1/session';
  static const String clientLogsSubmit = '/api/client/v1/logs/submit';

  // Server categories
  static const String categoryAutomatic = 'automatic';
  static const String categoryGeneral = 'general';
  static const String categoryStreaming = 'streaming';
  static const String categoryGaming = 'gaming';
  static const String categoryTorrent = 'torrent';

  // Protocols
  static const String protocolPingNetworkVlessV1 = 'ping_network_vless_v1';
  static const String protocolRynVlessV1 = 'ryn_vless_v1';
  static const String protocolRynVmessV1 = 'ryn_vmess_v1';
  static const String protocolRynWireguardV1 = 'ryn_wireguard_v1';
  static const String protocolRynDualHttpStream = 'ryn_dual_http_stream_pad_proxy';
  static const String protocolRynSingleHttpStream = 'ryn_single_http_stream_pad_proxy';
  static const String protocolSentinelVmessV1 = 'sentinel_vmess_v1';
  static const String protocolSentinelWireguardV1 = 'sentinel_wireguard_v1';

  // Default values
  static const int defaultRetryCount = 0;
  static const int defaultServerConfigCount = 2;
  static const bool defaultProvideFallback = true;
}
