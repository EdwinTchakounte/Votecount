import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:votecount/presentation/views/elction_stats_screen.dart';

import 'core/theme/color.dart';

// 🔐 Auth & Profil
import 'presentation/views/login_screen.dart';
import 'presentation/views/registry_screen.dart';
import 'presentation/views/complete_profile_screen.dart';

// 🗳️ Élections
import 'presentation/views/eligible_election_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 🔐 Initialisation Supabase
  await Supabase.initialize(
    url: 'https://rxjmtlkhbhurvuczbira.supabase.co',
    anonKey: 'sb_publishable_hWcCVd3NFTXZUdiSzu1Z_Q_5o8T1_RF',
  );
  runApp(
    const ProviderScope(
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VOTECOUNT',
      debugShowCheckedModeBanner: false,

      // 🎨 THÈME GLOBAL
      theme: ThemeData(
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          primary: AppColors.primary,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: Colors.white,
            minimumSize: const Size(double.infinity, 48),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(10),
            ),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          focusedBorder: const OutlineInputBorder(
            borderSide: BorderSide(color: AppColors.primary),
          ),
        ),
      ),

      // 🧭 ROUTE INITIALE
      initialRoute: '/login',

      // 🧭 ROUTES NOMMÉES
      routes: {
        // 🔐 AUTH
        '/login': (_) => const LoginScreen(),
        '/register': (_) => const RegisterScreen(),
        '/complete-profile': (_) => const CompleteProfileScreen(),

        // 🗳️ ÉLECTIONS
        '/eligible-elections': (_) =>
            const EligibleElectionsScreen(),

        '/election-stats': (_) =>
            const ElectionStatsScreen(),
      },
    );
  }
}
