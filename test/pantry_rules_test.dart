import 'package:flutter_test/flutter_test.dart';
import 'package:pocket_pantry/models/food_item.dart';
import 'package:pocket_pantry/utils/inventory_sort.dart';
import 'package:pocket_pantry/utils/pantry_rules.dart';

void main() {
  // My rules for student ID 202300724.
  final rules = PantryRules.mine;
  const threshold = 6;
  final today = DateTime(2026, 12, 2);

  FoodItem item(String name, int days) => FoodItem(
        id: '$name$days',
        name: name,
        expiry: today.add(Duration(days: days)),
        extraValue: '1 pcs',
      );

  List<String> names(List<FoodItem> items) =>
      items.map((item) => item.name).toList();

  group('rules from my student ID 202300724', () {
    test('A: last digit 4 gives a Soon threshold of 6 days', () {
      expect(rules.soonThreshold, threshold);
    });
    test('B: second-to-last digit 2 is even, so sort by expiry date', () {
      expect(rules.sortByExpiry, isTrue);
    });
    test('C: digit sum 20, remainder 2, so Quantity and unit', () {
      expect(rules.extraField, ExtraField.quantityAndUnit);
    });
  });

  group('status rule (threshold 6)', () {
    test('-1 day is Expired', () {
      expect(expiryStatus(-1, threshold), ExpiryStatus.expired);
    });
    test('0 days (today) is Soon', () {
      expect(expiryStatus(0, threshold), ExpiryStatus.soon);
    });
    test('6 days (the threshold) is Soon', () {
      expect(expiryStatus(6, threshold), ExpiryStatus.soon);
    });
    test('7 days (threshold + 1) is OK', () {
      expect(expiryStatus(7, threshold), ExpiryStatus.ok);
    });
    test('daysLeft counts calendar days, ignoring the time of day', () {
      expect(daysLeft(DateTime(2026, 12, 2, 1), DateTime(2026, 12, 2, 23)), 0);
      expect(daysLeft(DateTime(2026, 12, 1, 23), DateTime(2026, 12, 2, 1)), -1);
      expect(daysLeft(DateTime(2026, 12, 8), DateTime(2026, 12, 2, 20)), 6);
    });
  });

  group('sort rule (by expiry date)', () {
    test('fewest days left first', () {
      final items = [item('Bread', 8), item('Milk', -1), item('Yogurt', 2)];
      sortInventory(items, rules);
      expect(names(items), ['Milk', 'Yogurt', 'Bread']);
    });
    test('tie-break: same days left in A-Z name order', () {
      final items = [item('Yogurt', 2), item('apple', 2), item('Bread', 2)];
      sortInventory(items, rules);
      expect(names(items), ['apple', 'Bread', 'Yogurt']);
    });
  });

  test('days text: today, in N days, N days ago', () {
    expect(remainingDaysText(0), 'today');
    expect(remainingDaysText(1), 'in 1 day');
    expect(remainingDaysText(3), 'in 3 days');
    expect(remainingDaysText(-2), '2 days ago');
  });

  test('item JSON round trip keeps all fields', () {
    final original = item('Milk', 2);
    final restored = FoodItem.fromJson(original.toJson());
    expect(restored.toJson(), original.toJson());
  });
}
