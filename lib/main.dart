import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth/auth_service.dart';
import 'auth/token_store.dart';
import 'config/api_config.dart';
import 'screens/dashboard_screen.dart';
import 'screens/login_screen.dart';

void main() {
  runZonedGuarded(
    () {
      WidgetsFlutterBinding.ensureInitialized();

      FlutterError.onError = (FlutterErrorDetails details) {
        FlutterError.presentError(details);

        final log = {
          'type': 'FLUTTER_ERROR',
          'error': details.exceptionAsString(),
          'library': details.library,
          'context': details.context?.toDescription(),
          'timestamp': DateTime.now().toIso8601String(),
        };

        debugPrint(jsonEncode(log));
      };

      PlatformDispatcher.instance.onError = (error, stack) {
        final log = {
          'type': 'PLATFORM_ERROR',
          'error': error.toString(),
          'stackTrace': stack.toString(),
          'timestamp': DateTime.now().toIso8601String(),
        };

        debugPrint(jsonEncode(log));
        return true;
      };

      ApiConfig.logEnvironment();

      runApp(
        const ProviderScope(
          child: HawanaApp(),
        ),
      );
    },
    (error, stack) {
      final log = {
        'type': 'ZONE_ERROR',
        'error': error.toString(),
        'stackTrace': stack.toString(),
        'timestamp': DateTime.now().toIso8601String(),
      };

      debugPrint(jsonEncode(log));
    },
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
  final AuthService _authService = AuthService();

  bool _isLoading = true;
  bool _isAuthenticated = false;

  @override
  void initState() {
    super.initState();
    _bootstrapAuth();
  }

  Future<void> _bootstrapAuth() async {
    final isAuthenticated = await _authService.restoreSession();

    if (!mounted) return;

    setState(() {
      _isAuthenticated = isAuthenticated;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_isAuthenticated) {
      return DashboardScreen(
        onLogout: () {
          _authService.logout();
          setState(() {
            _isAuthenticated = false;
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

            if (!mounted) return;

            setState(() {
              _isAuthenticated = TokenStore.hasToken;
            });
          },
          child: const Text('Open Login'),
        ),
      ),
    );
  }
}