import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../models/expense_model.dart';
import '../services/expense_service.dart';
import '../services/receipt_api_service.dart';
import '../services/supabase_storage_service.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../utils/app_navigation.dart';
import 'dashboard_page.dart';

class ScanReceiptPage extends StatefulWidget {
  const ScanReceiptPage({super.key, this.imagePath});

  final String? imagePath;

  @override
  State<ScanReceiptPage> createState() => _ScanReceiptPageState();
}

class _ScanReceiptPageState extends State<ScanReceiptPage> {
  final TextEditingController _merchantController = TextEditingController();

  final TextEditingController _categoryController = TextEditingController();

  final TextEditingController _dateController = TextEditingController();

  final TextEditingController _totalController = TextEditingController();

  bool _isParsing = false;
  bool _isSaving = false;

  String? _imagePath;
  String? _receiptImageUrl;

  @override
  void initState() {
    super.initState();

    _imagePath = widget.imagePath;

    if (_imagePath != null) {
      _parseReceipt();
    }
  }

  // ==========================================================
  // PARSE RECEIPT
  // ==========================================================
  Future<void> _parseReceipt() async {
    if (_imagePath == null) return;

    setState(() {
      _isParsing = true;
    });

    try {
      if (_receiptImageUrl == null) {
        _receiptImageUrl =
            await SupabaseStorageService()
                .uploadReceipt(File(_imagePath!));
        print('IMAGE URL: $_receiptImageUrl');
      }

      // Send URL to Flask backend
      final data =
          await ReceiptApiService()
              .parseReceipt(_receiptImageUrl!);

      // Debug log
      print("=================================");
      print("RECEIPT DATA:");
      print(data);
      print("=================================");

      // Fill UI fields
      _merchantController.text =
          data['shop_name'] ?? data['merchant'] ?? 'Unknown Store';

      _categoryController.text = data['category'] ?? 'Other';

      _dateController.text = data['date'] ?? _formatDate(DateTime.now());

      _totalController.text = (data['total'] ?? data['amount'] ?? 0.0)
          .toString();
    } catch (e) {
      print("PARSE ERROR: $e");

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Parsing failed: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isParsing = false;
        });
      }
    }
  }

  // ==========================================================
  // PICK DATE
  // ==========================================================
  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
    );

    if (picked != null) {
      _dateController.text = _formatDate(picked);
    }
  }

  // ==========================================================
  // SAVE RECEIPT
  // ==========================================================
  Future<void> _saveReceipt() async {
    final amount = double.tryParse(_totalController.text);

    if (amount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid amount'),
          backgroundColor: Colors.redAccent,
        ),
      );

      return;
    }

    setState(() {
      _isSaving = true;
    });

    try {
      final expense = ExpenseModel(
        merchant: _merchantController.text.trim().isEmpty
            ? 'Unknown Store'
            : _merchantController.text.trim(),

        amount: amount,

        category: _categoryController.text.trim().isEmpty
            ? 'Other'
            : _categoryController.text.trim(),

        date: DateTime.tryParse(_dateController.text) ?? DateTime.now(),

        rawText: '',
        receiptUrl: _receiptImageUrl,
      );

      await ExpenseService().addExpense(expense);

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const DashboardPage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Save failed: $e'),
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

  // ==========================================================
  // RETAKE IMAGE
  // ==========================================================
  Future<void> _retakeImage() async {
    await _pickImage();
  }

  // ==========================================================
  // PICK IMAGE FROM CAMERA
  // ==========================================================
  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();

      final file = await picker.pickImage(
        source: ImageSource.camera,

        // VERY IMPORTANT FOR OCR
        imageQuality: 100,
        maxWidth: 2000,
      );

      if (file == null) return;

      // Clear previous values
      _merchantController.clear();
      _categoryController.clear();
      _dateController.clear();
      _totalController.clear();
      _receiptImageUrl = null;

      setState(() {
        _imagePath = file.path;
      });

      await _parseReceipt();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Camera error: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  // ==========================================================
  // PICK IMAGE FROM GALLERY
  // ==========================================================
  Future<void> _pickImageFromGallery() async {
    final pickedFile = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 100,
    );

    if (pickedFile == null) return;

    _merchantController.clear();
    _categoryController.clear();
    _dateController.clear();
    _totalController.clear();
    _receiptImageUrl = null;

    setState(() {
      _imagePath = pickedFile.path;
    });

    await _parseReceipt();
  }

  // ==========================================================
  // UI
  // ==========================================================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,

      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              // HEADER
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),

                child: Row(
                  children: [
                    IconButton(
                      icon: const Icon(Icons.arrow_back, color: Colors.white),

                      onPressed: () {
                        Navigator.pop(context);
                      },
                    ),

                    const Spacer(),

                    const Text(
                      'Scan Receipt',

                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),

                    const Spacer(),

                    const SizedBox(width: 48),
                  ],
                ),
              ),

              // BODY
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),

                  child: GlassCard(
                    padding: const EdgeInsets.all(20),

                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,

                      children: [
                        // IMAGE
                        if (_imagePath != null)
                          ClipRRect(
                            borderRadius: BorderRadius.circular(12),

                            child: Image.file(
                              File(_imagePath!),

                              height: 240,
                              width: double.infinity,

                              fit: BoxFit.cover,
                            ),
                          ),

                        const SizedBox(height: 20),

                        // LOADING
                        if (_isParsing)
                          const Center(
                            child: CircularProgressIndicator(
                              color: AppColors.accent,
                            ),
                          )
                        else ...[
                          // MERCHANT
                          GlassInputField(
                            controller: _merchantController,

                            hintText: 'Merchant',

                            prefixIcon: Icons.store,
                          ),

                          const SizedBox(height: 12),

                          // CATEGORY
                          GlassInputField(
                            controller: _categoryController,

                            hintText: 'Category',

                            prefixIcon: Icons.category,
                          ),

                          const SizedBox(height: 12),

                          // DATE
                          GestureDetector(
                            onTap: _pickDate,

                            child: GlassInputField(
                              controller: _dateController,

                              hintText: 'Date',

                              prefixIcon: Icons.calendar_today,

                              readOnly: true,
                            ),
                          ),

                          const SizedBox(height: 12),

                          // TOTAL
                          GlassInputField(
                            controller: _totalController,

                            hintText: 'Total',

                            prefixIcon: Icons.monetization_on,

                            keyboardType: TextInputType.number,
                          ),

                          const SizedBox(height: 24),

                          // BUTTONS
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _pickImage,
                                  icon: const Icon(Icons.camera_alt),
                                  label: const Text('Camera'),
                                ),
                              ),

                              const SizedBox(width: 12),

                              Expanded(
                                child: ElevatedButton.icon(
                                  onPressed: _pickImageFromGallery,
                                  icon: const Icon(Icons.photo_library),
                                  label: const Text('Gallery'),
                                ),
                              ),
                            ],
                          ),

                          const SizedBox(height: 12),

                          SizedBox(
                            width: double.infinity,
                            child: PrimaryButton(
                              onPressed: _saveReceipt,

                              isLoading: _isSaving,

                              child: const Text(
                                'Save',

                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),

      // BOTTOM NAVIGATION
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 2,

        onTap: (int index) =>
            handleBottomNavTap(context, index: index, currentIndex: 2),
      ),
    );
  }

  // ==========================================================
  // DATE FORMATTER
  // ==========================================================
  String _formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }
}
