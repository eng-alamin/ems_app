import 'package:flutter/material.dart';
import '../screens/admin/dashboard.dart';
import '../screens/login_screen.dart';

class RoleRedirect {
  RoleRedirect._();

  static Widget homeFor(String? role) {
    switch (role) {
      case 'admin':
        return const Dashboard();
      case 'teacher':
        return const _RoleNotReadyScreen(role: 'Teacher');
      case 'student':
        return const _RoleNotReadyScreen(role: 'Student');
      case 'parent':
        return const _RoleNotReadyScreen(role: 'Parent');
      default:
        return const LoginScreen();
    }
  }
}

class _RoleNotReadyScreen extends StatelessWidget {
  final String role;

  const _RoleNotReadyScreen({required this.role});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('$role Panel')),
      body: Center(
        child: Text('$role module ekhono banano hoyni'),
      ),
    );
  }
}