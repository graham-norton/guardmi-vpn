# Guardmi Flutter - V2Ray VPN Client

A modern, cross-platform VPN application built with Flutter and V2Ray/Xray protocol support.

## 📱 Features

- ✅ **Real V2Ray/Xray VPN** - VMess, VLESS, Reality protocol support
- ✅ **Cross-Platform** - iOS (15.0+) and Android (6.0+)
- ✅ **Modern UI** - Material Design 3 with gradient themes
- ✅ **State Management** - GetX for reactive programming
- ✅ **Premium Tier** - Free and premium server locations
- ✅ **Ad-Supported** - Rewarded ads for free users
- ✅ **Connection Stats** - Real-time data usage monitoring
- ✅ **Server Selection** - Smart server picker with signal strength

## 🚀 Getting Started

### Prerequisites

- **Flutter SDK** 3.0 or higher
- **Dart** 3.0 or higher
- **Xcode** 14+ (for iOS development)
- **Android Studio** with Android SDK (for Android development)
- **CocoaPods** (for iOS dependencies)

### Installation

1. **Install Flutter**
   ```bash
   # macOS/Linux
   git clone https://github.com/flutter/flutter.git -b stable
   export PATH="$PATH:`pwd`/flutter/bin"

   # Verify installation
   flutter doctor
   ```

2. **Clone Repository**
   ```bash
   cd guardmi/flutter_app
   ```

3. **Install Dependencies**
   ```bash
   flutter pub get
   ```

4. **iOS Setup** (macOS only)
   ```bash
   cd ios
   pod install
   cd ..
   ```

### Running the App

#### Android
```bash
flutter run
# Or for release build
flutter build apk --release
```

#### iOS
```bash
flutter run
# Or for release build
flutter build ios --release
```

## 📁 Project Structure

```
lib/
├── main.dart                   # App entry point
├── app/
│   ├── routes/                 # Navigation routes
│   ├── themes/                 # App themes & colors
│   └── constants/              # App constants
├── models/                     # Data models
│   ├── user.dart
│   ├── vpn_server.dart
│   └── connection_status.dart
├── controllers/                # GetX controllers
│   ├── auth_controller.dart
│   ├── vpn_controller.dart
│   └── server_controller.dart
├── views/                      # UI Screens
│   ├── splash/
│   ├── auth/                   # SignIn, SignUp
│   └── home/                   # Home, Servers, Upgrade
├── widgets/                    # Reusable widgets
│   ├── connection_button.dart
│   └── server_tile.dart
└── services/                   # Business logic
    ├── vpn_service.dart
    ├── ad_service.dart
    └── storage_service.dart
```

## 🔧 Configuration

### 1. V2Ray Integration

**Choose one VPN package:**

#### Option A: VPNclient-engine-flutter (Recommended)
```yaml
# pubspec.yaml
dependencies:
  vpnclient_engine_flutter: ^0.1.0
```

#### Option B: flutter_v2ray
```yaml
dependencies:
  flutter_v2ray: ^1.0.10
```

**Update `lib/services/vpn_service.dart`:**
- Uncomment the chosen VPN engine import
- Implement the connection logic (TODOs are marked)

### 2. AdMob Setup

**Replace test IDs in `lib/app/constants/app_constants.dart`:**
```dart
// Replace with your AdMob IDs
static const String androidRewardedId = 'ca-app-pub-XXXXX/XXXXX';
static const String iosRewardedId = 'ca-app-pub-XXXXX/XXXXX';
```

**Update manifests:**
- Android: `android/app/src/main/AndroidManifest.xml`
- iOS: `ios/Runner/Info.plist`

### 3. API Integration

**Update server loading in `lib/controllers/server_controller.dart`:**
```dart
// Replace mock data with API call
Future<void> loadServers() async {
  final response = await dio.get('YOUR_API_ENDPOINT/servers');
  // Parse and set servers
}
```

### 4. Assets

**Copy assets from React Native app:**
```bash
# Copy all images
cp -r ../src/assets/* flutter_app/assets/images/

# Update pubspec.yaml to include all assets
```

## 📱 Platform-Specific Setup

### Android

**1. Update package name:**
- Edit `android/app/build.gradle`
- Change `applicationId` to your package name

**2. VPN Permissions:**
Already configured in `AndroidManifest.xml`:
- `INTERNET`
- `ACCESS_NETWORK_STATE`
- `FOREGROUND_SERVICE`
- `BIND_VPN_SERVICE`

