import 'package:flutter/material.dart';
import '../../../models/hive/exam_model.dart';
import '../../../models/hive/topic_model.dart';
import '../../../models/hive/streak_model.dart';
import '../../../models/hive/subject_model.dart';
import '../../../services/database_service.dart';

class DashboardTab extends StatefulWidget {
  final DatabaseService databaseService;
  final ExamModel exam;
  final VoidCallback onRefresh;

  const DashboardTab({
    super.key,
    required this.databaseService,
    required this.exam,
    required this.onRefresh,
  });

  @override
  State<DashboardTab> createState() => _DashboardTabState();
}

class _DashboardTabState extends State<DashboardTab> {
  late StreakModel _streak;
  late Map<String, dynamic> _stats;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  void _loadData() {
    _streak = widget.databaseService.getStreakForExam(widget.exam.id);
    _stats = widget.databaseService.getExamStats(widget.exam.id);
  }

  List<({TopicModel topic, SubjectModel subject})> get _todaysTopics {
    final pending = <({TopicModel topic, SubjectModel subject})>[];
    final subjects = widget.databaseService.getSubjectsForExam(widget.exam.id);
    
    for (final subject in subjects) {
      final topics = widget.databaseService.getTopicsForSubject(subject.id);
      for (final topic in topics.where((t) => !t.done)) {
        pending.add((topic: topic, subject: subject));
        if (pending.length >= 5) break;
      }
      if (pending.length >= 5) break;
    }
    return pending;
  }

  List<({TopicModel topic, SubjectModel subject})> get _reviewDueTopics {
    final due = <({TopicModel topic, SubjectModel subject})>[];
    final subjects = widget.databaseService.getSubjectsForExam(widget.exam.id);
    
    for (final subject in subjects) {
      final topics = widget.databaseService.getTopicsForSubject(subject.id);
      for (final topic in topics.where((t) => t.isDueForReview)) {
        due.add((topic: topic, subject: subject));
      }
    }
    return due;
  }

  Future<void> _toggleTopic(TopicModel topic, SubjectModel subject) async {
    final wasCompleted = topic.done;
    
    if (wasCompleted) {
      topic.markIncomplete();
    } else {
      topic.markCompleted();
      await widget.databaseService.recordActivity(widget.exam.id);
      await widget.databaseService.logTopicCompleted(widget.exam.id, subject.id);
    }
    
    await widget.databaseService.updateTopic(topic);
    setState(() {
      _loadData();
    });
    widget.onRefresh();
  }

  Future<void> _markReviewed(TopicModel topic) async {
    topic.markReviewed();
    await widget.databaseService.updateTopic(topic);
    await widget.databaseService.recordActivity(widget.exam.id);
    await widget.databaseService.logTopicCompleted(widget.exam.id, null);
    setState(() {
      _loadData();
    });
    widget.onRefresh();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final progress = _stats['progressPercent'] as int;
    final totalTopics = _stats['totalTopics'] as int;
    final completedTopics = _stats['completedTopics'] as int;

    return RefreshIndicator(
      onRefresh: () async {
        setState(() {
          _loadData();
        });
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Streak Card
          if (_streak.current > 0 || _streak.best > 0)
            _buildStreakCard(theme),

          // Progress Card
          _buildProgressCard(theme, progress, totalTopics, completedTopics),

          const SizedBox(height: 16),

          // Today's Topics
          if (_todaysTopics.isNotEmpty) ...[
            _buildSectionHeader(theme, "Today's Focus", Icons.today, _todaysTopics.length),
            const SizedBox(height: 8),
            _buildTodaysTopicsCard(theme),
            const SizedBox(height: 16),
          ],

          // Review Due
          if (_reviewDueTopics.isNotEmpty) ...[
            _buildSectionHeader(theme, 'Review Due', Icons.replay, _reviewDueTopics.length),
            const SizedBox(height: 8),
            _buildReviewDueCard(theme),
          ],

          // Empty state
          if (_todaysTopics.isEmpty && _reviewDueTopics.isEmpty && totalTopics > 0)
            _buildAllDoneCard(theme),

          if (totalTopics == 0)
            _buildGetStartedCard(theme),
        ],
      ),
    );
  }

  Widget _buildStreakCard(ThemeData theme) {
    return Card(
      color: theme.colorScheme.primaryContainer,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Text('🔥', style: TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${_streak.current} day${_streak.current == 1 ? '' : 's'} streak!',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Best: ${_streak.best} days',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (_streak.isAtRisk)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                decoration: BoxDecoration(
                  color: theme.colorScheme.error,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  'At Risk!',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onError,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressCard(ThemeData theme, int progress, int total, int completed) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.insights, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Overall Progress',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const Spacer(),
                Text(
                  '$progress%',
                  style: theme.textTheme.headlineSmall?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: LinearProgressIndicator(
                value: total > 0 ? completed / total : 0,
                minHeight: 12,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Completed $completed of $total topics',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: Colors.grey[600],
                  ),
                ),
                if (widget.exam.daysLeft != null)
                  Text(
                    '${widget.exam.daysLeft} days left',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: widget.exam.daysLeft! <= 7 ? Colors.orange : Colors.grey[600],
                      fontWeight: widget.exam.daysLeft! <= 7 ? FontWeight.bold : null,
                    ),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(ThemeData theme, String title, IconData icon, int count) {
    return Row(
      children: [
        Icon(icon, size: 20, color: theme.colorScheme.primary),
        const SizedBox(width: 8),
        Text(
          title,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
          decoration: BoxDecoration(
            color: theme.colorScheme.primaryContainer,
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text('$count', style: theme.textTheme.labelSmall),
        ),
      ],
    );
  }

  Widget _buildTodaysTopicsCard(ThemeData theme) {
    return Card(
      child: Column(
        children: _todaysTopics.map((item) {
          return ListTile(
            leading: Checkbox(
              value: item.topic.done,
              onChanged: (_) => _toggleTopic(item.topic, item.subject),
            ),
            title: Text(
              item.topic.title,
              style: TextStyle(
                decoration: item.topic.done ? TextDecoration.lineThrough : null,
                color: item.topic.done ? Colors.grey : null,
              ),
            ),
            subtitle: Text(item.subject.name),
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildReviewDueCard(ThemeData theme) {
    return Card(
      child: Column(
        children: _reviewDueTopics.take(5).map((item) {
          return ListTile(
            leading: IconButton(
              icon: const Icon(Icons.check_circle_outline),
              color: theme.colorScheme.secondary,
              onPressed: () => _markReviewed(item.topic),
            ),
            title: Text(item.topic.title),
            subtitle: Text('${item.subject.name} • Review #${item.topic.completions}'),
            dense: true,
          );
        }).toList(),
      ),
    );
  }

  Widget _buildAllDoneCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.check_circle, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'All caught up! 🎉',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'No pending topics or reviews for today.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildGetStartedCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          children: [
            Icon(Icons.library_add, size: 64, color: theme.colorScheme.primary),
            const SizedBox(height: 16),
            Text(
              'Get Started',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Add some subjects and topics from the Subjects tab to start tracking your progress!',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: Colors.grey[600],
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
