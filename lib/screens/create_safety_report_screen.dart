import 'package:flutter/material.dart';

import '../api/api_client.dart';
import '../config/api_config.dart';
import '../features/safety_reports/safety_reports_api.dart';
import '../features/safety_reports/safety_reports_service.dart';

class CreateSafetyReportScreen extends StatefulWidget {
  const CreateSafetyReportScreen({super.key});

  @override
  State<CreateSafetyReportScreen> createState() =>
      _CreateSafetyReportScreenState();
}

class _CreateSafetyReportScreenState extends State<CreateSafetyReportScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _statusController =
      TextEditingController(text: 'OPEN');

  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final status = _statusController.text.trim();

    if (title.isEmpty) {
      setState(() {
        _error = 'Title is required';
      });
      return;
    }

    if (description.isEmpty) {
      setState(() {
        _error = 'Description is required';
      });
      return;
    }

    if (status.isEmpty) {
      setState(() {
        _error = 'Status is required';
      });
      return;
    }

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final client = ApiClient(
        baseUrl: ApiConfig.baseUrl,
      );

      final api = SafetyReportsApi(client);
      final service = SafetyReportsService(api);

      await service.createReport(
        title: title,
        description: description,
        status: status,
      );

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _error = e.toString();
      });
    }

    if (!mounted) return;

    setState(() {
      _loading = false;
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _statusController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Safety Report'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Title',
                border: OutlineInputBorder(),
                hintText: 'Enter report title',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Description',
                border: OutlineInputBorder(),
                hintText: 'Enter report description',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _statusController,
              decoration: const InputDecoration(
                labelText: 'Status',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            if (_error != null)
              Text(
                _error!,
                style: const TextStyle(color: Colors.red),
              ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loading ? null : _submit,
              child: _loading
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : const Text('Submit'),
            ),
          ],
        ),
      ),
    );
  }
}