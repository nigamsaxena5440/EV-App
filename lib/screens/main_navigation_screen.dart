import 'package:flutter/material.dart';

import 'package:ocpp_flutter_test/screens/profile_screen/profile_screen.dart';

import '../services/charging_api_service.dart';
import 'charging_screens/charging_history_screen.dart';
import 'home_screen/home_screen.dart';
import 'map_screen/map_screen.dart';
import 'payment_screen/wallet_screen.dart';

class MainNavigationScreen extends StatefulWidget {
  final ChargingApiService api;
  final int initialIndex;

  const MainNavigationScreen({
    super.key,
    required this.api,
    this.initialIndex = 0,
  });

  @override
  State<MainNavigationScreen> createState() =>
      _MainNavigationScreenState();
}

class _MainNavigationScreenState
    extends State<MainNavigationScreen> {
  late int currentIndex;

  late final List<Widget> screens;

  final GlobalKey<ChargingHistoryScreenState>
  historyKey =
  GlobalKey<ChargingHistoryScreenState>();

  final GlobalKey<WalletScreenState> walletKey =
  GlobalKey<WalletScreenState>();

  @override
  void initState() {
    super.initState();

    currentIndex = widget.initialIndex;

    screens = [
      HomeScreen(
        api: widget.api,
      ),

      MapScreen(
        api: widget.api,
      ),

      ChargingHistoryScreen(
        key: historyKey,
        api: widget.api,
      ),

      WalletScreen(
        key: walletKey,
      ),

      const ProfileScreen(),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: currentIndex,
        children: screens,
      ),

      bottomNavigationBar: NavigationBar(
        selectedIndex: currentIndex,

        onDestinationSelected: (index) {
          setState(() {
            currentIndex = index;
          });

          // Activity tab
          if (index == 2) {
            historyKey.currentState
                ?.loadHistory();
          }

          // Wallet
          if (index == 3) {
            walletKey.currentState?.loadWalletData();
          }
        },

        backgroundColor: Colors.white,

        indicatorColor:
        const Color(0xFFE4F5EF),

        destinations: const [
          NavigationDestination(
            icon: Icon(
              Icons.home_outlined,
            ),
            selectedIcon: Icon(
              Icons.home_rounded,
            ),
            label: 'Home',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.map_outlined,
            ),
            selectedIcon: Icon(
              Icons.map_rounded,
            ),
            label: 'Map',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.bolt_outlined,
            ),
            selectedIcon: Icon(
              Icons.bolt_rounded,
            ),
            label: 'Activity',
          ),

          NavigationDestination(
            icon: Icon(
              Icons
                  .account_balance_wallet_outlined,
            ),
            selectedIcon: Icon(
              Icons
                  .account_balance_wallet_rounded,
            ),
            label: 'Wallet',
          ),

          NavigationDestination(
            icon: Icon(
              Icons.person_outline_rounded,
            ),
            selectedIcon: Icon(
              Icons.person_rounded,
            ),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}