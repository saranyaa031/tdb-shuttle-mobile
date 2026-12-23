import 'package:flutter/material.dart';

void main() {
  runApp(const TdbShuttleSetupApp());
}

class TdbShuttleSetupApp extends StatelessWidget {
  const TdbShuttleSetupApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      home: Scaffold(
        body: Center(
          child: Text('TDB Shuttle setup'),
        ),
      ),
    );
  }
}
