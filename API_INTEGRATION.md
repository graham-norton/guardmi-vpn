# API Integration Guide

## Overview

The Flutter app has been fully integrated with your V2Ray backend API at `https://ryn-api-v3.kalagato.co`.

## API Services Implemented

### 1. ApiService (`lib/services/api_service.dart`)
Base HTTP client using Dio with:
- Automatic retry logic
- Request/response logging
- Error handling
- Timeout configuration (30s)

### 2. ClientApiService (`lib/services/client_api_service.dart`)
Client-facing API endpoints:

#### GET /api/client/v1/countries
Fetches available server countries by category
```dart
final categories = await _clientApi.getCountries(
  isPremium: true,
  ipLocationCountryCode: 'US',
  // ... other params
);
```

#### GET /api/client/v1/protocols
Fetches available VPN protocols
```dart
final protocols = await _clientApi.getProtocols(
  isPremium: true,
);
```

#### POST /api/client/v1/session
**Most Important** - Creates VPN session and returns server configs
```dart
final session = await _clientApi.createSession(
  isPremium: true,
  targetVpnLocation: 'DE', // country code
  protocol: 'ping_network_vless_v1',
  serverCategory: 'automatic',
);
// Returns: configs[] and fallback_configs[]
```

#### POST /api/client/v1/logs/submit
Submits connection logs
```dart
await _clientApi.submitConnectionLog(
  isConnected: true,
  targetVpnLocation: 'DE',
  connectionDuration: 120,
);
```

## Data Models

### API Request/Response Models (`lib/models/api_models.dart`)

**ServerConfigPayload** - VPN configuration from API:
```dart
{
  "client_id": "uuid",
  "config_link": "vless://...",  // V2Ray config URL
  "config_str": "...",           // Full config string
  "ip": "78.129.237.26",
  "port": 443,
  "protocol": "ping_network_vless_v1",
  "target_vpn_location_code": "DE",
  "target_vpn_location_name": "Germany"
}
```

**CountryCategoryMeta** - Country with protocols and apps:
```dart
{
  "country_code": "US",
  "country_name": "United States",
  "is_premium": false,
  "protocols": [
    {"protocol": "ping_network_vless_v1", "sort_order": 1},
    {"protocol": "ryn_vless_v1", "sort_order": 2}
  ],
  "supported_apps": ["netflix", "hulu", ...]
}
```

### Server Categories
- `automatic` - Best server for user
- `general` - Standard VPN servers
- `streaming` - Netflix, Hulu, etc.
- `gaming` - Low latency
- `torrent` - P2P optimized

### Supported Protocols
- `ping_network_vless_v1` - VLESS (Ping Network)
- `ryn_vless_v1` - VLESS (RYN)
- `ryn_vmess_v1` - VMess (RYN)
- `ryn_wireguard_v1` - WireGuard (RYN)
- `ryn_dual_http_stream_pad_proxy` - HTTP Stream (Dual)
- `ryn_single_http_stream_pad_proxy` - HTTP Stream (Single)
- `sentinel_vmess_v1` - VMess (Sentinel)
- `sentinel_wireguard_v1` - WireGuard (Sentinel)

## Controllers

### ServerController (`lib/controllers/server_controller.dart`)
- Loads server lists from API on init
- Organizes servers by category (automatic, general, streaming, gaming, torrent)
- Separates free vs premium servers
- Methods:
  - `loadServers()` - Fetch from API
  - `refreshServers()` - Reload
  - `setCategory(category)` - Switch category
  - `getBestProtocolForCountry(code)` - Get optimal protocol
  - `getProtocolsForCountry(code)` - Get all protocols

### VpnController (`lib/controllers/vpn_controller.dart`)
Updated to use API session:
```dart
await vpnController.connect(
  server,
  isPremium: true,
  protocol: 'ping_network_vless_v1',
  category: 'automatic',
);
```

## VPN Service

### VpnService (`lib/services/vpn_service.dart`)
Integration flow:
1. Call API to create session
2. Receive `configs[]` and `fallback_configs[]`
3. Try connecting with first config using `config_link` or `config_str`
4. If fails, try fallback configs
5. Submit connection log to API

**TODO:** Implement actual V2Ray connection
```dart
// Option 1: flutter_v2ray
if (config.configLink != null) {
  await _v2ray.importConfig(config.configLink!);
  await _v2ray.connect();
}

// Option 2: vpnclient_engine_flutter
// Parse config and use engine
```

## Constants

### ApiConstants (`lib/app/constants/api_constants.dart`)
```dart
static const String baseUrl = 'https://ryn-api-v3.kalagato.co';
static const String clientSession = '/api/client/v1/session';
// ... all endpoints and protocol names
```

### AppConstants (`lib/app/constants/app_constants.dart`)
AdMob IDs, storage keys, pricing plans

## Setup Requirements

