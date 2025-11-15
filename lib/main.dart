import 'package:flutter/material.dart';
import 'package:mini_ecommers/features/cart/data/repositories/cart_item_model.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/network/dio_client.dart';
import 'core/themes/app_theme.dart';

import 'features/products/data/data_sources/product_remote_data_source.dart';
import 'features/products/data/repositories/product_repository.dart';
import 'features/products/presentation/providers/product_provider.dart';
import 'features/products/presentation/screens/product_list_screen.dart';

import 'features/cart/data/data_sources/cart_local_data_source.dart';
import 'features/cart/presentation/providers/cart_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize SharedPreferences
  final sharedPreferences = await SharedPreferences.getInstance();

  runApp(MyApp(sharedPreferences: sharedPreferences));
}

class MyApp extends StatelessWidget {
  final SharedPreferences sharedPreferences;

  const MyApp({Key? key, required this.sharedPreferences}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Initialize DioClient
    final dioClient = DioClient();

    // Initialize Product Dependencies
    final productRemoteDataSource = ProductRemoteDataSource(
      dioClient: dioClient,
    );
    final productRepository = ProductRepository(
      remoteDataSource: productRemoteDataSource,
    );

    // Initialize Cart Dependencies
    final cartLocalDataSource = CartLocalDataSource(
      sharedPreferences: sharedPreferences,
    );
    final cartRepository = CartRepository(localDataSource: cartLocalDataSource);

    return MultiProvider(
      providers: [
        // Product Provider
        ChangeNotifierProvider(
          create: (_) => ProductProvider(repository: productRepository),
        ),

        // Cart Provider
        ChangeNotifierProvider(
          create: (_) => CartProvider(repository: cartRepository),
        ),
      ],
      child: MaterialApp(
        title: 'Mini E-Commerce',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const ProductListScreen(),
      ),
    );
  }
}
