import 'dart:async';
import 'dart:developer';
import 'dart:ui';

import 'package:card_game/core/router/app_material_app.dart';
import 'package:card_game/core/router/app_pages.dart';
import 'package:card_game/core/router/bindings.dart';
import 'package:card_game/core/router/web_route_helper.dart';
import 'package:card_game/core/services/common_services.dart';
import 'package:card_game/core/theme/app_motion.dart';
import 'package:card_game/core/theme/app_theme.dart';
import 'package:card_game/firebase_options.dart';
import 'package:card_game/utils/constants/constants.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:get/get.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:material_ui/material_ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  usePathUrlStrategy();

  await Future.wait([
    Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform),
    Supabase.initialize(
      url: Constants.supabaseUrl,
      publishableKey: Constants.supabaseKey,
    ),
    GoogleSignIn.instance.initialize(
      serverClientId: kIsWeb ? null : Constants.googleServerClientKey,
    ),
    CommonServices.init(),
  ]);
  SemanticsBinding.instance.ensureSemantics();

  if (kDebugMode) {
    Supabase.instance.client.realtime.onOpen(() {
      log('Realtime OPEN');
    });

    Supabase.instance.client.realtime.onClose((v) {
      log('Realtime CLOSED $v');
    });

    Supabase.instance.client.realtime.onError((error) {
      log('Realtime ERROR: $error');
    });
  }

  if (!kIsWeb) {
    unawaited(MobileAds.instance.initialize());
  }

  runApp(const CardGameApp());
}

class CardGameApp extends StatefulWidget {
  const CardGameApp({super.key});

  @override
  State<CardGameApp> createState() => _CardGameAppState();
}

class _CardGameAppState extends State<CardGameApp> {
  late final AppLifecycleListener _lifecycleListener;

  @override
  void initState() {
    super.initState();
    _lifecycleListener = AppLifecycleListener(onResume: _refreshExpiredSession);
  }

  Future<void> _refreshExpiredSession() async {
    if (Get.testMode) return;
    try {
      final session = Supabase.instance.client.auth.currentSession;
      if (session != null && session.isExpired) {
        await Supabase.instance.client.auth.refreshSession();
      }
    } catch (e, stackTrace) {
      log(
        'Supabase session refresh on resume failed: $e',
        stackTrace: stackTrace,
      );
    }
  }

  @override
  void dispose() {
    _lifecycleListener.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AppMaterialApp(
      title: 'Card Game',
      debugShowCheckedModeBanner: false,
      scrollBehavior: const MaterialScrollBehavior().copyWith(
        dragDevices: {
          PointerDeviceKind.mouse,
          PointerDeviceKind.stylus,
          PointerDeviceKind.touch,
          PointerDeviceKind.trackpad,
          PointerDeviceKind.unknown,
        },
      ),
      theme: AppTheme.dark,
      darkTheme: AppTheme.dark,
      themeMode: ThemeMode.dark,
      defaultTransition: Transition.cupertino,
      transitionDuration: AppMotion.standard,
      getPages: AppPages.routes,
      initialRoute: WebRouteHelper.getInitialRoute(),
      initialBinding: AppBinding(),
      builder: FToastBuilder(),
    );
  }
}
