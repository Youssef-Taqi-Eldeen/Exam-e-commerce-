import '../../../../core/errors/failures.dart';
import '../data_sources/product_remote_data_source.dart';
import '../models/product_model.dart';

class ProductRepository {
  final ProductRemoteDataSource remoteDataSource;

  ProductRepository({required this.remoteDataSource});

  Future<List<ProductModel>> getAllProducts() async {
    try {
      return await remoteDataSource.getAllProducts();
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Unexpected error in repository: $e');
    }
  }

  Future<ProductModel> getProductById(int id) async {
    try {
      return await remoteDataSource.getProductById(id);
    } on Failure {
      rethrow;
    } catch (e) {
      throw ServerFailure('Unexpected error in repository: $e');
    }
  }

  List<ProductModel> searchProducts(List<ProductModel> products, String query) {
    if (query.isEmpty) return products;

    final lowerQuery = query.toLowerCase();
    return products.where((product) {
      return product.title.toLowerCase().contains(lowerQuery) ||
          product.category.toLowerCase().contains(lowerQuery);
    }).toList();
  }
}
