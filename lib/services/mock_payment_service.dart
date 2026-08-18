import '../models/payment_models.dart';

class MockPaymentService {
  MockPaymentService._internal();

  static final MockPaymentService instance =
  MockPaymentService._internal();

  factory MockPaymentService() {
    return instance;
  }

  double _walletBalance = 1250.00;
  final List<WalletTransaction> _transactions = [];

  Wallet get wallet {
    return Wallet(
      balance: _walletBalance,
    );
  }

  Future<Wallet> getWallet() async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    return wallet;
  }

  Future<Wallet> addMoney(
      double amount,
      ) async {
    if (amount <= 0) {
      throw Exception(
        'Enter a valid amount.',
      );
    }

    await Future.delayed(
      const Duration(seconds: 1),
    );

    _walletBalance += amount;

    _transactions.add(
      WalletTransaction(
        transactionId:
        'WT-${DateTime.now().millisecondsSinceEpoch}',
        type: 'credit',
        title: 'Wallet Top-up',
        amount: amount,
        date: DateTime.now(),
        status: 'Success',
      ),
    );

    return wallet;
  }

  Future<PaymentResult> payWithWallet(
      double amount,
      ) async {
    if (amount <= 0) {
      return const PaymentResult(
        success: false,
        paymentId: '',
        method: 'Wallet',
        amount: 0,
        message: 'Invalid payment amount.',
      );
    }

    if (_walletBalance < amount) {
      return PaymentResult(
        success: false,
        paymentId: '',
        method: 'Wallet',
        amount: amount,
        message: 'Insufficient wallet balance.',
      );
    }

    await Future.delayed(
      const Duration(seconds: 1),
    );

    _walletBalance -= amount;

    _transactions.add(
      WalletTransaction(
        transactionId:
        'WT-${DateTime.now().millisecondsSinceEpoch}',
        type: 'debit',
        title: 'Charging Session',
        amount: amount,
        date: DateTime.now(),
        status: 'Success',
      ),
    );

    return PaymentResult(
      success: true,
      paymentId:
      'WALLET-${DateTime.now().millisecondsSinceEpoch}',
      method: 'Wallet',
      amount: amount,
      message: 'Payment successful.',
    );
  }

  Future<PaymentResult> payWithUpi(
      double amount,
      ) async {
    await Future.delayed(
      const Duration(seconds: 2),
    );

    final paymentId =
        'UPI-${DateTime.now().millisecondsSinceEpoch}';

    _transactions.add(
      WalletTransaction(
        transactionId: paymentId,
        type: 'debit',
        title: 'Charging Session - UPI',
        amount: amount,
        date: DateTime.now(),
        status: 'Success',
      ),
    );

    return PaymentResult(
      success: true,
      paymentId: paymentId,
      method: 'UPI',
      amount: amount,
      message: 'UPI test payment successful.',
    );
  }

  Future<PaymentResult> payWithCard(
      double amount,
      ) async {
    await Future.delayed(
      const Duration(seconds: 2),
    );

    final paymentId =
        'CARD-${DateTime.now().millisecondsSinceEpoch}';

    _transactions.add(
      WalletTransaction(
        transactionId: paymentId,
        type: 'debit',
        title: 'Charging Session - Card',
        amount: amount,
        date: DateTime.now(),
        status: 'Success',
      ),
    );

    return PaymentResult(
      success: true,
      paymentId: paymentId,
      method: 'Card',
      amount: amount,
      message: 'Card test payment successful.',
    );
  }


  Future<List<WalletTransaction>> getTransactions() async {
    await Future.delayed(
      const Duration(milliseconds: 300),
    );

    return List.unmodifiable(
      _transactions.reversed,
    );
  }
}