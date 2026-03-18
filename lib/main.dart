import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/token_store.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runApp(
    const ProviderScope(
      child: HawanaApp(),
    ),
  );
}

class HawanaApp extends StatelessWidget {
  const HawanaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hawana HSE',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      debugShowCheckedModeBanner: false,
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
  @override
  Widget build(BuildContext context) {
    if (TokenStore.hasToken) {
      return DashboardScreen(
        onLogout: () {
          setState(() {
            TokenStore.clear();
          });
        },
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Hawana HSE Login'),
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () async {
            await Navigator.push<String>(
              context,
              MaterialPageRoute(
                builder: (_) => const LoginScreen(),
              ),
            );

            setState(() {});
          },
          child: const Text('Open Login'),
        ),
      ),
    );
  }
}