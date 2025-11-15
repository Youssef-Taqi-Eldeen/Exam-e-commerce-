import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/errors/failures.dart';
import '../models/cart_item_model.dart';

class CartLocalDataSource {
  final SharedPreferences sharedPreferences;

  CartLocalDataSource({required this.sharedPreferences});

  Future<List<CartItemModel>> getCartItems() async {
    try {
      final jsonString = sharedPreferences.getString(
        AppConstants.cartStorageKey,
      );

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
      return jsonList
          .map((item) => CartItemModel.fromJson(item as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw CacheFailure('Failed to load cart items: $e');
    }
  }

  Future<bool> saveCartItems(List<CartItemModel> items) async {
    try {
      final jsonList = items.map((item) => item.toJson()).toList();
      final jsonString = json.encode(jsonList);
      return await sharedPreferences.setString(
        AppConstants.cartStorageKey,
        jsonString,
      );
    } catch (e) {
      throw CacheFailure('Failed to save cart items: $e');
    }
  }

  Future<bool> clearCart() async {
    try {
      return await sharedPreferences.remove(AppConstants.cartStorageKey);
    } catch (e) {
      throw CacheFailure('Failed to clear cart: $e');
    }
  }
}
