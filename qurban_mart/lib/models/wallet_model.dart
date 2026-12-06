class WalletModel {
  final String id;
  final String userId;
  final int balance;

  const WalletModel({
    required this.id,
    required this.userId,
    required this.balance,
  });

  factory WalletModel.fromMap(Map<String, dynamic> map) {
    return WalletModel(
      id: (map['id'] ?? '').toString(),
      userId: (map['user_id'] ?? '').toString(),
      balance: (map['balance'] as num?)?.toInt() ?? 0,
    );
  }
}

class WalletTransactionModel {
  final String id;
  final String title;
  final int amount;
  final bool isIncome;
  final DateTime createdAt;

  const WalletTransactionModel({
    required this.id,
    required this.title,
    required this.amount,
    required this.isIncome,
    required this.createdAt,
  });

  factory WalletTransactionModel.fromMap(Map<String, dynamic> map) {
    return WalletTransactionModel(
      id: (map['id'] ?? '').toString(),
      title: (map['title'] ?? '').toString(),
      amount: (map['amount'] as num?)?.toInt() ?? 0,
      isIncome: map['is_income'] == true,
      createdAt: DateTime.tryParse((map['created_at'] ?? '').toString()) ??
          DateTime.now(),
    );
  }
}
