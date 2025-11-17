# Guardmi - VPN UI Template

[![made with expo](https://img.shields.io/badge/MADE%20WITH%20EXPO-000.svg?style=for-the-badge&logo=expo&labelColor=4630eb&logoWidth=20)](https://github.com/expo/expo)
[![supports iOS and Android](https://img.shields.io/badge/Platforms-Native-4630EB.svg?style=for-the-badge&logo=EXPO&labelColor=000&logoColor=fff)](https://github.com/expo/expo)
![License](https://img.shields.io/github/license/jsxclan/guardmi?style=for-the-badge)
[![Twitter Follow](https://img.shields.io/twitter/follow/jsx_clan?style=for-the-badge)](https://twitter.com/jsx_clan)

![Guardmi](https://repository-images.githubusercontent.com/373394426/71b88f00-c43a-11eb-9525-77bf2266da19)

## Overview

**Guardmi** is a React Native/Expo mobile application template that provides a VPN-like user interface for iOS and Android platforms. This is a **UI-only template** designed to demonstrate VPN app design patterns, user flows, and monetization strategies using AdMob rewarded ads.

### ⚠️ Important Notice

**This application does NOT implement actual VPN functionality.** It is a visual template that simulates VPN connection states through UI changes. No real VPN protocols (OpenVPN, WireGuard, IPSec, etc.) are implemented, and no actual network traffic is routed through VPN servers.

## Table of Contents

- [Features](#features)
- [Architecture](#architecture)
- [How It Works](#how-it-works)
- [Installation](#installation)
- [Project Structure](#project-structure)
- [Technology Stack](#technology-stack)
- [State Management](#state-management)
- [Monetization](#monetization)
- [Customization](#customization)
- [Contributing](#contributing)
- [License](#license)

## Features

### Core Features
- **Modern UI/UX Design** - Clean, intuitive interface with smooth animations
- **Server Selection** - Visual server browser with country flags and signal strength indicators
- **Connection States** - Animated connection states (Disconnected, Connecting, Connected)
- **Authentication Flow** - Mock sign-in/sign-up screens with form validation
- **Free & Premium Tiers** - Differentiated server access levels
- **AdMob Integration** - Rewarded video ads for "connection" access
- **Persistent Storage** - AsyncStorage for user session management
- **Responsive Design** - Optimized for various screen sizes

### Technical Features
- Built with Expo SDK 41
- iOS and Android support
- React Navigation v5 for routing
- Redux for state management
- TypeScript support
- PropTypes validation
- Linear gradient animations
- Safe area handling

## Architecture

### Application Flow

```
App.tsx (Root)
  ├── Redux Provider (State Management)
  ├── React Native Paper Provider (UI Theme)
  └── Screen Navigator
       ├── Loading Screen (Splash)
       ├── Auth Stack
       │    ├── SignIn
       │    └── SignUp
       └── Logon Stack (Main App)
            ├── Home (Connection Interface)
            ├── Servers (Server Selection)
            └── Upgrade (Premium Features)
```

### State Management Architecture

The app uses Redux with a simple structure:

```javascript
Store
  ├── app     // Application-level state
  ├── auth    // User authentication state
  └── server  // VPN server and connection state
```

## How It Works

### "VPN Connection" Mechanism

**Important:** This app does NOT create real VPN connections. Here's what actually happens:

1. **User Authentication**
   - Users enter any email/password (no backend validation)
   - Mock user object is created and stored in AsyncStorage
   - Redux auth state is updated

2. **Server Selection**
   - Users browse through hardcoded server lists (free/premium)
   - Selecting a server updates Redux state with server info
   - No actual network connection to VPN servers occurs

3. **"Connection" Process**
   ```javascript
   // When user clicks "Connect" button:
   handleConnect() {
     // Step 1: Show AdMob rewarded video ad
     await Ads.rewardAds({
       rewardedVideoUserDidEarnReward: () => {
         // Step 2: User watches ad completely
         setConnected(true); // UI state changes to "Connected"
       }
     });
   }
   ```

4. **UI State Updates**
   - `connected` state variable controls UI appearance
   - Color gradients change (gray → green for connected)
   - Connection button rotates with animation
   - Status text updates (Disconnected → Connecting → Connected)

5. **No Actual VPN Tunnel**
   - No VPN protocols are implemented
   - No IP address masking occurs
   - No traffic encryption or routing
   - Device's actual network connection remains unchanged

### Server Data

Servers are statically defined in `/src/store/states/server.js`:

```javascript
servers: {
  free: [
    { country: 'USA', city: 'Atlanta', icon: '...', range: 1 },
    { country: 'Canada', city: 'Toronto', icon: '...', range: 2 },
    // ... more servers
  ],
  premium: [
    { country: 'USA', city: 'Chicago', icon: '...', range: 4 },
    // ... more premium servers
  ]
}
```

## Installation

### Prerequisites

- Node.js (v12 or higher)
- npm or yarn
- Expo CLI

### Setup Instructions

1. **Install Expo CLI globally**
   ```bash
   npm install -g expo-cli
   ```

2. **Clone the repository**
   ```bash
   git clone https://github.com/jsxclan/guardmi.git
   cd guardmi
   ```

3. **Install dependencies**
   ```bash
   npm install
   # or
   yarn install
   ```

4. **Start the development server**
   ```bash
   expo start
   # or
   npm start
   # or
   yarn start
   ```

5. **Run on your device**
   - Scan the QR code with Expo Go app (iOS/Android)
   - Or press `i` for iOS simulator
   - Or press `a` for Android emulator

## Project Structure

```
guardmi/
├── App.tsx                      # Root component
├── app.json                     # Expo configuration
├── package.json                 # Dependencies
├── babel.config.js              # Babel configuration
├── tsconfig.json                # TypeScript configuration
├── assets/                      # App icons and splash screens
├── src/
│   ├── assets/                  # Images and flag icons
│   │   ├── flags/              # Country flag images (200+ countries)
│   │   ├── global.png          # Background image
│   │   ├── logo.png            # App logo
│   │   ├── crown.png           # Premium indicator
│   │   └── checked/unchecked.png
│   ├── components/
│   │   ├── Ads.js              # AdMob integration
│   │   ├── Icon.tsx            # Custom icon component
│   │   └── index.js
│   ├── constants/
│   │   ├── dispatches.js       # Redux action types
│   │   ├── screens.js          # Screen name constants
│   │   └── index.js
│   ├── helpers/
│   │   └── storage.js          # AsyncStorage utilities
│   ├── screens/
│   │   ├── Loading.js          # Splash screen
│   │   ├── index.js            # Navigation setup
│   │   ├── Auth/
│   │   │   ├── SignIn.js       # Login screen
│   │   │   ├── SignUp.js       # Registration screen
│   │   │   └── styles.js
│   │   └── Logon/
│   │       ├── Home/
│   │       │   ├── index.js    # Main VPN screen
│   │       │   ├── TopHeader.js # Connection UI
│   │       │   ├── ServerContainer.js
│   │       │   ├── Upgrade.js  # Premium CTA
│   │       │   └── styles.js
│   │       ├── Servers/
│   │       │   └── index.js    # Server list screen
│   │       └── Upgrade/
│   │           └── index.js    # Premium upgrade screen
│   └── store/
│       ├── index.js            # Redux store configuration
│       ├── states/
│       │   ├── app.js          # App state
│       │   ├── auth.js         # Auth state
│       │   └── server.js       # Server state & data
│       └── reducers/
│           ├── app.js
│           ├── auth.js
│           └── server.js
```

## Technology Stack

### Core Technologies
- **React Native** - Mobile framework
- **Expo SDK 41** - Development platform
- **TypeScript** - Type safety
- **Redux** - State management
- **React Navigation v5** - Routing

### UI Libraries
- **React Native Paper** - Material Design components
- **Expo Linear Gradient** - Gradient effects
- **React Native SVG** - Vector graphics
- **@expo/vector-icons** - Icon library

### Monetization
- **expo-ads-admob** - Google AdMob integration

### Storage
- **@react-native-async-storage/async-storage** - Local data persistence

### Other Dependencies
- **expo-asset** - Asset loading
- **expo-linking** - Deep linking
- **expo-status-bar** - Status bar control
- **expo-store-review** - App store reviews
- **react-native-shadow** - Shadow effects
- **react-native-safe-area-context** - Safe area handling

## State Management

### Redux Store Structure

#### Auth State (`src/store/states/auth.js`)
```javascript
{
  user: {
    uid: string,
    name: string,
    email: string
  } | null
}
```

#### Server State (`src/store/states/server.js`)
```javascript
{
  connection: {
    country: string,
    city: string,
    icon: ImageSource,
    range: number (1-4)
  },
  servers: {
    free: Array<Server>,
    premium: Array<Server>
  }
}
```

### Redux Actions

- `SIGNIN` - User authentication
- `SIGNOUT` - User logout
- `SELECTED_SERVER` - Server selection

## Monetization

The app uses **AdMob rewarded video ads** as its monetization strategy:

### How It Works

1. Users must watch a rewarded video ad to "connect" to VPN
2. Each server change requires watching another ad
3. Premium upgrade removes ads (UI only, not implemented)

### Ad Configuration

Located in `src/components/Ads.js`:

```javascript
const adUnitID = {
  banner: 'ca-app-pub-3940256099942544/6300978111',
  interstitial: 'ca-app-pub-3940256099942544/1033173712',
  reward: 'ca-app-pub-3940256099942544/5224354917',
};
```

**Note:** These are test ad unit IDs. Replace with your own AdMob IDs for production.

### Setting Up Your AdMob Account

1. Create an account at [AdMob](https://admob.google.com/)
2. Create ad units for your app
3. Replace test IDs in `src/components/Ads.js`
4. Update IDs in `app.json`:
   ```json
   "ios": {
     "config": {
       "googleMobileAdsAppId": "YOUR_IOS_ADMOB_APP_ID"
     }
   },
   "android": {
     "config": {
       "googleMobileAdsAppId": "YOUR_ANDROID_ADMOB_APP_ID"
     }
   }
   ```

## Customization

### Adding/Modifying Servers

Edit `src/store/states/server.js`:

```javascript
servers: {
  free: [
    {
      country: 'Your Country',
      city: 'Your City',
      icon: require('../../assets/flags/your-flag.png'),
      range: 1-4  // Signal strength
    }
  ]
}
```

### Changing Theme Colors

Edit `App.tsx`:

```javascript
const theme = {
  colors: {
    primary: '#00b59c',        // Main brand color
    accent: '#f1c40f',         // Accent color
    connected: [...],          // Connected state gradient
    connecting: [...],         // Connecting state gradient
    disconnected: [...],       // Disconnected state gradient
  }
};
```

### Implementing Real VPN Functionality

To implement actual VPN functionality, you would need to:

1. **Choose a VPN Protocol**
   - OpenVPN
   - WireGuard
   - IPSec/IKEv2

2. **Backend Infrastructure**
   - Set up VPN servers
   - Implement authentication system
   - Create API endpoints

3. **Native Modules**
   - iOS: NetworkExtension framework
   - Android: VpnService API
   - React Native bridges

4. **Replace Mock Logic**
   - Replace ad-based connection with actual VPN tunnel creation
   - Implement real server communication
   - Add IP address verification
   - Implement traffic encryption

**Note:** Real VPN implementation requires significant native development and cannot be done purely in JavaScript/React Native.

## Key Code Locations

### VPN "Connection" Logic
- **Connection Handler**: `src/screens/Logon/Home/index.js:19-34`
- **Connection UI**: `src/screens/Logon/Home/TopHeader.js:15-72`
- **Server Selection**: `src/screens/Logon/Servers/index.js:15-30`

### Ad Integration
- **Rewarded Ads**: `src/components/Ads.js:76-98`
- **Ad Unit IDs**: `src/components/Ads.js:15-19`

### State Management
- **Server State**: `src/store/states/server.js`
- **Server Reducer**: `src/store/reducers/server.js`
- **Auth Reducer**: `src/store/reducers/auth.js`

## Screens Overview

### 1. Loading Screen
- Splash screen with app branding
- Checks for existing authentication
- Routes to Auth or Home

### 2. Authentication Screens
- **SignIn**: Mock login (accepts any credentials)
- **SignUp**: Mock registration
- Stores user in AsyncStorage

### 3. Home Screen
- Main VPN interface
- Animated connection button
- Current server display
- Connection status indicator
- Quick server change button

### 4. Servers Screen
- List of available servers
- Free vs Premium sections
- Signal strength indicators
- Current selection indicator
- Premium upgrade prompts

### 5. Upgrade Screen
- Premium feature showcase
- Pricing information
- Subscription options (UI only)

## Known Limitations

1. **No Real VPN**: This is a UI template only
2. **Mock Authentication**: Any credentials are accepted
3. **Static Server List**: Servers are hardcoded, not fetched from API
4. **No Backend**: No server-side infrastructure
5. **No Payment Integration**: Premium features are UI only
6. **Test Ads**: Uses AdMob test IDs
7. **No Analytics**: No usage tracking implemented
8. **Limited Error Handling**: Minimal error states

## Future Enhancement Ideas

- Integrate with real VPN backend
- Add payment gateway (Stripe, RevenueCat)
- Implement server latency testing
- Add usage statistics and analytics
- Implement speed tests
- Add connection history
- Implement kill switch UI
- Add split tunneling options
- Dark mode support
- Multi-language support
- Connection logs
- Data usage tracking

## Dependencies

| Package | Version | Purpose |
|---------|---------|---------|
| expo | ~41.0.1 | Development platform |
| react | 16.13.1 | UI framework |
| react-native | sdk-41.0.0 | Mobile framework |
| @react-navigation/native | ^5.9.4 | Navigation |
| redux | ^4.1.0 | State management |
| react-redux | ^7.2.4 | Redux bindings |
| react-native-paper | ^4.9.1 | UI components |
| expo-ads-admob | ~10.0.4 | AdMob integration |
| @react-native-async-storage/async-storage | ^1.13.0 | Local storage |

[View full package.json](./package.json)

## Development Commands

```bash
# Start development server
npm start
expo start

# Run on iOS
npm run ios
expo start --ios

# Run on Android
npm run android
expo start --android

# Run on web
npm run web
expo start --web

# Clear cache
expo start -c

# Build for iOS (requires Apple Developer account)
expo build:ios

# Build for Android
expo build:android
```

## Troubleshooting

### Expo CLI Issues
```bash
# Clear Expo cache
expo start -c

# Reinstall dependencies
rm -rf node_modules
npm install
```

### Ad Not Showing
- Check internet connection
- Verify AdMob test mode is enabled
- Check AdMob account status
- Try on real device (ads may not show in simulator)

### TypeScript Errors
```bash
# Regenerate TypeScript config
npx tsc --init
```

## Contributing

Contributions are very welcome! Here's how you can help:

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

### Contribution Guidelines

- Follow existing code style
- Add comments for complex logic
- Test on both iOS and Android
- Update README if adding features
- Keep commits atomic and descriptive

## License

This project is licensed under the **Apache 2.0 License** - see the [LICENSE](LICENSE) file for details.

## Disclaimer

This is a UI template for educational and demonstration purposes. It does not provide actual VPN functionality or security features. Do not market this as a functional VPN application without implementing proper VPN protocols and security measures.

## Credits

- Created by [jsx_clan](https://twitter.com/jsx_clan)
- Built with [Expo](https://expo.dev)
- Icons from [@expo/vector-icons](https://icons.expo.fyi/)
- UI components from [React Native Paper](https://callstack.github.io/react-native-paper/)

## Support

- **Issues**: [GitHub Issues](https://github.com/jsxclan/guardmi/issues)
- **Discussions**: [GitHub Discussions](https://github.com/jsxclan/guardmi/discussions)
- **Twitter**: [@jsx_clan](https://twitter.com/jsx_clan)

---

**⭐ If you find this template useful, please consider giving it a star!**

**Made with ❤️ using React Native and Expo**
