import 'package:client_pilot/pages/landing_page.dart';
import 'package:client_pilot/theme/app_colors.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Client Pilot',
      debugShowCheckedModeBanner: false,

      // Every color here comes from AppColors so there's one place to change
      // the look. The raw hex values live in lib/theme/app_colors.dart
      theme: ThemeData(
        useMaterial3: true,

        // Switched from dark to light. Every CRM my customers already use
        // (Jobber, Housecall Pro, Quickbooks) is light mode — dark reads more
        // like a developer tool than business software
        brightness: Brightness.light,

        scaffoldBackgroundColor: AppColors.background,

        colorScheme: const ColorScheme.light(
          primary:   AppColors.primary,    // navy blue — buttons, tabs, focused inputs
          secondary: AppColors.secondary,  // muted teal, used rarely
          surface:   AppColors.card,       // white cards
          error:     AppColors.danger,
          onPrimary: AppColors.onPrimary,  // white text on the navy buttons
          onSurface: AppColors.text,       // near-black text on white cards
        ),

        cardColor: AppColors.card,

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.card,
          foregroundColor: AppColors.text,
          elevation: 0,
          // Material 3 tints surfaces with the primary color by default, which
          // would give the white AppBar a faint blue wash. This kills that
          surfaceTintColor: Colors.transparent,
        ),

        bottomNavigationBarTheme: const BottomNavigationBarThemeData(
          backgroundColor: AppColors.card,
          selectedItemColor: AppColors.primary,  // navy marks the active tab
          unselectedItemColor: AppColors.muted,  // slate gray for the rest
          type: BottomNavigationBarType.fixed,
          elevation: 8,  // slight lift so the nav separates from the page content
        ),

        textTheme: const TextTheme(
          bodyMedium: TextStyle(color: AppColors.text),   // main text, near-black
          bodySmall:  TextStyle(color: AppColors.muted),  // secondary text, gray
        ),

        inputDecorationTheme: const InputDecorationTheme(
          labelStyle: TextStyle(color: AppColors.muted),
          enabledBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.border),  // hairline when idle
          ),
          focusedBorder: UnderlineInputBorder(
            borderSide: BorderSide(color: AppColors.primary), // navy when tapped into
          ),
        ),

        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
            foregroundColor: AppColors.onPrimary,
            minimumSize: const Size(double.infinity, 50),
            // Flat, no drop shadow — corporate UI tends to avoid shadows on buttons
            elevation: 0,
            shape: RoundedRectangleBorder(
              // 6 instead of 12. Sharper corners read more serious; heavily
              // rounded buttons feel consumer-app friendly
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),

        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: AppColors.primary,
            side: const BorderSide(color: AppColors.primary),
            minimumSize: const Size(double.infinity, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(6),
            ),
          ),
        ),
      ),
      home: const LandingPage(),
      // later add routes: { '/login': ..., '/signup': ... }
    );
  }
}
