import '../models/food_item.dart';
import 'pantry_rules.dart';

/// Sorts the inventory in place with the required secondary comparison.
void sortInventory(List<FoodItem> items, PantryRules rules) {
  items.sort((first, second) {
    final expiryComparison = DateTime.utc(
      first.expiry.year, first.expiry.month, first.expiry.day,
    ).compareTo(DateTime.utc(
      second.expiry.year, second.expiry.month, second.expiry.day,
    ));
    final nameComparison =
        first.name.toLowerCase().compareTo(second.name.toLowerCase());
    if (rules.sortByExpiry) {
      return expiryComparison != 0 ? expiryComparison : nameComparison;
    }
    return nameComparison != 0 ? nameComparison : expiryComparison;
  });
}
