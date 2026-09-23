import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../models/user_profile.dart';
import '../models/expense_model.dart';
import '../services/auth_service.dart';
import '../services/expense_service.dart';
import '../services/profile_service.dart';
import '../services/theme_controller.dart';
import '../theme/app_colors.dart';
import '../widgets/glass_components.dart';
import '../widgets/glass_background.dart';
import '../widgets/spendly_bottom_nav_bar.dart';
import '../utils/app_navigation.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final ProfileService _profileService = ProfileService();
  final ExpenseService _expenseService = ExpenseService();
  late final Stream<UserProfile> _profileStream;
  late final Stream<List<ExpenseModel>> _expensesStream;
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _budgetController = TextEditingController();
  final TextEditingController _currencyController = TextEditingController();
  final TextEditingController _currentPasswordController = TextEditingController();
  final TextEditingController _newPasswordController = TextEditingController();
  final TextEditingController _confirmNewPasswordController = TextEditingController();

  bool _isSaving = false;
  bool _isUploadingPhoto = false;
  bool _isChangingPassword = false;
  String? _loadedProfileKey;
  bool _passwordsMatch = false;
  int _passwordStrength = 0;

  // Visibility toggles
  bool _obscureCurrent = true;
  bool _obscureNew = true;
  bool _obscureConfirm = true;

  final List<Map<String, String>> _currencies = [
    {'code': 'RS.', 'name': 'Rupee', 'flag': '🇱🇰'},
    {'code': 'USD', 'name': 'US Dollar', 'flag': '🇺🇸'},
    {'code': 'EUR', 'name': 'Euro', 'flag': '🇪🇺'},
    {'code': 'GBP', 'name': 'British Pound', 'flag': '🇬🇧'},
    {'code': 'JPY', 'name': 'Japanese Yen', 'flag': '🇯🇵'},
    {'code': 'CAD', 'name': 'Canadian Dollar', 'flag': '🇨🇦'},
    {'code': 'AUD', 'name': 'Australian Dollar', 'flag': '🇦🇺'},
    {'code': 'INR', 'name': 'Indian Rupee', 'flag': '🇮🇳'},
  ];

  @override
  void initState() {
    super.initState();
    _profileStream = _profileService.watchProfile().asBroadcastStream();
    _expensesStream = _expenseService.watchExpenses().asBroadcastStream();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _budgetController.dispose();
    _currencyController.dispose();
    _currentPasswordController.dispose();
    _newPasswordController.dispose();
    _confirmNewPasswordController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_isSaving) return;
    final double? monthlyBudget = double.tryParse(_budgetController.text.trim().replaceAll(',', '.'));
    if (_nameController.text.trim().isEmpty) {
      _showSnackBar('Enter your name.');
      return;
    }
    if (monthlyBudget == null || monthlyBudget <= 0) {
      _showSnackBar('Enter a valid monthly budget.');
      return;
    }
    setState(() => _isSaving = true);
    try {
      await _profileService.updateProfile(
        displayName: _nameController.text,
        monthlyBudget: monthlyBudget,
        currency: _currencyController.text,
      );
      if (mounted) _showSnackBar('Profile updated.');
    } catch (error) {
      if (mounted) _showSnackBar('Unable to update profile: $error');
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  Future<void> _showPhotoOptions(UserProfile profile) async {
    await showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => GlassCard(
        margin: const EdgeInsets.all(16),
        padding: const EdgeInsets.symmetric(vertical: 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.photo_camera, color: AppColors.accent),
              title: const Text('Take Photo', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadProfilePhoto(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library, color: AppColors.accent),
              title: const Text('Choose from Gallery', style: TextStyle(color: Colors.white)),
              onTap: () {
                Navigator.pop(context);
                _pickAndUploadProfilePhoto(ImageSource.gallery);
              },
            ),
            if (profile.photoUrl.isNotEmpty)
              ListTile(
                leading: const Icon(Icons.person_remove, color: AppColors.accent),
                title: const Text('Use Initials', style: TextStyle(color: Colors.white)),
                onTap: () {
                  Navigator.pop(context);
                  _removeProfilePhoto();
                },
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _pickAndUploadProfilePhoto(ImageSource source) async {
    if (_isUploadingPhoto) return;
    final picker = ImagePicker();
    final pickedFile = await picker.pickImage(source: source, imageQuality: 82, maxWidth: 900);
    if (pickedFile == null) return;
    setState(() => _isUploadingPhoto = true);
    try {
      await _profileService.uploadProfilePicture(File(pickedFile.path));
      if (mounted) _showSnackBar('Profile picture updated.');
    } catch (e) {
      if (mounted) _showSnackBar('Upload failed: $e');
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  Future<void> _removeProfilePhoto() async {
    if (_isUploadingPhoto) return;
    setState(() => _isUploadingPhoto = true);
    try {
      await _profileService.removeProfilePicture();
      if (mounted) _showSnackBar('Using initials avatar.');
    } catch (e) {
      if (mounted) _showSnackBar('Failed to remove: $e');
    } finally {
      if (mounted) setState(() => _isUploadingPhoto = false);
    }
  }

  void _checkPasswordStrength(String password) {
    int score = 0;
    if (password.length >= 6) score++;
    if (password.contains(RegExp(r'[A-Z]'))) score++;
    if (password.contains(RegExp(r'[0-9]'))) score++;
    if (password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) score++;
    setState(() => _passwordStrength = score);
  }

  void _checkPasswordMatch() {
    setState(() {
      _passwordsMatch = _newPasswordController.text == _confirmNewPasswordController.text &&
          _newPasswordController.text.isNotEmpty;
    });
  }

  Future<void> _changePassword() async {
    if (_isChangingPassword) return;
    final current = _currentPasswordController.text;
    final newPass = _newPasswordController.text;
    final confirm = _confirmNewPasswordController.text;
    if (current.isEmpty || newPass.isEmpty) {
      _showSnackBar('Enter current and new password.');
      return;
    }
    if (newPass.length < 6) {
      _showSnackBar('Password must be at least 6 characters.');
      return;
    }
    if (newPass != confirm) {
      _showSnackBar('Passwords do not match.');
      return;
    }
    setState(() => _isChangingPassword = true);
    try {
      await _profileService.changePassword(currentPassword: current, newPassword: newPass);
      _currentPasswordController.clear();
      _newPasswordController.clear();
      _confirmNewPasswordController.clear();
      _passwordsMatch = false;
      _passwordStrength = 0;
      if (mounted) _showSnackBar('Password updated.');
    } on FirebaseAuthException catch (e) {
      if (mounted) _showSnackBar(e.message ?? 'Update failed.');
    } catch (e) {
      if (mounted) _showSnackBar('Error: $e');
    } finally {
      if (mounted) setState(() => _isChangingPassword = false);
    }
  }

  Future<void> _setThemeMode(bool useDarkMode) async {
    final mode = useDarkMode ? 'dark' : 'light';
    ThemeController.of(context).setThemeMode(mode);
    try {
      await _profileService.updateThemeMode(mode);
    } catch (e) {
      if (mounted) _showSnackBar('Theme save failed: $e');
    }
  }

  Future<void> _logout() async {
    await AuthService().logout();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (_) => const LoginPage()), (route) => false);
  }

  void _syncControllers(UserProfile profile) {
    final key = '${profile.uid}|${profile.displayName}|${profile.monthlyBudget}|${profile.currency}';
    if (_loadedProfileKey == key || _isSaving) return;
    _loadedProfileKey = key;
    _nameController.text = profile.friendlyName;
    _budgetController.text = profile.monthlyBudget.toStringAsFixed(2);
    _currencyController.text = profile.currency;
  }

  void _showSnackBar(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.redAccent));
  }

  Widget _buildPasswordStrengthBar() {
    List<Color> colors = [const Color(0xFFE57373), const Color(0xFFFFB74D), const Color(0xFF66BB6A), const Color(0xFF66BB6A)];
    return Row(
      children: List.generate(4, (index) {
        return Expanded(
          child: Container(
            margin: const EdgeInsets.symmetric(horizontal: 2),
            height: 4,
            decoration: BoxDecoration(
              color: index < _passwordStrength ? colors[index] : Colors.white24,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        );
      }),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bool isDarkMode = ThemeController.of(context).isDark;
    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBody: true,
      body: GlassBackground(
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Profile', style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: Colors.white)),
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: StreamBuilder<UserProfile>(
                    stream: _profileStream,
                    builder: (context, profileSnap) {
                      if (profileSnap.hasError) {
                        return Center(child: Text('Error: ${profileSnap.error}', style: const TextStyle(color: Colors.white)));
                      }
                      if (!profileSnap.hasData) {
                        return const Center(child: CircularProgressIndicator(color: AppColors.accent));
                      }
                      final profile = profileSnap.data!;
                      _syncControllers(profile);

                      return Column(
                        children: [
                          // Avatar
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              children: [
                                GestureDetector(
                                  onTap: () => _showPhotoOptions(profile),
                                  child: Stack(
                                    children: [
                                      CircleAvatar(
                                        radius: 48,
                                        backgroundColor: AppColors.accent,
                                        backgroundImage: profile.photoUrl.isNotEmpty ? NetworkImage(profile.photoUrl) : null,
                                        child: profile.photoUrl.isEmpty
                                            ? Text(_getInitials(profile.friendlyName), style: const TextStyle(fontSize: 32, color: Colors.white))
                                            : null,
                                      ),
                                      if (_isUploadingPhoto)
                                        const Positioned.fill(
                                          child: Center(child: CircularProgressIndicator(color: Colors.white)),
                                        ),
                                      Positioned(
                                        bottom: 0,
                                        right: 0,
                                        child: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: AppColors.accentStrong,
                                            shape: BoxShape.circle,
                                            border: Border.all(color: Colors.white, width: 2),
                                          ),
                                          child: const Icon(Icons.camera_alt, size: 16, color: Colors.white),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(profile.friendlyName, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                                const SizedBox(height: 4),
                                Text(profile.email, style: const TextStyle(color: Colors.white70)),
                                const SizedBox(height: 12),
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFF4CAF50).withOpacity(0.15),
                                    borderRadius: BorderRadius.circular(20),
                                    border: Border.all(color: const Color(0xFF4CAF50).withOpacity(0.3)),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(width: 6, height: 6, decoration: const BoxDecoration(color: Color(0xFF81C784), shape: BoxShape.circle)),
                                      const SizedBox(width: 6),
                                      const Text('Active', style: TextStyle(color: Color(0xFF81C784), fontSize: 12)),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Account details
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Account Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                const SizedBox(height: 16),
                                GlassInputField(
                                  controller: _nameController,
                                  hintText: 'Name',
                                  prefixIcon: Icons.person,
                                ),
                                const SizedBox(height: 12),
                                Row(
                                  children: [
                                    const Icon(Icons.monetization_on, color: Colors.white70, size: 20),
                                    const SizedBox(width: 12),
                                    Expanded(
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.08),
                                          borderRadius: BorderRadius.circular(10),
                                          border: Border.all(color: Colors.white24),
                                        ),
                                        child: DropdownButtonHideUnderline(
                                          child: DropdownButton<String>(
                                            value: _currencyController.text.isEmpty ? 'RS.' : _currencyController.text,
                                            dropdownColor: AppColors.deepTeal,
                                            icon: const Icon(Icons.arrow_drop_down, color: Colors.white70),
                                            style: const TextStyle(color: Colors.white),
                                            isExpanded: true,
                                            onChanged: (newValue) {
                                              setState(() {
                                                _currencyController.text = newValue!;
                                              });
                                            },
                                            items: _currencies.map((currency) {
                                              return DropdownMenuItem<String>(
                                                value: currency['code'],
                                                child: Row(
                                                  children: [
                                                    Text(currency['flag']!, style: const TextStyle(fontSize: 18)),
                                                    const SizedBox(width: 8),
                                                    Text('${currency['code']} - ${currency['name']}'),
                                                  ],
                                                ),
                                              );
                                            }).toList(),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 12),
                                GlassInputField(
                                  controller: _budgetController,
                                  hintText: 'Monthly Budget',
                                  prefixIcon: Icons.account_balance_wallet,
                                  keyboardType: TextInputType.number,
                                ),
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  onPressed: _saveProfile,
                                  isLoading: _isSaving,
                                  child: const Text('Save Changes', style: TextStyle(fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Spending stats
                          StreamBuilder<List<ExpenseModel>>(
                            stream: _expensesStream,
                            builder: (context, snap) {
                              final expenses = snap.data ?? [];
                              final totalReceipts = expenses.length;
                              final now = DateTime.now();
                              final monthTotal = expenses.where((e) => e.date.year == now.year && e.date.month == now.month).fold(0.0, (s, e) => s + e.amount);
                              final allTimeTotal = expenses.fold(0.0, (s, e) => s + e.amount);
                              return GlassCard(
                                padding: const EdgeInsets.all(20),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text('Spending Stats', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.white)),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(child: _StatTile(label: 'Receipts', value: '$totalReceipts')),
                                        const SizedBox(width: 12),
                                        Expanded(child: _StatTile(label: 'This Month', value: '${profile.currency}$monthTotal')),
                                        const SizedBox(width: 12),
                                        Expanded(child: _StatTile(label: 'All Time', value: '${profile.currency}$allTimeTotal')),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                          const SizedBox(height: 20),
                          // Theme toggle
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Row(
                              children: [
                                const Icon(Icons.dark_mode, color: AppColors.accent),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text('Dark Mode', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                                      Text(isDarkMode ? 'Using dark theme' : 'Using light theme', style: const TextStyle(color: Colors.white70, fontSize: 12)),
                                    ],
                                  ),
                                ),
                                Switch(
                                  value: isDarkMode,
                                  activeColor: AppColors.accent,
                                  onChanged: _setThemeMode,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Change Password
                          GlassCard(
                            padding: const EdgeInsets.all(20),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text('Change Password', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Colors.white)),
                                const SizedBox(height: 12),
                                // Current password with eye toggle
                                GlassInputField(
                                  controller: _currentPasswordController,
                                  hintText: 'Current password',
                                  prefixIcon: Icons.lock,
                                  obscureText: _obscureCurrent,
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscureCurrent ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                    onPressed: () => setState(() => _obscureCurrent = !_obscureCurrent),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                // New password with eye toggle + strength bar
                                GlassInputField(
                                  controller: _newPasswordController,
                                  hintText: 'New password (min 6 chars)',
                                  prefixIcon: Icons.lock_outline,
                                  obscureText: _obscureNew,
                                  suffixIcon: IconButton(
                                    icon: Icon(_obscureNew ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                                  ),
                                  onChanged: (value) {
                                    _checkPasswordStrength(value);
                                    _checkPasswordMatch();
                                  },
                                ),
                                const SizedBox(height: 6),
                                _buildPasswordStrengthBar(),
                                const SizedBox(height: 8),
                                // Confirm password with eye toggle and match check
                                TextField(
                                  controller: _confirmNewPasswordController,
                                  obscureText: _obscureConfirm,
                                  onChanged: (value) {
                                    _checkPasswordMatch();
                                  },
                                  style: const TextStyle(color: Colors.white),
                                  decoration: InputDecoration(
                                    hintText: 'Confirm new password',
                                    hintStyle: const TextStyle(color: Color(0x73FFFFFF)),
                                    prefixIcon: const Icon(Icons.lock_outline, color: Colors.white70),
                                    suffixIcon: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        if (_passwordsMatch)
                                          const Icon(Icons.check_circle, color: Color(0xFF4CAF50)),
                                        IconButton(
                                          icon: Icon(_obscureConfirm ? Icons.visibility_off : Icons.visibility, color: Colors.white70),
                                          onPressed: () => setState(() => _obscureConfirm = !_obscureConfirm),
                                        ),
                                      ],
                                    ),
                                    filled: true,
                                    fillColor: Colors.white.withOpacity(0.08),
                                    border: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: _passwordsMatch ? const Color(0xFF4CAF50).withOpacity(0.6) : Colors.white24,
                                      ),
                                    ),
                                    enabledBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: BorderSide(
                                        color: _passwordsMatch ? const Color(0xFF4CAF50).withOpacity(0.6) : Colors.white24,
                                      ),
                                    ),
                                    focusedBorder: OutlineInputBorder(
                                      borderRadius: BorderRadius.circular(10),
                                      borderSide: const BorderSide(color: AppColors.accent, width: 1.5),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                PrimaryButton(
                                  onPressed: _changePassword,
                                  isLoading: _isChangingPassword,
                                  child: const Text('Update Password', style: TextStyle(fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Delete Account card (outlined danger button + warning)
                          Container(
                            decoration: BoxDecoration(
                              color: const Color(0xFFE57373).withOpacity(0.06),
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(color: const Color(0xFFE57373).withOpacity(0.35)),
                            ),
                            child: GlassCard(
                              padding: const EdgeInsets.all(20),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  const Text('Delete Account', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: Color(0xFFFF6B6B))),
                                  const SizedBox(height: 12),
                                  // Warning box
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFF6B6B).withOpacity(0.1),
                                      borderRadius: BorderRadius.circular(8),
                                      border: Border.all(color: const Color(0xFFFF6B6B).withOpacity(0.3)),
                                    ),
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: const [
                                        Text('⚠️ You will lose:', style: TextStyle(color: Color(0xFFFF6B6B), fontWeight: FontWeight.w600, fontSize: 13)),
                                        SizedBox(height: 6),
                                        Text('• All transaction history', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        Text('• Your profile data and preferences', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        Text('• Uploaded receipt images', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                        Text('• Account access permanently', style: TextStyle(color: Colors.white70, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  OutlinedButton(
                                    onPressed: () => _showDeleteConfirmation(),
                                    style: OutlinedButton.styleFrom(
                                      side: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
                                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                                      minimumSize: const Size(double.infinity, 45),
                                    ),
                                    child: const Text('Delete Forever', style: TextStyle(color: Color(0xFFFF6B6B))),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 20),
                          // Logout button
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton(
                              onPressed: _logout,
                              style: OutlinedButton.styleFrom(
                                side: const BorderSide(color: Colors.white38, width: 1.5),
                                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                                padding: const EdgeInsets.symmetric(vertical: 12),
                              ),
                              child: const Text('Logout', style: TextStyle(color: Colors.white70, fontSize: 16)),
                            ),
                          ),
                          const SizedBox(height: 120),
                        ],
                      );
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: SpendlyBottomNavBar(
        selectedIndex: 4,
        onTap: (int index) => handleBottomNavTap(
          context,
          index: index,
          currentIndex: 4,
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

  void _showDeleteConfirmation() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Account', style: TextStyle(color: Colors.white)),
        content: const Text('This action is permanent. All your data will be lost forever.', style: TextStyle(color: Colors.white70)),
        backgroundColor: AppColors.deepTeal,
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancel', style: TextStyle(color: Colors.white70))),
          TextButton(
            onPressed: () async {
              Navigator.pop(context);
              _showSnackBar('Account deletion feature coming soon');
            },
            child: const Text('Delete', style: TextStyle(color: Color(0xFFFF6B6B))),
          ),
        ],
      ),
    );
  }
}

class _StatTile extends StatelessWidget {
  final String label;
  final String value;
  const _StatTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.05),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}
