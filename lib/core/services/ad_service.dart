import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:blockmagic/core/constants/ad_constants.dart';

class AdService extends ChangeNotifier {
  InterstitialAd? _interstitialAd;
  RewardedAd? _rewardedAd;

  bool _isInterstitialLoading = false;
  bool _isRewardedLoading = false;
  bool _isAdShowing = false;

  DateTime? _lastInterstitialTime;

  bool get isAdShowing => _isAdShowing;
  bool get isRewardedAdReady => _rewardedAd != null;

  /// Initialize Mobile Ads SDK and start preloading ads.
  Future<void> init() async {
    try {
      await MobileAds.instance.initialize();
      preloadAds();
    } catch (e) {
      debugPrint('AdService init error: $e');
    }
  }

  /// Preload interstitial and rewarded ads.
  void preloadAds() {
    loadInterstitialAd();
    loadRewardedAd();
  }

  // ───────────────────────────── Interstitial Ads ─────────────────────────────

  void loadInterstitialAd() {
    if (_interstitialAd != null || _isInterstitialLoading) return;
    _isInterstitialLoading = true;

    InterstitialAd.load(
      adUnitId: AdConstants.interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          _isInterstitialLoading = false;
          debugPrint('AdService: Interstitial Ad loaded');
        },
        onAdFailedToLoad: (error) {
          _interstitialAd = null;
          _isInterstitialLoading = false;
          debugPrint('AdService: Interstitial Ad failed to load: ${error.message}');
        },
      ),
    );
  }

  /// Shows an Interstitial Ad if available and frequency capping interval has passed.
  /// Always invokes [onAdClosed] when done or skipped.
  void showInterstitialAd({VoidCallback? onAdClosed}) {
    // Frequency capping check
    if (_lastInterstitialTime != null) {
      final elapsed = DateTime.now().difference(_lastInterstitialTime!);
      if (elapsed < AdConstants.minInterstitialInterval) {
        debugPrint('AdService: Frequency capping active. Skipping Interstitial.');
        onAdClosed?.call();
        return;
      }
    }

    if (_interstitialAd == null) {
      debugPrint('AdService: Interstitial Ad not ready.');
      loadInterstitialAd();
      onAdClosed?.call();
      return;
    }

    _isAdShowing = true;
    _interstitialAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _interstitialAd = null;
        _isAdShowing = false;
        _lastInterstitialTime = DateTime.now();
        loadInterstitialAd();
        onAdClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _interstitialAd = null;
        _isAdShowing = false;
        loadInterstitialAd();
        onAdClosed?.call();
      },
    );

    _interstitialAd!.show();
  }

  // ────────────────────────────── Rewarded Ads ──────────────────────────────

  void loadRewardedAd() {
    if (_rewardedAd != null || _isRewardedLoading) return;
    _isRewardedLoading = true;

    RewardedAd.load(
      adUnitId: AdConstants.rewardedAdUnitId,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          _rewardedAd = ad;
          _isRewardedLoading = false;
          notifyListeners();
          debugPrint('AdService: Rewarded Ad loaded');
        },
        onAdFailedToLoad: (error) {
          _rewardedAd = null;
          _isRewardedLoading = false;
          notifyListeners();
          debugPrint('AdService: Rewarded Ad failed to load: ${error.message}');
        },
      ),
    );
  }

  /// Shows a Rewarded Ad.
  /// [onUserEarnedReward] is ONLY called when the user successfully finishes watching the ad.
  void showRewardedAd({
    required Function(RewardItem reward) onUserEarnedReward,
    VoidCallback? onAdClosed,
    VoidCallback? onAdFailed,
  }) {
    if (_rewardedAd == null) {
      debugPrint('AdService: Rewarded Ad not ready.');
      loadRewardedAd();
      onAdFailed?.call();
      return;
    }

    bool userEarnedReward = false;
    _isAdShowing = true;

    _rewardedAd!.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _rewardedAd = null;
        _isAdShowing = false;
        notifyListeners();
        loadRewardedAd();
        onAdClosed?.call();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _rewardedAd = null;
        _isAdShowing = false;
        notifyListeners();
        loadRewardedAd();
        onAdFailed?.call();
      },
    );

    _rewardedAd!.show(
      onUserEarnedReward: (ad, reward) {
        userEarnedReward = true;
        onUserEarnedReward(reward);
      },
    );
  }

  // ────────────────────────────── Banner Ads ──────────────────────────────

  /// Creates and loads a [BannerAd]. Call `.load()` on the returned instance.
  BannerAd createBannerAd({
    required AdSize size,
    required void Function(Ad ad) onAdLoaded,
    required void Function(Ad ad, LoadAdError error) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: AdConstants.bannerAdUnitId,
      size: size,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onAdFailedToLoad(ad, error);
        },
      ),
    );
  }

  @override
  void dispose() {
    _interstitialAd?.dispose();
    _rewardedAd?.dispose();
    super.dispose();
  }
}
