import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:pocket_pantry/main.dart';
import 'package:pocket_pantry/screens/food_form_screen.dart';
import 'package:pocket_pantry/utils/pantry_rules.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Empty pantry displays correct information',
      (WidgetTester tester) async {
    final rules = PantryRules.mine;

    await tester.pumpWidget(PocketPantryApp(rules: rules));
    await tester.pumpAndSettle();

    expect(find.text('PocketPantry (0)'), findsOneWidget);
    expect(find.text('Your pantry is empty.'), findsOneWidget);
    expect(find.text('Sorted by expiration date'), findsOneWidget);
  });

  testWidgets('Add food button opens the food form',
      (WidgetTester tester) async {
    final rules = PantryRules.mine;

    await tester.pumpWidget(PocketPantryApp(rules: rules));
    await tester.pumpAndSettle();

    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();

    expect(find.byType(FoodFormScreen), findsOneWidget);
  });
}