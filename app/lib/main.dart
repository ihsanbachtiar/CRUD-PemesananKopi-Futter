import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/order_provider.dart';
import 'repositories/order_repository.dart';
import 'services/api_service.dart';
import 'screens/home_screen.dart';
import 'utils/constants.dart';
import 'utils/theme.dart';

void main() {
  runApp(const PesanKopiApp());
}

class PesanKopiApp extends StatelessWidget {
  const PesanKopiApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    // Dependency Injection
    final apiService = ApiService(baseUrl: Constants.apiBaseUrl);
    final orderRepository = OrderRepository(apiService);

    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => OrderProvider(orderRepository)),
      ],
      child: MaterialApp(
        title: 'Pesan Kopi',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const HomeScreen(),
      ),
    );
  }
}
