import 'package:flutter/material.dart';
import 'token_store.dart';
import '../screens/login_screen.dart';

class AuthGuard extends StatelessWidget {
  final Widget child;

  const AuthGuard({
    super.key,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    final token = TokenStore.token;

    if (token == null || token.isEmpty) {
      return const LoginScreen();
    }

    return child;
  }
}