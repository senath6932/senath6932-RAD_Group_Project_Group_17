import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'firebase_options.dart';
import 'screens/loading_page.dart';
import 'services/profile_service.dart';
import 'services/theme_controller.dart';
import 'theme/app_colors.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase Initialization
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Supabase Initialization
  await Supabase.initialize(
    url: 'https://ryxpywguzalnyvybmpps.supabase.co',
    anonKey: 'sb_publishable_5eEFeu8ezEFSH5izNcyTdA_v-z0LI48',
  );

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final ThemeController _themeController = ThemeController();

  @override
  void initState() {
    super.initState();

    FirebaseAuth.instance.authStateChanges().listen((user) async {
      if (user == null) {
        _themeController.setThemeMode('dark');
        return;
      }

      try {
        final profile = await ProfileService().getOrCreateProfile();

        _themeController.setThemeMode(profile.themeMode);
      } catch (_) {
        _themeController.setThemeMode('dark');
      }
    });
  }

  @override
  void dispose() {
    _themeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ThemeControllerScope(
      controller: _themeController,
      child: AnimatedBuilder(
        animation: _themeController,
        builder: (context, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'Spendly',

            themeMode: _themeController.themeMode,

            theme: ThemeData(
              brightness: Brightness.light,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accentSoft,
                brightness: Brightness.light,
              ),
              useMaterial3: true,
            ),

            darkTheme: ThemeData(
              brightness: Brightness.dark,
              colorScheme: ColorScheme.fromSeed(
                seedColor: AppColors.accentSoft,
                brightness: Brightness.dark,
              ),
              useMaterial3: true,
            ),

            home: const LoadingPage(),
          );
        },
      ),
    );
  }
}
