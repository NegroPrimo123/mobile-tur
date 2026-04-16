import 'package:flutter/material.dart';
import 'tours_screen.dart';
import 'my_bookings_screen.dart';
import 'my_reviews_screen.dart';
import 'profile_screen.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _currentIndex = 0;

  final List<Widget> _screens = [
    ToursScreen(),
    MyBookingsScreen(),
    MyReviewsScreen(),
    ProfileScreen(),
  ];

  final List<String> _titles = [
    'Туры',
    'Бронирования',
    'Отзывы',
    'Профиль',
  ];

  final List<IconData> _icons = [
    Icons.search,
    Icons.bookmark_border,
    Icons.star_border,
    Icons.person_outline,
  ];

  final List<IconData> _activeIcons = [
    Icons.search_rounded,
    Icons.bookmark_rounded,
    Icons.star_rounded,
    Icons.person_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: Colors.grey.shade200,
              blurRadius: 10,
              offset: const Offset(0, -5),
            ),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (index) => setState(() => _currentIndex = index),
          type: BottomNavigationBarType.fixed,
          selectedItemColor: Colors.blue,
          unselectedItemColor: Colors.grey,
          selectedLabelStyle: const TextStyle(fontWeight: FontWeight.w600),
          items: List.generate(
              4,
              (i) => BottomNavigationBarItem(
                    icon: Icon(_icons[i]),
                    activeIcon: Icon(_activeIcons[i]),
                    label: _titles[i],
                  )),
        ),
      ),
    );
  }
}
