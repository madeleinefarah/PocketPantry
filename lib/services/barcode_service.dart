import 'dart:async';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ProductNotFound implements Exception {
  const ProductNotFound();
}

class BarcodeService {
  Future<String> lookup(String barcode) async {
    final uri = Uri.https(
      'world.openfoodfacts.org',
      '/api/v2/product/$barcode.json',
      {'fields': 'product_name'},
    );

    final response = await http.get(
      uri,
      headers: {'User-Agent': 'PocketPantry/1.0 (USEK student project)'},
    ).timeout(const Duration(seconds: 12));

    if (response.statusCode == 404) throw const ProductNotFound();
    if (response.statusCode != 200) {
      throw StateError('Request failed');
    }

    final data = jsonDecode(response.body) as Map<String, dynamic>;
    final product = data['product'];
    final name = product is Map<String, dynamic> ? product['product_name'] : null;
    if (data['status'] == 0 || name is! String || name.trim().isEmpty) {
      throw const ProductNotFound();
    }
    return name.trim();
  }
}
