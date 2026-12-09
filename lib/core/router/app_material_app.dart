import 'package:flutter/foundation.dart';
import 'package:get/get.dart';
import 'package:material_ui/material_ui.dart';

/// Drop-in replacement for [GetMaterialApp] backed by `package:material_ui`'s
/// [MaterialApp] while preserving GetX routing, bindings, and dialogs.
///
/// `get` v4.x types [GetMaterialApp.theme] and [GetMaterialApp.themeMode]
/// against legacy `package:flutter/material.dart`. This widget accepts
/// `package:material_ui` [ThemeData] and [ThemeMode] directly and installs
/// [MaterialUiCompatibilityBridge] so GetX utilities (`Get.dialog`,
/// `Get.bottomSheet`) can still resolve legacy `Theme` and
/// `MaterialLocalizations`.
class AppMaterialApp extends StatelessWidget {
  const AppMaterialApp({
    super.key,
    this.navigatorKey,
    this.scaffoldMessengerKey,
    this.home,
    this.routes = const <String, WidgetBuilder>{},
    this.initialRoute,
    this.onGenerateRoute,
    this.onGenerateInitialRoutes,
    this.onUnknownRoute,
    this.navigatorObservers = const <NavigatorObserver>[],
    this.builder,
    this.textDirection,
    this.title = '',
    this.onGenerateTitle,
    this.color,
    this.theme,
    this.darkTheme,
    this.themeMode = ThemeMode.system,
    this.locale,
    this.fallbackLocale,
    this.localizationsDelegates,
    this.localeListResolutionCallback,
    this.localeResolutionCallback,
    this.supportedLocales = const <Locale>[Locale('en', 'US')],
    this.debugShowMaterialGrid = false,
    this.showPerformanceOverlay = false,
    this.checkerboardRasterCacheImages = false,
    this.checkerboardOffscreenLayers = false,
    this.showSemanticsDebugger = false,
    this.debugShowCheckedModeBanner = true,
    this.shortcuts,
    this.scrollBehavior,
    this.customTransition,
    this.translationsKeys,
    this.translations,
    this.onInit,
    this.onReady,
    this.onDispose,
    this.routingCallback,
    this.defaultTransition,
    this.getPages,
    this.opaqueRoute,
    this.enableLog = kDebugMode,
    this.logWriterCallback,
    this.popGesture,
    this.transitionDuration,
    this.defaultGlobalState,
    this.smartManagement = SmartManagement.full,
    this.initialBinding,
    this.unknownRoute,
    this.highContrastTheme,
    this.highContrastDarkTheme,
    this.actions,
  });

  final GlobalKey<NavigatorState>? navigatorKey;
  final GlobalKey<ScaffoldMessengerState>? scaffoldMessengerKey;
  final Widget? home;
  final Map<String, WidgetBuilder>? routes;
  final String? initialRoute;
  final RouteFactory? onGenerateRoute;
  final InitialRouteListFactory? onGenerateInitialRoutes;
  final RouteFactory? onUnknownRoute;
  final List<NavigatorObserver>? navigatorObservers;
  final TransitionBuilder? builder;
  final String title;
  final GenerateAppTitle? onGenerateTitle;
  final ThemeData? theme;
  final ThemeData? darkTheme;
  final ThemeMode themeMode;
  final CustomTransition? customTransition;
  final Color? color;
  final Map<String, Map<String, String>>? translationsKeys;
  final Translations? translations;
  final TextDirection? textDirection;
  final Locale? locale;
  final Locale? fallbackLocale;
  final Iterable<LocalizationsDelegate<dynamic>>? localizationsDelegates;
  final LocaleListResolutionCallback? localeListResolutionCallback;
  final LocaleResolutionCallback? localeResolutionCallback;
  final Iterable<Locale> supportedLocales;
  final bool showPerformanceOverlay;
  final bool checkerboardRasterCacheImages;
  final bool checkerboardOffscreenLayers;
  final bool showSemanticsDebugger;
  final bool debugShowCheckedModeBanner;
  final Map<LogicalKeySet, Intent>? shortcuts;
  final ScrollBehavior? scrollBehavior;
  final ThemeData? highContrastTheme;
  final ThemeData? highContrastDarkTheme;
  final Map<Type, Action<Intent>>? actions;
  final bool debugShowMaterialGrid;
  final ValueChanged<Routing?>? routingCallback;
  final Transition? defaultTransition;
  final bool? opaqueRoute;
  final VoidCallback? onInit;
  final VoidCallback? onReady;
  final VoidCallback? onDispose;
  final bool? enableLog;
  final LogWriterCallback? logWriterCallback;
  final bool? popGesture;
  final SmartManagement smartManagement;
  final Bindings? initialBinding;
  final Duration? transitionDuration;
  final bool? defaultGlobalState;
  final List<GetPage<dynamic>>? getPages;
  final GetPage<dynamic>? unknownRoute;

