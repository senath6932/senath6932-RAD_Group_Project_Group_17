import '../models/expense_model.dart';
import '../models/financial_summary.dart';
import '../models/user_profile.dart';
import 'expense_service.dart';
import 'profile_service.dart';

class AiContextService {
  AiContextService({
    ExpenseService? expenseService,
    ProfileService? profileService,
  })  : _expenseService = expenseService ?? ExpenseService(),
        _profileService = profileService ?? ProfileService();

  final ExpenseService _expenseService;
  final ProfileService _profileService;

  Future<FinancialSummary> buildSummary() async {
    final UserProfile profile = await _profileService.getOrCreateProfile();
    final List<ExpenseModel> expenses = await _expenseService.watchExpenses().first;

    final DateTime now = DateTime.now();
    final DateTime currentMonth = DateTime(now.year, now.month);
    final DateTime previousMonth = DateTime(now.year, now.month - 1);
    final int currentMonthKey = _monthKey(currentMonth);
    final int previousMonthKey = _monthKey(previousMonth);

    final Map<String, double> categoryTotals = <String, double>{};
    final Map<String, _MerchantStats> merchantStats = <String, _MerchantStats>{};

    double currentMonthSpent = 0.0;
    double previousMonthSpent = 0.0;
    ExpenseModel? largestTransaction;

    for (final ExpenseModel expense in expenses) {
      final DateTime date = expense.date.toLocal();
      final DateTime monthDate = DateTime(date.year, date.month);
      final int monthKey = _monthKey(monthDate);
      final double amount = expense.amount;
      final String category = expense.category.trim().isEmpty ? 'Other' : expense.category.trim();
      final String merchant = expense.merchant.trim().isEmpty ? 'Unknown Store' : expense.merchant.trim();

      if (monthKey == currentMonthKey) {
        currentMonthSpent += amount;
      } else if (monthKey == previousMonthKey) {
        previousMonthSpent += amount;
      }

      categoryTotals[category] = (categoryTotals[category] ?? 0.0) + amount;

      final _MerchantStats existing = merchantStats[merchant] ?? const _MerchantStats();
      merchantStats[merchant] = _MerchantStats(
        transactionCount: existing.transactionCount + 1,
        totalAmount: existing.totalAmount + amount,
      );

      if (largestTransaction == null || amount > largestTransaction!.amount) {
        largestTransaction = expense;
      }
    }

    final MapEntry<String, double>? topCategoryEntry = _topCategory(categoryTotals);
    final MapEntry<String, _MerchantStats>? topMerchantEntry = _topMerchant(merchantStats);
    final double monthlyBudget = profile.monthlyBudget;
    final double budgetRemaining = monthlyBudget - currentMonthSpent;
    final double dailyAverage = currentMonthSpent / now.day;
    final double spendingTrendPercent = _calculateTrendPercent(
      currentMonthSpent: currentMonthSpent,
      previousMonthSpent: previousMonthSpent,
    );

    return FinancialSummary(
      currency: _resolveCurrency(profile.currency),
      monthlyBudget: monthlyBudget,
      currentMonthSpent: currentMonthSpent,
      budgetRemaining: budgetRemaining,
      dailyAverage: dailyAverage,
      topCategory: topCategoryEntry?.key ?? '',
      topCategorySpend: topCategoryEntry?.value ?? 0.0,
      topMerchant: topMerchantEntry?.key ?? '',
      largestTransaction: _formatLargestTransaction(
        expense: largestTransaction,
        currency: _resolveCurrency(profile.currency),
      ),
      spendingTrendPercent: spendingTrendPercent,
    );
  }

  String _resolveCurrency(String currency) {
    final String clean = currency.trim();
    return clean.isEmpty ? UserProfile.defaultCurrency : clean;
  }

  int _monthKey(DateTime date) => date.year * 100 + date.month;

  MapEntry<String, double>? _topCategory(Map<String, double> totals) {
    if (totals.isEmpty) {
      return null;
    }

    return totals.entries.reduce((MapEntry<String, double> a, MapEntry<String, double> b) {
      if (b.value > a.value) {
        return b;
      }
      return a;
    });
  }

  MapEntry<String, _MerchantStats>? _topMerchant(Map<String, _MerchantStats> stats) {
    if (stats.isEmpty) {
      return null;
    }

    return stats.entries.reduce((MapEntry<String, _MerchantStats> a, MapEntry<String, _MerchantStats> b) {
      if (b.value.transactionCount > a.value.transactionCount) {
        return b;
      }
      if (b.value.transactionCount == a.value.transactionCount &&
          b.value.totalAmount > a.value.totalAmount) {
        return b;
      }
      return a;
    });
  }

  double _calculateTrendPercent({
    required double currentMonthSpent,
    required double previousMonthSpent,
  }) {
    if (previousMonthSpent <= 0) {
      return 0.0;
    }

    return ((currentMonthSpent - previousMonthSpent) / previousMonthSpent) * 100;
  }

  String _formatLargestTransaction({
    required ExpenseModel? expense,
    required String currency,
  }) {
    if (expense == null) {
      return '';
    }

    return '${expense.merchant} - $currency ${expense.amount.toStringAsFixed(2)}';
  }
}

class _MerchantStats {
  const _MerchantStats({
    this.transactionCount = 0,
    this.totalAmount = 0.0,
  });

  final int transactionCount;
  final double totalAmount;
}
