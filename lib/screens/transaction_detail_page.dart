import 'package:flutter/material.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_background.dart';
import '../widgets/glass_components.dart';

class TransactionDetailPage extends StatefulWidget {
  const TransactionDetailPage({super.key, required this.expense});

  final ExpenseModel expense;

  @override
  State<TransactionDetailPage> createState() => _TransactionDetailPageState();
}

class _TransactionDetailPageState extends State<TransactionDetailPage> {
  final ExpenseService _expenseService = ExpenseService();
  late ExpenseModel _expense;
  bool _isDeleting = false;

  @override
  void initState() {
    super.initState();
    _expense = widget.expense;
  }

  @override
  Widget build(BuildContext context) {
    final bool isDark = Theme.of(context).brightness == Brightness.dark;
    final Color textColor = isDark ? Colors.white : const Color(0xFF1A2E3A);
    final Color secondaryTextColor = isDark ? Colors.white70 : Colors.black54;
    final String? receiptUrl = _expense.receiptUrl?.trim().isNotEmpty == true
        ? _expense.receiptUrl
        : null;

    return GlassBackground(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.arrow_back, color: Colors.white),
                    ),
                    const SizedBox(width: 4),
                    const Expanded(
                      child: Text(
                        'Transaction Details',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w600,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
                const SizedBox(height: 12),
                GlassCard(
                  padding: const EdgeInsets.all(12),
                  child: _buildReceiptSection(context, receiptUrl),
                ),
                const SizedBox(height: 16),
                GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _DetailItem(
                        label: 'Merchant',
                        value: _expense.merchant,
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),
                      const SizedBox(height: 16),
                      _DetailItem(
                        label: 'Amount',
                        value: _expense.amount.toStringAsFixed(2),
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                        valueColor: AppColors.accent,
                        valueStyle: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                          color: AppColors.accent,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _DetailItem(
                        label: 'Category',
                        value: _expense.category,
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),
                      const SizedBox(height: 16),
                      _DetailItem(
                        label: 'Date',
                        value: _formatDateTime(_expense.date),
                        textColor: textColor,
                        secondaryTextColor: secondaryTextColor,
                      ),
                      if (_expense.rawText.trim().isNotEmpty) ...[
                        const SizedBox(height: 16),
                        _DetailItem(
                          label: 'Notes',
                          value: _expense.rawText.trim(),
                          textColor: textColor,
                          secondaryTextColor: secondaryTextColor,
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _isDeleting ? null : _showEditExpenseSheet,
                        icon: const Icon(Icons.edit_outlined),
                        label: const Text('Edit'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: AppColors.accent),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: TextButton.icon(
                        onPressed: _isDeleting ? null : _confirmDelete,
                        icon: _isDeleting
                            ? const SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Icon(Icons.delete_outline),
                        label: const Text('Delete'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFFF87171),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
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
  }

  Future<void> _showEditExpenseSheet() async {
    final BuildContext pageContext = context;
    if (_expense.id == null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(pageContext).showSnackBar(
        const SnackBar(
          content: Text('This expense cannot be edited yet.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final TextEditingController merchantController = TextEditingController(
      text: _expense.merchant,
    );
    final TextEditingController amountController = TextEditingController(
      text: _expense.amount.toStringAsFixed(2),
    );
    final TextEditingController categoryController = TextEditingController(
      text: _expense.category,
    );
    final TextEditingController dateController = TextEditingController(
      text: _formatDate(_expense.date),
    );
    final TextEditingController notesController = TextEditingController(
      text: _expense.rawText,
    );
    DateTime selectedDate = _expense.date;
    bool isSaving = false;

    try {
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        backgroundColor: Colors.transparent,
        builder: (BuildContext sheetContext) {
          final EdgeInsets bottomInset = MediaQuery.of(sheetContext).viewInsets;

          return Padding(
            padding: EdgeInsets.only(bottom: bottomInset.bottom),
            child: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: GlassCard(
                  padding: const EdgeInsets.all(16),
                  child: StatefulBuilder(
                    builder: (BuildContext context, StateSetter setSheetState) {
                      Future<void> pickDate() async {
                        final DateTime? picked = await showDatePicker(
                          context: sheetContext,
                          initialDate: selectedDate,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );

                        if (picked != null) {
                          setSheetState(() {
                            selectedDate = picked;
                            dateController.text = _formatDate(picked);
                          });
                        }
                      }

                      Future<void> saveChanges() async {
                        final double? amount = double.tryParse(
                          amountController.text.trim(),
                        );
                        final String merchant = merchantController.text.trim();
                        final String category = categoryController.text.trim();

                        if (merchant.isEmpty ||
                            category.isEmpty ||
                            amount == null) {
                          ScaffoldMessenger.of(sheetContext).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'Enter a merchant, category, and valid amount.',
                              ),
                              backgroundColor: Colors.redAccent,
                            ),
                          );
                          return;
                        }

                        setSheetState(() {
                          isSaving = true;
                        });

                        try {
                          final ExpenseModel updatedExpense = ExpenseModel(
                            id: _expense.id,
                            merchant: merchant,
                            amount: amount,
                            category: category,
                            date: selectedDate,
                            rawText: notesController.text.trim(),
                            receiptUrl: _expense.receiptUrl,
                            receiptImageUrl: _expense.receiptImageUrl,
                          );

                          await _expenseService.updateExpense(
                            _expense.id!,
                            updatedExpense,
                          );

                          if (!mounted) {
                            return;
                          }

                          setState(() {
                            _expense = updatedExpense;
                          });

                          if (sheetContext.mounted) {
                            Navigator.of(sheetContext).pop();
                          }

                          ScaffoldMessenger.of(pageContext).showSnackBar(
                            const SnackBar(
                              content: Text('Expense updated.'),
                              backgroundColor: AppColors.accentStrong,
                            ),
                          );
                        } catch (error) {
                          if (!mounted) {
                            return;
                          }

                          if (sheetContext.mounted) {
                            ScaffoldMessenger.of(sheetContext).showSnackBar(
                              SnackBar(
                                content: Text(
                                  'Unable to update expense: $error',
                                ),
                                backgroundColor: Colors.redAccent,
                              ),
                            );
                            setSheetState(() {
                              isSaving = false;
                            });
                          }
                        }
                      }

                      return SingleChildScrollView(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Row(
                              children: [
                                const Expanded(
                                  child: Text(
                                    'Edit Expense',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 18,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  onPressed: () =>
                                      Navigator.of(sheetContext).pop(),
                                  icon: const Icon(
                                    Icons.close,
                                    color: Colors.white70,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            GlassInputField(
                              controller: merchantController,
                              hintText: 'Merchant',
                              prefixIcon: Icons.store,
                            ),
                            const SizedBox(height: 12),
                            GlassInputField(
                              controller: categoryController,
                              hintText: 'Category',
                              prefixIcon: Icons.category,
                            ),
                            const SizedBox(height: 12),
                            GlassInputField(
                              controller: amountController,
                              hintText: 'Amount',
                              prefixIcon: Icons.payments_outlined,
                              keyboardType:
                                  const TextInputType.numberWithOptions(
                                    decimal: true,
                                  ),
                            ),
                            const SizedBox(height: 12),
                            GlassInputField(
                              controller: dateController,
                              hintText: 'Date',
                              prefixIcon: Icons.calendar_today,
                              readOnly: true,
                              onTap: pickDate,
                            ),
                            const SizedBox(height: 12),
                            GlassInputField(
                              controller: notesController,
                              hintText: 'Notes',
                              prefixIcon: Icons.receipt_long_outlined,
                            ),
                            const SizedBox(height: 16),
                            SizedBox(
                              width: double.infinity,
                              child: PrimaryButton(
                                onPressed: isSaving ? null : saveChanges,
                                isLoading: isSaving,
                                child: const Text(
                                  'Save Changes',
                                  style: TextStyle(fontWeight: FontWeight.w600),
                                ),
                              ),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          );
        },
      );
    } finally {
      merchantController.dispose();
      amountController.dispose();
      categoryController.dispose();
      dateController.dispose();
      notesController.dispose();
    }
  }

  Future<void> _confirmDelete() async {
    final BuildContext pageContext = context;
    if (_expense.id == null) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(pageContext).showSnackBar(
        const SnackBar(
          content: Text('This expense cannot be deleted yet.'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    final bool shouldDelete =
        await showDialog<bool>(
          context: context,
          builder: (BuildContext dialogContext) {
            return AlertDialog(
              backgroundColor: const Color(0xFF16343B),
              title: const Text(
                'Delete expense?',
                style: TextStyle(color: Colors.white),
              ),
              content: const Text(
                'This will permanently remove the record from your account.',
                style: TextStyle(color: Colors.white70),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(true),
                  child: const Text(
                    'Delete',
                    style: TextStyle(color: Color(0xFFF87171)),
                  ),
                ),
              ],
            );
          },
        ) ??
        false;

    if (!shouldDelete) {
      return;
    }

    setState(() {
      _isDeleting = true;
    });

    try {
      await _expenseService.deleteExpense(_expense.id!);
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(pageContext).showSnackBar(
        const SnackBar(
          content: Text('Expense deleted.'),
          backgroundColor: Color(0xFFF87171),
        ),
      );
      Navigator.pop(context);
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(pageContext).showSnackBar(
        SnackBar(
          content: Text('Unable to delete expense: $error'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isDeleting = false;
        });
      }
    }
  }

  Widget _buildReceiptSection(BuildContext context, String? receiptUrl) {
    if (receiptUrl == null || receiptUrl.isEmpty) {
      return const Padding(
        padding: EdgeInsets.symmetric(vertical: 36),
        child: Center(
          child: Text(
            'No receipt image available',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 15,
              fontWeight: FontWeight.w500,
            ),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: AspectRatio(
        aspectRatio: 3 / 4,
        child: InteractiveViewer(
          minScale: 0.8,
          maxScale: 4.0,
          child: Image.network(
            receiptUrl,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.medium,
            loadingBuilder: (context, child, loadingProgress) {
              if (loadingProgress == null) {
                return child;
              }

              return const Center(
                child: CircularProgressIndicator(color: AppColors.accent),
              );
            },
            errorBuilder: (context, error, stackTrace) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(
                    'Unable to load receipt image',
                    style: TextStyle(
                      color: Colors.white70,
                      fontSize: 15,
                      fontWeight: FontWeight.w500,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String _formatDateTime(DateTime date) {
    final DateTime local = date.toLocal();
    final List<String> months = <String>[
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
    final int hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final String minute = local.minute.toString().padLeft(2, '0');
    final String period = local.hour >= 12 ? 'PM' : 'AM';
    return '${local.day} ${months[local.month - 1]} ${local.year}, $hour:$minute $period';
  }
}

class _DetailItem extends StatelessWidget {
  const _DetailItem({
    required this.label,
    required this.value,
    required this.textColor,
    required this.secondaryTextColor,
    this.valueColor,
    this.valueStyle,
  });

  final String label;
  final String value;
  final Color textColor;
  final Color secondaryTextColor;
  final Color? valueColor;
  final TextStyle? valueStyle;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: secondaryTextColor,
            fontSize: 13,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          value,
          style:
              valueStyle ??
              TextStyle(
                color: valueColor ?? textColor,
                fontSize: 16,
                fontWeight: FontWeight.w600,
              ),
        ),
      ],
    );
  }
}
