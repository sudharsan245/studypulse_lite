import 'dart:async';
import 'package:flutter/material.dart';
import '../../../models/hive/exam_model.dart';
import '../../../services/database_service.dart';

class ToolsTab extends StatefulWidget {
  final DatabaseService databaseService;
  final ExamModel exam;

  const ToolsTab({
    super.key,
    required this.databaseService,
    required this.exam,
  });

  @override
  State<ToolsTab> createState() => _ToolsTabState();
}

class _ToolsTabState extends State<ToolsTab> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Pomodoro Timer Card
        _buildPomodoroCard(theme),
        const SizedBox(height: 16),

        // Study Log Card
        _buildStudyLogCard(theme),
        const SizedBox(height: 16),

        // Quick Stats Card
        _buildQuickStatsCard(theme),
      ],
    );
  }

  Widget _buildPomodoroCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.timer, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Pomodoro Timer',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Stay focused with timed study sessions',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _openPomodoroTimer(25),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('25 min'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _openPomodoroTimer(50),
                    icon: const Icon(Icons.play_arrow),
                    label: const Text('50 min'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _openPomodoroTimer(int minutes) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PomodoroTimerPage(
          databaseService: widget.databaseService,
          examId: widget.exam.id,
          workMinutes: minutes,
          breakMinutes: minutes == 25 ? 5 : 10,
        ),
      ),
    );
  }

  Widget _buildStudyLogCard(ThemeData theme) {
    final logs = widget.databaseService.getStudyLogsForExam(widget.exam.id, days: 7);
    final totalMinutes = logs.fold<int>(0, (sum, log) => sum + log.minutesStudied);
    final totalPomodoros = logs.fold<int>(0, (sum, log) => sum + log.pomodoroSessions);
    final totalTopics = logs.fold<int>(0, (sum, log) => sum + log.topicsCompleted);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.history, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'This Week',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: _buildLogStat(
                    theme,
                    '${(totalMinutes / 60).toStringAsFixed(1)}h',
                    'Study Time',
                    Icons.access_time,
                  ),
                ),
                Expanded(
                  child: _buildLogStat(
                    theme,
                    '$totalPomodoros',
                    'Pomodoros',
                    Icons.timer,
                  ),
                ),
                Expanded(
                  child: _buildLogStat(
                    theme,
                    '$totalTopics',
                    'Topics',
                    Icons.check_circle,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildLogStat(ThemeData theme, String value, String label, IconData icon) {
    return Column(
      children: [
        Icon(icon, color: theme.colorScheme.primary, size: 28),
        const SizedBox(height: 8),
        Text(
          value,
          style: theme.textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: Colors.grey[600],
          ),
        ),
      ],
    );
  }

  Widget _buildQuickStatsCard(ThemeData theme) {
    final streak = widget.databaseService.getStreakForExam(widget.exam.id);
    final stats = widget.databaseService.getExamStats(widget.exam.id);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            ListTile(
              leading: const Icon(Icons.share),
              title: const Text('Share Progress'),
              subtitle: Text('${stats['progressPercent']}% complete'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'I\'ve completed ${stats['progressPercent']}% of my ${widget.exam.name} preparation! 📚',
                    ),
                  ),
                );
              },
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.backup),
              title: const Text('Export Data'),
              subtitle: const Text('Backup your progress'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () async {
                final data = await widget.databaseService.exportAllData();
                if (mounted) {
                  showDialog(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Export Data'),
                      content: SingleChildScrollView(
                        child: SelectableText(
                          data,
                          style: const TextStyle(fontSize: 10),
                        ),
                      ),
                      actions: [
                        TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Close'),
                        ),
                      ],
                    ),
                  );
                }
              },
            ),
          ],
        ),
      ),
    );
  }
}

// Pomodoro Timer Page
class PomodoroTimerPage extends StatefulWidget {
  final DatabaseService databaseService;
  final String examId;
  final int workMinutes;
  final int breakMinutes;

  const PomodoroTimerPage({
    super.key,
    required this.databaseService,
    required this.examId,
    required this.workMinutes,
    required this.breakMinutes,
  });

  @override
  State<PomodoroTimerPage> createState() => _PomodoroTimerPageState();
}

class _PomodoroTimerPageState extends State<PomodoroTimerPage> {
  late int _secondsRemaining;
  Timer? _timer;
  bool _isRunning = false;
  bool _isBreak = false;
  int _sessionsCompleted = 0;

  @override
  void initState() {
    super.initState();
    _secondsRemaining = widget.workMinutes * 60;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTimer() {
    setState(() {
      _isRunning = true;
    });
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() {
          _secondsRemaining--;
        });
      } else {
        _timer?.cancel();
        _onTimerComplete();
      }
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isBreak = false;
      _secondsRemaining = widget.workMinutes * 60;
    });
  }

  Future<void> _onTimerComplete() async {
    if (!_isBreak) {
      // Work session completed
      _sessionsCompleted++;
      await widget.databaseService.logPomodoroSession(
        widget.examId,
        widget.workMinutes,
      );
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Session $_sessionsCompleted complete! Time for a break.'),
            backgroundColor: Colors.green,
          ),
        );
      }

      setState(() {
        _isBreak = true;
        _secondsRemaining = widget.breakMinutes * 60;
        _isRunning = false;
      });
    } else {
      // Break completed
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Break over! Ready for another session?'),
            backgroundColor: Colors.blue,
          ),
        );
      }

      setState(() {
        _isBreak = false;
        _secondsRemaining = widget.workMinutes * 60;
        _isRunning = false;
      });
    }
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = _isBreak
        ? 1 - (_secondsRemaining / (widget.breakMinutes * 60))
        : 1 - (_secondsRemaining / (widget.workMinutes * 60));

    return Scaffold(
      appBar: AppBar(
        title: Text(_isBreak ? 'Break Time' : 'Focus Time'),
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Timer circle
              SizedBox(
                width: 250,
                height: 250,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: progress,
                      strokeWidth: 12,
                      backgroundColor: theme.colorScheme.surfaceContainerHighest,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        _isBreak ? Colors.green : theme.colorScheme.primary,
                      ),
                    ),
                    Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            _formatTime(_secondsRemaining),
                            style: theme.textTheme.displayLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            _isBreak ? '☕ Break' : '📚 Focus',
                            style: theme.textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 48),

              // Controls
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  IconButton.outlined(
                    icon: const Icon(Icons.refresh, size: 32),
                    onPressed: _resetTimer,
                  ),
                  const SizedBox(width: 24),
                  FilledButton(
                    onPressed: _isRunning ? _pauseTimer : _startTimer,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 48,
                        vertical: 16,
                      ),
                    ),
                    child: Icon(
                      _isRunning ? Icons.pause : Icons.play_arrow,
                      size: 32,
                    ),
                  ),
                  const SizedBox(width: 24),
                  IconButton.outlined(
                    icon: const Icon(Icons.skip_next, size: 32),
                    onPressed: () {
                      _timer?.cancel();
                      _onTimerComplete();
                    },
                  ),
                ],
              ),

              const SizedBox(height: 32),

              // Sessions completed
              Text(
                'Sessions completed: $_sessionsCompleted',
                style: theme.textTheme.titleMedium,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
