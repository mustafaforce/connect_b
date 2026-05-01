import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/features/home/data/models/job_post.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:flutter/material.dart';

class CreateJobPage extends StatefulWidget {
  const CreateJobPage({super.key});

  @override
  State<CreateJobPage> createState() => _CreateJobPageState();
}

class _CreateJobPageState extends State<CreateJobPage> {
  final _repo = MvpRepository();
  final _titleController = TextEditingController();
  final _companyController = TextEditingController();
  final _locationController = TextEditingController();
  final _urlController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  JobPost? _editItem;
  DateTime? _deadline;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is JobPost && _editItem == null) {
      _editItem = arg;
      _titleController.text = arg.title;
      _companyController.text = arg.company;
      _locationController.text = arg.location ?? '';
      _urlController.text = arg.applicationUrl ?? '';
      _deadline = arg.deadline;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _companyController.dispose();
    _locationController.dispose();
    _urlController.dispose();
    super.dispose();
  }

  bool get _isEditing => _editItem != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _deadline ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365)),
      builder: (context, child) {
        return Theme(
          data: Theme.of(context).copyWith(
            datePickerTheme: DatePickerThemeData(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await _repo.updateJob(
          id: _editItem!.id,
          title: _titleController.text,
          company: _companyController.text,
          location: _locationController.text,
          deadline: _deadline,
          applicationUrl: _urlController.text,
        );
      } else {
        await _repo.createJob(
          title: _titleController.text,
          company: _companyController.text,
          location: _locationController.text,
          deadline: _deadline,
          applicationUrl: _urlController.text,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save job.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Job' : 'Create Job'),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _titleController,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: const InputDecoration(
                labelText: 'Job Title',
                hintText: 'Software Engineer',
              ),
              validator: (v) {
                if (v == null || v.trim().length < 3) {
                  return 'Title must be at least 3 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _companyController,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: const InputDecoration(
                labelText: 'Company',
                hintText: 'Google, Meta...',
              ),
              validator: (v) {
                if (v == null || v.trim().length < 2) {
                  return 'Enter a company name.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: const InputDecoration(
                labelText: 'Location (optional)',
                hintText: 'Dhaka, Bangladesh',
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: TextFormField(
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    labelText: 'Deadline (optional)',
                    hintText: 'Select deadline',
                    suffixIcon: const Icon(
                      Icons.calendar_today,
                      size: 18,
                      color: AppColors.stone,
                    ),
                  ),
                  controller: TextEditingController(
                    text: _deadline != null
                        ? '${_deadline!.day}/${_deadline!.month}/${_deadline!.year}'
                        : '',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _urlController,
              style: Theme.of(context).textTheme.bodyMedium,
              keyboardType: TextInputType.url,
              decoration: const InputDecoration(
                labelText: 'Application URL (optional)',
                hintText: 'https://...',
              ),
            ),
            const SizedBox(height: 24),
            FilledButton(
              onPressed: _saving ? null : _save,
              child: _saving
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: AppColors.pureWhite,
                      ),
                    )
                  : Text(_isEditing ? 'Update' : 'Create'),
            ),
          ],
        ),
      ),
    );
  }
}
