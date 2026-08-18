import 'package:flutter/material.dart';
import 'package:ocpp_flutter_test/screens/main_navigation_screen.dart';

import 'screens/home_screen/home_screen.dart';
import 'services/charging_api_service.dart';

void main() {
  runApp(const OcppTestApp());
}

class OcppTestApp extends StatelessWidget {
  const OcppTestApp({super.key});

  @override
  Widget build(BuildContext context) {
    final api = ChargingApiService(
      useMockApi: true,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'EV Charge',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF0B6B57),
        ),
        useMaterial3: true,
      ),
      home: MainNavigationScreen(
        api: api,
      ),
    );
  }
}