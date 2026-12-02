import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/food_item.dart';

class StorageService {
  static const _key = 'pocket_pantry_inventory';

  Future<List<FoodItem>> loadProducts() async {
    final preferences = await SharedPreferences.getInstance();
    final saved = preferences.getString(_key);
    if (saved == null) return [];
    final records = jsonDecode(saved) as List<dynamic>;
    return records
        .map((record) => FoodItem.fromJson(record as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveProducts(List<FoodItem> products) async {
    final preferences = await SharedPreferences.getInstance();
    final encoded = jsonEncode(products.map((item) => item.toJson()).toList());
    final success = await preferences.setString(_key, encoded);
    if (!success) throw StateError('Could not save inventory.');
  }
}
