import 'dart:async';

import 'package:flutter/material.dart';
import 'package:ocpp_flutter_test/screens/payment_screen/wallet_screen.dart';
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../../services/mock_payment_service.dart';
import '../../widgets/station_card.dart';
import '../charging_screens/charging_screen.dart';
import '../station_details/station_detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final ChargingApiService api;

  const HomeScreen({
    super.key,
    required this.api,
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {

  Widget _buildWalletCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.account_balance_wallet_rounded,
                color: Color(0xFF0B6B57),
                size: 20,
              ),
              SizedBox(width: 6),
              Text(
                'Wallet',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 14,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Text(
            '₹${walletBalance.toStringAsFixed(2)}',
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
            ),
          ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            height: 36,
            child: OutlinedButton(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WalletScreen(),
                  ),
                );

                _loadWalletBalance();
              },
              style: OutlinedButton.styleFrom(
                foregroundColor:
                const Color(0xFF0B6B57),
                side: const BorderSide(
                  color: Color(0xFF0B6B57),
                ),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'View Wallet',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActiveChargingCard() {
    if (activeSession == null) {
      return _buildNoChargingCard();
    }

    final session = activeSession!;

    return Container(
      padding: const EdgeInsets.all(16),
      height: 160,
      decoration: BoxDecoration(
        color: const Color(0xFF0B6B57),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 4),
            color: const Color(0xFF0B6B57)
                .withOpacity(0.18),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.bolt_rounded,
                color: Colors.white,
                size: 18,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Charging',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 14,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Text(
            '${session.energyKwh.toStringAsFixed(2)} kWh',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 3),

          Text(
            '₹${session.amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),

          const Spacer(),

          SizedBox(
            width: double.infinity,
            height: 36,
            child: FilledButton(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ChargingScreen(
                      sessionId: session.sessionId,
                      api: widget.api,
                    ),
                  ),
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor: Colors.white,
                foregroundColor:
                const Color(0xFF0B6B57),
                padding: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(10),
                ),
              ),
              child: const Text(
                'View',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildNoChargingCard() {
    return Container(
      padding: const EdgeInsets.all(16),
      height: 160,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: Colors.grey.shade200,
        ),
      ),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.ev_station_outlined,
            color: Color(0xFF0B6B57),
            size: 22,
          ),
          const SizedBox(height: 12),
          const Text(
            'No Active Charging',
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            'Find a charger nearby',
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey.shade600,
            ),
          ),
          const Spacer(),
          const Icon(
            Icons.arrow_forward_rounded,
            color: Color(0xFF0B6B57),
          ),
        ],
      ),
    );
  }

  Widget _activeValue(
      String value,
      String label,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
          ),
        ),
      ],
    );
  }

  ChargingSession? activeSession;
  Timer? _activeTimer;
  final paymentService = MockPaymentService.instance;

  double walletBalance = 0;


  late Future<List<ChargingStation>> futureStations;

  String searchText = '';
  String selectedFilter = 'All';

  final List<String> filters = [
    'All',
    'Available',
    'DC Fast',
    'AC',
  ];

  @override
  void initState() {
    super.initState();

    futureStations = widget.api.getStations();

    _loadActiveSession();
    _loadWalletBalance();

    _activeTimer = Timer.periodic(
      const Duration(seconds: 2),
          (_) {
        _loadActiveSession();
        _loadWalletBalance();
      },
    );
  }

  @override
  void dispose() {
    _activeTimer?.cancel();
    super.dispose();
  }

  Future<void> _loadWalletBalance() async {
    try {
      final wallet =
      await paymentService.getWallet();

      if (!mounted) return;

      setState(() {
        walletBalance = wallet.balance;
      });
    } catch (e) {
      debugPrint(
        'WALLET BALANCE ERROR: $e',
      );
    }
  }

  Future<void> _loadActiveSession() async {
    try {
      final result = await widget.api.getActiveSession();

      if (!mounted) return;

      setState(() {
        activeSession = result;
      });
    } catch (e) {
      debugPrint(
        'ACTIVE SESSION ERROR: $e',
      );
    }
  }


  Future<void> _refresh() async {
    setState(() {
      futureStations = widget.api.getStations();
    });

    await futureStations;
  }

  List<ChargingStation> _filterStations(
      List<ChargingStation> stations,
      ) {
    return stations.where((station) {
      final query = searchText.trim().toLowerCase();

      final matchesSearch =
          query.isEmpty ||
              station.stationName
                  .toLowerCase()
                  .contains(query) ||
              station.address
                  .toLowerCase()
                  .contains(query);

      if (!matchesSearch) {
        return false;
      }

      if (selectedFilter == 'All') {
        return true;
      }

      if (selectedFilter == 'Available') {
        return station.status.toLowerCase() ==
            'available';
      }

      if (selectedFilter == 'DC Fast') {
        return station.connectors.any(
              (connector) =>
          connector.powerKw >= 40,
        );
      }

      if (selectedFilter == 'AC') {
        return station.connectors.any(
              (connector) =>
          connector.powerKw < 40,
        );
      }

      return true;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'EV Charge',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: FutureBuilder<List<ChargingStation>>(
        future: futureStations,
        builder: (context, snapshot) {
          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(),
            );
          }

          if (snapshot.hasError) {
            return _errorWidget(
              snapshot.error.toString(),
            );
          }

          final stations =
              snapshot.data ?? [];

          final filteredStations =
          _filterStations(stations);

          return RefreshIndicator(
            onRefresh: _refresh,
            child: ListView(
              physics:
              const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.fromLTRB(
                16,
                12,
                16,
                30,
              ),
              children: [
                _welcomeSection(),

                const SizedBox(height: 16),

                Row(
                  children: [
                    Expanded(
                      child: _buildWalletCard(),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _buildActiveChargingCard(),
                    ),
                  ],
                ),

                const SizedBox(height: 18),

                const SizedBox(height: 18),

                _searchBar(),

                const SizedBox(height: 16),

                _filterRow(),

                const SizedBox(height: 22),

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Nearby Charging Stations',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    Text(
                      '${filteredStations.length} found',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 13),

                if (filteredStations.isEmpty)
                  _emptyState()
                else
                  ...filteredStations.map(
                        (station) => StationCard(
                      station: station,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) =>
                                StationDetailScreen(
                                  stationId:
                                  station.stationId,
                                ),
                          ),
                        );
                      },
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _welcomeSection() {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          'Good Evening 👋',
          style: TextStyle(
            fontSize: 14,
            color: Colors.grey.shade600,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Where do you want to charge?',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.w800,
          ),
        ),
      ],
    );
  }

  Widget _searchBar() {
    return TextField(
      onChanged: (value) {
        setState(() {
          searchText = value;
        });
      },
      decoration: InputDecoration(
        hintText: 'Search charging station',
        prefixIcon: const Icon(
          Icons.search_rounded,
        ),
        suffixIcon: const Icon(
          Icons.tune_rounded,
        ),
        filled: true,
        fillColor: Colors.white,
        contentPadding:
        const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 15,
        ),
        border: OutlineInputBorder(
          borderRadius:
          BorderRadius.circular(16),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _filterRow() {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: filters.length,
        separatorBuilder: (_, __) =>
        const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final filter = filters[index];
          final selected =
              selectedFilter == filter;

          return ChoiceChip(
            label: Text(filter),
            selected: selected,
            onSelected: (_) {
              setState(() {
                selectedFilter = filter;
              });
            },
            selectedColor:
            const Color(0xFF0B6B57),
            labelStyle: TextStyle(
              color: selected
                  ? Colors.white
                  : Colors.black87,
              fontWeight:
              selected
                  ? FontWeight.w700
                  : FontWeight.w500,
            ),
            backgroundColor: Colors.white,
            side: BorderSide.none,
          );
        },
      ),
    );
  }

  Widget _emptyState() {
    return Container(
      margin: const EdgeInsets.only(top: 50),
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        children: [
          Icon(
            Icons.ev_station_outlined,
            size: 70,
            color: Colors.grey.shade400,
          ),
          const SizedBox(height: 15),
          const Text(
            'No charging stations found',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Try another search or filter.',
            style: TextStyle(
              color: Colors.grey.shade600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _errorWidget(String error) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.wifi_off_rounded,
              size: 55,
              color: Colors.grey,
            ),
            const SizedBox(height: 15),
            const Text(
              'Unable to load stations',
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              error,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 15),
            FilledButton(
              onPressed: _refresh,
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }
}