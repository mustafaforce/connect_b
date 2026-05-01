import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:connect_b/features/profile/data/models/app_profile.dart';
import 'package:flutter/material.dart';

class ProfileEditPage extends StatefulWidget {
  const ProfileEditPage({super.key});

  @override
  State<ProfileEditPage> createState() => _ProfileEditPageState();
}

class _ProfileEditPageState extends State<ProfileEditPage> {
  final _formKey = GlobalKey<FormState>();
  final _repository = MvpRepository();
  final _fullNameController = TextEditingController();
  final _departmentController = TextEditingController();
  final _batchController = TextEditingController();
  final _companyController = TextEditingController();
  final _countryController = TextEditingController();
  final _expertiseController = TextEditingController();
  bool _loading = true;
  bool _saving = false;
  String? _role;
  String? _email;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _departmentController.dispose();
    _batchController.dispose();
    _companyController.dispose();
    _countryController.dispose();
    _expertiseController.dispose();
    super.dispose();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _repository.fetchCurrentUserProfile();
      if (!mounted) return;
      _fillFromProfile(profile);
      setState(() => _loading = false);
    } catch (_) {
      if (!mounted) return;
      setState(() => _loading = false);
      _showMessage('Could not load profile.');
    }
  }

  void _fillFromProfile(AppProfile profile) {
    _fullNameController.text = profile.fullName;
    _departmentController.text = profile.department ?? '';
    _batchController.text = profile.batch ?? '';
    _companyController.text = profile.company ?? '';
    _countryController.text = profile.country ?? '';
    _expertiseController.text = profile.expertise ?? '';
    _role = profile.role.trim().isEmpty ? null : profile.role;
    _email = profile.email;
  }

  Future<void> _save() async {
    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    setState(() => _saving = true);
    try {
      await _repository.updateCurrentUserProfile(
        fullName: _fullNameController.text,
        department: _departmentController.text,
        batch: _batchController.text,
        company: _companyController.text,
        country: _countryController.text,
        expertise: _expertiseController.text,
      );
      if (!mounted) return;
      _showMessage('Profile updated.');
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      _showMessage('Could not update profile.');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Edit Profile')),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  if (_email != null || _role != null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: AppColors.snow,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          if (_email != null)
                            Text(
                              'Email: $_email',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                          if (_role != null)
                            Text(
                              'Role: ${_capitalized(_role!)}',
                              style: Theme.of(context).textTheme.bodyMedium,
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 14),
                  _ProfileField(
                    controller: _fullNameController,
                    label: 'Full Name',
                    hint: 'Your full name',
                    validator: (value) {
                      if (value == null || value.trim().length < 2) {
                        return 'Enter valid full name.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    controller: _departmentController,
                    label: 'Department',
                    hint: 'CSE, EEE, BBA...',
                    validator: (value) {
                      if (value == null || value.trim().length < 2) {
                        return 'Enter department.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    controller: _batchController,
                    label: 'Batch',
                    hint: '2019',
                    keyboardType: TextInputType.number,
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter batch.';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    controller: _companyController,
                    label: 'Company (Optional)',
                    hint: 'Company name',
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    controller: _countryController,
                    label: 'Country (Optional)',
                    hint: 'Bangladesh',
                  ),
                  const SizedBox(height: 12),
                  _ProfileField(
                    controller: _expertiseController,
                    label: 'Expertise (Optional)',
                    hint: 'Mobile Development, Networking...',
                    maxLines: 3,
                  ),
                  const SizedBox(height: 18),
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
                        : const Text('Save Profile'),
                  ),
                ],
              ),
            ),
    );
  }
}

String _capitalized(String value) {
  if (value.isEmpty) return value;
  return '${value[0].toUpperCase()}${value.substring(1)}';
}

class _ProfileField extends StatelessWidget {
  const _ProfileField({
    required this.controller,
    required this.label,
    required this.hint,
    this.validator,
    this.keyboardType,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String hint;
  final String? Function(String?)? validator;
  final TextInputType? keyboardType;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: controller,
      validator: validator,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: Theme.of(context).textTheme.bodyMedium,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
      ),
    );
  }
}
