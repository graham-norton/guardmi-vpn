# Quick RevenueCat Dashboard Setup Guide

## ✅ Current Code Configuration
- Package: com.vpn.newryn
- Android API Key: goog_kETCMWUGkTlHtQhSDWCjSbAGPSy
- Entitlement Identifier: **pro** (configured in code)

## 🎯 Required Dashboard Setup

### Step 1: Create Entitlement
1. Go to RevenueCat Dashboard → **Entitlements**
2. Click **+ New Entitlement**
3. Enter:
   - **Identifier**: `pro` (MUST match code)
   - **Display Name**: "Pro Access" (can be anything)
4. Click **Save**

### Step 2: Create Products
1. Go to **Products**
2. Click **+ New**
3. Create products (example):

**Monthly Product:**
- Identifier: `monthly_pro`
- Store Product IDs:
  - Google Play: `com.vpn.newryn.monthly` (your actual product ID)

**Annual Product:**
- Identifier: `annual_pro`
- Store Product IDs:
  - Google Play: `com.vpn.newryn.annual` (your actual product ID)

### Step 3: Create Offering
1. Go to **Offerings**
2. Click **+ New Offering**
3. Enter:
   - **Identifier**: `default` (matches code)
   - **Display Name**: "Default Offering"
4. Click **Add Package**
5. For each package:
   - Select product (monthly_pro, annual_pro)
   - **⚠️ IMPORTANT: Attach entitlement** → Select `pro`
6. Click **Save**

### Step 4: Configure Paywall (Optional but Recommended)
1. Go to **Paywalls**
2. Click **+ Create Paywall**
3. Choose template
4. Customize design
5. **Link to offering** → Select `default`
6. Click **Publish**

## ✅ Verification Checklist

After setup, verify:
- [ ] Entitlement `pro` exists in dashboard
- [ ] Products created and linked to Google Play
- [ ] Offering `default` exists
- [ ] Packages in offering have `pro` entitlement attached
- [ ] Paywall created and linked to `default` offering
- [ ] Paywall published

## 🧪 Test the Integration

### From Code Side (Already Done ✅):
```dart
// We check for 'pro' entitlement
customerInfo.entitlements.active.containsKey("pro")
```

### From Dashboard Side (You Need to Do):
1. Make sure products have `pro` entitlement attached
2. Test purchase with sandbox/internal testing
3. Check RevenueCat dashboard → Customers
4. Verify customer has `pro` entitlement active

## ⚠️ Common Issues

### Issue: Premium status not updating after purchase
**Cause**: Products don't have `pro` entitlement attached in dashboard
**Solution**:
1. Go to Offerings
2. Edit your offering
3. For each package, verify entitlement is set to `pro`
4. Save changes

### Issue: PaywallView shows products but purchase doesn't grant premium
**Cause**: Same as above - entitlement not attached
**Solution**: Attach `pro` entitlement to all packages in offering

## 📱 Testing Flow

1. **Install app** on test device
2. **Navigate to "Go Premium"** → PaywallView appears
3. **Select package** → Complete test purchase
4. **Check logs** → Should see: "Premium status updated: true"
5. **Check dashboard** → Customer should have `pro` entitlement active
6. **Verify in app** → Premium features unlocked

---

**Key Point**: The entitlement name `pro` MUST be the same in:
- ✅ Code (revenue_cat_service.dart) - Already set to "pro"
- ✅ Code (paywall_screen.dart) - Already checking "pro"
- ⏳ RevenueCat Dashboard - You need to create "pro" entitlement
- ⏳ RevenueCat Products - You need to attach "pro" to packages
