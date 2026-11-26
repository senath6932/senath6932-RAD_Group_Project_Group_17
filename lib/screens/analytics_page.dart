import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../models/user_profile.dart';
import '../utils/app_navigation.dart';
import 'transaction_detail_page.dart';

class AnalyticsPage extends StatefulWidget {
  const AnalyticsPage({super.key});

  @override
  State<AnalyticsPage> createState() => _AnalyticsPageState();
}

class _AnalyticsPageState extends State<AnalyticsPage> {
  static const String defaultCurrency = 'RS.';
  final ProfileService _profileService = ProfileService();
  final ExpenseService _expenseService = ExpenseService();
  late final Stream<UserProfile> _profileStream;
  late final Stream<List<ExpenseModel>> _expensesStream;

  @override
  void initState() {
    super.initState();
    _profileStream = _profileService.watchProfile().asBroadcastStream();
    _expensesStream = _expenseService
        .watchExpensesNewestFirst()
        .asBroadcastStream();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Center(
                  child: Text(
                    'Analytics',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: textColor,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: StreamBuilder<UserProfile>(
                  stream: _profileStream,
                  builder:
                      (
                        BuildContext context,
                        AsyncSnapshot<UserProfile> profileSnapshot,
                      ) {
                        if (profileSnapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${profileSnapshot.error}',
                              style: TextStyle(color: textColor),
                            ),
                          );
                        }

                        final String currency = _resolveCurrency(
                          profileSnapshot.data,
                        );
                        final double monthlyBudget =
                            profileSnapshot.data?.monthlyBudget ??
                            UserProfile.defaultMonthlyBudget;

                        return StreamBuilder<List<ExpenseModel>>(
                          stream: _expensesStream,
                          builder:
                              (
                                BuildContext context,
                                AsyncSnapshot<List<ExpenseModel>> snapshot,
                              ) {
                                if (snapshot.hasError) {
                                  return Center(
                                    child: Text(
                                      'Error: ${snapshot.error}',
                                      style: TextStyle(color: textColor),
                                    ),
                                  );
                                }

                                if (!snapshot.hasData) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      color: AppColors.accent,
                                    ),
                                  );
                                }

                                final int selectedYear = DateTime.now().year;
                                final List<ExpenseModel> expenses = snapshot
                                    .data!
                                    .where(
                                      (ExpenseModel expense) =>
                                          expense.date.year == selectedYear,
                                    )
                                    .toList();
                                final _AnalyticsSummary summary =
                                    _buildAnalyticsSummary(expenses);
                                final List<ExpenseModel> allExpenses =
                                    snapshot.data!;

                                return SingleChildScrollView(
                                  padding: const EdgeInsets.fromLTRB(
                                    20,
                                    8,
                                    20,
                                    120,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: <Widget>[
                                      GlassCard(
                                        padding: const EdgeInsets.all(18),
                                        child: Row(
                                          children: <Widget>[
                                            Expanded(
                                              child: _AnalyticsStatTile(
                                                label: 'Total Spend',
                                                value: formatAmount(
                                                  summary.totalSpent,
                                                  currency,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _AnalyticsStatTile(
                                                label: 'Average',
                                                value: formatAmount(
                                                  summary.averageSpend,
                                                  currency,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(width: 12),
                                            Expanded(
                                              child: _AnalyticsStatTile(
                                                label: 'Highest',
                                                value: formatAmount(
                                                  summary.highestExpenseAmount,
                                                  currency,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Category Breakdown',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      GlassCard(
                                        padding: const EdgeInsets.all(18),
                                        child: _CategoryBreakdownChart(
                                          expenses: expenses,
                                          totalSpent: summary.totalSpent,
                                          currency: currency,
                                          secondaryTextColor:
                                              secondaryTextColor,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Spending Comparison',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      GlassCard(
                                        padding: const EdgeInsets.all(18),
                                        child: _SpendingComparison(
                                          expenses: allExpenses,
                                          currency: currency,
                                          secondaryTextColor: secondaryTextColor,
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      Text(
                                        'Insights',
                                        style: TextStyle(
                                          color: textColor,
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 12),
                                      GlassCard(
                                        padding: const EdgeInsets.all(18),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: <Widget>[
                                            _InsightRow(
                                              title: 'Transactions',
                                              value: summary.totalTransactions
                                                  .toString(),
                                            ),
                                            const SizedBox(height: 12),
                                            _InsightRow(
                                              title: 'Active Categories',
                                              value: summary.activeCategories
                                                  .toString(),
                                            ),
                                            const SizedBox(height: 12),
                                            _InsightRow(
                                              title: 'This Month',
                                              value: formatAmount(
                                                summary.currentMonthSpent,
                                                currency,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(height: 20),
                                      _buildTopCategoryCard(
                                        summary: summary,
                                        currency: currency,
                                        textColor: textColor,
                                        secondaryTextColor: secondaryTextColor,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildMonthlyBudgetCard(
                                        summary: summary,
                                        currency: currency,
                                        monthlyBudget: monthlyBudget,
                                        textColor: textColor,
                                        secondaryTextColor: secondaryTextColor,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildDailyAverageCard(
                                        summary: summary,
                                        currency: currency,
                                        textColor: textColor,
                                        secondaryTextColor: secondaryTextColor,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildTopMerchantCard(
                                        summary: summary,
                                        currency: currency,
                                        textColor: textColor,
                                        secondaryTextColor: secondaryTextColor,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildLargestTransactionCard(
                                        context: context,
                                        summary: summary,
                                        currency: currency,
                                        textColor: textColor,
                                        secondaryTextColor: secondaryTextColor,
                                      ),
                                      const SizedBox(height: 12),
                                      _buildSpendingTrendCard(
                                        summary: summary,
                                        textColor: textColor,
                                        secondaryTextColor: secondaryTextColor,
                                      ),
                                    ],
                                  ),
                                );
                              },
                        );
                      },
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 3,
        onTap: (int index) =>
            handleBottomNavTap(context, index: index, currentIndex: 3),
      ),
    );
  }

  String formatAmount(double amount, String currency) {
    return '$currency ${amount.toStringAsFixed(2)}';
  }

  String _resolveCurrency(UserProfile? profile) {
    final String currency = (profile?.currency ?? '').trim();
    return currency.isEmpty ? defaultCurrency : currency;
  }

  _AnalyticsSummary _buildAnalyticsSummary(List<ExpenseModel> expenses) {
    final DateTime now = DateTime.now();
    final DateTime currentMonth = DateTime(now.year, now.month);
    final DateTime previousMonth = DateTime(now.year, now.month - 1);
    final int currentMonthKey = _monthKey(currentMonth);
    final int previousMonthKey = _monthKey(previousMonth);
    final List<DateTime> months = List<DateTime>.generate(
      6,
      (int index) => DateTime(now.year, now.month - 5 + index),
    );
    final Map<int, double> monthlyTotals = <int, double>{};
    final Map<String, double> categoryTotals = <String, double>{};
    final Map<String, _MerchantAggregate> merchantTotals =
        <String, _MerchantAggregate>{};
    double totalSpent = 0.0;
    double currentMonthSpent = 0.0;
    double previousMonthSpent = 0.0;
    ExpenseModel? largestExpense;

    for (final ExpenseModel expense in expenses) {
      final DateTime date = expense.date.toLocal();
      final double amount = expense.amount;
      final String category = expense.category.trim().isEmpty
          ? 'Other'
          : expense.category.trim();
      final String merchant = expense.merchant.trim().isEmpty
          ? 'Unknown Store'
          : expense.merchant.trim();
      final int monthKey = _monthKey(DateTime(date.year, date.month));

      totalSpent += amount;
      monthlyTotals[monthKey] = (monthlyTotals[monthKey] ?? 0.0) + amount;

      if (monthKey == currentMonthKey) {
        currentMonthSpent += amount;
      } else if (monthKey == previousMonthKey) {
        previousMonthSpent += amount;
      }

      categoryTotals[category] = (categoryTotals[category] ?? 0.0) + amount;
      merchantTotals[merchant] = merchantTotals.containsKey(merchant)
          ? merchantTotals[merchant]!.copyWith(
              transactionCount: merchantTotals[merchant]!.transactionCount + 1,
              totalAmount: merchantTotals[merchant]!.totalAmount + amount,
            )
          : _MerchantAggregate(
              merchant: merchant,
              transactionCount: 1,
              totalAmount: amount,
            );

      if (largestExpense == null || amount > largestExpense!.amount) {
        largestExpense = expense;
      }
    }

    final List<double> monthlyData = months
        .map((DateTime month) => monthlyTotals[_monthKey(month)] ?? 0.0)
        .toList();

    final MapEntry<String, double>? topCategoryEntry =
        categoryTotals.entries.isEmpty
        ? null
        : categoryTotals.entries.reduce((
            MapEntry<String, double> a,
            MapEntry<String, double> b,
          ) {
            if (b.value > a.value) {
              return b;
            }
            return a;
          });

    final _MerchantAggregate? topMerchant = merchantTotals.values.isEmpty
        ? null
        : merchantTotals.values.reduce((
            _MerchantAggregate a,
            _MerchantAggregate b,
          ) {
            if (b.transactionCount > a.transactionCount) {
              return b;
            }
            if (b.transactionCount == a.transactionCount &&
                b.totalAmount > a.totalAmount) {
              return b;
            }
            return a;
          });

    return _AnalyticsSummary(
      totalSpent: totalSpent,
      averageSpend: expenses.isEmpty ? 0.0 : totalSpent / expenses.length,
      highestExpenseAmount: largestExpense?.amount ?? 0.0,
      totalTransactions: expenses.length,
      activeCategories: categoryTotals.length,
      monthlyData: monthlyData,
      currentMonthSpent: currentMonthSpent,
      previousMonthSpent: previousMonthSpent,
      dailyAverage: currentMonthSpent / now.day,
      topCategoryName: topCategoryEntry?.key ?? '',
      topCategoryAmount: topCategoryEntry?.value ?? 0.0,
      topCategoryPercentage: totalSpent <= 0
          ? 0.0
          : ((topCategoryEntry?.value ?? 0.0) / totalSpent) * 100,
      topMerchant: topMerchant,
      largestExpense: largestExpense,
    );
  }

  int _monthKey(DateTime date) => date.year * 100 + date.month;

  String _formatShortDate(DateTime date) {
    final DateTime local = date.toLocal();
    const List<String> months = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];

    return '${local.day} ${months[local.month - 1]} ${local.year}';
  }

  Widget _buildTopCategoryCard({
    required _AnalyticsSummary summary,
    required String currency,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Top Category',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (summary.topCategoryName.isEmpty)
            Text(
              'No expense data yet',
              style: TextStyle(color: secondaryTextColor),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  summary.topCategoryName,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  formatAmount(summary.topCategoryAmount, currency),
                  style: const TextStyle(
                    color: AppColors.accentSoft,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  '${summary.topCategoryPercentage.round()}% of total spending',
                  style: TextStyle(color: secondaryTextColor, fontSize: 13),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildMonthlyBudgetCard({
    required _AnalyticsSummary summary,
    required String currency,
    required double monthlyBudget,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    final double spent = summary.currentMonthSpent;
    final double budget = monthlyBudget;
    final double progress = budget <= 0
        ? 0.0
        : (spent / budget).clamp(0.0, 1.0);
    final double usedPercent = budget <= 0 ? 0.0 : (spent / budget) * 100;
    final bool overBudget = spent > budget;
    final String status = budget <= 0
        ? 'Warning'
        : spent < budget * 0.8
        ? 'On Track'
        : spent <= budget
        ? 'Warning'
        : 'Budget Exceeded';
    final Color statusColor = status == 'On Track'
        ? const Color(0xFF6EE7B7)
        : status == 'Warning'
        ? const Color(0xFFFBBF24)
        : const Color(0xFFF87171);

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'Monthly Budget',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 18,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(999),
                  border: Border.all(
                    color: statusColor.withValues(alpha: 0.32),
                  ),
                ),
                child: Text(
                  status,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            'This month spent: ${formatAmount(spent, currency)}',
            style: TextStyle(color: secondaryTextColor, fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            'Monthly budget: ${formatAmount(budget, currency)}',
            style: TextStyle(color: secondaryTextColor, fontSize: 13),
          ),
          const SizedBox(height: 14),
          LinearProgressIndicator(
            value: progress,
            minHeight: 8,
            backgroundColor: Colors.white.withValues(alpha: 0.12),
            valueColor: AlwaysStoppedAnimation<Color>(statusColor),
          ),
          const SizedBox(height: 14),
          Text(
            overBudget
                ? 'Over Budget: ${formatAmount(spent - budget, currency)}'
                : 'Remaining: ${formatAmount(budget - spent, currency)}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 18,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            '${usedPercent.clamp(0.0, 9999.0).toStringAsFixed(0)}% used',
            style: TextStyle(color: secondaryTextColor, fontSize: 13),
          ),
          const SizedBox(height: 8),
          Text(
            'Budget updates with the current profile settings.',
            style: TextStyle(color: secondaryTextColor, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildDailyAverageCard({
    required _AnalyticsSummary summary,
    required String currency,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Daily Average',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            formatAmount(summary.dailyAverage, currency),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            'Average daily spending this month',
            style: TextStyle(color: secondaryTextColor, fontSize: 13),
          ),
        ],
      ),
    );
  }

  Widget _buildTopMerchantCard({
    required _AnalyticsSummary summary,
    required String currency,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    final _MerchantAggregate? merchant = summary.topMerchant;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Top Merchant',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (merchant == null)
            Text(
              'No expense data yet',
              style: TextStyle(color: secondaryTextColor),
            )
          else
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(
                  merchant.merchant,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  '${merchant.transactionCount} transactions',
                  style: TextStyle(color: secondaryTextColor, fontSize: 13),
                ),
                const SizedBox(height: 6),
                Text(
                  formatAmount(merchant.totalAmount, currency),
                  style: const TextStyle(
                    color: AppColors.accentSoft,
                    fontSize: 17,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildLargestTransactionCard({
    required BuildContext context,
    required _AnalyticsSummary summary,
    required String currency,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    final ExpenseModel? largestExpense = summary.largestExpense;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: largestExpense == null
            ? null
            : () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                        TransactionDetailPage(expense: largestExpense),
                  ),
                );
              },
        child: GlassCard(
          padding: const EdgeInsets.all(18),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                children: <Widget>[
                  Expanded(
                    child: Text(
                      'Largest Transaction',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  Icon(
                    Icons.arrow_forward_ios_rounded,
                    size: 14,
                    color: secondaryTextColor,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              if (largestExpense == null)
                Text(
                  'No expense data yet',
                  style: TextStyle(color: secondaryTextColor),
                )
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      largestExpense.merchant,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      largestExpense.category,
                      style: TextStyle(color: secondaryTextColor, fontSize: 13),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      formatAmount(largestExpense.amount, currency),
                      style: const TextStyle(
                        color: AppColors.accentSoft,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      _formatShortDate(largestExpense.date),
                      style: TextStyle(color: secondaryTextColor, fontSize: 12),
                    ),
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSpendingTrendCard({
    required _AnalyticsSummary summary,
    required Color textColor,
    required Color secondaryTextColor,
  }) {
    final double current = summary.currentMonthSpent;
    final double previous = summary.previousMonthSpent;

    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(
            'Spending Trend',
            style: TextStyle(
              color: textColor,
              fontSize: 18,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 12),
          if (previous <= 0 && current <= 0)
            Text('Not enough data', style: TextStyle(color: secondaryTextColor))
          else if (previous <= 0)
            Text('Not enough data', style: TextStyle(color: secondaryTextColor))
          else if (current > previous)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(Icons.trending_up_rounded, color: Color(0xFF6EE7B7)),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Spending increased by ${(((current - previous) / previous) * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Compared to last month',
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else if (current < previous)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Icon(
                  Icons.trending_down_rounded,
                  color: Color(0xFFF87171),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Spending decreased by ${(((previous - current) / previous) * 100).round()}%',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Compared to last month',
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            )
          else
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Icon(Icons.trending_flat_rounded, color: secondaryTextColor),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        'Spending stayed the same',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Compared to last month',
                        style: TextStyle(
                          color: secondaryTextColor,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }
}

class _SpendingComparison extends StatefulWidget {
  const _SpendingComparison({
    required this.expenses,
    required this.currency,
    required this.secondaryTextColor,
  });

  final List<ExpenseModel> expenses;
  final String currency;
  final Color secondaryTextColor;

  @override
  State<_SpendingComparison> createState() => _SpendingComparisonState();
}

class _SpendingComparisonState extends State<_SpendingComparison> {
  static const List<String> _monthNames = <String>[
    'January', 'February', 'March', 'April', 'May', 'June',
    'July', 'August', 'September', 'October', 'November', 'December',
  ];

  late int _firstMonth;
  late int _firstYear;
  late int _secondMonth;
  late int _secondYear;

  @override
  void initState() {
    super.initState();
    final DateTime now = DateTime.now();
    final DateTime previous = DateTime(now.year, now.month - 1);
    _firstMonth = previous.month;
    _firstYear = previous.year;
    _secondMonth = now.month;
    _secondYear = now.year;
  }

  @override
  Widget build(BuildContext context) {
    final Map<String, double> firstTotals = <String, double>{};
    final Map<String, double> secondTotals = <String, double>{};

    for (final ExpenseModel expense in widget.expenses) {
      final DateTime date = expense.date.toLocal();
      final String category = expense.category.trim().isEmpty
          ? 'Other'
          : expense.category.trim();
      if (date.year == _firstYear && date.month == _firstMonth) {
        firstTotals[category] = (firstTotals[category] ?? 0) + expense.amount;
      } else if (date.year == _secondYear && date.month == _secondMonth) {
        secondTotals[category] = (secondTotals[category] ?? 0) + expense.amount;
      }
    }

    final List<String> categories = <String>{
      ...firstTotals.keys,
      ...secondTotals.keys,
    }.toList()
      ..sort((String a, String b) =>
          ((firstTotals[b] ?? 0) + (secondTotals[b] ?? 0)).compareTo(
            (firstTotals[a] ?? 0) + (secondTotals[a] ?? 0),
          ));

    final int currentYear = DateTime.now().year;
    final Set<int> yearSet = <int>{
      for (int year = currentYear - 20; year <= currentYear + 5; year++) year,
      _firstYear,
      _secondYear,
    };
    for (final ExpenseModel expense in widget.expenses) {
      yearSet.add(expense.date.toLocal().year);
    }
    final List<int> years = yearSet.toList()..sort();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        Row(
          children: <Widget>[
            Expanded(child: _buildMonthPicker('First month', _firstMonth, _firstYear, years, (int month, int year) {
              setState(() { _firstMonth = month; _firstYear = year; });
            })),
            const SizedBox(width: 12),
            Expanded(child: _buildMonthPicker('Second month', _secondMonth, _secondYear, years, (int month, int year) {
              setState(() { _secondMonth = month; _secondYear = year; });
            })),
          ],
        ),
        const SizedBox(height: 16),
        Row(
          children: <Widget>[
            const Expanded(child: Text('Category', style: TextStyle(color: Colors.white70, fontSize: 12))),
            Expanded(child: Text('${_monthNames[_firstMonth - 1]} $_firstYear', textAlign: TextAlign.right, style: TextStyle(color: widget.secondaryTextColor, fontSize: 11))),
            const SizedBox(width: 10),
            Expanded(child: Text('${_monthNames[_secondMonth - 1]} $_secondYear', textAlign: TextAlign.right, style: TextStyle(color: widget.secondaryTextColor, fontSize: 11))),
          ],
        ),
        const SizedBox(height: 12),
        if (categories.isEmpty)
          Text('No spending recorded for either selected month.', style: TextStyle(color: widget.secondaryTextColor))
        else
          ...categories.map((String category) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: <Widget>[
                    Expanded(child: Text(category, style: const TextStyle(color: Colors.white, fontSize: 13))),
                    Expanded(child: Text(_formatAmount(firstTotals[category] ?? 0), textAlign: TextAlign.right, style: TextStyle(color: widget.secondaryTextColor, fontSize: 12))),
                    const SizedBox(width: 10),
                    Expanded(child: Text(_formatAmount(secondTotals[category] ?? 0), textAlign: TextAlign.right, style: const TextStyle(color: AppColors.accentSoft, fontSize: 12, fontWeight: FontWeight.w600))),
                  ],
                ),
              )),
      ],
    );
  }

  Widget _buildMonthPicker(String label, int month, int year, List<int> years,
      void Function(int month, int year) onChanged) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: TextStyle(color: widget.secondaryTextColor, fontSize: 12)),
        const SizedBox(height: 6),
        DropdownButton<int>(
          value: month,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          dropdownColor: const Color(0xFF24343D),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: List<DropdownMenuItem<int>>.generate(12, (int index) => DropdownMenuItem<int>(
                value: index + 1,
                child: Text(_monthNames[index], overflow: TextOverflow.ellipsis),
              )),
          onChanged: (int? value) {
            if (value != null) onChanged(value, year);
          },
        ),
        DropdownButton<int>(
          value: year,
          isExpanded: true,
          underline: const SizedBox.shrink(),
          dropdownColor: const Color(0xFF24343D),
          style: const TextStyle(color: Colors.white, fontSize: 13),
          items: years.map((int value) => DropdownMenuItem<int>(value: value, child: Text('$value'))).toList(),
          onChanged: (int? value) {
            if (value != null) onChanged(month, value);
          },
        ),
      ],
    );
  }

  String _formatAmount(double value) =>
      '${widget.currency} ${value.toStringAsFixed(2)}';
}

class _AnalyticsStatTile extends StatelessWidget {
  const _AnalyticsStatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 15,
            fontWeight: FontWeight.bold,
          ),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }
}

class _AnalyticsSummary {
  const _AnalyticsSummary({
    required this.totalSpent,
    required this.averageSpend,
    required this.highestExpenseAmount,
    required this.totalTransactions,
    required this.activeCategories,
    required this.monthlyData,
    required this.currentMonthSpent,
    required this.previousMonthSpent,
    required this.dailyAverage,
    required this.topCategoryName,
    required this.topCategoryAmount,
    required this.topCategoryPercentage,
    required this.topMerchant,
    required this.largestExpense,
  });

  final double totalSpent;
  final double averageSpend;
  final double highestExpenseAmount;
  final int totalTransactions;
  final int activeCategories;
  final List<double> monthlyData;
  final double currentMonthSpent;
  final double previousMonthSpent;
  final double dailyAverage;
  final String topCategoryName;
  final double topCategoryAmount;
  final double topCategoryPercentage;
  final _MerchantAggregate? topMerchant;
  final ExpenseModel? largestExpense;
}

class _MerchantAggregate {
  const _MerchantAggregate({
    required this.merchant,
    required this.transactionCount,
    required this.totalAmount,
  });

  final String merchant;
  final int transactionCount;
  final double totalAmount;

  _MerchantAggregate copyWith({
    String? merchant,
    int? transactionCount,
    double? totalAmount,
  }) {
    return _MerchantAggregate(
      merchant: merchant ?? this.merchant,
      transactionCount: transactionCount ?? this.transactionCount,
      totalAmount: totalAmount ?? this.totalAmount,
    );
  }
}

class _InsightRow extends StatelessWidget {
  const _InsightRow({required this.title, required this.value});

  final String title;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Expanded(
          child: Text(
            title,
            style: const TextStyle(color: Colors.white70, fontSize: 14),
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            color: AppColors.accentSoft,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
        ),
      ],
    );
  }
}

class _CategoryBreakdownChart extends StatelessWidget {
  const _CategoryBreakdownChart({
    required this.expenses,
    required this.totalSpent,
    required this.currency,
    required this.secondaryTextColor,
  });

  final List<ExpenseModel> expenses;
  final double totalSpent;
  final String currency;
  final Color secondaryTextColor;

  static const List<Color> _colors = <Color>[
    AppColors.accent,
    Color(0xFF8B7CFF),
    Color(0xFFFFB86B),
    Color(0xFF54D6C5),
    Color(0xFFFF7C9B),
    Color(0xFF78A9FF),
    Color(0xFFD6A5FF),
    Color(0xFFB7D96C),
  ];

  @override
  Widget build(BuildContext context) {
    final Map<String, double> totals = <String, double>{};
    for (final ExpenseModel expense in expenses) {
      final String category = expense.category.trim().isEmpty
          ? 'Other'
          : expense.category.trim();
      totals[category] = (totals[category] ?? 0) + expense.amount;
    }
    final List<MapEntry<String, double>> categories = totals.entries.toList()
      ..sort((MapEntry<String, double> a, MapEntry<String, double> b) =>
          b.value.compareTo(a.value));

    return Column(
      children: <Widget>[
        SizedBox(
          width: 220,
          height: 220,
          child: Stack(
            alignment: Alignment.center,
            children: <Widget>[
              CustomPaint(
                size: const Size(220, 220),
                painter: _CategoryDonutPainter(
                  values: categories.map((MapEntry<String, double> e) => e.value).toList(),
                  colors: _colors,
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 34),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Total Spend',
                      style: TextStyle(color: secondaryTextColor, fontSize: 12),
                    ),
                    const SizedBox(height: 5),
                    FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        '$currency ${totalSpent.toStringAsFixed(2)}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (categories.isEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: Text('No expense data yet', style: TextStyle(color: secondaryTextColor)),
          )
        else ...<Widget>[
          const SizedBox(height: 18),
          ...List<Widget>.generate(categories.length, (int index) {
            final MapEntry<String, double> entry = categories[index];
            final double percentage = totalSpent <= 0 ? 0 : entry.value / totalSpent * 100;
            return Padding(
              padding: EdgeInsets.only(bottom: index == categories.length - 1 ? 0 : 12),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 10,
                    height: 10,
                    decoration: BoxDecoration(
                      color: _colors[index % _colors.length],
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(entry.key, style: const TextStyle(color: Colors.white, fontSize: 13)),
                  ),
                  Text('${percentage.toStringAsFixed(1)}%', style: TextStyle(color: secondaryTextColor, fontSize: 13, fontWeight: FontWeight.w600)),
                ],
              ),
            );
          }),
        ],
      ],
    );
  }
}

class _CategoryDonutPainter extends CustomPainter {
  const _CategoryDonutPainter({required this.values, required this.colors});

  final List<double> values;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    const double strokeWidth = 22;
    final Rect rect = Rect.fromCircle(
      center: size.center(Offset.zero),
      radius: (math.min(size.width, size.height) - strokeWidth) / 2,
    );
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;
    final double total = values.fold<double>(0, (double sum, double value) => sum + value);
    if (total <= 0) {
      paint.color = Colors.white.withValues(alpha: 0.12);
      canvas.drawArc(rect, 0, math.pi * 2, false, paint);
      return;
    }
    double startAngle = -math.pi / 2;
    for (int index = 0; index < values.length; index++) {
      final double sweep = values[index] / total * math.pi * 2;
      paint.color = colors[index % colors.length];
      canvas.drawArc(rect, startAngle, sweep, false, paint);
      startAngle += sweep;
    }
  }

  @override
  bool shouldRepaint(_CategoryDonutPainter oldDelegate) =>
      oldDelegate.values != values || oldDelegate.colors != colors;
}

class _AnalyticsBarChart extends StatelessWidget {
  const _AnalyticsBarChart({
    required this.monthlyData,
    required this.textColor,
    required this.secondaryTextColor,
    required this.currency,
  });

  final List<double> monthlyData;
  final Color textColor;
  final Color secondaryTextColor;
  final String currency;

  @override
  Widget build(BuildContext context) {
    const List<String> monthLabels = <String>[
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
    ];
    final double maxValue = monthlyData.isEmpty
        ? 1.0
        : monthlyData.reduce(math.max);

    if (monthlyData.every((double value) => value == 0)) {
      return SizedBox(
        height: 180,
        child: Center(
          child: Text(
            'No expense data yet',
            style: TextStyle(color: secondaryTextColor),
          ),
        ),
      );
    }

    return SizedBox(
      height: 180,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: List<Widget>.generate(monthlyData.length, (int index) {
          final double value = monthlyData[index];
          final double height = maxValue == 0
              ? 8
              : ((value / maxValue) * 130).clamp(8, 130).toDouble();
          final bool isCurrent = index == monthlyData.length - 1;

          return Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: <Widget>[
              Text(
                value == 0 ? '-' : '$currency ${value.toStringAsFixed(0)}',
                style: TextStyle(color: secondaryTextColor, fontSize: 10),
              ),
              const SizedBox(height: 8),
              Container(
                width: 28,
                height: height,
                decoration: BoxDecoration(
                  color: isCurrent ? AppColors.accent : AppColors.panelSoft,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                monthLabels[index],
                style: TextStyle(
                  color: isCurrent ? textColor : secondaryTextColor,
                  fontSize: 11,
                ),
              ),
            ],
          );
        }),
      ),
    );
  }
}
