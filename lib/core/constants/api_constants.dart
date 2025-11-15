class ApiConstants {
  static const String baseUrl = 'https://fakestoreapi.com';
  static const String products = '/products';

  // Endpoints
  static String productDetails(int id) => '$products/$id';

  // Timeouts
  static const Duration connectionTimeout = Duration(seconds: 30);
  static const Duration receiveTimeout = Duration(seconds: 30);
}
