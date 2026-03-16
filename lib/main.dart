import 'package:flutter/material.dart';

import 'api/api_client.dart';
import 'api/safety_reports_api.dart';
import 'auth/auth_service.dart';
import 'config/api_config.dart';
import 'models/safety_report.dart';
import 'screens/login_screen.dart';
import 'services/safety_reports_service.dart';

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

    return DashboardPage(
      accessToken: accessToken!,
      onLogout: () {
        setState(() {
          accessToken = null;
        });
      },
    );
  }
}

class DashboardPage extends StatelessWidget {
  final String accessToken;
  final VoidCallback onLogout;

  const DashboardPage({
    super.key,
    required this.accessToken,
    required this.onLogout,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Hawana HSE Dashboard'),
        actions: [
          IconButton(
            onPressed: onLogout,
            icon: const Icon(Icons.logout),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Center(
        child: ElevatedButton(
          onPressed: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => SafetyReportsPage(
                  accessToken: accessToken,
                ),
              ),
            );
          },
          child: const Text('Safety Reports'),
        ),
      ),
    );
  }
}

class SafetyReportsPage extends StatefulWidget {
  final String accessToken;

  const SafetyReportsPage({
    super.key,
    required this.accessToken,
  });

  @override
  State<SafetyReportsPage> createState() => _SafetyReportsPageState();
}

class _SafetyReportsPageState extends State<SafetyReportsPage> {
  late final SafetyReportsService _service;

  bool loading = true;
  String? error;
  List<SafetyReport> reports = [];

  @override
  void initState() {
    super.initState();

    final client = ApiClient(
      baseUrl: ApiConfig.baseUrl,
      accessToken: widget.accessToken,
    );

    final api = SafetyReportsApi(client);

    _service = SafetyReportsService(api);

    loadReports();
  }

  Future<void> loadReports() async {
    setState(() {
      loading = true;
      error = null;
    });

    try {
      final loadedReports = await _service.getReports();

      setState(() {
        reports = loadedReports;
        loading = false;
      });
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (loading) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Safety Reports'),
        ),
        body: const Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (error != null) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Safety Reports'),
        ),
        body: Center(
          child: Text(
            error!,
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Safety Reports'),
      ),
      body: ListView.builder(
        itemCount: reports.length,
        itemBuilder: (context, index) {
          final report = reports[index];

          return ListTile(
            leading: const Icon(Icons.warning),
            title: Text(report.description),
            subtitle: Text('Status: ${report.status}'),
          );
        },
      ),
    );
  }
}