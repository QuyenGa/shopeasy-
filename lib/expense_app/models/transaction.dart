enum TransactionType { expense, income, transfer }

class TransactionItem {
  final String id;
  final String title;
  final int amount;
  final TransactionType type;
  final String categoryId;
  final String? subCategory;
  final String walletId;
  final String? toWalletId; // Dành riêng cho giao dịch Chuyển tiền (Transfer)
  final DateTime date;
  final String? note;

  TransactionItem({
    required this.id,
    required this.title,
    required this.amount,
    required this.type,
    required this.categoryId,
    this.subCategory,
    required this.walletId,
    this.toWalletId,
    required this.date,
    this.note,
  });
}
