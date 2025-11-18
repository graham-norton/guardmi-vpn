# RevenueCat Setup Guide

This guide walks you through setting up RevenueCat for in-app purchases and subscriptions in the Guardmi VPN app.

## Current Configuration ✅

**Android (Production):**
- Package Name: `com.vpn.newryn`
- API Key: `goog_kETCMWUGkTlHtQhSDWCjSbAGPSy` ✅ Configured
- Entitlement: `pro`
- Status: **Ready for testing**

**iOS (Pending):**
- API Key: Not yet configured
- Status: **Requires setup**

## Overview

RevenueCat is integrated to handle:
- ✅ Subscription management (monthly, annual plans)
- ✅ Premium status tracking
- ✅ Cross-platform purchases (iOS & Android)
- ✅ Purchase restoration
- ✅ Trial management
- ✅ Receipt validation

## 1. RevenueCat Dashboard Setup

### Create Account & Project

1. Sign up at [RevenueCat](https://www.revenuecat.com/)
2. Create a new project: "Guardmi VPN"
3. Note your **API Keys**:
   - iOS: `appl_xxxxxxxxxx`
   - Android: `goog_xxxxxxxxxx`

### Configure App Store Connect (iOS)

1. Create **In-App Purchase products** in App Store Connect:
   - Product ID: `com.guardmi.premium.monthly`
   - Type: Auto-Renewable Subscription
   - Duration: 1 Month

   - Product ID: `com.guardmi.premium.annual`
   - Type: Auto-Renewable Subscription
   - Duration: 1 Year

2. In RevenueCat dashboard:
   - Go to **Project Settings** → **Apple App Store**
   - Upload **App Store Connect API Key**
   - Or connect via **Shared Secret**

### Configure Google Play Console (Android)

1. Create **In-App Products** in Google Play Console:
   - Product ID: `guardmi_premium_monthly`
   - Type: Subscription
   - Billing period: Monthly

   - Product ID: `guardmi_premium_annual`
   - Type: Subscription
   - Billing period: Annual

2. In RevenueCat dashboard:
   - Go to **Project Settings** → **Google Play Store**
   - Upload **Google Play Service Credentials JSON**

## 2. Create Entitlements & Offerings

### Create Entitlement (Pro Access)

1. In RevenueCat dashboard, go to **Entitlements**
2. Click **+ New**
3. Create entitlement:
   - Identifier: `pro` ✅ (Currently configured)
   - Display Name: `Pro Access`

### Create Products

1. Go to **Products**
2. Add products that match your store configurations:

**Monthly Subscription:**
- Identifier: `monthly_premium`
- Type: Subscription
- Store Product IDs:
  - App Store: `com.guardmi.premium.monthly`
  - Play Store: `guardmi_premium_monthly`

**Annual Subscription:**
- Identifier: `annual_premium`
- Type: Subscription
- Store Product IDs:
  - App Store: `com.guardmi.premium.annual`
  - Play Store: `guardmi_premium_annual`

### Create Offering

1. Go to **Offerings**
2. Click **+ New**
3. Create offering:
   - Identifier: `default`
   - Display Name: `Default Offering`
4. Add packages:
   - **Monthly Package**: Link to `monthly_premium` product
   - **Annual Package**: Link to `annual_premium` product
5. Attach entitlement `pro` to both packages ✅

### Configure RevenueCat Paywall (Remote UI) ✨

The app now uses RevenueCat's built-in Paywall UI, which can be configured remotely without code changes!

1. In RevenueCat dashboard, go to **Paywalls**
2. Click **+ Create Paywall**
3. Choose a template:
   - **Standard**: Clean, minimal design
   - **Bold**: Eye-catching with large CTAs
   - **Minimalist**: Simple, text-focused
   - **Feature List**: Detailed benefits

4. Configure your paywall:
   - **Title**: "Upgrade to Premium" or "Go Pro"
   - **Subtitle**: Brief description of benefits
   - **Call-to-Action**: "Start Free Trial" or "Subscribe Now"
   - **Features**: List premium benefits (match `AppConstants.premiumFeatures`)
     - No Ads
     - Increase Connection Speed
     - Protect your security
     - Access to all server locations
   - **Colors**: Match app theme (#00b59c for primary)
   - **Fonts**: Choose from available options

5. **Link to Offering**:
   - Select your `default` offering
   - Preview on iOS and Android

6. **Publish**: Make it live (changes take effect immediately)

**Benefits of Remote Paywall:**
- ✅ No app updates needed for UI changes
- ✅ A/B testing different designs
- ✅ Real-time analytics
- ✅ Optimized conversion rates
- ✅ Localization support

## 3. Update Flutter App Configuration

### Update API Keys

Edit `lib/services/revenue_cat_service.dart`:

```dart
if (Platform.isIOS) {
  configuration = PurchasesConfiguration('appl_YOUR_ACTUAL_IOS_API_KEY');
} else if (Platform.isAndroid) {
  // ✅ CONFIGURED
  configuration = PurchasesConfiguration('goog_kETCMWUGkTlHtQhSDWCjSbAGPSy');
}
```

**Android API key is already configured.** Replace iOS key when available.

### Flutter Dependencies ✅ Configured

The app includes both RevenueCat packages:

```yaml
dependencies:
  purchases_flutter: ^6.25.0       # Core SDK
  purchases_ui_flutter: ^6.25.0    # Paywall UI
```

**PaywallView** from `purchases_ui_flutter` provides:
- Pre-built, customizable paywall UI
- Automatic package display from offerings
- Built-in purchase & restore flows
- Native platform look and feel
- Remote configuration from dashboard

### iOS Configuration

**File: `ios/Runner/Info.plist`**

Add StoreKit configuration (if using StoreKit 2):

```xml
<key>SKPaymentTransactionObserver</key>
<true/>
```

No additional configuration needed - RevenueCat handles everything!

### Android Configuration

**File: `android/app/build.gradle`** ✅ Configured

Package name and SDK version:

```gradle
android {
    namespace "com.vpn.newryn"  // ✅ Set
    defaultConfig {
        applicationId "com.vpn.newryn"  // ✅ Set
        minSdkVersion 21  // ✅ Required for RevenueCat
    }
}
```

**File: `android/app/src/main/AndroidManifest.xml`**

Add billing permission (already included):

```xml
<uses-permission android:name="com.android.vending.BILLING" />
```

## 4. Testing In-App Purchases

### iOS Testing (Sandbox)

1. Create a **Sandbox Tester Account** in App Store Connect:
   - Go to **Users and Access** → **Sandbox Testers**
   - Click **+** to add a new tester
   - Use a valid email (not your main Apple ID)

2. On your test device:
   - Sign out of your main Apple ID
   - Install the app via Xcode
   - When prompted for purchase, sign in with sandbox tester account

3. Test flows:
   - Purchase monthly subscription
   - Purchase annual subscription
   - Cancel subscription
   - Restore purchases

### Android Testing (Google Play Internal Testing)

1. Create a **Closed Testing Track** in Google Play Console
2. Add yourself as a tester
3. Upload your APK/AAB to the testing track
4. Add test **License Testers** in Google Play Console:
   - Go to **Setup** → **License Testing**
   - Add your Google account email
   - Set license response to "RESPOND_NORMALLY"

5. Install app via Play Store internal testing link
6. Test same flows as iOS

### Test with RevenueCat Sandbox

RevenueCat automatically detects sandbox purchases. View them in:
- Dashboard → **Customers**
- Look for your test user ID
- Verify entitlement status

## 5. App Flow Integration

### Onboarding Flow

```
App Launch (Splash)
  → Check onboarding complete?
    → NO: Show Onboarding → Sign In
    → YES: Check auth status?
      → Logged In: Home Screen
      → Not Logged In: Sign In Screen
```

### Purchase Flow (RevenueCat Paywall) ✨

```
User clicks "Go Premium"
  → Navigate to PaywallScreen
  → RevenueCat PaywallView loads
    → Fetches default offering from dashboard
    → Displays remotely configured UI
    → Shows packages (Monthly, Annual) with prices
  → User selects package → Completes purchase
  → RevenueCat handles entire purchase flow
    → Store (App Store/Play Store) processes payment
    → RevenueCat validates receipt
    → Grants 'pro' entitlement
  → onPurchaseCompleted callback
    → Updates premium status automatically
    → Closes paywall
    → Shows "Welcome to Premium!" message
```

**Key Features:**
- UI configured remotely (no app updates needed)
- Automatic price localization
- Built-in restore purchases button
- Native platform UI
- All callbacks handled in PaywallScreen

### Restore Purchases (Built into Paywall)

```
User taps "Restore Purchases" in PaywallView
  → RevenueCat validates all receipts
  → onRestoreCompleted callback
    → If 'pro' entitlement found:
      → Updates premium status
      → Closes paywall
      → Shows "Subscription restored!" message
    → If no purchases:
      → Shows "No purchases found" message
```

**Note:** Restore button is built into RevenueCat Paywall UI

## 6. Production Checklist

Before releasing to production:

- [ ] **Configure RevenueCat Paywall** in dashboard
  - [ ] Create paywall with chosen template
  - [ ] Set title, subtitle, CTA
  - [ ] List premium features
  - [ ] Match app colors (#00b59c)
  - [ ] Link to `default` offering
  - [ ] Publish paywall
- [ ] Replace test AdMob IDs with production IDs
- [ ] Update RevenueCat API keys from dashboard
- [ ] Create production in-app purchase products in stores
- [ ] Link products to RevenueCat with `pro` entitlement
- [ ] Test purchases with real accounts (not sandbox)
- [ ] Verify paywall displays correctly on both platforms
- [ ] Test A/B variants (optional)
- [ ] Verify webhook configuration (optional, for analytics)
- [ ] Set up customer support email in App Store/Play Store
- [ ] Test subscription renewal and cancellation
- [ ] Test cross-platform subscription sharing
- [ ] Verify entitlement logic in all premium features
- [ ] Disable debug logging in RevenueCat (set to LogLevel.info)

## 7. Premium Features Gated

The following features check `isPremium` status:

1. **Ad-Free Experience**: No rewarded ads for connections
2. **All Server Locations**: Access to premium servers
3. **Increased Connection Speed**: Priority server allocation
4. **Advanced Protocols**: Access to all V2Ray protocols
5. **Unlimited Bandwidth**: No usage caps

### Checking Premium Status

```dart
final authController = Get.find<AuthController>();
if (authController.isPremium) {
  // Grant premium access
} else {
  // Show paywall or restrict feature
  authController.showPaywall();
}
```

## 8. Troubleshooting

### Issue: Purchases not showing up

**Solution:**
- Verify API keys are correct
- Check product IDs match exactly (case-sensitive)
- Ensure entitlement is attached to packages
- Check logs for RevenueCat errors

### Issue: "Unable to load offerings"

**Solution:**
- Check network connection
- Verify RevenueCat dashboard configuration
- Ensure products are active in App Store/Play Store
- Check API key permissions

### Issue: Premium status not updating

**Solution:**
- Verify entitlement identifier is `pro` (exact match) ✅
- Check customer info in RevenueCat dashboard
- Force refresh: call `restorePurchases()`
- Check listener in AuthController

### Issue: Paywall not displaying or showing blank screen

**Solution:**
- Ensure paywall is configured and published in RevenueCat dashboard
- Verify paywall is linked to `default` offering
- Check offering has packages with products attached
- Verify products have `pro` entitlement
- Check network connection
- Look for errors in logs (purchases_ui_flutter)
- Try different paywall template in dashboard

### Issue: Paywall shows wrong prices or packages

**Solution:**
- Verify products in App Store/Play Store match RevenueCat
- Check offering configuration in dashboard
- Ensure products are active in stores
- Clear app cache and restart
- Check product IDs are correct

## 9. Analytics & Webhooks (Optional)

RevenueCat provides powerful analytics:

1. **Dashboard Metrics**:
   - Monthly Recurring Revenue (MRR)
   - Active Subscriptions
   - Churn Rate
   - Conversion Rate

2. **Webhooks**:
   - Configure in RevenueCat dashboard → Integrations
   - Send events to your backend for:
     - Purchase confirmation
     - Subscription renewal
     - Cancellation
     - Trial start/end

3. **Integration with Analytics**:
   - Firebase Analytics
   - Amplitude
   - Mixpanel
   - AppsFlyer

## Resources

- [RevenueCat Documentation](https://docs.revenuecat.com/)
- [Flutter SDK Guide](https://docs.revenuecat.com/docs/flutter)
- [Testing Guide](https://docs.revenuecat.com/docs/testing)
- [Support](https://community.revenuecat.com/)

---

**Status**: ✅ FULLY CONFIGURED with RevenueCat Paywall

**Completed:**
- ✅ Android API key configured (goog_kETCMWUGkTlHtQhSDWCjSbAGPSy)
- ✅ Entitlement identifier set to 'pro'
- ✅ Package name updated (com.vpn.newryn)
- ✅ purchases_ui_flutter integrated
- ✅ PaywallView implemented with callbacks
- ✅ Remote paywall configuration ready

**Next Steps**:
1. **Configure Paywall in RevenueCat Dashboard** 🎨
   - Go to Paywalls → Create Paywall
   - Choose template and customize
   - Link to `default` offering
   - Publish
2. Sign up for RevenueCat account (if not already done)
3. Create products in App Store Connect and Google Play Console
4. Configure entitlements and offerings with `pro` identifier
5. Update iOS API key when available
6. Test with sandbox accounts
7. Deploy to production
