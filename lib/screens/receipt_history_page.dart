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

class ReceiptHistoryPage extends StatefulWidget {
  const ReceiptHistoryPage({super.key});

  @override
  State<ReceiptHistoryPage> createState() => _ReceiptHistoryPageState();
}

class _ReceiptHistoryPageState extends State<ReceiptHistoryPage> {
  final ExpenseService _expenseService = ExpenseService();
  final ProfileService _profileService = ProfileService();
  late final Stream<UserProfile> _profileStream;
  late final Stream<List<ExpenseModel>> _expensesStream;

  @override
  void initState() {
    super.initState();
    _profileStream = _profileService.watchProfile().asBroadcastStream();
    _expensesStream = _expenseService.watchExpensesNewestFirst().asBroadcastStream();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                      onPressed: () => Navigator.pop(context),
                    ),
                    const Spacer(),
                    const Text(
                      'Receipt History',
                      style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white),
                    ),
                    const Spacer(),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: StreamBuilder<UserProfile>(
                  stream: _profileStream,
                  builder: (context, profileSnap) {
                    final currency = profileSnap.data?.currency ?? UserProfile.defaultCurrency;
                    return StreamBuilder<List<ExpenseModel>>(
                      stream: _expensesStream,
                      builder: (context, snap) {
                        if (snap.hasError) {
                          return Center(
                            child: Text(
                              'Error: ${snap.error}',
                              style: const TextStyle(color: Colors.white),
                            ),
                          );
                        }
                        if (!snap.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(color: AppColors.accent),
                          );
                        }
                        final expenses = snap.data!;
                        if (expenses.isEmpty) {
                          return GlassCard(
                            margin: const EdgeInsets.all(20),
                            padding: const EdgeInsets.symmetric(vertical: 40),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(Icons.receipt_long_outlined, size: 48, color: Colors.white54),
                                  const SizedBox(height: 12),
                                  const Text(
                                    'No receipts yet.\nScan a receipt to get started.',
                                    textAlign: TextAlign.center,
                                    style: TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                            ),
                          );
                        }
                        return ListView.builder(
                          padding: const EdgeInsets.fromLTRB(16, 16, 16, 120),
                          itemCount: expenses.length,
                          itemBuilder: (context, index) {
                            final expense = expenses[index];
                            return Padding(
                              padding: const EdgeInsets.only(bottom: 12),
                              child: Material(
                                color: Colors.transparent,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(16),
                                  onTap: expense.id == null
                                      ? null
                                      : () {
                                          Navigator.push(
                                            context,
                                            MaterialPageRoute(
                                              builder: (_) => TransactionDetailPage(expense: expense),
                                            ),
                                          );
                                        },
                                  child: GlassCard(
                                    padding: const EdgeInsets.all(16),
                                    child: Row(
                                      children: [
                                        Container(
                                          width: 48,
                                          height: 48,
                                          decoration: BoxDecoration(
                                            color: Colors.white.withValues(alpha: 0.1),
                                            borderRadius: BorderRadius.circular(12),
                                          ),
                                          child: const Icon(Icons.receipt, color: AppColors.accent),
                                        ),
                                        const SizedBox(width: 16),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                expense.merchant,
                                                style: const TextStyle(
                                                  fontWeight: FontWeight.bold,
                                                  color: Colors.white,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${expense.category} - ${_formatDate(expense.date)}',
                                                style: const TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        const SizedBox(width: 12),
                                        Column(
                                          crossAxisAlignment: CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '$currency${expense.amount.toStringAsFixed(2)}',
                                              style: const TextStyle(
                                                fontWeight: FontWeight.bold,
                                                color: AppColors.accent,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            const Icon(
                                              Icons.chevron_right_rounded,
                                              color: Colors.white54,
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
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
        selectedIndex: 1,
        onTap: (int index) => handleBottomNavTap(
          context,
          index: index,
          currentIndex: 1,
        ),
      ),
    );
  }

  String _formatDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';
}
