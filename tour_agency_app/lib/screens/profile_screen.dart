import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'edit_profile_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.currentUser;
    return Scaffold(
      appBar: AppBar(title: const Text('Профиль'), centerTitle: true),
      body: user == null
          ? const Center(child: Text('Не авторизован'))
          : RefreshIndicator(
              onRefresh: () async => await auth.loadUser(),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                              color: Colors.blue.shade100,
                              blurRadius: 20,
                              offset: const Offset(0, 5)),
                        ],
                      ),
                      child: CircleAvatar(
                        radius: 60,
                        backgroundColor: Colors.blue.shade50,
                        child: Icon(Icons.person,
                            size: 60, color: Colors.blue.shade300),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      '${user.firstName} ${user.lastName}',
                      style: const TextStyle(
                          fontSize: 24, fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(user.email,
                        style: TextStyle(color: Colors.grey.shade600)),
                    Text(user.phone,
                        style: TextStyle(color: Colors.grey.shade600)),
                    const SizedBox(height: 32),
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                              color: Colors.grey.shade100,
                              blurRadius: 10,
                              offset: const Offset(0, 2)),
                        ],
                      ),
                      child: Column(
                        children: [
                          ListTile(
                            leading:
                                Icon(Icons.edit, color: Colors.blue.shade400),
                            title: const Text('Редактировать профиль'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => Navigator.push(
                              context,
                              MaterialPageRoute(
                                  builder: (_) => EditProfileScreen()),
                            ),
                          ),
                          const Divider(height: 1),
                          ListTile(
                            leading:
                                Icon(Icons.logout, color: Colors.red.shade400),
                            title: const Text('Выйти'),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () async {
                              await auth.logout();
                              if (context.mounted) {
                                Navigator.pushNamedAndRemoveUntil(
                                    context, '/login', (route) => false);
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),
    );
  }
}