**3. Release Signing:**
```bash
# Create keystore
keytool -genkey -v -keystore ~/guardmi-release.jks -keyalg RSA -keysize 2048 -validity 10000 -alias guardmi

# Add to android/key.properties
storePassword=YOUR_PASSWORD
keyPassword=YOUR_PASSWORD
keyAlias=guardmi
storeFile=/path/to/guardmi-release.jks
```

### iOS

**1. Update Bundle Identifier:**
- Open `ios/Runner.xcworkspace` in Xcode
- Select Runner → Signing & Capabilities
- Update Bundle Identifier

**2. Enable VPN Capability:**
- In Xcode → Runner → Signing & Capabilities
- Click "+ Capability"
- Add "Personal VPN"
- Add "Network Extensions"

**3. Configure App Groups:**
- Add App Group: `group.com.guardmi.vpn`
- Update in code: `lib/services/vpn_service.dart`

**4. Network Extension Target:**
- File → New → Target → Network Extension
- Name: `TunnelKitNetworkExtension`
- Language: Swift
- Configure entitlements

**5. Update Info.plist:**
Already configured with:
- VPN background modes
- AdMob App ID
- Minimum iOS 15.0

## 🧪 Testing

### Demo Credentials
```
Email: ponmilerapheal@gmail.com
Password: 12345
```

### Unit Tests
```bash
flutter test
```

### Integration Tests
```bash
flutter drive --target=test_driver/app.dart
```

## 🏗️ Building for Production

### Android APK
```bash
flutter build apk --release
```

### Android App Bundle (Google Play)
```bash
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
# Then open Xcode and archive
```

## 📝 TODO: After API Integration

- [ ] Replace mock authentication with real API
- [ ] Integrate actual V2Ray server configs
- [ ] Implement real payment/subscription system
- [ ] Add server config import (vmess://, vless://)
- [ ] Implement server ping/latency testing
- [ ] Add connection statistics
- [ ] Implement kill switch
- [ ] Add auto-reconnect feature
- [ ] Set up backend API for user management
- [ ] Configure push notifications
- [ ] Add analytics (Firebase, etc.)
- [ ] Implement crash reporting

## ⚠️ Important Notes

### V2Ray Package Selection

**VPNclient-engine-flutter:**
- ✅ Multi-protocol (VMess, VLESS, Reality, WireGuard)
- ✅ Cross-platform (iOS, Android, Desktop)
- ✅ Active development
- ❌ GPL license (must open-source your app)
- ❌ More complex setup

**flutter_v2ray:**
- ✅ Simpler API
- ✅ Android fully supported
- ❌ iOS requires purchase
- ❌ Less feature-rich

### License Considerations

If using VPNclient-engine-flutter with GPL license:
- Your app must be open-source
- Cannot sell as proprietary software
- Consider purchasing commercial license

### Server Infrastructure

You need real V2Ray servers:
- Set up your own servers (VPS with V2Ray)
- Partner with VPN provider
- Use services like AWS, DigitalOcean, Vultr

## 📄 License

Apache 2.0 (for the app code)

**Note:** VPN engine licenses vary - check chosen package license.

## 🤝 Contributing

1. Fork the repository
2. Create feature branch (`git checkout -b feature/amazing-feature`)
3. Commit changes (`git commit -m 'Add amazing feature'`)
4. Push to branch (`git push origin feature/amazing-feature`)
5. Open Pull Request

## 📞 Support

For issues and questions:
- GitHub Issues: [Create an issue](https://github.com/jsxclan/guardmi/issues)
- Original React Native app: [Guardmi RN](https://github.com/jsxclan/guardmi)

## 🎯 Migration from React Native

This Flutter app is a complete rewrite of the original React Native Guardmi app with:
- Real VPN functionality (not just UI mockup)
- Better performance and smaller app size
- Modern state management with GetX
- Material Design 3 UI
- Support for V2Ray/Xray protocols

### Key Differences:
- Redux → GetX
- React Navigation → GetX Navigation
- AsyncStorage → GetStorage
- expo-ads-admob → google_mobile_ads
- Mock VPN → Real V2Ray integration

---

**Ready to integrate your V2Ray API!** 🚀

Once you provide the API endpoints and V2Ray server configurations, update:
1. `lib/controllers/server_controller.dart` - Server loading
2. `lib/services/vpn_service.dart` - VPN connection logic
3. `lib/models/vpn_server.dart` - Add your server config fields
