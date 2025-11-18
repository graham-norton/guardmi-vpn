class AppConstants {
  static const String appName = 'Guardmi';

  // AdMob Test IDs (replace with real IDs in production)
  static const String androidBannerId = 'ca-app-pub-3940256099942544/6300978111';
  static const String iosBannerId = 'ca-app-pub-3940256099942544/2934735716';

  static const String androidInterstitialId = 'ca-app-pub-3940256099942544/1033173712';
  static const String iosInterstitialId = 'ca-app-pub-3940256099942544/4411468910';

  static const String androidRewardedId = 'ca-app-pub-3940256099942544/5224354917';
  static const String iosRewardedId = 'ca-app-pub-3940256099942544/1712485313';

  // Storage keys
  static const String keyIsLoggedIn = 'isLoggedIn';
  static const String keyUserData = 'userData';
  static const String keySelectedServer = 'selectedServer';
  static const String keyOnboardingComplete = 'onboardingComplete';
  static const String keyFirstLaunch = 'firstLaunch';

  // Premium pricing
  static const Map<String, dynamic> pricingPlans = {
    '1_month': {
      'price': '\$12.99',
      'duration': '1 Month',
    },
    '6_month': {
      'price': '\$8.99/month',
      'duration': '6 Month',
      'label': 'Better Value',
    },
    '12_month': {
      'price': '\$4.99/month',
      'duration': '12 Month',
      'label': 'Best Value',
    },
  };

  // Premium features
  static const List<String> premiumFeatures = [
    'No Ads',
    'Increase Connection Speed',
    'Protect your security',
    'Access to all server locations',
  ];
}
