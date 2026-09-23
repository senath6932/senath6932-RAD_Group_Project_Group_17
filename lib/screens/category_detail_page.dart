import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../models/user_profile.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../theme/app_colors.dart';
import '../utils/app_navigation.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import 'transaction_detail_page.dart';

class CategoryDetailPage extends StatefulWidget {
  const CategoryDetailPage({
    super.key,
    required this.categoryName,
    required this.icon,
  });

  final String categoryName;
  final IconData icon;

  @override
  State<CategoryDetailPage> createState() => _CategoryDetailPageState();
}

class _CategoryDetailPageState extends State<CategoryDetailPage> {
  final ExpenseService _expenseService = ExpenseService();
  final ProfileService _profileService = ProfileService();
  late final Stream<UserProfile> _profileStream;
  late final Stream<List<ExpenseModel>> _expensesStream;
  late final Stream<List<ExpenseModel>> _categoryExpensesStream;
  final TextEditingController _merchantController = TextEditingController();
  final TextEditingController _amountController = TextEditingController();
  final TextEditingController _dateController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  late final List<int> _years;
  late int _selectedYear;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _profileStream = _profileService.watchProfile().asBroadcastStream();
    _expensesStream = _expenseService.watchExpenses().asBroadcastStream();
    _categoryExpensesStream = _expenseService.getExpensesByCategory(widget.categoryName).asBroadcastStream();
    final currentYear = DateTime.now().year;
    _years = List<int>.generate(8, (index) => currentYear - 3 + index);
    _selectedYear = currentYear;
    _dateController.text = _formatDate(DateTime.now());
  }

  @override
  void dispose() {
    _merchantController.dispose();
    _amountController.dispose();
    _dateController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        extendBody: true,
        body: SafeArea(
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: <Widget>[
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
                    ),
                    Expanded(
                      child: Column(
                        children: <Widget>[
                          Text(
                            widget.categoryName,
                            style: TextStyle(
                              color: textColor,
                              fontSize: 20,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            'Category details',
                            style: TextStyle(
                              color: secondaryTextColor,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: AppColors.accent.withOpacity(0.18),
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: Colors.white.withOpacity(0.12)),
                      ),
                      child: Icon(widget.icon, color: AppColors.accentSoft),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: StreamBuilder<UserProfile>(
                  stream: _profileStream,
                  builder: (context, profileSnapshot) {
                    final UserProfile profile =
                        profileSnapshot.data ?? UserProfile.defaults(uid: '', email: '');
                    return StreamBuilder<List<ExpenseModel>>(
                      stream: _expensesStream,
                      builder: (context, expenseSnapshot) {
                        final List<ExpenseModel> categoryExpenses = _filterCategoryExpenses(
                          expenseSnapshot.data ?? <ExpenseModel>[],
                        );
                        final List<ExpenseModel> yearExpenses = categoryExpenses
                            .where((expense) => expense.date.year == _selectedYear)
                            .toList();
                        final List<double> monthlyData =
                            _getMonthlyExpensesForYear(categoryExpenses, _selectedYear);
                        final double monthlyTotal = _getSelectedMonthTotal(categoryExpenses);
                        final ExpenseModel? highestExpense = yearExpenses.isEmpty
                            ? null
                            : yearExpenses.reduce(
                                (current, next) => next.amount > current.amount ? next : current,
                              );

                        return SingleChildScrollView(
                          padding: const EdgeInsets.fromLTRB(16, 8, 16, 120),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              GlassCard(
                                borderRadius: BorderRadius.circular(28),
                                padding: const EdgeInsets.fromLTRB(20, 22, 20, 20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Row(
                                      children: <Widget>[
                                        Container(
                                          width: 52,
                                          height: 52,
                                          decoration: BoxDecoration(
                                            color: AppColors.accent.withOpacity(0.16),
                                            borderRadius: BorderRadius.circular(18),
                                          ),
                                          child: Icon(widget.icon, color: AppColors.accentSoft, size: 28),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: <Widget>[
                                              Text(
                                                widget.categoryName,
                                                style: TextStyle(
                                                  color: textColor,
                                                  fontSize: 22,
                                                  fontWeight: FontWeight.w700,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                'Track yearly trends, top spending, and add bills manually.',
                                                style: TextStyle(
                                                  color: secondaryTextColor,
                                                  fontSize: 12.5,
                                                  height: 1.35,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 20),
                                    Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: _MiniStatCard(
                                            label: 'This Month',
                                            value: _formatCurrency(profile.currency, monthlyTotal),
                                            icon: Icons.calendar_month_rounded,
                                            textColor: textColor,
                                            secondaryTextColor: secondaryTextColor,
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: _MiniStatCard(
                                            label: 'Highest Expense',
                                            value: highestExpense == null
                                                ? '${profile.currency}0.00'
                                                : _formatCurrency(profile.currency, highestExpense.amount),
                                            icon: Icons.trending_up_rounded,
                                            textColor: textColor,
                                            secondaryTextColor: secondaryTextColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: <Widget>[
                                  Text(
                                    'Monthly Expenses',
                                    style: TextStyle(
                                      color: textColor,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  _CategoryYearDropdown(
                                    selectedYear: _selectedYear,
                                    years: _years,
                                    onChanged: (year) => setState(() => _selectedYear = year),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                              GlassCard(
                                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 16),
                                child: _CategoryBarChart(
                                  monthlyData: monthlyData,
                                  selectedYear: _selectedYear,
                                  currency: profile.currency,
                                  isDark: isDark,
                                ),
                              ),
                              const SizedBox(height: 18),
                              GlassCard(
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Highest Expense',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 16,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (highestExpense == null)
                                      Text(
                                        'No expenses recorded in $_selectedYear for ${widget.categoryName}.',
                                        style: TextStyle(color: secondaryTextColor, fontSize: 13),
                                      )
                                    else
                                      Row(
                                        children: <Widget>[
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: <Widget>[
                                                Text(
                                                  highestExpense.merchant,
                                                  style: TextStyle(
                                                    color: textColor,
                                                    fontSize: 15,
                                                    fontWeight: FontWeight.w600,
                                                  ),
                                                ),
                                                const SizedBox(height: 4),
                                                Text(
                                                  'Date: ${highestExpense.date.day}/${highestExpense.date.month}/${highestExpense.date.year}',
                                                  style: TextStyle(color: secondaryTextColor, fontSize: 12),
                                                ),
                                              ],
                                            ),
                                          ),
                                          Text(
                                            _formatCurrency(profile.currency, highestExpense.amount),
                                            style: const TextStyle(
                                              color: AppColors.accent,
                                              fontSize: 18,
                                              fontWeight: FontWeight.w700,
                                            ),
                                          ),
                                        ],
                                      ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 20),
                              Text(
                                'Receipt Gallery',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              const SizedBox(height: 12),
                              GlassCard(
                                borderRadius: BorderRadius.circular(24),
                                padding: const EdgeInsets.all(18),
                                child: StreamBuilder<List<ExpenseModel>>(
                                  stream: _categoryExpensesStream,
                                  builder: (context, receiptSnapshot) {
                                    debugPrint('Selected category: ${widget.categoryName}');

                                    if (receiptSnapshot.hasError) {
                                      debugPrint(
                                        'Receipt gallery error: ${receiptSnapshot.error}',
                                      );

                                      return Padding(
                                        padding: const EdgeInsets.all(16),
                                        child: SelectableText(
                                          receiptSnapshot.error.toString(),
                                          style: const TextStyle(color: Colors.red),
                                        ),
                                      );
                                    }

                                    if (receiptSnapshot.connectionState == ConnectionState.waiting) {
                                      return const Padding(
                                        padding: EdgeInsets.symmetric(vertical: 24),
                                        child: Center(
                                          child: CircularProgressIndicator(color: AppColors.accent),
                                        ),
                                      );
                                    }

                                    debugPrint(
                                      'Receipt count: ${receiptSnapshot.data?.length ?? 0}',
                                    );

                                    for (final ExpenseModel expense in receiptSnapshot.data ?? <ExpenseModel>[]) {
                                      debugPrint('Expense category: ${expense.category}');
                                      debugPrint('Receipt URL: ${expense.receiptUrl}');
                                    }

                                    final List<ExpenseModel> visibleReceipts = (receiptSnapshot.data ?? <ExpenseModel>[])
                                        .where(
                                          (ExpenseModel expense) =>
                                              expense.receiptUrl?.isNotEmpty ?? false,
                                        )
                                        .toList();
                                    final List<ExpenseModel> manualExpenses = (receiptSnapshot.data ?? <ExpenseModel>[])
                                        .where(
                                          (ExpenseModel expense) =>
                                              expense.receiptUrl?.isNotEmpty != true,
                                        )
                                        .toList();

                                    return Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: <Widget>[
                                        if (visibleReceipts.isEmpty)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 24),
                                            child: Center(
                                              child: Text(
                                                'No receipts available for this category',
                                                style: TextStyle(
                                                  color: secondaryTextColor,
                                                  fontSize: 13,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          )
                                        else
                                          GridView.builder(
                                            shrinkWrap: true,
                                            physics: const NeverScrollableScrollPhysics(),
                                            itemCount: visibleReceipts.length,
                                            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                                              crossAxisCount: 2,
                                              crossAxisSpacing: 12,
                                              mainAxisSpacing: 12,
                                              childAspectRatio: 0.65,
                                            ),
                                            itemBuilder: (context, index) {
                                              final ExpenseModel expense = visibleReceipts[index];
                                              return Material(
                                                color: Colors.transparent,
                                                child: InkWell(
                                                  borderRadius: BorderRadius.circular(18),
                                                  onTap: () {
                                                    Navigator.push(
                                                      context,
                                                      MaterialPageRoute(
                                                        builder: (_) => TransactionDetailPage(
                                                          expense: expense,
                                                        ),
                                                      ),
                                                    );
                                                  },
                                                  child: Container(
                                                    decoration: BoxDecoration(
                                                      color: Colors.white.withOpacity(0.04),
                                                      borderRadius: BorderRadius.circular(18),
                                                      border: Border.all(
                                                        color: Colors.white.withOpacity(0.10),
                                                      ),
                                                    ),
                                                    padding: const EdgeInsets.all(10),
                                                    child: Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: <Widget>[
                                                        Expanded(
                                                          child: ClipRRect(
                                                            borderRadius: BorderRadius.circular(16),
                                                            child: Image.network(
                                                              expense.receiptUrl!,
                                                              width: double.infinity,
                                                              fit: BoxFit.cover,
                                                              // Gallery tiles do not need full-resolution receipt images.
                                                              cacheWidth: 480,
                                                              filterQuality: FilterQuality.low,
                                                              loadingBuilder: (context, child, loadingProgress) {
                                                                if (loadingProgress == null) {
                                                                  return child;
                                                                }
                                                                return const Center(
                                                                  child: CircularProgressIndicator(
                                                                    color: AppColors.accent,
                                                                    strokeWidth: 2,
                                                                  ),
                                                                );
                                                              },
                                                              errorBuilder: (context, error, stackTrace) {
                                                                return Container(
                                                                  color: Colors.white.withOpacity(0.06),
                                                                  alignment: Alignment.center,
                                                                  child: const Icon(
                                                                    Icons.broken_image_outlined,
                                                                    color: Colors.white54,
                                                                  ),
                                                                );
                                                              },
                                                            ),
                                                          ),
                                                        ),
                                                        const SizedBox(height: 8),
                                                        Flexible(
                                                          child: Column(
                                                            crossAxisAlignment: CrossAxisAlignment.start,
                                                            mainAxisSize: MainAxisSize.min,
                                                            children: <Widget>[
                                                              Text(
                                                                expense.merchant,
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: TextStyle(
                                                                  color: textColor,
                                                                  fontSize: 14,
                                                                  fontWeight: FontWeight.w600,
                                                                ),
                                                              ),
                                                              const SizedBox(height: 4),
                                                              Text(
                                                                _formatCurrency(profile.currency, expense.amount),
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: const TextStyle(
                                                                  color: AppColors.accent,
                                                                  fontSize: 13,
                                                                  fontWeight: FontWeight.w700,
                                                                ),
                                                              ),
                                                              const SizedBox(height: 4),
                                                              Text(
                                                                _formatReceiptDate(expense.date),
                                                                maxLines: 1,
                                                                overflow: TextOverflow.ellipsis,
                                                                style: TextStyle(
                                                                  color: secondaryTextColor,
                                                                  fontSize: 11,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ),
                                              );
                                            },
                                          ),
                                        const SizedBox(height: 18),
                                        Text(
                                          'Manual Input Details',
                                          style: TextStyle(
                                            color: textColor,
                                            fontSize: 18,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        const SizedBox(height: 12),
                                        if (manualExpenses.isEmpty)
                                          Padding(
                                            padding: const EdgeInsets.symmetric(vertical: 20),
                                            child: Center(
                                              child: Text(
                                                'No manual bills added for this category yet.',
                                                style: TextStyle(
                                                  color: secondaryTextColor,
                                                  fontSize: 13,
                                                ),
                                                textAlign: TextAlign.center,
                                              ),
                                            ),
                                          )
                                        else
                                          Column(
                                            children: manualExpenses.map((ExpenseModel expense) {
                                              return Padding(
                                                padding: const EdgeInsets.only(bottom: 12),
                                                child: Material(
                                                  color: Colors.transparent,
                                                  child: InkWell(
                                                    borderRadius: BorderRadius.circular(18),
                                                    onTap: () {
                                                      Navigator.push(
                                                        context,
                                                        MaterialPageRoute(
                                                          builder: (_) => TransactionDetailPage(
                                                            expense: expense,
                                                          ),
                                                        ),
                                                      );
                                                    },
                                                    child: Container(
                                                      width: double.infinity,
                                                      padding: const EdgeInsets.all(14),
                                                      decoration: BoxDecoration(
                                                        color: Colors.white.withOpacity(0.04),
                                                        borderRadius: BorderRadius.circular(18),
                                                        border: Border.all(
                                                          color: Colors.white.withOpacity(0.10),
                                                        ),
                                                      ),
                                                      child: Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: <Widget>[
                                                          Row(
                                                            children: <Widget>[
                                                              Container(
                                                                width: 42,
                                                                height: 42,
                                                                decoration: BoxDecoration(
                                                                  color: AppColors.accent.withOpacity(0.16),
                                                                  borderRadius: BorderRadius.circular(14),
                                                                ),
                                                                child: const Icon(
                                                                  Icons.receipt_long_rounded,
                                                                  color: AppColors.accentSoft,
                                                                  size: 22,
                                                                ),
                                                              ),
                                                              const SizedBox(width: 12),
                                                              Expanded(
                                                                child: Column(
                                                                  crossAxisAlignment: CrossAxisAlignment.start,
                                                                  children: <Widget>[
                                                                    Text(
                                                                      expense.merchant,
                                                                      maxLines: 1,
                                                                      overflow: TextOverflow.ellipsis,
                                                                      style: TextStyle(
                                                                        color: textColor,
                                                                        fontSize: 15,
                                                                        fontWeight: FontWeight.w600,
                                                                      ),
                                                                    ),
                                                                    const SizedBox(height: 4),
                                                                    Text(
                                                                      _formatReceiptDate(expense.date),
                                                                      style: TextStyle(
                                                                        color: secondaryTextColor,
                                                                        fontSize: 12,
                                                                      ),
                                                                    ),
                                                                  ],
                                                                ),
                                                              ),
                                                              Text(
                                                                _formatCurrency(profile.currency, expense.amount),
                                                                style: const TextStyle(
                                                                  color: AppColors.accent,
                                                                  fontSize: 16,
                                                                  fontWeight: FontWeight.w700,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                          if (expense.rawText.trim().isNotEmpty) ...<Widget>[
                                                            const SizedBox(height: 10),
                                                            Text(
                                                              expense.rawText,
                                                              style: TextStyle(
                                                                color: secondaryTextColor,
                                                                fontSize: 12.5,
                                                                height: 1.35,
                                                              ),
                                                            ),
                                                          ],
                                                        ],
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                      ],
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: 20),
                              GlassCard(
                                borderRadius: BorderRadius.circular(24),
                                padding: const EdgeInsets.all(18),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Add Bill Manually',
                                      style: TextStyle(
                                        color: textColor,
                                        fontSize: 18,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Text(
                                      'Enter the bill information and save it to ${widget.categoryName}.',
                                      style: TextStyle(
                                        color: secondaryTextColor,
                                        fontSize: 12.5,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    GlassInputField(
                                      controller: _merchantController,
                                      hintText: 'Store or merchant name',
                                      prefixIcon: Icons.storefront_outlined,
                                    ),
                                    const SizedBox(height: 12),
                                    GlassInputField(
                                      controller: _amountController,
                                      hintText: 'Amount',
                                      prefixIcon: Icons.payments_outlined,
                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                    ),
                                    const SizedBox(height: 12),
                                    GestureDetector(
                                      onTap: _pickDate,
                                      child: AbsorbPointer(
                                        child: GlassInputField(
                                          controller: _dateController,
                                          hintText: 'Bill date',
                                          prefixIcon: Icons.calendar_today_outlined,
                                          readOnly: true,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    GlassInputField(
                                      controller: _notesController,
                                      hintText: 'Notes or bill details',
                                      prefixIcon: Icons.receipt_long_outlined,
                                    ),
                                    const SizedBox(height: 16),
                                    PrimaryButton(
                                      onPressed: _isSaving ? null : _saveManualBill,
                                      isLoading: _isSaving,
                                      child: const Text(
                                        'Save Bill',
                                        style: TextStyle(fontWeight: FontWeight.w700),
                                      ),
                                    ),
                                  ],
                                ),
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
        bottomNavigationBar: SpendlyBottomNavBar(
          selectedIndex: 1,
          onTap: (int index) => handleBottomNavTap(
            context,
            index: index,
            currentIndex: 1,
          ),
        ),
      ),
    );
  }

  List<ExpenseModel> _filterCategoryExpenses(List<ExpenseModel> expenses) {
    final String selectedCategory = _normalizeCategory(widget.categoryName);
    return expenses.where((expense) {
      return _normalizeCategory(expense.category) == selectedCategory;
    }).toList();
  }

  List<double> _getMonthlyExpensesForYear(List<ExpenseModel> expenses, int year) {
    return List<double>.generate(12, (index) {
      final int month = index + 1;
      return expenses
          .where((expense) => expense.date.year == year && expense.date.month == month)
          .fold(0.0, (sum, expense) => sum + expense.amount);
    });
  }

  double _getSelectedMonthTotal(List<ExpenseModel> expenses) {
    final DateTime now = DateTime.now();
    return expenses
        .where((expense) => expense.date.year == now.year && expense.date.month == now.month)
        .fold(0.0, (sum, expense) => sum + expense.amount);
  }

  String _normalizeCategory(String value) {
    return value.trim().toLowerCase().replaceAll('&', 'and');
  }

  String _formatCurrency(String currency, double amount) {
    return '$currency${amount.toStringAsFixed(2)}';
  }

  String _formatReceiptDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> _pickDate() async {
    final DateTime initialDate =
        DateTime.tryParse(_dateController.text) ?? DateTime.now();
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2035),
    );

    if (picked != null) {
      _dateController.text = _formatDate(picked);
    }
  }

  Future<void> _saveManualBill() async {
    final double? amount = double.tryParse(_amountController.text.trim());
    if (_merchantController.text.trim().isEmpty || amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Enter a merchant name and valid amount.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final ExpenseModel expense = ExpenseModel(
        merchant: _merchantController.text.trim(),
        amount: amount,
        category: widget.categoryName,
        date: DateTime.tryParse(_dateController.text) ?? DateTime.now(),
        rawText: _notesController.text.trim(),
      );

      await _expenseService.addExpense(expense);

      _merchantController.clear();
      _amountController.clear();
      _notesController.clear();
      _dateController.text = _formatDate(DateTime.now());

      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${widget.categoryName} bill saved successfully.'),
          backgroundColor: AppColors.accentStrong,
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to save bill: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}

class _MiniStatCard extends StatelessWidget {
  const _MiniStatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.textColor,
    required this.secondaryTextColor,
  });

  final String label;
  final String value;
  final IconData icon;
  final Color textColor;
  final Color secondaryTextColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.white.withOpacity(0.10)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(icon, color: AppColors.accentSoft, size: 20),
          const SizedBox(height: 10),
          Text(
            label,
            style: TextStyle(
              color: secondaryTextColor,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _CategoryYearDropdown extends StatelessWidget {
  const _CategoryYearDropdown({
    required this.selectedYear,
    required this.years,
    required this.onChanged,
  });

  final int selectedYear;
  final List<int> years;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? Colors.white.withOpacity(0.10) : Colors.white.withOpacity(0.60),
        borderRadius: BorderRadius.circular(30),
        border: Border.all(color: isDark ? Colors.white.withOpacity(0.18) : Colors.black.withOpacity(0.10)),
      ),
      child: DropdownButton<int>(
        value: selectedYear,
        dropdownColor: isDark ? AppColors.deepTeal : Colors.white,
        underline: const SizedBox(),
        icon: Icon(Icons.arrow_drop_down, color: isDark ? Colors.white : Colors.black54),
        style: TextStyle(color: isDark ? Colors.white : const Color(0xFF1A2E3A)),
        onChanged: (year) {
          if (year != null) {
            onChanged(year);
          }
        },
        items: years
            .map((year) => DropdownMenuItem<int>(value: year, child: Text(year.toString())))
            .toList(),
      ),
    );
  }
}

class _CategoryBarChart extends StatelessWidget {
  const _CategoryBarChart({
    required this.monthlyData,
    required this.selectedYear,
    required this.currency,
    required this.isDark,
  });

  final List<double> monthlyData;
  final int selectedYear;
  final String currency;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final double maxValue = monthlyData.isEmpty ? 1.0 : monthlyData.reduce(math.max);
    const List<String> monthLabels = <String>[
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
    final DateTime now = DateTime.now();
    final int currentMonthIndex = selectedYear == now.year ? now.month - 1 : -1;
    final Color labelColor = isDark ? Colors.white70 : const Color(0xFF1A2E3A);

    return SizedBox(
      height: 220,
      child: Column(
        children: <Widget>[
          if (monthlyData.every((value) => value == 0))
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(
                'No expenses recorded in $selectedYear',
                style: TextStyle(color: labelColor, fontSize: 12),
              ),
            ),
          Expanded(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: List<Widget>.generate(monthlyData.length, (index) {
                final double value = monthlyData[index];
                final double normalizedHeight = maxValue == 0 ? 0.0 : (value / maxValue) * 140;
                final double height = value == 0 ? 4.0 : normalizedHeight.clamp(12.0, 140.0);
                final bool isActive = index == currentMonthIndex;

                return Column(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: <Widget>[
                    if (value > 0)
                      Container(
                        margin: const EdgeInsets.only(bottom: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: isDark ? Colors.white.withOpacity(0.2) : Colors.black.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Text(
                          '$currency${value.toStringAsFixed(0)}',
                          style: TextStyle(color: labelColor, fontSize: 10),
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
                    Text(
                      monthLabels[index],
                      style: TextStyle(fontSize: 10, color: labelColor),
                    ),
                  ],
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class GroceriesCategoryPage extends StatelessWidget {
  const GroceriesCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Groceries',
      icon: Icons.local_grocery_store_outlined,
    );
  }
}

class FoodDiningCategoryPage extends StatelessWidget {
  const FoodDiningCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Food & Dining',
      icon: Icons.restaurant_outlined,
    );
  }
}

class TransportationCategoryPage extends StatelessWidget {
  const TransportationCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Transportation',
      icon: Icons.directions_bus_outlined,
    );
  }
}

class ShoppingCategoryPage extends StatelessWidget {
  const ShoppingCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Shopping',
      icon: Icons.shopping_bag_outlined,
    );
  }
}

class UtilitiesCategoryPage extends StatelessWidget {
  const UtilitiesCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Utilities',
      icon: Icons.electrical_services_outlined,
    );
  }
}

class EntertainmentCategoryPage extends StatelessWidget {
  const EntertainmentCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Entertainment',
      icon: Icons.movie_creation_outlined,
    );
  }
}

class HealthcareCategoryPage extends StatelessWidget {
  const HealthcareCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Healthcare',
      icon: Icons.health_and_safety_outlined,
    );
  }
}

class EducationCategoryPage extends StatelessWidget {
  const EducationCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Education',
      icon: Icons.menu_book_outlined,
    );
  }
}

class TravelCategoryPage extends StatelessWidget {
  const TravelCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Travel',
      icon: Icons.luggage_outlined,
    );
  }
}

class OtherCategoryPage extends StatelessWidget {
  const OtherCategoryPage({super.key});

  @override
  Widget build(BuildContext context) {
    return const CategoryDetailPage(
      categoryName: 'Other',
      icon: Icons.category_outlined,
    );
  }
}



