import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/product.dart';

class StorageService {
  static const String _productsKey = 'local_products';

  Future<void> saveProducts(List<Product> products) async {
    final prefs = await SharedPreferences.getInstance();
    final String encodedData = json.encode(
      products.map((p) => p.toJson()).toList(),
    );
    await prefs.setString(_productsKey, encodedData);
  }

  Future<List<Product>> loadProducts() async {
    final prefs = await SharedPreferences.getInstance();
    final String? productsString = prefs.getString(_productsKey);

    if (productsString != null) {
      final List<dynamic> jsonList = json.decode(productsString);
      return jsonList.map((json) => Product.fromJson(json)).toList();
    }
    return [];
  }

  Future<void> clearProducts() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_productsKey);
  }
}
