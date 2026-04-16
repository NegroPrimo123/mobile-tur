import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'edit_profile_screen.dart';
import 'my_bookings_screen.dart';
import 'my_reviews_screen.dart';

class ProfileScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: Text('Профиль')),
      body: user == null
          ? Center(child: Text('Не авторизован'))
          : Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                children: [
                  CircleAvatar(radius: 50, child: Icon(Icons.person, size: 50)),
                  SizedBox(height: 16),
                  Text('${user.firstName} ${user.lastName}',
                      style: TextStyle(fontSize: 22)),
                  Text(user.email),
                  Text(user.phone),
                  SizedBox(height: 24),
                  ListTile(
                    leading: Icon(Icons.edit),
                    title: Text('Редактировать профиль'),
                    onTap: () => Navigator.push(context,
                        MaterialPageRoute(builder: (_) => EditProfileScreen())),
                  ),
                  ListTile(
                    leading: Icon(Icons.bookmark),
                    title: Text('Мои бронирования'),
                    onTap: () => Navigator.pushNamed(context, '/my-bookings'),
                  ),
                  ListTile(
                    leading: Icon(Icons.star),
                    title: Text('Мои отзывы'),
                    onTap: () => Navigator.pushNamed(context, '/my-reviews'),
                  ),
                  ListTile(
                    leading: Icon(Icons.logout, color: Colors.red),
                    title: Text('Выйти', style: TextStyle(color: Colors.red)),
                    onTap: () async {
                      await auth.logout();
                      Navigator.pushReplacementNamed(context, '/login');
                    },
                  ),
                ],
              ),
            ),
    );
  }
}
