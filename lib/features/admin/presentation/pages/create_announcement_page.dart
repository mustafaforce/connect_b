import 'package:connect_b/app/theme/app_theme.dart';
import 'package:connect_b/features/home/data/models/announcement_item.dart';
import 'package:connect_b/features/home/data/mvp_repository.dart';
import 'package:flutter/material.dart';

class CreateAnnouncementPage extends StatefulWidget {
  const CreateAnnouncementPage({super.key});

  @override
  State<CreateAnnouncementPage> createState() => _CreateAnnouncementPageState();
}

class _CreateAnnouncementPageState extends State<CreateAnnouncementPage> {
  final _repo = MvpRepository();
  final _titleController = TextEditingController();
  final _detailsController = TextEditingController();
  final _locationController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  AnnouncementItem? _editItem;
  DateTime? _eventDate;
  bool _saving = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final arg = ModalRoute.of(context)?.settings.arguments;
    if (arg is AnnouncementItem && _editItem == null) {
      _editItem = arg;
      _titleController.text = arg.title;
      _detailsController.text = arg.details;
      _locationController.text = arg.eventLocation ?? '';
      _eventDate = arg.eventDate;
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _detailsController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  bool get _isEditing => _editItem != null;

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _eventDate ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 30)),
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
    if (picked != null) setState(() => _eventDate = picked);
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() => _saving = true);
    try {
      if (_isEditing) {
        await _repo.updateAnnouncement(
          id: _editItem!.id,
          title: _titleController.text,
          details: _detailsController.text,
          eventLocation: _locationController.text,
          eventDate: _eventDate,
        );
      } else {
        await _repo.createAnnouncement(
          title: _titleController.text,
          details: _detailsController.text,
          eventLocation: _locationController.text,
          eventDate: _eventDate,
        );
      }
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save announcement.')),
      );
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditing ? 'Edit Announcement' : 'Create Announcement'),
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
                labelText: 'Title',
                hintText: 'Seminar on AI',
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
              controller: _detailsController,
              style: Theme.of(context).textTheme.bodyMedium,
              maxLines: 4,
              decoration: const InputDecoration(
                labelText: 'Details',
                hintText: 'Describe the event...',
              ),
              validator: (v) {
                if (v == null || v.trim().length < 5) {
                  return 'Details must be at least 5 characters.';
                }
                return null;
              },
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _locationController,
              style: Theme.of(context).textTheme.bodyMedium,
              decoration: const InputDecoration(
                labelText: 'Event Location (optional)',
                hintText: 'Room 301, CSE Building',
              ),
            ),
            const SizedBox(height: 14),
            GestureDetector(
              onTap: _pickDate,
              child: AbsorbPointer(
                child: TextFormField(
                  style: Theme.of(context).textTheme.bodyMedium,
                  decoration: InputDecoration(
                    labelText: 'Event Date (optional)',
                    hintText: 'Select date',
                    suffixIcon: const Icon(
                      Icons.calendar_today,
                      size: 18,
                      color: AppColors.stone,
                    ),
                  ),
                  controller: TextEditingController(
                    text: _eventDate != null
                        ? '${_eventDate!.day}/${_eventDate!.month}/${_eventDate!.year}'
                        : '',
                  ),
                ),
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