### 1. Dependencies (pubspec.yaml)
```yaml
dependencies:
  dio: ^5.4.0                    # HTTP client
  device_info_plus: ^10.0.1      # Device info for logs
  get_storage: ^2.1.1            # Local storage
  get: ^4.6.6                    # State management
```

### 2. V2Ray Package (Choose One)

**Option A: flutter_v2ray** (Recommended for simplicity)
```yaml
flutter_v2ray: ^1.0.10
```
- ✅ Simple API
- ✅ Supports VLESS, VMess
- ❌ iOS requires purchase

**Option B: vpnclient_engine_flutter** (Recommended for features)
```yaml
vpnclient_engine_flutter: ^0.1.0
```
- ✅ Multi-protocol (VLESS, VMess, WireGuard, Reality)
- ✅ iOS supported
- ❌ GPL license (must open-source)

### 3. Platform Permissions

**Android** (`android/app/src/main/AndroidManifest.xml`):
```xml
<uses-permission android:name="android.permission.INTERNET" />
<uses-permission android:name="android.permission.FOREGROUND_SERVICE" />
```

**iOS** (`ios/Runner/Info.plist`):
```xml
<key>UIBackgroundModes</key>
<array>
    <string>network-authentication</string>
</array>
```

## Testing

### 1. Test Server Loading
```dart
final controller = Get.find<ServerController>();
await controller.loadServers();
print('Loaded ${controller.allServers.length} servers');
```

### 2. Test Session Creation
```dart
final session = await ClientApiService().createSession(
  isPremium: false,
  targetVpnLocation: 'US',
  protocol: 'ping_network_vless_v1',
  serverCategory: 'automatic',
);
print('Got ${session.configs.length} configs');
```

### 3. Test with Real V2Ray Engine
Once V2Ray package is installed:
1. Uncomment VPN engine initialization in `vpn_service.dart`
2. Uncomment connection logic in `_connectWithConfig()`
3. Test connection with a real server

## User Location Detection (TODO)

Add these for better server selection:
```dart
// IP-based location (use geoip API or service)
String? ipLocationCountryCode = await GeoIP.getCountryCode();
String? ipLocationIspAsnCode = await GeoIP.getISP();

// Telephony-based (SIM card country)
import 'package:telephony/telephony.dart';
String? telephonyLocation = await Telephony.getSimCountryCode();

// Pass to API calls
await clientApi.getCountries(
  ipLocationCountryCode: ipLocationCountryCode,
  telephonyLocation: telephonyLocation,
);
```

## Next Steps

1. **Choose V2Ray Package**
   - Test flutter_v2ray vs vpnclient_engine_flutter
   - Add to pubspec.yaml
   - Uncomment imports in vpn_service.dart

2. **Implement V2Ray Connection**
   - Update `_connectWithConfig()` in vpn_service.dart
   - Parse `config_link` (vless://, vmess://)
   - Or use `config_str` directly

3. **Add Location Detection**
   - IP geolocation API
   - Telephony API for SIM country
   - Pass to server selection

4. **Test End-to-End**
   - Load servers from API ✅
   - Select server ✅
   - Create session ✅
   - Connect with V2Ray engine ⏳
   - Monitor connection stats ⏳
   - Submit logs ✅

5. **Production Readiness**
   - Replace AdMob test IDs
   - Add error handling/retry logic
   - Implement connection health checks
   - Add reconnection on network change
   - Handle VPN permission requests

## Troubleshooting

### API Returns 404 "No servers found"
- Check user's premium status
- Verify target country code is valid
- Check protocol is supported for that country
- Try different server category

### Connection Fails
- Verify V2Ray engine is initialized
- Check `config_link` format is valid
- Try fallback configs
- Check network permissions
- Review VPN service logs

### Server List Empty
- Check internet connection
- Verify API base URL is correct
- Check GetStorage is initialized
- Review ApiService error logs

## API Response Examples

### Create Session Response
```json
{
  "configs": [
    {
      "client_id": "f4998fcb-798f-49c3-8adb-38060f6ee252",
      "config_link": "vless://uuid@78.129.237.26:443?...",
      "ip": "78.129.237.26",
      "port": 443,
      "protocol": "ping_network_vless_v1",
      "target_vpn_location_code": "DE",
      "target_vpn_location_name": "Germany"
    }
  ],
  "fallback_configs": [...]
}
```

### Countries Response
```json
{
  "server_categories": {
    "automatic": [
      {
        "country_code": "US",
        "country_name": "United States",
        "is_premium": false,
        "protocols": [
          {"protocol": "ping_network_vless_v1", "sort_order": 1}
        ],
        "supported_apps": ["netflix", "hulu"]
      }
    ],
    "general": [...],
    "streaming": [...],
    "gaming": [...],
    "torrent": [...]
  }
}
```

---

**Status:** API integration complete ✅
**TODO:** V2Ray engine implementation (waiting for package choice)
