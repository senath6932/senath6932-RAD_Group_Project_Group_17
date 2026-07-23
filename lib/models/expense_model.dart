class ExpenseModel {
  final String? id;
  final String merchant;
  final double amount;
  final String category;
  final DateTime date;
  final String rawText;
  final String? receiptImageUrl;
  final String? receiptUrl;

  ExpenseModel({
    this.id,
    required this.merchant,
    required this.amount,
    required this.category,
    required this.date,
    required this.rawText,
    this.receiptImageUrl,
    this.receiptUrl,
  });

  Map<String, dynamic> toMap() {
    return {
      'merchant': merchant,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'rawText': rawText,
      if (receiptUrl != null) 'receiptUrl': receiptUrl,
      'createdAt': DateTime.now().toIso8601String(),
    };
  }

  Map<String, dynamic> toUpdateMap() {
    return {
      'merchant': merchant,
      'amount': amount,
      'category': category,
      'date': date.toIso8601String(),
      'rawText': rawText,
      if (receiptUrl != null) 'receiptUrl': receiptUrl,
      'updatedAt': DateTime.now().toIso8601String(),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map, {String? id}) {
    return ExpenseModel(
      id: id,
      merchant: (map['merchant'] ?? 'Unknown Store').toString(),
      amount: _parseAmount(map['amount']),
      category: (map['category'] ?? 'Other').toString(),
      date: DateTime.tryParse((map['date'] ?? '').toString()) ?? DateTime.now(),
      rawText: (map['rawText'] ?? '').toString(),
      receiptImageUrl: map['receiptUrl'] as String?,
      receiptUrl: map['receiptUrl'] as String?,
    );
  }

  static double _parseAmount(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }

    return double.tryParse(value.toString()) ?? 0;
  }
}
