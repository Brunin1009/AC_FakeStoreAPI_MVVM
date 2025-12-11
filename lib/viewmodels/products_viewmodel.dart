import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/storage_service.dart';

class ProductsViewModel extends ChangeNotifier {
  final ApiService _apiService = ApiService();
  final StorageService _storageService = StorageService();

  List<Product> _products = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Product> get products => _products;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  ProductsViewModel() {
    _loadData();
  }

  Future<void> _loadData() async {
    _setLoading(true);
    try {
      // 1. Try to load from Local Storage
      List<Product> localProducts = await _storageService.loadProducts();

      if (localProducts.isNotEmpty) {
        _products = localProducts;
      } else {
        // 2. If empty, fetch from API
        List<Product> apiProducts = await _apiService.fetchProducts();
        _products = apiProducts;
        // 3. Save to Local Storage for future use
        await _storageService.saveProducts(_products);
      }
    } catch (e) {
      _errorMessage = 'Failed to load data: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> refreshData() async {
    _setLoading(true);
    try {
      // Force fetch from API and overwrite local storage
      List<Product> apiProducts = await _apiService.fetchProducts();
      _products = apiProducts;
      await _storageService.saveProducts(_products);
    } catch (e) {
      _errorMessage = 'Failed to refresh data: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addProduct(Product product) async {
    _products.add(product);
    await _storageService.saveProducts(_products);
    notifyListeners();
  }

  Future<void> updateProduct(Product updatedProduct) async {
    final index = _products.indexWhere((p) => p.id == updatedProduct.id);
    if (index != -1) {
      _products[index] = updatedProduct;
      await _storageService.saveProducts(_products);
      notifyListeners();
    }
  }

  Future<void> deleteProduct(int id) async {
    _products.removeWhere((p) => p.id == id);
    await _storageService.saveProducts(_products);
    notifyListeners();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
