import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class EditProfileScreen extends StatefulWidget {
  @override
  _EditProfileScreenState createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _firstNameController;
  late TextEditingController _lastNameController;
  late TextEditingController _phoneController;
  late TextEditingController _passwordController;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final user = Provider.of<AuthProvider>(context, listen: false).currentUser;
    _firstNameController = TextEditingController(text: user?.firstName);
    _lastNameController = TextEditingController(text: user?.lastName);
    _phoneController = TextEditingController(text: user?.phone);
    _passwordController = TextEditingController();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    return Scaffold(
      appBar: AppBar(title: Text('Редактировать профиль')),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                  controller: _firstNameController,
                  decoration: InputDecoration(labelText: 'Имя'),
                  validator: (v) => v!.isEmpty ? 'Введите имя' : null),
              TextFormField(
                  controller: _lastNameController,
                  decoration: InputDecoration(labelText: 'Фамилия'),
                  validator: (v) => v!.isEmpty ? 'Введите фамилию' : null),
              TextFormField(
                  controller: _phoneController,
                  decoration: InputDecoration(labelText: 'Телефон'),
                  validator: (v) => v!.isEmpty ? 'Введите телефон' : null),
              TextFormField(
                  controller: _passwordController,
                  decoration: InputDecoration(
                      labelText:
                          'Новый пароль (оставьте пустым, если не менять)'),
                  obscureText: true),
              SizedBox(height: 24),
              _loading
                  ? CircularProgressIndicator()
                  : ElevatedButton(
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) return;
                        setState(() => _loading = true);
                        final data = <String, dynamic>{};
                        if (_firstNameController.text !=
                            auth.currentUser?.firstName)
                          data['first_name'] = _firstNameController.text;
                        if (_lastNameController.text !=
                            auth.currentUser?.lastName)
                          data['last_name'] = _lastNameController.text;
                        if (_phoneController.text != auth.currentUser?.phone)
                          data['phone'] = _phoneController.text;
                        if (_passwordController.text.isNotEmpty)
                          data['password'] = _passwordController.text;
                        if (data.isEmpty) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Нет изменений')));
                          setState(() => _loading = false);
                          return;
                        }
                        final success = await auth.updateProfile(data);
                        setState(() => _loading = false);
                        if (success) {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Профиль обновлён')));
                          Navigator.pop(context);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(content: Text('Ошибка обновления')));
                        }
                      },
                      child: Text('Сохранить'),
                    ),
            ],
          ),
        ),
      ),
    );
  }
}
