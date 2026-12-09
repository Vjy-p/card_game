import 'dart:developer';

import 'package:card_game/utils/constants/constants.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

class BannerAdWidget extends StatefulWidget {
  const BannerAdWidget({
    super.key,
    this.horizontalPadding = 0,
    this.verticalPadding = 10,
  });
  final double horizontalPadding;
  final double verticalPadding;

  @override
  BannerAdWidgetState createState() => BannerAdWidgetState();
}

class BannerAdWidgetState extends State<BannerAdWidget> {
  BannerAd? bannerAd;
  bool isLoaded = false;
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
      log('Banner Ad Unit: ${Constants.bannerAdUnitId}');
      bannerAd = BannerAd(
        adUnitId: Constants.bannerAdUnitId,
        request: const AdRequest(),
        size: AdSize.banner,
        listener: BannerAdListener(
          onAdLoaded: (ad) {
            log('ad loaded $ad');
            if (!mounted) {
              ad.dispose();
              if (identical(bannerAd, ad)) {
                bannerAd = null;
              }
              return;
            }
            setState(() {
              isLoaded = true;
            });
          },
          onAdFailedToLoad: (ad, err) {
            ad.dispose();
            if (identical(bannerAd, ad)) {
              bannerAd = null;
            }
            if (!mounted) return;
            setState(() {
              isLoaded = false;
              isError = true;
            });
            log('error Banner Ad $err');
          },
        ),
      );
      bannerAd?.load();
      if (mounted) {
        setState(() {});
      }
    } catch (e, stackTree) {
      log('error Banner Ad catch $e $stackTree');
      bannerAd?.dispose();
      bannerAd = null;
      if (!mounted) return;
      setState(() {
        isLoaded = false;
        isError = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final ad = bannerAd;
    return isLoaded && ad != null
        ? Container(
            width: ad.size.width.toDouble(),
            height: ad.size.height.toDouble(),
            decoration: BoxDecoration(borderRadius: BorderRadius.circular(12)),
            margin: EdgeInsets.symmetric(
              horizontal: widget.horizontalPadding,
              vertical: widget.verticalPadding,
            ),
            clipBehavior: Clip.antiAlias,
            child: AdWidget(ad: ad),
          ).animate().fadeIn().scaleY(begin: -0.2)
        : const SizedBox.shrink();
  }

  @override
  void dispose() {
    bannerAd?.dispose();
    bannerAd = null;
    super.dispose();
  }
}
