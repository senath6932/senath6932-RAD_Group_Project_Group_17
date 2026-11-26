import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../theme/app_colors.dart';
import '../models/expense_model.dart';
import '../models/user_profile.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../utils/app_navigation.dart';
import 'transaction_detail_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  final ExpenseService _expenseService = ExpenseService();
  final ProfileService _profileService = ProfileService();
  late final Stream<UserProfile> _profileStream;
  late final Stream<List<ExpenseModel>> _expensesStream;
  late final List<int> _years;
  late int _selectedYear;

  @override
  void initState() {
    super.initState();
    _profileStream = _profileService.watchProfile().asBroadcastStream();
    // One ordered source is enough for both the chart and recent transactions.
    _expensesStream = _expenseService
        .watchExpensesNewestFirst()
        .asBroadcastStream();
    final currentYear = DateTime.now().year;
    _years = List<int>.generate(8, (index) => currentYear - 3 + index);
    _selectedYear = currentYear;
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final iconColor = isDark ? Colors.white70 : Colors.black54;
    final activeIconColor = AppColors.accent;

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,

        body: SafeArea(
          child: Column(
            children: [
              // Header
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 12,
                ),
                child: Row(
                  children: [
                    StreamBuilder<UserProfile>(
                      stream: _profileStream,
                      builder: (context, snapshot) {
                        final profile =
                            snapshot.data ??
                            UserProfile.defaults(uid: '', email: '');
                        return CircleAvatar(
                          radius: 20,
                          backgroundColor: activeIconColor,
                          child: Text(
                            _getInitials(profile.friendlyName),
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        );
                      },
                    ),
                    const Spacer(),
                    Text(
                      'Home',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w500,
                        color: textColor,
                      ),
                    ),
                    const Spacer(),
                    const SizedBox(width: 24),
                  ],
                ),
              ),
              // Scrollable content
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      StreamBuilder<List<ExpenseModel>>(
                        stream: _expensesStream,
                        builder: (context, snapshot) {
                          final expenses = snapshot.data ?? [];
                          final yearlyExpenses = expenses
                              .where(
                                (expense) => expense.date.year == _selectedYear,
                              )
                              .toList();
                          final yearlyTotal = yearlyExpenses.fold(
                            0.0,
                            (sum, expense) => sum + expense.amount,
                          );

                          return StreamBuilder<UserProfile>(
                            stream: _profileStream,
                            builder: (context, profileSnapshot) {
                              final profile =
                                  profileSnapshot.data ??
                                  UserProfile.defaults(uid: '', email: '');
                              final currency = profile.currency;
                              final monthlyData = _getMonthlyExpensesForYear(
                                expenses,
                                _selectedYear,
                              );

                              return Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Analytics',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w600,
                                          color: textColor,
                                        ),
                                      ),
                                      _YearDropdown(
                                        selectedYear: _selectedYear,
                                        years: _years,
                                        onChanged: (year) => setState(
                                          () => _selectedYear = year,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 16),
                                  GlassCard(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 16,
                                      horizontal: 8,
                                    ),
                                    child: _BarChart(
                                      monthlyData: monthlyData,
                                      isDark: isDark,
                                      selectedYear: _selectedYear,
                                      currency: currency,
                                    ),
                                  ),
                                  const SizedBox(height: 28),
                                  GlassCard(
                                    padding: const EdgeInsets.all(20),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Total Expenses',
                                          style: TextStyle(
                                            color: secondaryTextColor,
                                            fontSize: 14,
                                          ),
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          _formatCurrency(
                                            currency,
                                            yearlyTotal,
                                          ),
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 26,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 28),
                      Text(
                        'Transactions',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                          color: textColor,
                        ),
                      ),
                      const SizedBox(height: 12),
                      StreamBuilder<List<ExpenseModel>>(
                        stream: _expensesStream,
                        builder: (context, snapshot) {
                          final expenses = snapshot.data ?? [];
                          return StreamBuilder<UserProfile>(
                            stream: _profileStream,
                            builder: (context, profileSnapshot) {
                              final profile =
                                  profileSnapshot.data ??
                                  UserProfile.defaults(uid: '', email: '');
                              if (expenses.isEmpty) {
                                return GlassCard(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 32,
                                  ),
                                  child: Center(
                                    child: Column(
                                      children: [
                                        Icon(
                                          Icons.receipt_long_outlined,
                                          size: 48,
                                          color: secondaryTextColor,
                                        ),
                                        const SizedBox(height: 12),
                                        Text(
                                          'No transactions yet. Scan a receipt!',
                                          style: TextStyle(
                                            color: secondaryTextColor,
                                            fontSize: 14,
                                          ),
                                          textAlign: TextAlign.center,
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              }
                              return Column(
                                children: expenses.take(5).map((e) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 12),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(16),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) =>
                                                  TransactionDetailPage(
                                                    expense: e,
                                                  ),
                                            ),
                                          );
                                        },
                                        child: GlassCard(
                                          padding: const EdgeInsets.all(12),
                                          child: Row(
                                            children: [
                                              Container(
                                                width: 48,
                                                height: 48,
                                                decoration: BoxDecoration(
                                                  color: isDark
                                                      ? Colors.white
                                                            .withOpacity(0.1)
                                                      : Colors.black
                                                            .withOpacity(0.05),
                                                  borderRadius:
                                                      BorderRadius.circular(12),
                                                ),
                                                child: const Icon(
                                                  Icons.receipt,
                                                  color: AppColors.accent,
                                                ),
                                              ),
                                              const SizedBox(width: 16),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      e.merchant,
                                                      style: TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: textColor,
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(
                                                      e.category,
                                                      style: TextStyle(
                                                        color:
                                                            secondaryTextColor,
                                                        fontSize: 12,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.end,
                                                children: [
                                                  Text(
                                                    _formatCurrency(
                                                      profile.currency,
                                                      e.amount,
                                                    ),
                                                    style: const TextStyle(
                                                      fontWeight:
                                                          FontWeight.w700,
                                                      color: AppColors.accent,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 4),
                                                  Text(
                                                    '${e.date.day}/${e.date.month}',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: secondaryTextColor,
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          );
                        },
                      ),
                      const SizedBox(height: 120),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        bottomNavigationBar: SpendlyBottomNavBar(
          selectedIndex: 0,
          onTap: (int index) =>
              handleBottomNavTap(context, index: index, currentIndex: 0),
        ),
      ),
    );
  }

  String _getInitials(String name) {
    final parts = name.trim().split(RegExp(r'\s+'));
    if (parts.isEmpty) return 'U';
    if (parts.length == 1) return parts[0][0].toUpperCase();
    return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
  }

  List<double> _getMonthlyExpensesForYear(
    List<ExpenseModel> expenses,
    int year,
  ) {
    return List<double>.generate(12, (index) {
      final month = index + 1;
      return expenses
          .where(
            (expense) =>
                expense.date.year == year && expense.date.month == month,
          )
          .fold(0.0, (sum, expense) => sum + expense.amount);
    });
  }

  String _formatCurrency(String currency, double amount) {
    return '$currency${amount.toStringAsFixed(2)}';
  }
}

class _YearDropdown extends StatefulWidget {
  const _YearDropdown({
    required this.selectedYear,
    required this.years,
    required this.onChanged,
  });

  final int selectedYear;
  final List<int> years;
  final ValueChanged<int> onChanged;

  @override
  State<_YearDropdown> createState() => _YearDropdownState();
}

class _YearDropdownState extends State<_YearDropdown> {
  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark
            ? Colors.white.withOpacity(0.10)
            : Colors.white.withOpacity(0.60),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(
          color: isDark
              ? Colors.white.withOpacity(0.18)
              : Colors.black.withOpacity(0.10),
        ),
      ),
      child: DropdownButton<int>(
        value: widget.selectedYear,
        dropdownColor: isDark ? AppColors.deepTeal : Colors.white,
        underline: const SizedBox(),
        icon: Icon(
          Icons.arrow_drop_down,
          color: isDark ? Colors.white : Colors.black54,
        ),
        style: TextStyle(
          color: isDark ? Colors.white : const Color(0xFF1A2E3A),
        ),
        onChanged: (year) {
          if (year != null) {
            widget.onChanged(year);
          }
        },
        items: widget.years
            .map(
              (year) =>
                  DropdownMenuItem(value: year, child: Text(year.toString())),
            )
            .toList(),
      ),
    );
  }
}

class _BarChart extends StatelessWidget {
  final List<double> monthlyData;
  final bool isDark;
  final int selectedYear;
  final String currency;

  const _BarChart({
    required this.monthlyData,
    required this.isDark,
    required this.selectedYear,
    required this.currency,
  });

  @override
  Widget build(BuildContext context) {
    final maxValue = monthlyData.isEmpty ? 1.0 : monthlyData.reduce(math.max);
    const monthLabels = [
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
    final now = DateTime.now();
    final currentMonthIndex = selectedYear == now.year ? now.month - 1 : -1;
    final labelColor = isDark ? Colors.white70 : const Color(0xFF1A2E3A);

    return SizedBox(
      height: 220,
      child: Column(
        children: [
          if (monthlyData.every((value) => value == 0))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'No expenses recorded in $selectedYear',
                style: TextStyle(color: labelColor, fontSize: 12),
              ),
            ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: List.generate(monthlyData.length, (i) {
                  final value = monthlyData[i];
                  final normalizedHeight = maxValue == 0
                      ? 0.0
                      : (value / maxValue) * 140;
                  final height = value == 0
                      ? 4.0
                      : normalizedHeight.clamp(12.0, 140.0);
                  final isActive =
                      i == currentMonthIndex && monthlyData.isNotEmpty;

                  return Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        if (value > 0)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 2,
                                ),
                                decoration: BoxDecoration(
                                  color: isDark
                                      ? Colors.white.withOpacity(0.2)
                                      : Colors.black.withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(4),
                                ),
                                child: Text(
                                  '$currency${value.toStringAsFixed(0)}',
                                  style: TextStyle(
                                    color: labelColor,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 220),
                          width: 16,
                          height: height,
                          decoration: BoxDecoration(
                            color: value == 0
                                ? AppColors.panelSoft.withOpacity(0.45)
                                : isActive
                                ? AppColors.accent
                                : AppColors.panelSoft,
                            borderRadius: BorderRadius.circular(6),
                          ),
                        ),
                        const SizedBox(height: 8),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            monthLabels[i],
                            style: TextStyle(fontSize: 10, color: labelColor),
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
