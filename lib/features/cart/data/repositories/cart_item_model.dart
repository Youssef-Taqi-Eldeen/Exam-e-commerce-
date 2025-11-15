import '../../../../core/errors/failures.dart';
import '../data_sources/cart_local_data_source.dart';
import '../models/cart_item_model.dart';
import '../../../products/data/models/product_model.dart';

class CartRepository {
  final CartLocalDataSource localDataSource;

  CartRepository({required this.localDataSource});

  Future<List<CartItemModel>> getCartItems() async {
    try {
      return await localDataSource.getCartItems();
    } on Failure {
      rethrow;
    } catch (e) {
      throw CacheFailure('Unexpected error getting cart items: $e');
    }
  }

  Future<bool> saveCartItems(List<CartItemModel> items) async {
    try {
      return await localDataSource.saveCartItems(items);
    } on Failure {
      rethrow;
    } catch (e) {
      throw CacheFailure('Unexpected error saving cart items: $e');
    }
  }

  Future<bool> clearCart() async {
    try {
      return await localDataSource.clearCart();
    } on Failure {
      rethrow;
    } catch (e) {
      throw CacheFailure('Unexpected error clearing cart: $e');
    }
  }

  List<CartItemModel> addProductToCart(
    List<CartItemModel> currentItems,
    ProductModel product,
  ) {
    final existingIndex = currentItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (existingIndex != -1) {
      // Product already exists, increase quantity
      currentItems[existingIndex].quantity++;
    } else {
      // Add new product
      currentItems.add(CartItemModel(product: product, quantity: 1));
    }

    return currentItems;
  }

  List<CartItemModel> removeProductFromCart(
    List<CartItemModel> currentItems,
    int productId,
  ) {
    currentItems.removeWhere((item) => item.product.id == productId);
    return currentItems;
  }

  List<CartItemModel> updateQuantity(
    List<CartItemModel> currentItems,
    int productId,
    int newQuantity,
  ) {
    if (newQuantity <= 0) {
      return removeProductFromCart(currentItems, productId);
    }

    final index = currentItems.indexWhere(
      (item) => item.product.id == productId,
    );

    if (index != -1) {
      currentItems[index].quantity = newQuantity;
    }

    return currentItems;
  }

  double calculateTotal(List<CartItemModel> items) {
    return items.fold(0.0, (sum, item) => sum + item.totalPrice);
  }
}
