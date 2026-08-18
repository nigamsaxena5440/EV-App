class Wallet {
  final double balance;

  const Wallet({
    required this.balance,
  });

  Wallet copyWith({
    double? balance,
  }) {
    return Wallet(
      balance: balance ?? this.balance,
    );
  }
}

class PaymentResult {
  final bool success;
  final String paymentId;
  final String method;
  final double amount;
  final String message;

  const PaymentResult({
    required this.success,
    required this.paymentId,
    required this.method,
    required this.amount,
    required this.message,
  });
}

class WalletTransaction {
  final String transactionId;
  final String type;
  final String title;
  final double amount;
  final DateTime date;
  final String status;

  const WalletTransaction({
    required this.transactionId,
    required this.type,
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
  });
}