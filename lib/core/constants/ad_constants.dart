import 'dart:io';

class AdConstants {
  /// Toggle this to `false` when preparing for production releases.
  /// ALWAYS leave `true` during development to prevent AdMob policy violations.
  static const bool isTestMode = true;

  // ───────────────────────────── Test Ad Unit IDs ─────────────────────────────
  static const String _testBannerAndroid = 'ca-app-pub-3940256099942544/6300978111';
  static const String _testInterstitialAndroid = 'ca-app-pub-3940256099942544/1033173712';
  static const String _testRewardedAndroid = 'ca-app-pub-3940256099942544/5224354917';

  static const String _testBannerIOS = 'ca-app-pub-3940256099942544/2934735716';
  static const String _testInterstitialIOS = 'ca-app-pub-3940256099942544/4486956871';
  static const String _testRewardedIOS = 'ca-app-pub-3940256099942544/8691691433';

  // ────────────────────────── Production Ad Unit IDs ──────────────────────────
  // Replace these placeholder strings with your actual AdMob production IDs:
  static const String _prodBannerAndroid = 'ca-app-pub-8179313379582779/1111111111';
  static const String _prodInterstitialAndroid = 'ca-app-pub-8179313379582779/2222222222';
  static const String _prodRewardedAndroid = 'ca-app-pub-8179313379582779/3333333333';

  static const String _prodBannerIOS = 'ca-app-pub-8179313379582779/4444444444';
  static const String _prodInterstitialIOS = 'ca-app-pub-8179313379582779/5555555555';
  static const String _prodRewardedIOS = 'ca-app-pub-8179313379582779/6666666666';

  // ───────────────────────────── Getters ─────────────────────────────

  static String get bannerAdUnitId {
    if (isTestMode) {
      return Platform.isAndroid ? _testBannerAndroid : _testBannerIOS;
    }
    return Platform.isAndroid ? _prodBannerAndroid : _prodBannerIOS;
  }

  static String get interstitialAdUnitId {
    if (isTestMode) {
      return Platform.isAndroid ? _testInterstitialAndroid : _testInterstitialIOS;
    }
    return Platform.isAndroid ? _prodInterstitialAndroid : _prodInterstitialIOS;
  }

  static String get rewardedAdUnitId {
    if (isTestMode) {
      return Platform.isAndroid ? _testRewardedAndroid : _testRewardedIOS;
    }
    return Platform.isAndroid ? _prodRewardedAndroid : _prodRewardedIOS;
  }

  /// Minimum duration between consecutive Interstitial ads to prevent annoying users.
  static const Duration minInterstitialInterval = Duration(seconds: 45);
}
