class FinancialSummary {
  const FinancialSummary({
    required this.currency,
    required this.monthlyBudget,
    required this.currentMonthSpent,
    required this.budgetRemaining,
    required this.dailyAverage,
    required this.topCategory,
    required this.topCategorySpend,
    required this.topMerchant,
    required this.largestTransaction,
    required this.spendingTrendPercent,
  });

  final String currency;
  final double monthlyBudget;
  final double currentMonthSpent;
  final double budgetRemaining;
  final double dailyAverage;
  final String topCategory;
  final double topCategorySpend;
  final String topMerchant;
  final String largestTransaction;
  final double spendingTrendPercent;

  Map<String, dynamic> toMap() {
    return <String, dynamic>{
      'currency': currency,
      'monthlyBudget': monthlyBudget,
      'currentMonthSpent': currentMonthSpent,
      'budgetRemaining': budgetRemaining,
      'dailyAverage': dailyAverage,
      'topCategory': topCategory,
      'topCategorySpend': topCategorySpend,
      'topMerchant': topMerchant,
      'largestTransaction': largestTransaction,
      'spendingTrendPercent': spendingTrendPercent,
    };
  }

  factory FinancialSummary.fromMap(Map<String, dynamic> map) {
    return FinancialSummary(
      currency: (map['currency'] ?? 'RS.').toString(),
      monthlyBudget: _parseDouble(map['monthlyBudget']),
      currentMonthSpent: _parseDouble(map['currentMonthSpent']),
      budgetRemaining: _parseDouble(map['budgetRemaining']),
      dailyAverage: _parseDouble(map['dailyAverage']),
      topCategory: (map['topCategory'] ?? '').toString(),
      topCategorySpend: _parseDouble(map['topCategorySpend']),
      topMerchant: (map['topMerchant'] ?? '').toString(),
      largestTransaction: (map['largestTransaction'] ?? '').toString(),
      spendingTrendPercent: _parseDouble(map['spendingTrendPercent']),
    );
  }

  FinancialSummary copyWith({
    String? currency,
    double? monthlyBudget,
    double? currentMonthSpent,
    double? budgetRemaining,
    double? dailyAverage,
    String? topCategory,
    double? topCategorySpend,
    String? topMerchant,
    String? largestTransaction,
    double? spendingTrendPercent,
  }) {
    return FinancialSummary(
      currency: currency ?? this.currency,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      currentMonthSpent: currentMonthSpent ?? this.currentMonthSpent,
      budgetRemaining: budgetRemaining ?? this.budgetRemaining,
      dailyAverage: dailyAverage ?? this.dailyAverage,
      topCategory: topCategory ?? this.topCategory,
      topCategorySpend: topCategorySpend ?? this.topCategorySpend,
      topMerchant: topMerchant ?? this.topMerchant,
      largestTransaction: largestTransaction ?? this.largestTransaction,
      spendingTrendPercent: spendingTrendPercent ?? this.spendingTrendPercent,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? 0.0;
  }
}
