import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'api/mock_shuttle_api.dart';
import 'api/shuttle_api.dart';
import 'core/time/ist_clock.dart';
import 'features/trips/trip_list_page.dart';
import 'features/trips/trip_search_controller.dart';

class TdbShuttleApp extends StatefulWidget {
  const TdbShuttleApp({
    super.key,
    this.api,
    this.nowIst,
  });

  final ShuttleApi? api;
  final DateTime Function()? nowIst;

  @override
  State<TdbShuttleApp> createState() => _TdbShuttleAppState();
}

class _TdbShuttleAppState extends State<TdbShuttleApp> {
  late final ShuttleApi _api;
  late final DateTime Function() _nowIst;

  @override
  void initState() {
    super.initState();
    _nowIst = widget.nowIst ?? IstClock.now;
    IstClock.nowFn = _nowIst;
    _api = widget.api ?? MockShuttleApi(nowIst: _nowIst);
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ShuttleApi>.value(value: _api),
        ChangeNotifierProvider(
          create: (_) => TripSearchController(api: _api, nowIst: _nowIst),
        ),
      ],
      child: MaterialApp(
        title: 'TDB Shuttle',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFB45309)),
          useMaterial3: true,
        ),
        home: const TripListPage(),
      ),
    );
  }
}
