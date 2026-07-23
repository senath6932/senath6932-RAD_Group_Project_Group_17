import 'package:flutter/material.dart';

class ThemeController extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;

  ThemeMode get themeMode => _themeMode;

  bool get isDark => _themeMode == ThemeMode.dark;

  void setThemeMode(String value) {
    final ThemeMode nextMode = value == 'light' ? ThemeMode.light : ThemeMode.dark;
    if (_themeMode == nextMode) {
      return;
    }

    _themeMode = nextMode;
    notifyListeners();
  }

  static ThemeController of(BuildContext context) {
    final ThemeControllerScope? scope =
        context.dependOnInheritedWidgetOfExactType<ThemeControllerScope>();
    assert(scope != null, 'ThemeControllerScope was not found in the widget tree.');
    return scope!.controller;
  }
}

class ThemeControllerScope extends InheritedNotifier<ThemeController> {
  const ThemeControllerScope({
    super.key,
    required this.controller,
    required super.child,
  }) : super(notifier: controller);

  final ThemeController controller;
}
