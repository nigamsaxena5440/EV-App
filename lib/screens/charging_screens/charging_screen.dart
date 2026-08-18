import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import 'charging_complete_screen.dart';

class ChargingScreen extends StatefulWidget {
  final String sessionId;
  final ChargingApiService api;

  const ChargingScreen({
    super.key,
    required this.sessionId,
    required this.api,
  });

  @override
  State<ChargingScreen> createState() => _ChargingScreenState();
}

class _ChargingScreenState extends State<ChargingScreen> {
  Timer? _timer;

  ChargingSession? session;
  double targetEnergyKwh = 20.0;

  bool isLoading = true;
  bool isStopping = false;

  String? errorMessage;

  @override
  void initState() {
    super.initState();

    _loadSession();

    _timer = Timer.periodic(
      const Duration(seconds: 2),
          (_) => _loadSession(),
    );
  }

  Future<void> _loadSession() async {
    try {
      final result = await widget.api.getSessionStatus(
        widget.sessionId,
      );

      if (!mounted) return;

      setState(() {
        session = result;
        isLoading = false;
        errorMessage = null;
      });

      if (result.status == 'Completed') {
        _timer?.cancel();

        if (!mounted) return;

        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (_) => ChargingCompleteScreen(
              session: result,
              api: widget.api,
            ),
          ),
        );
        return;
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });
    }
  }

  Future<void> _stopCharging() async {
    if (session == null || isStopping) return;

    final shouldStop = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Stop Charging?'),
          content: const Text(
            'Are you sure you want to stop the charging session?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Stop'),
            ),
          ],
        );
      },
    );

    if (shouldStop != true) return;

    setState(() {
      isStopping = true;
    });

    try {
      await widget.api.stopCharging(
        widget.sessionId,
      );

      await Future.delayed(
        const Duration(milliseconds: 500),
      );

      await _loadSession();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    } finally {
      if (!mounted) return;

      setState(() {
        isStopping = false;
      });
    }
  }

  double _chargingProgress() {
    final energy = session?.energyKwh ?? 0;

    if (targetEnergyKwh <= 0) {
      return 0;
    }

    return (energy / targetEnergyKwh)
        .clamp(0.0, 1.0);
  }

  String _progressPercentage() {
    return '${(_chargingProgress() * 100).toStringAsFixed(0)}%';
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        title: const Text(
          'Live Charging',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (isLoading && session == null) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null && session == null) {
      return _buildError();
    }

    if (session == null) {
      return const Center(
        child: Text('No charging session found'),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSession,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(
          16,
          16,
          16,
          30,
        ),
        children: [
          _buildStationCard(),
          const SizedBox(height: 16),
          _buildChargingStatusCard(),
          const SizedBox(height: 16),
          _buildEnergyCard(),
          const SizedBox(height: 16),
          _buildMetricsGrid(),
          const SizedBox(height: 20),
          _buildStopButton(),
        ],
      ),
    );
  }

  Widget _buildStationCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 12,
            offset: const Offset(0, 4),
            color: Colors.black.withOpacity(0.06),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 52,
            width: 52,
            decoration: BoxDecoration(
              color: const Color(0xFFE4F5EF),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.ev_station_rounded,
              color: Color(0xFF0B6B57),
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session?.stationName ?? '--',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  "${session?.connectorType ?? '--'} • ${session?.powerKw ?? ''}",
                  style: TextStyle(
                    fontSize: 13,
                    color: Colors.grey.shade600,
                  ),
                ),
              ],
            ),
          ),
          _statusChip(),
        ],
      ),
    );
  }
  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'preparing':
        return Colors.orange;

      case 'charging':
        return const Color(0xFF0B6B57);

      case 'finishing':
        return Colors.blue;

      case 'completed':
        return Colors.grey;

      default:
        return Colors.grey;
    }
  }

  Widget _statusChip() {
    final status =
        session?.status ?? 'Unknown';

    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 12,
        vertical: 7,
      ),
      decoration: BoxDecoration(
        color: color.withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }

  Widget _buildChargingStatusCard() {
    final status = session?.status ?? 'Unknown';

    if (status == 'Preparing') {
      return _buildPreparingCard();
    }

    if (status == 'Finishing') {
      return _buildFinishingCard();
    }

    return _buildChargingProgressCard();
  }

  Widget _buildPreparingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: const Color(0xFF0B6B57),
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Text(
            'Preparing charging...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 24),

          SizedBox(
            height: 55,
            width: 55,
            child: CircularProgressIndicator(
              strokeWidth: 5,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 18),

          Text(
            'Please wait while the charger starts.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildFinishingCard() {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.blueGrey,
        borderRadius: BorderRadius.circular(24),
      ),
      child: const Column(
        children: [
          Text(
            'Finishing charging...',
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),

          SizedBox(height: 24),

          SizedBox(
            height: 55,
            width: 55,
            child: CircularProgressIndicator(
              strokeWidth: 5,
              color: Colors.white,
            ),
          ),

          SizedBox(height: 18),

          Text(
            'Finalizing charging session.',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChargingProgressCard() {
    final progress = _chargingProgress();

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: const Color(0xFF0B6B57),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            blurRadius: 18,
            offset: const Offset(0, 7),
            color: const Color(0xFF0B6B57)
                .withOpacity(0.20),
          ),
        ],
      ),
      child: Column(
        children: [
          const Text(
            'Charging in progress',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 20),

          SizedBox(
            height: 190,
            width: 190,
            child: Stack(
              alignment: Alignment.center,
              children: [
                SizedBox(
                  height: 180,
                  width: 180,
                  child: CircularProgressIndicator(
                    value: progress,
                    strokeWidth: 12,
                    backgroundColor: Colors.white24,
                    valueColor:
                    const AlwaysStoppedAnimation<Color>(
                      Colors.white,
                    ),
                  ),
                ),

                Column(
                  mainAxisAlignment:
                  MainAxisAlignment.center,
                  children: [
                    Text(
                      '${(progress * 100).toStringAsFixed(0)}%',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 30,
                        fontWeight: FontWeight.w800,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${session?.energyKwh.toStringAsFixed(2) ?? '0.00'} kWh',
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),

          const SizedBox(height: 20),

          Text(
            '₹${(session?.amount ?? 0).toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 28,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 4),

          const Text(
            'Current charging amount',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEnergyCard() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: _cardDecoration(),
      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,
        children: [
          const Text(
            'Session Information',
            style: TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _infoItem(
                  icon: Icons.bolt_rounded,
                  title: 'Energy',
                  value:
                  '${session?.energyKwh.toStringAsFixed(2) ?? '0.00'} kWh',
                ),
              ),
              Expanded(
                child: _infoItem(
                  icon: Icons.currency_rupee_rounded,
                  title: 'Amount',
                  value:
                  '₹${session?.amount.toStringAsFixed(2) ?? '0.00'}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: _infoItem(
                  icon: Icons.speed_rounded,
                  title: 'Rate',
                  value:
                  '₹${session?.pricePerKwh.toStringAsFixed(2) ?? '0.00'}/kWh',
                ),
              ),
              Expanded(
                child: _infoItem(
                  icon: Icons.ev_station,
                  title: 'Connector',
                  value: session?.connectorType ?? '--'
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _infoItem({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Container(
          height: 40,
          width: 40,
          decoration: BoxDecoration(
            color: const Color(0xFFEAF5F1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            icon,
            color: const Color(0xFF0B6B57),
            size: 20,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 11,
                  color: Colors.grey.shade600,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMetricsGrid() {
    return Row(
      children: [
        Expanded(
          child: _metricCard(
            icon: Icons.flash_on_rounded,
            title: 'Power',
            value:
            '${session?.powerKw.toStringAsFixed(1) ?? '0.0'} kW',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _metricCard(
            icon: Icons.electric_bolt_rounded,
            title: 'Voltage',
            value:
            '${session?.voltage.toStringAsFixed(0) ?? '0'} V',
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _metricCard(
            icon: Icons.battery_charging_full_rounded,
            title: 'Current',
            value:
            '${session?.current.toStringAsFixed(0) ?? '0'} A',
          ),
        ),
      ],
    );
  }

  Widget _metricCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 14,
      ),
      decoration: _cardDecoration(),
      child: Column(
        children: [
          Icon(
            icon,
            color: const Color(0xFF0B6B57),
            size: 22,
          ),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 11,
              color: Colors.grey.shade600,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStopButton() {
    final status = session?.status ?? '';

    final disableStop =
        status == 'Preparing' ||
            status == 'Finishing' ||
            status == 'Completed' ||
            isStopping;

    final showLoader =
        isStopping || status == 'Finishing';

    return SizedBox(
      height: 56,
      child: FilledButton(
        onPressed:
        disableStop ? null : _stopCharging,
        style: FilledButton.styleFrom(
          backgroundColor: Colors.red.shade600,
          disabledBackgroundColor:
          Colors.grey.shade300,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: showLoader
            ? const SizedBox(
          height: 22,
          width: 22,
          child: CircularProgressIndicator(
            strokeWidth: 2.5,
            color: Colors.white,
          ),
        )
            : Row(
          mainAxisAlignment:
          MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.stop_circle_outlined,
            ),
            const SizedBox(width: 8),
            Text(
              status == 'Preparing'
                  ? 'Preparing...'
                  : 'Stop Charging',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.error_outline,
              size: 55,
              color: Colors.red,
            ),
            const SizedBox(height: 12),
            const Text(
              'Unable to load charging session',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              errorMessage ?? 'Unknown error',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.grey.shade600,
              ),
            ),
            const SizedBox(height: 18),
            FilledButton(
              onPressed: () {
                setState(() {
                  isLoading = true;
                  errorMessage = null;
                });

                _loadSession();
              },
              child: const Text('Retry'),
            ),
          ],
        ),
      ),
    );
  }

  BoxDecoration _cardDecoration() {
    return BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      boxShadow: [
        BoxShadow(
          blurRadius: 12,
          offset: const Offset(0, 4),
          color: Colors.black.withOpacity(0.05),
        ),
      ],
    );
  }
}