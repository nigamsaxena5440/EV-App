import 'package:flutter/material.dart';
import '../../models/payment_models.dart';
import '../../models/charging_models.dart';
import '../../services/charging_api_service.dart';
import '../../services/mock_payment_service.dart';
import 'invoice_screen.dart';

class PaymentScreen extends StatefulWidget {
  final ChargingSession session;

  const PaymentScreen({
    super.key,
    required this.session,
  });

  @override
  State<PaymentScreen> createState() =>
      _PaymentScreenState();
}

class _PaymentScreenState
    extends State<PaymentScreen> {
  final paymentService =
      MockPaymentService.instance;
  final chargingApi = ChargingApiService();

  String selectedMethod = 'Wallet';

  Wallet? wallet;

  bool isLoadingWallet = true;
  bool isPaying = false;

  @override
  void initState() {
    super.initState();

    _loadWallet();
  }

  Future<void> _loadWallet() async {
    try {
      final result =
      await paymentService.getWallet();

      if (!mounted) return;

      setState(() {
        wallet = result;
        isLoadingWallet = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingWallet = false;
      });
    }
  }

  Future<void> _addMoney() async {
    final controller =
    TextEditingController();

    final amount = await showDialog<double>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text(
            'Add Money',
          ),
          content: TextField(
            controller: controller,
            keyboardType:
            const TextInputType.numberWithOptions(
              decimal: true,
            ),
            decoration:
            const InputDecoration(
              labelText: 'Amount',
              prefixText: '₹ ',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: const Text(
                'Cancel',
              ),
            ),
            FilledButton(
              onPressed: () {
                final value =
                double.tryParse(
                  controller.text.trim(),
                );

                Navigator.pop(
                  context,
                  value,
                );
              },
              child: const Text(
                'Add',
              ),
            ),
          ],
        );
      },
    );

    controller.dispose();

    if (amount == null || amount <= 0) {
      return;
    }

    try {
      final result =
      await paymentService.addMoney(
        amount,
      );

      if (!mounted) return;

      setState(() {
        wallet = result;
      });

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            '₹${amount.toStringAsFixed(2)} added successfully.',
          ),
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(
        SnackBar(
          content: Text(
            e.toString(),
          ),
        ),
      );
    }
  }

  Future<void> _pay() async {
    if (isPaying) return;

    setState(() {
      isPaying = true;
    });

    try {
      late PaymentResult result;

      final amount =
          widget.session.amount;

      switch (selectedMethod) {
        case 'Wallet':
          result =
          await paymentService
              .payWithWallet(amount);
          break;

        case 'UPI':
          result =
          await paymentService
              .payWithUpi(amount);
          break;

        case 'Card':
          result =
          await paymentService
              .payWithCard(amount);
          break;

        default:
          throw Exception(
            'Invalid payment method.',
          );
      }

      if (!mounted) return;

      if (!result.success) {
        ScaffoldMessenger.of(context)
            .showSnackBar(
          SnackBar(
            content: Text(
              result.message,
            ),
          ),
        );

        return;
      }

      if (selectedMethod == 'Wallet') {
        wallet =
        await paymentService.getWallet();
      }

      await chargingApi.markSessionPaid(
        sessionId: widget.session.sessionId,
        paymentMethod: result.method,
        paymentId: result.paymentId,
      );

      ScaffoldMessenger.of(context)
          .showSnackBar(
        const SnackBar(
          content: Text(
            'Payment successful.',
          ),
        ),
      );

      final paidSession = ChargingSession(
        sessionId: widget.session.sessionId,
        stationId: widget.session.stationId,
        stationName: widget.session.stationName,
        chargerId: widget.session.chargerId,
        connectorId: widget.session.connectorId,
        connectorType: widget.session.connectorType,
        transactionId: widget.session.transactionId,
        status: widget.session.status,
        energyKwh: widget.session.energyKwh,
        powerKw: widget.session.powerKw,
        voltage: widget.session.voltage,
        current: widget.session.current,
        pricePerKwh: widget.session.pricePerKwh,
        amount: widget.session.amount,
        startedAtUtc: widget.session.startedAtUtc,
        stoppedAtUtc: widget.session.stoppedAtUtc,

        paymentStatus: 'PAID',
        paymentMethod: result.method,
        paymentId: result.paymentId,
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => InvoiceScreen(
            session: paidSession,
            api: chargingApi,
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPaying = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final amount =
        widget.session.amount;

    return Scaffold(
      backgroundColor:
      const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text(
          'Payment',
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
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _amountCard(amount),

          const SizedBox(height: 18),

          if (!isLoadingWallet) _walletCard(),

          const SizedBox(height: 18),

          const Text(
            'Payment Method',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),

          const SizedBox(height: 12),

          _paymentOption(
            title: 'Wallet',
            subtitle:
            wallet == null
                ? 'Loading balance'
                : 'Balance ₹${wallet!.balance.toStringAsFixed(2)}',
            icon: Icons.account_balance_wallet,
            value: 'Wallet',
          ),

          _paymentOption(
            title: 'UPI',
            subtitle:
            'Test UPI payment',
            icon: Icons.account_balance,
            value: 'UPI',
          ),

          _paymentOption(
            title: 'Card',
            subtitle:
            'Test card payment',
            icon: Icons.credit_card,
            value: 'Card',
          ),

          const SizedBox(height: 24),

          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed:
              isPaying ? null : _pay,
              child: isPaying
                  ? const SizedBox(
                height: 22,
                width: 22,
                child:
                CircularProgressIndicator(
                  strokeWidth: 2.5,
                  color: Colors.white,
                ),
              )
                  : Text(
                'Pay ₹${amount.toStringAsFixed(2)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight:
                  FontWeight.w700,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _amountCard(
      double amount,
      ) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF0B6B57),
        borderRadius:
        BorderRadius.circular(22),
      ),
      child: Column(
        children: [
          const Text(
            'Amount to Pay',
            style: TextStyle(
              color: Colors.white70,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '₹${amount.toStringAsFixed(2)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget _walletCard() {
    final balance =
        wallet?.balance ?? 0;

    final enough =
        balance >= widget.session.amount;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius:
        BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color:
              const Color(0xFFE4F5EF),
              borderRadius:
              BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons
                  .account_balance_wallet_rounded,
              color: Color(0xFF0B6B57),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment:
              CrossAxisAlignment.start,
              children: [
                const Text(
                  'Wallet Balance',
                  style: TextStyle(
                    fontWeight:
                    FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '₹${balance.toStringAsFixed(2)}',
                  style: TextStyle(
                    color: enough
                        ? const Color(
                      0xFF0B6B57,
                    )
                        : Colors.red,
                    fontWeight:
                    FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
          OutlinedButton(
            onPressed: _addMoney,
            child: const Text(
              'Add Money',
            ),
          ),
        ],
      ),
    );
  }

  Widget _paymentOption({
    required String title,
    required String subtitle,
    required IconData icon,
    required String value,
  }) {
    final selected =
        selectedMethod == value;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedMethod = value;
        });
      },
      child: Container(
        margin:
        const EdgeInsets.only(bottom: 12),
        padding:
        const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius:
          BorderRadius.circular(18),
          border: Border.all(
            color: selected
                ? const Color(0xFF0B6B57)
                : Colors.grey.shade200,
            width:
            selected ? 2 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              height: 45,
              width: 45,
              decoration: BoxDecoration(
                color:
                const Color(0xFFEAF5F1),
                borderRadius:
                BorderRadius.circular(13),
              ),
              child: Icon(
                icon,
                color:
                const Color(0xFF0B6B57),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment
                    .start,
                children: [
                  Text(
                    title,
                    style:
                    const TextStyle(
                      fontWeight:
                      FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors
                          .grey.shade600,
                    ),
                  ),
                ],
              ),
            ),
            Radio<String>(
              value: value,
              groupValue:
              selectedMethod,
              onChanged: (newValue) {
                if (newValue ==
                    null) return;

                setState(() {
                  selectedMethod =
                      newValue;
                });
              },
            ),
          ],
        ),
      ),
    );
  }
}