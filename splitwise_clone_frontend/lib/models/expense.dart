class Expense {
  final int id;
  final int paidBy;
  final double amount;
  final String description;
  final String category;
  final List<int> splitBetween;
  final bool settleUp;
  final String timestamp;

  Expense({
    required this.id,
    required this.paidBy,
    required this.amount,
    required this.description,
    required this.category,
    required this.splitBetween,
    required this.settleUp,
    required this.timestamp,
  });

  factory Expense.fromJson(Map<String, dynamic> json) {
    return Expense(
      id: json['id'],
      paidBy: json['paid_by'],
      amount: (json['amount'] as num).toDouble(),
      description: json['description'] ?? "",
      category: json['category'] ?? "general",
      splitBetween: List<int>.from(json['split_between']),
      settleUp: json['settle_up'] ?? false,
      timestamp: json['timestamp'],
    );
  }
}
