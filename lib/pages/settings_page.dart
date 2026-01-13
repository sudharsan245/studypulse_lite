import 'package:flutter/material.dart';
import '../models/exam.dart';
import '../services/storage_service.dart';
import '../services/notification_service.dart';

class SettingsPage extends StatefulWidget {
  final StorageService storageService;
  final Exam exam;

  const SettingsPage({
    super.key,
    required this.storageService,
    required this.exam,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  late TextEditingController _examNameController;
  DateTime? _examDate;
  TimeOfDay? _reminderTime;
  bool _isLoading = true;

  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _examNameController = TextEditingController(text: widget.exam.name);
    _examDate = widget.exam.date;
    _loadReminderTime();
  }

  Future<void> _loadReminderTime() async {
    final time = await widget.storageService.getReminderTime();
    setState(() {
      _reminderTime = time;
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _examNameController.dispose();
    super.dispose();
  }

  Future<void> _saveExam() async {
    final exam = Exam(
      name: _examNameController.text.trim(),
      date: _examDate,
    );
    await widget.storageService.saveExam(exam);
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Exam details saved')),
      );
    }
  }

  Future<void> _pickExamDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _examDate ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 2)),
    );
    if (picked != null) {
      setState(() {
        _examDate = picked;
      });
    }
  }

  Future<void> _pickReminderTime() async {
    // Request notification permission first
    final hasPermission = await _notificationService.requestPermissions();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Please enable notification permissions in settings'),
          ),
        );
      }
      return;
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 9, minute: 0),
    );
    if (picked != null) {
      setState(() {
        _reminderTime = picked;
      });
      await widget.storageService.saveReminderTime(picked);
      await _notificationService.scheduleDailyReminder(picked);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Daily reminder set for ${_formatTime(picked)}',
            ),
          ),
        );
      }
    }
  }

  Future<void> _deleteReminder() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Reminder'),
        content: const Text('Are you sure you want to delete the daily reminder?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await _notificationService.cancelAllReminders();
      await widget.storageService.clearReminderTime();
      setState(() {
        _reminderTime = null;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Reminder deleted')),
        );
      }
    }
  }

  String _formatTime(TimeOfDay time) {
    final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour:$minute $period';
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                // Exam Settings Section
                Text(
                  'Exam Details',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        TextField(
                          controller: _examNameController,
                          decoration: const InputDecoration(
                            labelText: 'Exam Name',
                            border: OutlineInputBorder(),
                            prefixIcon: Icon(Icons.school),
                          ),
                        ),
                        const SizedBox(height: 16),
                        ListTile(
                          contentPadding: EdgeInsets.zero,
                          leading: const Icon(Icons.calendar_today),
                          title: const Text('Exam Date'),
                          subtitle: Text(
                            _examDate != null
                                ? _formatDate(_examDate!)
                                : 'Not set',
                          ),
                          trailing: TextButton(
                            onPressed: _pickExamDate,
                            child: const Text('Change'),
                          ),
                        ),
                        const SizedBox(height: 8),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton.icon(
                            onPressed: _saveExam,
                            icon: const Icon(Icons.save),
                            label: const Text('Save Exam Details'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 32),
                // Reminder Settings Section
                Text(
                  'Daily Reminder',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                const SizedBox(height: 16),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: Column(
                      children: [
                        ListTile(
                          leading: const Icon(Icons.notifications),
                          title: const Text('Reminder Time'),
                          subtitle: Text(
                            _reminderTime != null
                                ? _formatTime(_reminderTime!)
                                : 'Not set',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Expanded(
                              child: FilledButton.icon(
                                onPressed: _pickReminderTime,
                                icon: const Icon(Icons.access_time),
                                label: Text(_reminderTime != null ? 'Change Time' : 'Set Time'),
                              ),
                            ),
                            if (_reminderTime != null) ...[
                              const SizedBox(width: 8),
                              OutlinedButton.icon(
                                onPressed: _deleteReminder,
                                icon: const Icon(Icons.delete_outline),
                                label: const Text('Delete'),
                              ),
                            ],
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                  child: Text(
                    'You will receive a daily notification at this time to remind you to study.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                  ),
                ),
              ],
            ),
    );
  }
}
