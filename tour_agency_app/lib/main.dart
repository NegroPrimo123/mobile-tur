import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/register_screen.dart';
import 'screens/tours_screen.dart';
import 'screens/profile_screen.dart';
import 'screens/my_bookings_screen.dart';
import 'screens/my_reviews_screen.dart';
import 'utils/navigation.dart';

void main() {
  // Устанавливаем глобальный обработчик неавторизованных запросов
  ApiService.onUnauthorized = () {
    // Этот колбек будет вызван из ApiService при 401
    // Но так как мы не имеем здесь контекста, используем глобальный ключ навигатора
    // Более элегантно: можно использовать GlobalKey<NavigatorState>, но для простоты сделаем через изоляцию.
    // Лучше перенести в main.dart и использовать rootNavigatorKey.
  };
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()),
      ],
      child: MaterialApp(
        title: 'ТурАгентство',
        theme: ThemeData(primarySwatch: Colors.blue),
        initialRoute: '/',
        routes: {
          '/': (context) => Consumer<AuthProvider>(
                builder: (ctx, auth, _) {
                  if (auth.currentUser != null) {
                    return const ToursScreen();
                  }
                  return LoginScreen();
                },
              ),
          '/login': (context) => LoginScreen(),
          '/register': (context) => RegisterScreen(),
          '/tours': (context) => ToursScreen(),
          '/profile': (context) => ProfileScreen(),
          '/my-bookings': (context) => MyBookingsScreen(),
          '/my-reviews': (context) => MyReviewsScreen(),
        },
      ),
    );
  }
}
