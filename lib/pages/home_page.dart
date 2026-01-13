import 'package:flutter/material.dart';
import '../models/exam.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../models/streak.dart';
import '../services/storage_service.dart';
import 'subject_page.dart';
import 'settings_page.dart';

class HomePage extends StatefulWidget {
  final StorageService storageService;

  const HomePage({super.key, required this.storageService});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  Exam _exam = Exam();
  List<Subject> _subjects = [];
  Streak _streak = Streak();
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final exam = await widget.storageService.getExam();
    final subjects = await widget.storageService.getSubjects();
    final streak = await widget.storageService.getStreak();
    setState(() {
      _exam = exam;
      _subjects = subjects;
      _streak = streak;
      _isLoading = false;
    });
  }

  // Calculate totals across all subjects
  int get _totalTopics => _subjects.fold(0, (sum, s) => sum + s.totalTopicsCount);
  int get _completedTopics => _subjects.fold(0, (sum, s) => sum + s.completedTopicsCount);
  double get _overallProgress => _totalTopics == 0 ? 0.0 : _completedTopics / _totalTopics;

  // Get pending topics for "Today's Topics" (3-5 items)
  List<({Topic topic, Subject subject})> get _todaysTopics {
    final pending = <({Topic topic, Subject subject})>[];
    for (final subject in _subjects) {
      for (final topic in subject.pendingTopics) {
        pending.add((topic: topic, subject: subject));
        if (pending.length >= 5) break;
      }
      if (pending.length >= 5) break;
    }
    return pending.take(5).toList();
  }

  // Get topics due for review
  List<({Topic topic, Subject subject})> get _reviewDueTopics {
    final due = <({Topic topic, Subject subject})>[];
    for (final subject in _subjects) {
      for (final topic in subject.topicsDueForReview) {
        due.add((topic: topic, subject: subject));
      }
    }
    return due;
  }

  Future<void> _addSubject() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Subject'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Subject Name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Add'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty) {
      final subject = Subject(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: result,
        icon: Subject.getIconForName(result),
      );
      setState(() {
        _subjects.add(subject);
      });
      await widget.storageService.saveSubjects(_subjects);
    }
  }

  Future<void> _deleteSubject(Subject subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subject'),
        content: Text(
          'Are you sure you want to delete "${subject.name}" and all its ${subject.topics.length} topics?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm == true) {
      final deletedSubject = subject;
      final index = _subjects.indexOf(subject);
      
      setState(() {
        _subjects.removeWhere((s) => s.id == subject.id);
      });
      await widget.storageService.saveSubjects(_subjects);

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Deleted "${deletedSubject.name}"'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () async {
                setState(() {
                  _subjects.insert(index, deletedSubject);
                });
                await widget.storageService.saveSubjects(_subjects);
              },
            ),
          ),
        );
      }
    }
  }

  Future<void> _editSubjectName(Subject subject) async {
    final controller = TextEditingController(text: subject.name);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Subject'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Subject Name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.words,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Save'),
          ),
        ],
      ),
    );

    if (result != null && result.isNotEmpty && result != subject.name) {
      setState(() {
        subject.name = result;
        subject.icon = Subject.getIconForName(result);
      });
      await widget.storageService.saveSubjects(_subjects);
    }
  }

  Future<void> _toggleTopicFromHome(Topic topic, Subject subject) async {
    final wasCompleted = topic.isCompleted;
    
    setState(() {
      if (wasCompleted) {
        topic.markIncomplete();
      } else {
        topic.markCompleted();
      }
    });
    
    await widget.storageService.saveSubjects(_subjects);
    
    // Record activity for streak if completing a topic
    if (!wasCompleted) {
      final updatedStreak = await widget.storageService.recordActivity();
      setState(() {
        _streak = updatedStreak;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    
    return Scaffold(
      appBar: AppBar(
        title: const Text('StudyPulse Lite'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => SettingsPage(
                    storageService: widget.storageService,
                    exam: _exam,
                  ),
                ),
              );
              _loadData();
            },
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadData,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  // Streak Card
                  if (_streak.currentStreak > 0 || _streak.bestStreak > 0)
                    _buildStreakCard(theme),
                  
                  // Exam Info Card with Progress
                  _buildExamCard(theme),
                  
                  const SizedBox(height: 16),
                  
                  // Overall Progress Dashboard
                  if (_totalTopics > 0) ...[
                    _buildProgressDashboard(theme),
                    const SizedBox(height: 16),
                  ],
                  
                  // Today's Topics Section
                  if (_todaysTopics.isNotEmpty) ...[
                    _buildTodaysTopicsSection(theme),
                    const SizedBox(height: 16),
                  ],
                  
                  // Review Due Section
                  if (_reviewDueTopics.isNotEmpty) ...[
                    _buildReviewDueSection(theme),
                    const SizedBox(height: 16),
                  ],
                  
                  // Subjects Section
                  _buildSubjectsSection(theme),
                ],
              ),
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSubject,
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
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
                    'Current Streak: ${_streak.currentStreak} day${_streak.currentStreak == 1 ? '' : 's'}',
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Best: ${_streak.bestStreak} day${_streak.bestStreak == 1 ? '' : 's'}',
                    style: theme.textTheme.bodyMedium,
                  ),
                ],
              ),
            ),
            if (_streak.isAtRisk && !_streak.wasActiveToday)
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

  Widget _buildExamCard(ThemeData theme) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.school, color: theme.colorScheme.primary),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _exam.name.isEmpty ? 'No Exam Set' : _exam.name,
                    style: theme.textTheme.headlineSmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (_exam.date != null) ...[
              Text(
                'Date: ${_formatDate(_exam.date!)}',
                style: theme.textTheme.bodyLarge,
              ),
              const SizedBox(height: 4),
              Text(
                _getDaysLeftText(_exam.daysLeft),
                style: theme.textTheme.titleMedium?.copyWith(
                  color: _getDaysLeftColor(_exam.daysLeft),
                  fontWeight: FontWeight.bold,
                ),
              ),
            ] else
              Text(
                'No date set',
                style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressDashboard(ThemeData theme) {
    final percentage = (_overallProgress * 100).toInt();
    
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
                  '$percentage%',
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
                value: _overallProgress,
                minHeight: 12,
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Completed $_completedTopics of $_totalTopics topics',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTodaysTopicsSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.today, color: theme.colorScheme.primary, size: 20),
            const SizedBox(width: 8),
            Text(
              "Today's Focus",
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
              child: Text(
                '${_todaysTopics.length}',
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: _todaysTopics.map((item) {
              return ListTile(
                leading: Checkbox(
                  value: item.topic.isCompleted,
                  onChanged: (_) => _toggleTopicFromHome(item.topic, item.subject),
                ),
                title: Text(
                  item.topic.name,
                  style: TextStyle(
                    decoration: item.topic.isCompleted ? TextDecoration.lineThrough : null,
                    color: item.topic.isCompleted ? Colors.grey : null,
                  ),
                ),
                subtitle: Text(item.subject.name),
                dense: true,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildReviewDueSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(Icons.replay, color: theme.colorScheme.secondary, size: 20),
            const SizedBox(width: 8),
            Text(
              'Review Due Today',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(width: 8),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
              decoration: BoxDecoration(
                color: theme.colorScheme.secondaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                '${_reviewDueTopics.length}',
                style: theme.textTheme.labelSmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Card(
          child: Column(
            children: _reviewDueTopics.take(5).map((item) {
              return ListTile(
                leading: IconButton(
                  icon: const Icon(Icons.check_circle_outline),
                  color: theme.colorScheme.secondary,
                  onPressed: () async {
                    setState(() {
                      item.topic.markReviewed();
                    });
                    await widget.storageService.saveSubjects(_subjects);
                    final updatedStreak = await widget.storageService.recordActivity();
                    setState(() {
                      _streak = updatedStreak;
                    });
                  },
                ),
                title: Text(item.topic.name),
                subtitle: Text('${item.subject.name} • Review #${item.topic.completions}'),
                dense: true,
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildSubjectsSection(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(
              'Subjects (${_subjects.length})',
              style: theme.textTheme.titleLarge,
            ),
          ],
        ),
        const SizedBox(height: 12),
        if (_subjects.isEmpty)
          Card(
            child: Padding(
              padding: const EdgeInsets.all(32),
              child: Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.library_books_outlined,
                      size: 64,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No subjects yet.\nTap + to add your first subject.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyLarge?.copyWith(
                        color: Colors.grey[600],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          )
        else
          ...(_subjects.map((subject) => Dismissible(
                key: Key(subject.id),
                direction: DismissDirection.endToStart,
                confirmDismiss: (_) async {
                  return await showDialog<bool>(
                    context: context,
                    builder: (context) => AlertDialog(
                      title: const Text('Delete Subject'),
                      content: Text('Delete "${subject.name}"?'),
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
                },
                onDismissed: (_) async {
                  final index = _subjects.indexOf(subject);
                  setState(() {
                    _subjects.remove(subject);
                  });
                  await widget.storageService.saveSubjects(_subjects);
                  
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text('Deleted "${subject.name}"'),
                        action: SnackBarAction(
                          label: 'Undo',
                          onPressed: () async {
                            setState(() {
                              _subjects.insert(index, subject);
                            });
                            await widget.storageService.saveSubjects(_subjects);
                          },
                        ),
                      ),
                    );
                  }
                },
                background: Container(
                  alignment: Alignment.centerRight,
                  padding: const EdgeInsets.only(right: 16),
                  color: theme.colorScheme.error,
                  child: Icon(
                    Icons.delete,
                    color: theme.colorScheme.onError,
                  ),
                ),
                child: Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Icon(
                        subject.icon,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                    title: Text(subject.name),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${subject.completedTopicsCount}/${subject.topics.length} topics completed',
                        ),
                        const SizedBox(height: 4),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(4),
                          child: LinearProgressIndicator(
                            value: subject.progressPercentage,
                            minHeight: 4,
                          ),
                        ),
                      ],
                    ),
                    trailing: PopupMenuButton<String>(
                      onSelected: (value) async {
                        if (value == 'edit') {
                          await _editSubjectName(subject);
                        } else if (value == 'delete') {
                          await _deleteSubject(subject);
                        }
                      },
                      itemBuilder: (context) => [
                        const PopupMenuItem(
                          value: 'edit',
                          child: Row(
                            children: [
                              Icon(Icons.edit),
                              SizedBox(width: 8),
                              Text('Edit'),
                            ],
                          ),
                        ),
                        const PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(Icons.delete),
                              SizedBox(width: 8),
                              Text('Delete'),
                            ],
                          ),
                        ),
                      ],
                    ),
                    onTap: () async {
                      await Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => SubjectPage(
                            subject: subject,
                            storageService: widget.storageService,
                            allSubjects: _subjects,
                            onStreakUpdate: (streak) {
                              setState(() {
                                _streak = streak;
                              });
                            },
                          ),
                        ),
                      );
                      _loadData();
                    },
                    onLongPress: () => _editSubjectName(subject),
                  ),
                ),
              ))),
      ],
    );
  }

  String _formatDate(DateTime date) {
    final months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 
                    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return '${date.day} ${months[date.month - 1]} ${date.year}';
  }

  String _getDaysLeftText(int? daysLeft) {
    if (daysLeft == null) return '';
    if (daysLeft < 0) return 'Exam was ${-daysLeft} days ago';
    if (daysLeft == 0) return 'Exam is TODAY!';
    if (daysLeft == 1) return '1 day left';
    return '$daysLeft days left';
  }

  Color _getDaysLeftColor(int? daysLeft) {
    if (daysLeft == null) return Colors.grey;
    if (daysLeft < 0) return Colors.grey;
    if (daysLeft <= 3) return Colors.red;
    if (daysLeft <= 7) return Colors.orange;
    return Colors.green;
  }
}
