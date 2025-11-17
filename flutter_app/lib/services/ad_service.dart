import 'dart:io';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import '../app/constants/app_constants.dart';

class AdService extends GetxService {
  RewardedAd? _rewardedAd;
  bool _isRewardedAdReady = false;

  String get rewardedAdUnitId {
    if (Platform.isAndroid) {
      return AppConstants.androidRewardedId;
    } else if (Platform.isIOS) {
      return AppConstants.iosRewardedId;
    } else {
      throw UnsupportedError('Unsupported platform');
    }
  }

  // Load rewarded ad
  void loadRewardedAd() {
    RewardedAd.load(
      adUnitId: rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedAdReady = true;

          // Set callbacks
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdShowedFullScreenContent: (ad) {
              print('Rewarded ad showed full screen content.');
            },
            onAdDismissedFullScreenContent: (ad) {
              print('Rewarded ad dismissed full screen content.');
              ad.dispose();
              _isRewardedAdReady = false;
              // Load next ad
              loadRewardedAd();
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              print('Rewarded ad failed to show: $error');
              ad.dispose();
              _isRewardedAdReady = false;
              // Load next ad
              loadRewardedAd();
            },
          );
        },
        onAdFailedToLoad: (error) {
          print('Rewarded ad failed to load: $error');
          _isRewardedAdReady = false;
          // Retry after delay
          Future.delayed(const Duration(seconds: 5), loadRewardedAd);
        },
      ),
    );
  }

  // Show rewarded ad
  Future<bool> showRewardedAd() async {
    if (!_isRewardedAdReady || _rewardedAd == null) {
      print('Rewarded ad not ready');
      // For testing purposes, return true if ad not loaded
      return true;
    }

    final completer = Completer<bool>();

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        print('User earned reward: ${reward.amount} ${reward.type}');
        completer.complete(true);
      },
    );

    // If dismissed without reward
    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        if (!completer.isCompleted) {
          completer.complete(false);
        }
        ad.dispose();
        _isRewardedAdReady = false;
        loadRewardedAd();
      },
    );

    return completer.future;
  }

  bool get isRewardedAdReady => _isRewardedAdReady;

  @override
  void onInit() {
    super.onInit();
    loadRewardedAd();
  }

  @override
  void onClose() {
    _rewardedAd?.dispose();
    super.onClose();
  }
}
