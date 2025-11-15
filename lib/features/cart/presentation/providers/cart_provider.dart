import 'package:flutter/foundation.dart';
import 'package:mini_ecommers/features/cart/data/repositories/cart_item_model.dart';
import '../../../../core/errors/failures.dart';
import '../../../products/data/models/product_model.dart';
import '../../data/models/cart_item_model.dart';

class CartProvider with ChangeNotifier {
  final CartRepository repository;

  CartProvider({required this.repository}) {
    loadCart();
  }

  // State
  List<CartItemModel> _items = [];
  bool _isLoading = false;
  String? _errorMessage;

  // Getters
  List<CartItemModel> get items => _items;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  int get itemCount => _items.length;
  int get totalItems => _items.fold(0, (sum, item) => sum + item.quantity);
  double get totalPrice => repository.calculateTotal(_items);
  bool get hasItems => _items.isNotEmpty;

  // Load cart from storage
  Future<void> loadCart() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _items = await repository.getCartItems();
    } on Failure catch (e) {
      _errorMessage = e.message;
    } catch (e) {
      _errorMessage = 'Failed to load cart';
    }

    _isLoading = false;
    notifyListeners();
  }

  // Add product to cart
  Future<void> addProduct(ProductModel product) async {
    try {
      _items = repository.addProductToCart(_items, product);
      await repository.saveCartItems(_items);
      notifyListeners();
    } on Failure catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  // Remove product from cart
  Future<void> removeProduct(int productId) async {
    try {
      _items = repository.removeProductFromCart(_items, productId);
      await repository.saveCartItems(_items);
      notifyListeners();
    } on Failure catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  // Update quantity
  Future<void> updateQuantity(int productId, int newQuantity) async {
    try {
      _items = repository.updateQuantity(_items, productId, newQuantity);
      await repository.saveCartItems(_items);
      notifyListeners();
    } on Failure catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  // Increment quantity
  Future<void> incrementQuantity(int productId) async {
    final item = _items.firstWhere((item) => item.product.id == productId);
    await updateQuantity(productId, item.quantity + 1);
  }

  // Decrement quantity
  Future<void> decrementQuantity(int productId) async {
    final item = _items.firstWhere((item) => item.product.id == productId);
    await updateQuantity(productId, item.quantity - 1);
  }

  // Clear cart
  Future<void> clearCart() async {
    try {
      await repository.clearCart();
      _items = [];
      notifyListeners();
    } on Failure catch (e) {
      _errorMessage = e.message;
      notifyListeners();
    }
  }

  // Check if product is in cart
  bool isInCart(int productId) {
    return _items.any((item) => item.product.id == productId);
  }

  // Get quantity of product in cart
  int getProductQuantity(int productId) {
    final item = _items.firstWhere(
      (item) => item.product.id == productId,
      orElse: () => CartItemModel(
        product: ProductModel(
          id: 0,
          title: '',
          price: 0,
          description: '',
          category: '',
          image: '',
          rating: Rating(rate: 0, count: 0),
        ),
        quantity: 0,
      ),
    );
    return item.quantity;
  }
}
