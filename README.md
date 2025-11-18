# Guardmi - Flutter VPN Application
[![made with Flutter](https://img.shields.io/badge/MADE%20WITH%20FLUTTER-02569B.svg?style=for-the-badge&logo=flutter&labelColor=02569B&logoWidth=20)](https://flutter.dev)
[![supports iOS and Android](https://img.shields.io/badge/Platforms-iOS%20%7C%20Android-4630EB.svg?style=for-the-badge&logo=flutter&labelColor=02569B&logoColor=fff)](https://flutter.dev)
![License](https://img.shields.io/github/license/jsxclan/guardmi?style=for-the-badge)

![Guardmi](https://repository-images.githubusercontent.com/373394426/71b88f00-c43a-11eb-9525-77bf2266da19)

A modern, feature-rich VPN application built with Flutter, supporting V2Ray/Xray protocols with advanced features including subscription management, onboarding flow, and polished animations.

# Features

## 🚀 Core Features
- **V2Ray/Xray Protocol Support** - Multiple protocol support (VLESS, VMess, WireGuard, Reality)
- **Cross-Platform** - iOS and Android support
- **Multi-Server Categories** - Automatic, General, Streaming, Gaming, Torrent
- **Connection Statistics** - Real-time upload/download speed and data tracking
- **Server Fallback** - Automatic fallback to backup servers on connection failure
- **Premium Subscriptions** - RevenueCat integration with remote paywall configuration

## 🎨 User Experience
- **Onboarding Flow** - Beautiful 5-page introduction for first-time users
- **Micro Interactions** - Polished animations throughout the app
- **Animated VPN Button** - Status-based animations (pulsing, rotating, success)
- **Haptic Feedback** - Tactile feedback on all interactions
- **Dark Mode Support** - Light and dark theme support

## 💳 Monetization
- **RevenueCat Integration** - Complete subscription management
- **Remote Paywall** - Configure paywall design from dashboard without app updates
- **A/B Testing** - Test different paywall variants
- **Ad Support** - Google Mobile Ads for free users
- **Restore Purchases** - Built-in purchase restoration

## 🔐 Technical Features
- **State Management** - GetX for reactive state management
- **Local Storage** - GetStorage for persistent data
- **API Integration** - Complete backend API integration with Dio
- **Connection Logs** - Automatic logging to backend
- **Device Info** - Device identification for analytics

# Installation

## Prerequisites
- Flutter SDK (3.0.0 or higher)
- Dart SDK
- Android Studio / Xcode
- RevenueCat account (for subscriptions)
- Google Play Console / App Store Connect (for distribution)

## Setup

Clone the repository:
```bash
git clone https://github.com/jsxclan/guardmi.git
cd guardmi
```

Navigate to the Flutter app directory:
```bash
cd flutter_app
```

Install dependencies:
```bash
flutter pub get
```

## Configuration

### 1. RevenueCat Setup
Update API keys in `lib/services/revenue_cat_service.dart`:
```dart
// Android (already configured)
configuration = PurchasesConfiguration('goog_kETCMWUGkTlHtQhSDWCjSbAGPSy');

// iOS (update when ready)
configuration = PurchasesConfiguration('appl_YOUR_IOS_API_KEY');
```

Configure dashboard:
1. Create entitlement: `pro`
2. Create products in Google Play Console / App Store Connect
3. Link products to `pro` entitlement
4. Configure paywall in RevenueCat dashboard

See `REVENUECAT_SETUP.md` and `REVENUECAT_DASHBOARD_SETUP.md` for detailed instructions.

### 2. AdMob Setup
Replace test AdMob IDs in `lib/app/constants/app_constants.dart` with your production IDs.

### 3. API Configuration
The app is configured to use the backend API at `https://ryn-api-v3.kalagato.co`.
Update if needed in `lib/app/constants/api_constants.dart`.

## Run

### Android
```bash
flutter run
```

### iOS
```bash
flutter run
cd ios && pod install && cd ..
flutter run
```

### Build Release

Android APK:
```bash
flutter build apk --release
```

Android App Bundle:
```bash
flutter build appbundle --release
```

iOS:
```bash
flutter build ipa --release
```

# Project Structure

```
flutter_app/
├── lib/
│   ├── app/
│   │   ├── constants/       # App-wide constants
│   │   ├── routes/          # Navigation routes
│   │   ├── screens/         # Onboarding, Paywall screens
│   │   ├── themes/          # App themes
│   │   ├── utils/           # Animation constants, helpers
│   │   └── widgets/         # Reusable animated widgets
│   ├── controllers/         # GetX controllers
│   │   ├── auth_controller.dart
│   │   ├── server_controller.dart
│   │   └── vpn_controller.dart
│   ├── models/              # Data models
│   │   ├── api_models.dart
│   │   ├── connection_status.dart
│   │   ├── user.dart
│   │   └── vpn_server.dart
│   ├── services/            # Business logic services
│   │   ├── api_service.dart
│   │   ├── client_api_service.dart
│   │   ├── revenue_cat_service.dart
│   │   ├── storage_service.dart
│   │   └── vpn_service.dart
│   ├── views/               # UI screens
│   │   ├── auth/            # Sign in/up screens
│   │   ├── home/            # Main app screens
│   │   └── splash/          # Splash screen
│   └── main.dart            # App entry point
├── android/                 # Android native code
├── ios/                     # iOS native code
└── pubspec.yaml            # Dependencies
```

# Dependencies

## Core
- [flutter](https://flutter.dev) - UI framework
- [get](https://pub.dev/packages/get) ^4.6.6 - State management and navigation
- [get_storage](https://pub.dev/packages/get_storage) ^2.1.1 - Local storage

## VPN
- [vpnclient_engine_flutter](https://pub.dev/packages/vpnclient_engine_flutter) ^0.1.0 - V2Ray/Xray engine

## Subscriptions
- [purchases_flutter](https://pub.dev/packages/purchases_flutter) ^6.25.0 - RevenueCat SDK
- [purchases_ui_flutter](https://pub.dev/packages/purchases_ui_flutter) ^6.25.0 - RevenueCat Paywall UI

## Networking
- [dio](https://pub.dev/packages/dio) ^5.4.0 - HTTP client
- [connectivity_plus](https://pub.dev/packages/connectivity_plus) ^5.0.2 - Network connectivity

## UI/UX
- [introduction_screen](https://pub.dev/packages/introduction_screen) ^3.1.14 - Onboarding
- [smooth_page_indicator](https://pub.dev/packages/smooth_page_indicator) ^1.1.0 - Page indicators
- [google_mobile_ads](https://pub.dev/packages/google_mobile_ads) ^5.0.0 - Ad monetization
- [flutter_svg](https://pub.dev/packages/flutter_svg) ^2.0.9 - SVG support

## Utilities
- [intl](https://pub.dev/packages/intl) ^0.19.0 - Internationalization
- [device_info_plus](https://pub.dev/packages/device_info_plus) ^10.0.1 - Device information
- [shared_preferences](https://pub.dev/packages/shared_preferences) ^2.2.2 - Persistent storage

# Architecture

## State Management
- **GetX** for reactive state management
- Controllers for business logic separation
- Observables for automatic UI updates

## Service Layer
- **ApiService** - Base HTTP client with interceptors
- **ClientApiService** - API endpoint wrappers
- **VpnService** - VPN connection management
- **RevenueCatService** - Subscription management
- **StorageService** - Local data persistence

## Navigation
- **GetX Navigation** - Declarative routing
- Named routes for all screens
- Transition animations between screens

# API Integration

The app integrates with a V2Ray backend API providing:
- Server configurations by category
- Session creation with multiple configs
- Fallback server support
- Connection logging
- Protocol support for 8 different V2Ray protocols

See `API_INTEGRATION.md` for complete API documentation.

# Animations

The app includes a comprehensive animation system:
- **AnimatedButton** - Press animations with haptic feedback
- **AnimatedVPNButton** - Status-based connection animations
- **AnimatedListItem** - Staggered list reveals
- **SuccessAnimation** - Checkmark draw animation
- **ErrorAnimation** - Shake animation
- **LoadingDots** - Bouncing dot loader
- **ShimmerLoading** - Skeleton loading effect

All animations are optimized for 60fps performance.

# Configuration Files

- `REVENUECAT_SETUP.md` - Complete RevenueCat setup guide
- `REVENUECAT_DASHBOARD_SETUP.md` - Quick dashboard configuration reference
- `API_INTEGRATION.md` - Backend API integration guide

# Testing

## Android
- Build APK and upload to Google Play Internal Testing
- Use sandbox testing for in-app purchases
- Test all VPN protocols and server categories

## iOS
- Build IPA and upload to TestFlight
- Use sandbox tester accounts for purchases
- Test with actual VPN connection on device

**Note:** VPN features require testing on physical devices, not emulators.

# Platform-Specific Notes

## Android
- Package: `com.vpn.newryn`
- Min SDK: 21 (Android 5.0)
- Permissions: VPN, Network, Billing
- VPN service configured in AndroidManifest.xml

## iOS
- Network Extension capabilities required
- App Groups: `group.com.guardmi.vpn`
- VPN entitlements in Runner.entitlements
- Background modes: network-authentication, voip

# Premium Features

Users with active `pro` entitlement get:
- ✅ Ad-free experience
- ✅ All server locations
- ✅ Increased connection speed (priority servers)
- ✅ All 8 V2Ray protocols
- ✅ Unlimited bandwidth

# Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## Development Setup
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## Code Style
- Follow Flutter/Dart style guide
- Use meaningful variable and function names
- Add comments for complex logic
- Keep functions small and focused

# License

This project is Open Source and available under the Apache 2 License.

# Support

For issues, questions, or contributions:
- Open an issue on GitHub
- Review documentation in `/docs` folder
- Check `REVENUECAT_SETUP.md` for subscription setup
- Check `API_INTEGRATION.md` for backend integration

---

**Built with** ❤️ **using Flutter**
