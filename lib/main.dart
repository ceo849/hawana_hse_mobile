import 'package:flutter/material.dart';

import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hawana HSE',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
        useMaterial3: true,
      ),
      home: const LoginGate(),
    );
  }
}

class LoginGate extends StatefulWidget {
  const LoginGate({super.key});

  @override
  State<LoginGate> createState() => _LoginGateState();
}

class _LoginGateState extends State<LoginGate> {
  String? accessToken;

  Future<void> _openLogin() async {
    final token = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginScreen(),
      ),
    );

    if (token == null || token.isEmpty) return;

    setState(() {
      accessToken = token;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (accessToken == null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Hawana HSE Login'),
        ),
        body: Center(
          child: ElevatedButton(
            onPressed: _openLogin,
            child: const Text('Open Login'),
          ),
        ),
      );
    }

    return DashboardScreen(
      accessToken: accessToken!,
      onLogout: () {
        setState(() {
          accessToken = null;
        });
      },
    );
  }
}