  @override
  Widget build(BuildContext context) {
    return GetBuilder<GetMaterialController>(
      init: Get.rootController,
      dispose: (_) {
        onDispose?.call();
      },
      initState: (_) {
        Get.engine.addPostFrameCallback((_) {
          onReady?.call();
        });
        if (locale != null) Get.locale = locale;
        if (fallbackLocale != null) Get.fallbackLocale = fallbackLocale;
        if (translations != null) {
          Get.addTranslations(translations!.keys);
        } else if (translationsKeys != null) {
          Get.addTranslations(translationsKeys!);
        }

        Get.customTransition = customTransition;
        initialBinding?.dependencies();
        if (getPages != null) {
          Get.addPages(getPages!);
        }

        Get.smartManagement = smartManagement;
        onInit?.call();

        Get.config(
          enableLog: enableLog ?? Get.isLogEnable,
          logWriterCallback: logWriterCallback,
          defaultTransition: defaultTransition ?? Get.defaultTransition,
          defaultOpaqueRoute: opaqueRoute ?? Get.isOpaqueRouteDefault,
          defaultPopGesture: popGesture ?? Get.isPopGestureEnable,
          defaultDurationTransition:
              transitionDuration ?? Get.defaultTransitionDuration,
        );
      },
      builder: (ctrl) => MaterialApp(
        key: ctrl.unikey,
        navigatorKey: navigatorKey == null ? Get.key : Get.addKey(navigatorKey!),
        scaffoldMessengerKey: scaffoldMessengerKey,
        home: home,
        routes: routes ?? const <String, WidgetBuilder>{},
        initialRoute: initialRoute,
        onGenerateRoute: getPages != null ? _generator : onGenerateRoute,
        onGenerateInitialRoutes: (getPages == null || home != null)
            ? onGenerateInitialRoutes
            : _initialRoutesGenerate,
        onUnknownRoute: onUnknownRoute,
        navigatorObservers: <NavigatorObserver>[
          GetObserver(routingCallback, Get.routing),
          ...?navigatorObservers,
        ],
        builder: _defaultBuilder,
        title: title,
        onGenerateTitle: onGenerateTitle,
        color: color,
        theme: theme ?? ThemeData.fallback(),
        darkTheme: darkTheme ?? theme ?? ThemeData.fallback(),
        highContrastTheme: highContrastTheme,
        highContrastDarkTheme: highContrastDarkTheme,
        themeMode: themeMode,
        locale: Get.locale ?? locale,
        localizationsDelegates: localizationsDelegates,
        localeListResolutionCallback: localeListResolutionCallback,
        localeResolutionCallback: localeResolutionCallback,
        supportedLocales: supportedLocales,
        debugShowMaterialGrid: debugShowMaterialGrid,
        showPerformanceOverlay: showPerformanceOverlay,
        checkerboardRasterCacheImages: checkerboardRasterCacheImages,
        checkerboardOffscreenLayers: checkerboardOffscreenLayers,
        showSemanticsDebugger: showSemanticsDebugger,
        debugShowCheckedModeBanner: debugShowCheckedModeBanner,
        shortcuts: shortcuts,
        actions: actions,
        scrollBehavior: scrollBehavior,
      ),
    );
  }

  Widget _defaultBuilder(BuildContext context, Widget? child) {
    final resolvedChild = Directionality(
      textDirection:
          textDirection ??
          (rtlLanguages.contains(Get.locale?.languageCode)
              ? TextDirection.rtl
              : TextDirection.ltr),
      // Bridge theme & localizations for third-party GetX dialogs/bottomSheets
      // that still depend on package:flutter/material.dart.
      // ignore: deprecated_member_use
      child: MaterialUiCompatibilityBridge(
        child: child ?? const Material(),
      ),
    );
    return builder == null
        ? resolvedChild
        : builder!(context, resolvedChild);
  }

  Route<dynamic> _generator(RouteSettings settings) {
    return PageRedirect(
      settings: settings,
      unknownRoute: unknownRoute,
    ).page();
  }

  List<Route<dynamic>> _initialRoutesGenerate(String name) {
    return [
      PageRedirect(
        settings: RouteSettings(name: name),
        unknownRoute: unknownRoute,
      ).page(),
    ];
  }
}
