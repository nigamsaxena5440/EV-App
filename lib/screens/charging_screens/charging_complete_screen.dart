import 'package:flutter/material.dart';
import 'package:ocpp_flutter_test/screens/payment_screen/payment_screen.dart';
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../payment_screen/invoice_screen.dart';

class ChargingCompleteScreen extends StatelessWidget {
  final ChargingSession session;
  final ChargingApiService api;

  const ChargingCompleteScreen({
    super.key,
    required this.session,
    required this.api,
  });

  String _formatDuration() {
    if (session.startedAtUtc == null ||
        session.stoppedAtUtc == null) {
      return '--';
    }

    final duration =
    session.stoppedAtUtc!.difference(
      session.startedAtUtc!,
    );

    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);

    if (hours > 0) {
      return '${hours}h ${minutes}m ${seconds}s';
    }

    return '${minutes}m ${seconds}s';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Charging Complete',
          style: TextStyle(
            color: Colors.black,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SizedBox(height: 10),

          /// SUCCESS ICON
          Center(
            child: Container(
              height: 95,
              width: 95,
              decoration: const BoxDecoration(
                color: Color(0xFFE3F5EC),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.check_rounded,
                size: 58,
                color: Color(0xFF0B6B57),
              ),
            ),
          ),

          const SizedBox(height: 18),

          const Text(
            'Charging completed successfully',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 21,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 6),

          Text(
            'Thank you for using our charging network',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: Colors.grey.shade600,
              fontSize: 13,
            ),
          ),

          const SizedBox(height: 24),

          /// AMOUNT CARD
          Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(
              color: const Color(0xFF0B6B57),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Column(
              children: [
                const Text(
                  'Total Amount',
                  style: TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '₹${session.amount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${session.energyKwh.toStringAsFixed(2)} kWh consumed',
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 18),

          /// SESSION DETAILS
          Container(
            padding: const EdgeInsets.all(18),
            decoration: _cardDecoration(),
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Session Details',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(height: 18),

                _detailRow(
                  'Station',
                  session.stationName,
                ),

                _divider(),

                _detailRow(
                  'Connector',
                    session?.connectorType ?? '--'
                ),

                _divider(),

                _detailRow(
                  'Charging Power',
                  '${session.powerKw.toStringAsFixed(1)} kW',
                ),

                _divider(),

                _detailRow(
                  'Energy Consumed',
                  '${session.energyKwh.toStringAsFixed(2)} kWh',
                ),

                _divider(),

                _detailRow(
                  'Rate',
                  '₹${session.pricePerKwh.toStringAsFixed(2)}/kWh',
                ),

                _divider(),

                _detailRow(
                  'Duration',
                  _formatDuration(),
                ),

                _divider(),

                _detailRow(
                  'Session ID',
                  session.sessionId,
                ),
              ],
            ),
          ),

          // const SizedBox(height: 18),
          //
          // /// PAYMENT STATUS
          // Container(
          //   padding: const EdgeInsets.all(16),
          //   decoration: BoxDecoration(
          //     color: Colors.white,
          //     borderRadius: BorderRadius.circular(18),
          //   ),
          //   child: Row(
          //     children: [
          //       Container(
          //         height: 42,
          //         width: 42,
          //         decoration: const BoxDecoration(
          //           color: Color(0xFFE3F5EC),
          //           shape: BoxShape.circle,
          //         ),
          //         child: const Icon(
          //           Icons.payment_rounded,
          //           color: Color(0xFF0B6B57),
          //         ),
          //       ),
          //       const SizedBox(width: 12),
          //       const Expanded(
          //         child: Column(
          //           crossAxisAlignment:
          //           CrossAxisAlignment.start,
          //           children: [
          //             Text(
          //               'Payment Status',
          //               style: TextStyle(
          //                 fontWeight: FontWeight.w600,
          //               ),
          //             ),
          //             SizedBox(height: 4),
          //             Text(
          //               'Payment completed successfully',
          //               style: TextStyle(
          //                 fontSize: 12,
          //                 color: Colors.grey,
          //               ),
          //             ),
          //           ],
          //         ),
          //       ),
          //       const Text(
          //         'PAID',
          //         style: TextStyle(
          //           color: Color(0xFF0B6B57),
          //           fontWeight: FontWeight.w800,
          //           fontSize: 12,
          //         ),
          //       ),
          //     ],
          //   ),
          // ),

          const SizedBox(height: 20),

          /// INVOICE BUTTON
          SizedBox(
            height: 54,
            child: OutlinedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => InvoiceScreen(
                      session: session,
                      api: api,
                    ),
                  ),
                );
              },
              icon: const Icon(
                Icons.receipt_long_rounded,
              ),
              label: const Text(
                'View Invoice',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                ),
              ),
              style: OutlinedButton.styleFrom(
                foregroundColor:
                const Color(0xFF0B6B57),
                side: const BorderSide(
                  color: Color(0xFF0B6B57),
                ),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
            ),
          ),

          const SizedBox(height: 12),

          if (session.paymentStatus.toUpperCase() != 'PAID') ...[
            const SizedBox(height: 12),

            SizedBox(
              width: double.infinity,
              height: 54,
              child: FilledButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => PaymentScreen(
                        session: session,
                      ),
                    ),
                  );
                },
                child: const Text(
                  'Pay Now',
                  style: TextStyle(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ),
          ],

          const SizedBox(height: 12),

          /// BACK HOME
          SizedBox(
            height: 54,
            child: FilledButton(
              onPressed: () {
                Navigator.popUntil(
                  context,
                      (route) => route.isFirst,
                );
              },
              style: FilledButton.styleFrom(
                backgroundColor:
                const Color(0xFF0B6B57),
                shape: RoundedRectangleBorder(
                  borderRadius:
                  BorderRadius.circular(16),
                ),
              ),
              child: const Text(
                'Back to Activity',
                style: TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 15,
                ),
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  Widget _detailRow(
      String title,
      String value,
      ) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 13,
              color: Colors.grey.shade600,
            ),
          ),
        ),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }

  Widget _divider() {
    return Padding(
      padding: const EdgeInsets.symmetric(
        vertical: 13,
      ),
      child: Divider(
        height: 1,
        color: Colors.grey.shade200,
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