import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'utils/pantry_rules.dart';
import 'utils/presentation.dart';

void main() {
  // Rules come from my student ID 202300724 (see README and pantry_rules.dart).
  runApp(PocketPantryApp(rules: PantryRules.mine));
}

class PocketPantryApp extends StatelessWidget {
  final PantryRules rules;
  const PocketPantryApp({super.key, required this.rules});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PocketPantry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: sage),
        scaffoldBackgroundColor: background,
        appBarTheme: const AppBarTheme(
          backgroundColor: background,
          foregroundColor: darkGreen,
          centerTitle: false,
          elevation: 0,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            minimumSize: const Size(0, 50),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
          ),
        ),
      ),
      home: HomeScreen(rules: rules),
    );
  }
}
