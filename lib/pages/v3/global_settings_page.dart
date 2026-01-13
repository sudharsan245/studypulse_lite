import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/hive/app_settings_model.dart';
import '../../services/database_service.dart';
import '../../services/notification_service.dart';
import '../../config/app_theme.dart';
import '../../main.dart';

class GlobalSettingsPage extends StatefulWidget {
  final DatabaseService databaseService;

  const GlobalSettingsPage({
    super.key,
    required this.databaseService,
  });

  @override
  State<GlobalSettingsPage> createState() => _GlobalSettingsPageState();
}

class _GlobalSettingsPageState extends State<GlobalSettingsPage> {
  late AppSettingsModel _settings;
  final NotificationService _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _settings = widget.databaseService.getSettings();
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

  Future<void> _importData() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Import Data'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Paste your exported JSON data below.'),
            const SizedBox(height: 16),
            TextField(
              controller: controller,
              maxLines: 5,
              decoration: const InputDecoration(
                labelText: 'JSON Data',
                border: OutlineInputBorder(),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: const Text('Import'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final success = await widget.databaseService.importAllData(result);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(success ? 'Data imported successfully!' : 'Import failed'),
          ),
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
                  const SizedBox(height: 12),
                  Text(
                    'Current: ${AppTheme.themes[StudyPulseLiteApp.of(context)?.currentThemeIndex ?? 0].name}',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w500,
                    ),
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

          // Data Management
          _buildSectionHeader('Data Management', Icons.storage),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.upload),
                  title: const Text('Export All Data'),
                  subtitle: const Text('Copy as JSON to clipboard'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _exportData,
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(Icons.download),
                  title: const Text('Import Data'),
                  subtitle: const Text('Restore from JSON backup'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: _importData,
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
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      Icons.psychology,
                      size: 32,
                      color: theme.colorScheme.primary,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'StudyPulse',
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          'Phase 3 - Multi-Exam Edition',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Spaced Repetition • Analytics • Pomodoro',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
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
