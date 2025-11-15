import 'package:flutter/foundation.dart';
import '../../../../core/errors/failures.dart';
import '../../data/models/product_model.dart';
import '../../data/repositories/product_repository.dart';

enum ProductStatus { initial, loading, success, error }

class ProductProvider with ChangeNotifier {
  final ProductRepository repository;

  ProductProvider({required this.repository});

  // State for list
  ProductStatus _status = ProductStatus.initial;
  List<ProductModel> _products = [];
  List<ProductModel> _filteredProducts = [];
  String _searchQuery = '';
  String? _errorMessage;

  // State for single product details
  ProductStatus _detailsStatus = ProductStatus.initial;
  ProductModel? _selectedProduct;
  String? _detailsErrorMessage;

  // Getters
  ProductStatus get status => _status;
  List<ProductModel> get products => _filteredProducts;
  String get searchQuery => _searchQuery;
  String? get errorMessage => _errorMessage;
  bool get hasProducts => _filteredProducts.isNotEmpty;

  // Details Getters
  ProductStatus get detailsStatus => _detailsStatus;
  ProductModel? get selectedProduct => _selectedProduct;
  String? get detailsErrorMessage => _detailsErrorMessage;

  // Fetch all products
  Future<void> fetchProducts() async {
    _status = ProductStatus.loading;
    _errorMessage = null;
    notifyListeners();

    try {
      _products = await repository.getAllProducts();
      _filteredProducts = _products;
      _status = ProductStatus.success;
    } on Failure catch (e) {
      _status = ProductStatus.error;
      _errorMessage = e.message;
    } catch (e) {
      _status = ProductStatus.error;
      _errorMessage = 'An unexpected error occurred';
    }

    notifyListeners();
  }

  // Fetch product by ID
  Future<void> fetchProductById(int id) async {
    _detailsStatus = ProductStatus.loading;
    _detailsErrorMessage = null;
    _selectedProduct = null;
    notifyListeners();

    try {
      _selectedProduct = await repository.getProductById(id);
      _detailsStatus = ProductStatus.success;
    } on Failure catch (e) {
      _detailsStatus = ProductStatus.error;
      _detailsErrorMessage = e.message;
    } catch (e) {
      _detailsStatus = ProductStatus.error;
      _detailsErrorMessage = 'An unexpected error occurred';
    }

    notifyListeners();
  }

  // Search products
  void searchProducts(String query) {
    _searchQuery = query;
    _filteredProducts = repository.searchProducts(_products, query);
    notifyListeners();
  }

  // Clear search
  void clearSearch() {
    _searchQuery = '';
    _filteredProducts = _products;
    notifyListeners();
  }

  // Retry loading list
  Future<void> retry() async {
    await fetchProducts();
  }

  // Retry loading details
  Future<void> retryDetails(int id) async {
    await fetchProductById(id);
  }

  // Clear selected product
  void clearSelectedProduct() {
    _selectedProduct = null;
    _detailsStatus = ProductStatus.initial;
    _detailsErrorMessage = null;
  }
}
