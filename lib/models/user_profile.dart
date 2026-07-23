class UserProfile {
  static const String defaultCurrency = 'RS.';
  static const double defaultMonthlyBudget = 5000;
  static const String defaultThemeMode = 'dark';

  const UserProfile({
    required this.uid,
    required this.displayName,
    required this.email,
    required this.monthlyBudget,
    required this.currency,
    required this.photoUrl,
    required this.themeMode,
    required this.createdAt,
    required this.updatedAt,
  });

  final String uid;
  final String displayName;
  final String email;
  final double monthlyBudget;
  final String currency;
  final String photoUrl;
  final String themeMode;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get friendlyName {
    if (displayName.trim().isNotEmpty) {
      return displayName.trim();
    }
    if (email.contains('@')) {
      return email.split('@').first;
    }
    return 'Spendly User';
  }

  Map<String, dynamic> toMap() {
    return {
      'displayName': displayName,
      'email': email,
      'monthlyBudget': monthlyBudget,
      'currency': currency,
      'photoUrl': photoUrl,
      'themeMode': themeMode,
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? displayName,
    String? email,
    double? monthlyBudget,
    String? currency,
    String? photoUrl,
    String? themeMode,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      monthlyBudget: monthlyBudget ?? this.monthlyBudget,
      currency: currency ?? this.currency,
      photoUrl: photoUrl ?? this.photoUrl,
      themeMode: themeMode ?? this.themeMode,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  factory UserProfile.fromMap({
    required String uid,
    required Map<String, dynamic> map,
    required String fallbackEmail,
  }) {
    final DateTime now = DateTime.now();

    return UserProfile(
      uid: uid,
      displayName: (map['displayName'] ?? '').toString(),
      email: (map['email'] ?? fallbackEmail).toString(),
      monthlyBudget: _parseDouble(
        map['monthlyBudget'],
        defaultMonthlyBudget,
      ),
      currency: (map['currency'] ?? defaultCurrency).toString(),
      photoUrl: (map['photoUrl'] ?? '').toString(),
      themeMode: _parseThemeMode(map['themeMode']),
      createdAt: _parseDate(map['createdAt']) ?? now,
      updatedAt: _parseDate(map['updatedAt']) ?? now,
    );
  }

  static UserProfile defaults({
    required String uid,
    required String email,
    String displayName = '',
  }) {
    final DateTime now = DateTime.now();

    return UserProfile(
      uid: uid,
      displayName: displayName,
      email: email,
      monthlyBudget: defaultMonthlyBudget,
      currency: defaultCurrency,
      photoUrl: '',
      themeMode: defaultThemeMode,
      createdAt: now,
      updatedAt: now,
    );
  }

  static String _parseThemeMode(dynamic value) {
    final String rawValue = (value ?? defaultThemeMode).toString();
    if (rawValue == 'light' || rawValue == 'dark') {
      return rawValue;
    }
    return defaultThemeMode;
  }

  static DateTime? _parseDate(dynamic value) {
    if (value == null) {
      return null;
    }
    return DateTime.tryParse(value.toString());
  }

  static double _parseDouble(dynamic value, double fallback) {
    if (value is num) {
      return value.toDouble();
    }
    return double.tryParse(value.toString()) ?? fallback;
  }
}
