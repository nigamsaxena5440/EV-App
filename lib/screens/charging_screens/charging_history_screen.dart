import 'package:flutter/material.dart';
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../payment_screen/invoice_screen.dart';

class ChargingHistoryScreen extends StatefulWidget {
  final ChargingApiService api;

  const ChargingHistoryScreen({
    super.key,
    required this.api,
  });

  @override
  State<ChargingHistoryScreen> createState() =>
      ChargingHistoryScreenState();
}

class ChargingHistoryScreenState
    extends State<ChargingHistoryScreen> {
  List<ChargingSession> history = [];

  bool isLoading = true;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    loadHistory();
  }

  Future<void> loadHistory() async {
    try {
      if (mounted) {
        setState(() {
          isLoading = true;
          errorMessage = null;
        });
      }

      final result =
      await widget.api.getChargingHistory();

      debugPrint(
        'HISTORY SCREEN COUNT: ${result.length}',
      );

      if (!mounted) return;

      setState(() {
        history = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = e.toString();
      });

      debugPrint(
        'HISTORY SCREEN ERROR: $e',
      );
    }
  }

  Future<void> _refresh() async {
    await loadHistory();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),

      appBar: AppBar(
        title: const Text(
          'Charging History',
          style: TextStyle(
            fontWeight: FontWeight.w700,
            color: Colors.black,
          ),
        ),
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        iconTheme: const IconThemeData(
          color: Colors.black,
        ),
      ),

      body: _buildHistoryBody(),
    );
  }

  Widget _buildHistoryBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 50,
                color: Colors.red,
              ),

              const SizedBox(height: 12),

              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 16),

              FilledButton(
                onPressed: loadHistory,
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    if (history.isEmpty) {
      return RefreshIndicator(
        onRefresh: _refresh,
        child: ListView(
          physics:
          const AlwaysScrollableScrollPhysics(),
          children: const [
            SizedBox(height: 180),

            Icon(
              Icons.ev_station_outlined,
              size: 70,
              color: Colors.grey,
            ),

            SizedBox(height: 15),

            Center(
              child: Text(
                'No charging history yet',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),

            SizedBox(height: 8),

            Center(
              child: Text(
                'Completed charging sessions will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _refresh,
      child: ListView.builder(
        physics:
        const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.all(16),
        itemCount: history.length,
        itemBuilder: (context, index) {
          final session = history[index];

          return _historyCard(session);
        },
      ),
    );
  }

  Widget _historyCard(
      ChargingSession session,
      ) {
    return Container(
      margin: const EdgeInsets.only(
        bottom: 14,
      ),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            blurRadius: 10,
            offset: const Offset(0, 3),
            color:
            Colors.black.withOpacity(0.05),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              Container(
                height: 48,
                width: 48,
                decoration: BoxDecoration(
                  color:
                  const Color(0xFFE4F5EF),
                  borderRadius:
                  BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.ev_station_rounded,
                  color:
                  Color(0xFF0B6B57),
                ),
              ),

              const SizedBox(width: 12),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,
                  children: [
                    Text(
                      session.stationName,
                      maxLines: 1,
                      overflow:
                      TextOverflow.ellipsis,
                      style:
                      const TextStyle(
                        fontSize: 16,
                        fontWeight:
                        FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      '${session.connectorType} • '
                          '${session.powerKw.toStringAsFixed(0)} kW',
                      style: TextStyle(
                        fontSize: 12,
                        color:
                        Colors.grey.shade600,
                      ),
                    ),
                  ],
                ),
              ),

              _paymentStatusChip(
                session.paymentStatus,
              ),
            ],
          ),

          const SizedBox(height: 14),

          Divider(
            color: Colors.grey.shade200,
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: _historyInfo(
                  'Energy',
                  '${session.energyKwh.toStringAsFixed(2)} kWh',
                ),
              ),

              Expanded(
                child: _historyInfo(
                  'Amount',
                  '₹${session.amount.toStringAsFixed(2)}',
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _historyInfo(
                  'Rate',
                  '₹${session.pricePerKwh.toStringAsFixed(2)}/kWh',
                ),
              ),

              Expanded(
                child: _historyInfo(
                  'Session',
                  session.sessionId,
                ),
              ),
            ],
          ),

          const SizedBox(height: 10),

          Row(
            children: [
              Expanded(
                child: _historyInfo(
                  'Payment',
                  session.paymentMethod.isEmpty
                      ? '--'
                      : session.paymentMethod,
                ),
              ),

              Expanded(
                child: _historyInfo(
                  'Payment ID',
                  session.paymentId.isEmpty
                      ? '--'
                      : session.paymentId,
                ),
              ),
            ],
          ),

          const SizedBox(height: 14),

          SizedBox(
            width: double.infinity,
            height: 44,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        InvoiceScreen(
                          session: session,
                          api: widget.api,
                        ),
                  ),
                );
              },
              icon: const Icon(
                Icons.receipt_long_rounded,
              ),
              label: const Text(
                'View Invoice',
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentStatusChip(
      String status,
      ) {
    final paid =
        status.toUpperCase() == 'PAID';

    return Container(
      padding:
      const EdgeInsets.symmetric(
        horizontal: 9,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: paid
            ? const Color(0xFFE4F5EF)
            : const Color(0xFFFFF3E0),
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Text(
        paid ? 'PAID' : status,
        style: TextStyle(
          fontSize: 10,
          fontWeight:
          FontWeight.w700,
          color: paid
              ? const Color(0xFF0B6B57)
              : Colors.orange,
        ),
      ),
    );
  }

  Widget _historyInfo(
      String title,
      String value,
      ) {
    return Column(
      crossAxisAlignment:
      CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: TextStyle(
            fontSize: 11,
            color:
            Colors.grey.shade600,
          ),
        ),

        const SizedBox(height: 4),

        Text(
          value,
          maxLines: 1,
          overflow:
          TextOverflow.ellipsis,
          style: const TextStyle(
            fontSize: 13,
            fontWeight:
            FontWeight.w700,
          ),
        ),
      ],
    );
  }
}