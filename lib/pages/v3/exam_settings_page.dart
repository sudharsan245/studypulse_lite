import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/hive/exam_model.dart';
import '../../models/hive/app_settings_model.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';
import '../../config/app_theme.dart';
import '../../main.dart';

class ExamSettingsPage extends StatefulWidget {
  final DatabaseService databaseService;
  final ExamModel exam;

  const ExamSettingsPage({
    super.key,
    required this.databaseService,
    required this.exam,
  });

  @override
  State<ExamSettingsPage> createState() => _ExamSettingsPageState();
}

class _ExamSettingsPageState extends State<ExamSettingsPage> {
  late TextEditingController _nameController;
  late AppSettingsModel _settings;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.exam.name);
    _settings = widget.databaseService.getSettings();
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveExamName() async {
    if (_nameController.text.trim().isNotEmpty &&
        _nameController.text.trim() != widget.exam.name) {
      widget.exam.name = _nameController.text.trim();
      await widget.databaseService.updateExam(widget.exam);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Exam name updated')),
        );
      }
    }
  }

  Future<void> _pickExamDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: widget.exam.date ?? DateTime.now().add(const Duration(days: 30)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );
    if (picked != null) {
      setState(() {
        widget.exam.date = picked;
      });
      await widget.databaseService.updateExam(widget.exam);
    }
  }

  Future<void> _pickReminderTime() async {
    final hasPermission = await _notificationService.requestPermissions();
    if (!hasPermission) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Please enable notification permissions')),
        );
      }
      return;
    }

    final currentTime = _settings.hasReminder
        ? TimeOfDay(hour: _settings.reminderHour!, minute: _settings.reminderMinute!)
        : const TimeOfDay(hour: 9, minute: 0);

    final picked = await showTimePicker(context: context, initialTime: currentTime);
    if (picked != null) {
      _settings.reminderHour = picked.hour;
      _settings.reminderMinute = picked.minute;
      await widget.databaseService.saveSettings(_settings);
      await _notificationService.scheduleDailyReminder(picked);
      setState(() {});
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Reminder set for ${_formatTime(picked)}')),
        );
      }
    }
  }

  Future<void> _deleteReminder() async {
    await _notificationService.cancelAllReminders();
    _settings.reminderHour = null;
    _settings.reminderMinute = null;
    await widget.databaseService.saveSettings(_settings);
    setState(() {});
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reminder deleted')),
      );
    }
  }

  Future<void> _exportData() async {
    try {
      final jsonData = await widget.databaseService.exportAllData();
      await Clipboard.setData(ClipboardData(text: jsonData));
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Data exported to clipboard!')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Export failed: $e')),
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
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Settings'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Exam Details
          _buildSectionHeader('Exam Details', Icons.school),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  TextField(
                    controller: _nameController,
                    decoration: const InputDecoration(
                      labelText: 'Exam Name',
                      border: OutlineInputBorder(),
                      prefixIcon: Icon(Icons.edit),
                    ),
                    onSubmitted: (_) => _saveExamName(),
                  ),
                  const SizedBox(height: 16),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.calendar_today),
                    title: const Text('Exam Date'),
                    subtitle: Text(
                      widget.exam.date != null
                          ? _formatDate(widget.exam.date!)
                          : 'Not set',
                    ),
                    trailing: TextButton(
                      onPressed: _pickExamDate,
                      child: const Text('Change'),
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: _saveExamName,
                      icon: const Icon(Icons.save),
                      label: const Text('Save Changes'),
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Theme Color
          _buildSectionHeader('Theme Color', Icons.palette),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Choose your accent color',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: List.generate(AppTheme.themes.length, (index) {
                      final appTheme = AppTheme.themes[index];
                      final isSelected = StudyPulseLiteApp.of(context)?.currentThemeIndex == index;
                      
                      return GestureDetector(
                        onTap: () {
                          StudyPulseLiteApp.of(context)?.updateTheme(index);
                          setState(() {});
                        },
                        child: Container(
                          width: 48,
                          height: 48,
                          decoration: BoxDecoration(
                            color: appTheme.seedColor,
                            borderRadius: BorderRadius.circular(12),
                            border: isSelected
                                ? Border.all(color: theme.colorScheme.onSurface, width: 3)
                                : null,
                          ),
                          child: isSelected
                              ? const Icon(Icons.check, color: Colors.white, size: 24)
                              : null,
                        ),
                      );
                    }),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          // Reminder
          _buildSectionHeader('Daily Reminder', Icons.notifications),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(
                      Icons.alarm,
                      color: _settings.hasReminder ? theme.colorScheme.primary : Colors.grey,
                    ),
                    title: const Text('Reminder Time'),
                    subtitle: Text(
                      _settings.hasReminder
                          ? _formatTime(TimeOfDay(
                              hour: _settings.reminderHour!,
                              minute: _settings.reminderMinute!,
                            ))
                          : 'Not set',
                    ),
                  ),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _pickReminderTime,
                          icon: const Icon(Icons.access_time),
                          label: Text(_settings.hasReminder ? 'Change' : 'Set Time'),
                        ),
                      ),
                      if (_settings.hasReminder) ...[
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

          const SizedBox(height: 24),

          // Data
          _buildSectionHeader('Data', Icons.storage),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload),
                  title: const Text('Export All Data'),
                  subtitle: const Text('Copy as JSON'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _exportData,
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // About
          _buildSectionHeader('About', Icons.info_outline),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.psychology, size: 40, color: theme.colorScheme.primary),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'StudyPulse Phase 3',
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'Multi-Exam • Analytics • Pomodoro',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 32),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title, IconData icon) {
    return Row(
      children: [
        Icon(icon, size: 20, color: Theme.of(context).colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
      ],
    );
  }
}
