class TransactionModel {
  final String title;
  final int amount;
  final String type; // masuk / keluar
  final DateTime date;

  TransactionModel({
    required this.title,
    required this.amount,
    required this.type,
    DateTime? date,
  }) : date = date ?? DateTime.now();
}