import 'package:flutter/material.dart';

import '../api/action_plans_api.dart';
import '../api/api_client.dart';
import '../config/api_config.dart';
import '../services/action_plans_service.dart';

class CreateActionPlanScreen extends StatefulWidget {
  final String reportId;
  final String reportTitle;

  const CreateActionPlanScreen({
    super.key,
    required this.reportId,
    required this.reportTitle,
  });

  @override
  State<CreateActionPlanScreen> createState() => _CreateActionPlanScreenState();
}

class _CreateActionPlanScreenState extends State<CreateActionPlanScreen> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  final TextEditingController _dueDateController = TextEditingController();

  bool _loading = false;
  String? _error;

  Future<void> _submit() async {
    final title = _titleController.text.trim();
    final description = _descriptionController.text.trim();
    final dueDate = _dueDateController.text.trim();

    if (title.isEmpty) {
      setState(() {
        _error = 'Action Plan Title is required';
      });
      return;
    }

    if (description.isEmpty) {
      setState(() {
        _error = 'Action Description is required';
      });
      return;
    }

    if (dueDate.isEmpty) {
      setState(() {
        _error = 'Due Date is required';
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

      final api = ActionPlansApi(client);
      final service = ActionPlansService(api);

      await service.createActionPlan(
        safetyReportId: widget.reportId,
        title: title,
        description: description,
        dueDate: dueDate,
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
    _dueDateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Create Action Plan'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              'Related Report: ${widget.reportTitle}',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: 'Action Plan Title',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _descriptionController,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Action Description',
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _dueDateController,
              decoration: const InputDecoration(
                labelText: 'Due Date',
                hintText: 'YYYY-MM-DD',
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