class Expense {
  final String id;
  final String title;
  final double amount;
  final String category;
  final String type; // Income / Expense
  final DateTime date;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.category,
    required this.type,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'title': title,
      'amount': amount,
      'category': category,
      'type': type,
      'date': date,
    };
  }
}
