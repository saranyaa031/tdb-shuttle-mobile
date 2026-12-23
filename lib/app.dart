import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import 'api/mock_shuttle_api.dart';
import 'api/shuttle_api.dart';
import 'core/routing/app_router.dart';
import 'core/storage/app_prefs.dart';
import 'core/theme/app_theme.dart';
import 'core/time/ist_clock.dart';
import 'core/widgets/app_backdrop.dart';
import 'features/bookings/my_bookings_controller.dart';
import 'features/locale_controller.dart';
import 'features/splash/splash_gate.dart';
import 'features/theme_controller.dart';
import 'features/trips/trip_search_controller.dart';
import 'l10n/generated/app_localizations.dart';

class TdbShuttleApp extends StatefulWidget {
  const TdbShuttleApp({
    super.key,
    required this.prefs,
    this.api,
    this.nowIst,
    this.showSplash = true,
    this.initialLocation = '/',
  });

  final AppPrefs prefs;
  final ShuttleApi? api;
  final DateTime Function()? nowIst;
  final bool showSplash;
  final String initialLocation;

  @override
  State<TdbShuttleApp> createState() => _TdbShuttleAppState();
}

class _TdbShuttleAppState extends State<TdbShuttleApp> {
  late final ShuttleApi _api;
  late final GoRouter _router;
  late final DateTime Function() _nowIst;

  @override
  void initState() {
    super.initState();
    _nowIst = widget.nowIst ?? IstClock.now;
    IstClock.nowFn = _nowIst;
    _api =
        widget.api ??
        MockShuttleApi(nowIst: _nowIst, storage: widget.prefs.storage);
    _router = createAppRouter(
      prefs: widget.prefs,
      nowIst: _nowIst,
      initialLocation: widget.initialLocation,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ShuttleApi>.value(value: _api),
        Provider<AppPrefs>.value(value: widget.prefs),
        ChangeNotifierProvider(create: (_) => LocaleController(widget.prefs)),
        ChangeNotifierProvider(create: (_) => ThemeController(widget.prefs)),
        ChangeNotifierProvider(
          create: (_) => TripSearchController(
            api: _api,
            prefs: widget.prefs,
            nowIst: _nowIst,
          ),
        ),
        ChangeNotifierProvider(
          create: (_) => MyBookingsController(api: _api, nowIst: _nowIst),
        ),
      ],
      child: Consumer2<LocaleController, ThemeController>(
        builder: (context, localeController, themeController, _) {
          return MaterialApp.router(
            title: 'TDB Shuttle',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeController.mode,
            locale: localeController.locale,
            supportedLocales: AppLocalizations.supportedLocales,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            builder: (context, child) {
              return SplashGate(
                enabled: widget.showSplash,
                child: AppBackdrop(child: child ?? const SizedBox.shrink()),
              );
            },
            routerConfig: _router,
          );
        },
      ),
    );
  }
}
