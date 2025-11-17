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

### Purchase Flow

```
User clicks "Go Premium"
  → Navigate to Paywall Screen
  → Load offerings from RevenueCat
  → Display packages (Monthly, Annual)
  → User selects package → Taps "Continue"
  → RevenueCat handles purchase
  → On success: Update premium status → Close paywall
  → On cancel: Show "Maybe later" message
```

### Restore Purchases

```
User clicks "Restore Purchases"
  → Call RevenueCatService.restorePurchases()
  → RevenueCat validates receipts
  → Updates premium status if valid purchase found
  → Show success/failure message
```

## 6. Production Checklist

Before releasing to production:

- [ ] Replace test AdMob IDs with production IDs
- [ ] Update RevenueCat API keys from dashboard
- [ ] Create production in-app purchase products in stores
- [ ] Link products to RevenueCat
- [ ] Test purchases with real accounts (not sandbox)
- [ ] Verify webhook configuration (optional, for analytics)
- [ ] Set up customer support email in App Store/Play Store
- [ ] Test subscription renewal and cancellation
- [ ] Test cross-platform subscription sharing
- [ ] Verify entitlement logic in all premium features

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
- Verify entitlement identifier is `premium` (exact match)
- Check customer info in RevenueCat dashboard
- Force refresh: call `restorePurchases()`
- Check listener in AuthController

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

**Status**: Configuration guide complete ✅

**Next Steps**:
1. Sign up for RevenueCat account
2. Create products in App Store Connect and Google Play Console
3. Configure entitlements and offerings
4. Update API keys in the app
5. Test with sandbox accounts
6. Deploy to production
