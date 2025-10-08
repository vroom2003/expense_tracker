class Expense {
  String id;
  String title;
  double amount;
  DateTime date;
  String category;
  String userId;

  Expense({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.category,
    required this.userId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'amount': amount,
      'date': date.toIso8601String(),
      'category': category,
      'userId': userId,
    };
  }

  factory Expense.fromJson(Map<String, dynamic> json) {
    try {
      // Ensure all fields have values with proper null handling
      final id = json['id']?.toString() ??
          DateTime.now().millisecondsSinceEpoch.toString();
      final title = json['title']?.toString() ?? 'Unknown Expense';
      final amount = (json['amount'] is double)
          ? json['amount']
          : double.tryParse(json['amount']?.toString() ?? '0') ?? 0.0;

      DateTime date;
      try {
        date = DateTime.parse(
            json['date']?.toString() ?? DateTime.now().toIso8601String());
      } catch (e) {
        date = DateTime.now();
      }

      final category = json['category']?.toString() ?? 'Other';
      final userId = json['userId']?.toString() ?? 'unknown';

      return Expense(
        id: id,
        title: title,
        amount: amount,
        date: date,
        category: category,
        userId: userId,
      );
    } catch (e) {
      print('❌ Error creating Expense from JSON: $e');
      // Return a default expense if parsing fails
      return Expense(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Recovered Expense',
        amount: 0.0,
        date: DateTime.now(),
        category: 'Other',
        userId: 'unknown',
      );
    }
  }

  @override
  String toString() {
    return 'Expense{id: $id, title: $title, amount: $amount, category: $category}';
  }
}
