import 'dart:developer';

import 'package:card_game/utils/constants/constants.dart';
import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdsController extends GetxController {
  InterstitialAd? interstitialAd;
  RxBool isLoaded = false.obs;

  @override
  void onInit() {
    if (!Get.testMode) {
      loadInterstitialAd();
    }
    super.onInit();
  }

  void loadInterstitialAd() {
    if (kIsWeb) {
      return;
    }
    try {
      log(
        'ad id ${Constants.interstitialAdUnitId} ${Constants.interstitialIOSAdUnitId}',
      );
      InterstitialAd.load(
        adUnitId: Constants.interstitialAdUnitId,
        // adUnitId: Constants.interstitialTestAdUnitId,
        request: const AdRequest(),
        adLoadCallback: InterstitialAdLoadCallback(
          // Called when an ad is successfully received.
          onAdLoaded: (ad) {
            if (isClosed) {
              ad.dispose();
              return;
            }
            log('$ad loaded.');
            if (interstitialAd != null && !identical(interstitialAd, ad)) {
              interstitialAd?.dispose();
            }
            interstitialAd = ad;
            isLoaded.value = true;

            // Handle full-screen events
            setAdEvents(ad);
          },
          // Called when an ad request failed.
          onAdFailedToLoad: (LoadAdError error) {
            log('InterstitialAd failed to load: $error');
            isLoaded.value = false;
            interstitialAd?.dispose();
            interstitialAd = null;
          },
        ),
      );
    } catch (e, stackTrace) {
      log('AdsController.loadInterstitialAd failed: $e', stackTrace: stackTrace);
    }
  }

  void setAdEvents(InterstitialAd ad) {
    ad.fullScreenContentCallback = FullScreenContentCallback(
      // Called when the ad is shown.
      onAdShowedFullScreenContent: (ad) => log('Ad showed.'),

      // Called when the ad is dismissed.
      onAdDismissedFullScreenContent: (ad) {
        log('Ad dismissed.');
        if (identical(interstitialAd, ad)) {
          interstitialAd = null;
          isLoaded.value = false;
        }
        ad.dispose(); // Always dispose of the ad after it's dismissed
        if (!isClosed) {
          loadInterstitialAd(); // Load a new one so it's ready for next time
        }
      },

      // Called when the ad failed to show.
      onAdFailedToShowFullScreenContent: (ad, error) {
        log('Ad failed to show: $error');
        if (identical(interstitialAd, ad)) {
          interstitialAd = null;
          isLoaded.value = false;
        }
        ad.dispose();
        if (!isClosed) {
          loadInterstitialAd();
        }
      },
    );
  }

  void showInterstitialAd() {
    try {
      final ad = interstitialAd;
      if (isLoaded.value && ad != null) {
        interstitialAd = null;
        isLoaded.value = false;
        ad.show();
      } else {
        log('Interstitial ad is not ready yet.');
        // Optionally: Proceed to the next screen anyway if the ad isn't ready
      }
    } catch (e, stackTrace) {
      log('AdsController.showInterstitialAd failed: $e', stackTrace: stackTrace);
    }
  }

  @override
  void onClose() {
    interstitialAd?.dispose();
    interstitialAd = null;
    isLoaded.value = false;
    super.onClose();
  }

  @override
  void dispose() {
    interstitialAd?.dispose();
    interstitialAd = null;
    isLoaded.value = false;
    super.dispose();
  }
}
