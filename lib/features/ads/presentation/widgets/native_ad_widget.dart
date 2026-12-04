import 'dart:developer';

import 'package:card_game/core/theme/app_colors.dart';
import 'package:card_game/utils/constants/constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

class NativeAdWidget extends StatefulWidget {
  const NativeAdWidget({super.key});

  @override
  State<NativeAdWidget> createState() => _NativeAdWidgetState();
}

class _NativeAdWidgetState extends State<NativeAdWidget> {
  NativeAd? nativeAd;
  bool loaded = false;
  bool isError = false;

  @override
  void initState() {
    super.initState();
    if (kIsWeb || Get.testMode) {
      return;
    }
    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      loadAd();
    });
  }

  void loadAd() {
    if (!mounted) return;
    try {
      nativeAd = NativeAd(
        adUnitId: Constants.nativeBannerAdUnitId,
        request: const AdRequest(),
        nativeAdOptions: NativeAdOptions(
          mediaAspectRatio: MediaAspectRatio.square,
        ),
        listener: NativeAdListener(
          onAdLoaded: (ad) {
            if (!mounted) {
              ad.dispose();
              if (identical(nativeAd, ad)) {
                nativeAd = null;
              }
              return;
            }
            setState(() {
              loaded = true;
            });
            log('ad loaded $ad');
          },
          onAdFailedToLoad: (ad, err) {
            ad.dispose();
            if (identical(nativeAd, ad)) {
              nativeAd = null;
            }
            if (!mounted) return;
            setState(() {
              loaded = false;
              isError = true;
            });
            log('error add $err');
          },
        ),

        nativeTemplateStyle: NativeTemplateStyle(
          // Required: Choose a template.
          templateType: TemplateType.small,
          mainBackgroundColor: AppColors.backgroundPrimary,
          cornerRadius: 10.0,
          callToActionTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.textPrimary,
            backgroundColor: AppColors.surfaceElevated,
            style: NativeTemplateFontStyle.monospace,
            size: 12,
          ),
          primaryTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.textPrimary,
            backgroundColor: AppColors.transparent,
            style: NativeTemplateFontStyle.italic,
            size: 12,
          ),
          secondaryTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.textMuted,
            backgroundColor: AppColors.adBackground,
            style: NativeTemplateFontStyle.bold,
            size: 12,
          ),
          tertiaryTextStyle: NativeTemplateTextStyle(
            textColor: AppColors.lightTextPrimary,
            backgroundColor: AppColors.gold,
            style: NativeTemplateFontStyle.normal,
            size: 11,
          ),
        ),
      );

      nativeAd?.load();

      if (mounted) {
        setState(() {});
      }
    } catch (e, stackTree) {
      log('error add $e $stackTree');
      nativeAd?.dispose();
      nativeAd = null;
      if (!mounted) return;
      setState(() {
        loaded = false;
        isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ad = nativeAd;
    return loaded && !isError && ad != null
        ? Padding(
            padding: const EdgeInsets.all(8.0),
            child: AspectRatio(
              aspectRatio: MediaQuery.sizeOf(context).width / 90,
              child: AdWidget(
                ad: ad,
              ).animate().fadeIn().scaleY(begin: -0.2),
            ),
          )
        : const SizedBox.shrink();
  }

  @override
  void dispose() {
    nativeAd?.dispose();
    nativeAd = null;
    super.dispose();
  }
}
