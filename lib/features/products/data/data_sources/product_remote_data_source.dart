import 'package:dio/dio.dart';
import '../../../../core/network/dio_client.dart';
import '../../../../core/constants/api_constants.dart';
import '../../../../core/errors/failures.dart';
import '../models/product_model.dart';

class ProductRemoteDataSource {
  final DioClient dioClient;

  ProductRemoteDataSource({required this.dioClient});

  Future<List<ProductModel>> getAllProducts() async {
    try {
      final response = await dioClient.get(ApiConstants.products);

      if (response.statusCode == 200) {
        final List<dynamic> data = response.data as List<dynamic>;
        return data.map((json) => ProductModel.fromJson(json)).toList();
      } else {
        throw ServerFailure('Failed to load products');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw NetworkFailure('No internet connection.');
      } else {
        throw ServerFailure('Server error: ${e.message}');
      }
    } catch (e) {
      throw ServerFailure('Unexpected error: $e');
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      final response = await dioClient.get(ApiConstants.productDetails(id));

      if (response.statusCode == 200) {
        return ProductModel.fromJson(response.data);
      } else {
        throw ServerFailure('Failed to load product details');
      }
    } on DioException catch (e) {
      if (e.type == DioExceptionType.connectionTimeout ||
          e.type == DioExceptionType.receiveTimeout) {
        throw NetworkFailure('Connection timeout. Please check your internet.');
      } else if (e.type == DioExceptionType.connectionError) {
        throw NetworkFailure('No internet connection.');
      } else {
        throw ServerFailure('Server error: ${e.message}');
      }
    } catch (e) {
      throw ServerFailure('Unexpected error: $e');
    }
  }
}
