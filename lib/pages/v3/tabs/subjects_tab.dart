import 'package:flutter/material.dart';
import '../../../models/hive/exam_model.dart';
import '../../../models/hive/subject_model.dart';
import '../../../models/hive/topic_model.dart';
import '../../../services/database_service.dart';

class SubjectsTab extends StatefulWidget {
  final DatabaseService databaseService;
  final ExamModel exam;
  final VoidCallback onRefresh;

  const SubjectsTab({
    super.key,
    required this.databaseService,
    required this.exam,
    required this.onRefresh,
  });

  @override
  State<SubjectsTab> createState() => _SubjectsTabState();
}

class _SubjectsTabState extends State<SubjectsTab> {
  List<SubjectModel> _subjects = [];
  SubjectModel? _selectedSubject;

  @override
  void initState() {
    super.initState();
    _loadSubjects();
  }

  void _loadSubjects() {
    setState(() {
      _subjects = widget.databaseService.getSubjectsForExam(widget.exam.id);
    });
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
      await widget.databaseService.createSubject(
        examId: widget.exam.id,
        name: result,
        iconCodePoint: _getIconForName(result),
      );
      _loadSubjects();
      widget.onRefresh();
    }
  }

  int _getIconForName(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('math')) return Icons.calculate.codePoint;
    if (lowerName.contains('physics')) return Icons.science.codePoint;
    if (lowerName.contains('chemistry')) return Icons.biotech.codePoint;
    if (lowerName.contains('biology')) return Icons.eco.codePoint;
    if (lowerName.contains('english')) return Icons.menu_book.codePoint;
    if (lowerName.contains('history')) return Icons.history_edu.codePoint;
    if (lowerName.contains('computer')) return Icons.computer.codePoint;
    return Icons.book.codePoint;
  }

  IconData _getIconFromCodePoint(int codePoint) {
    // Map code points to constant icons for tree shaking
    if (codePoint == Icons.calculate.codePoint) return Icons.calculate;
    if (codePoint == Icons.science.codePoint) return Icons.science;
    if (codePoint == Icons.biotech.codePoint) return Icons.biotech;
    if (codePoint == Icons.eco.codePoint) return Icons.eco;
    if (codePoint == Icons.menu_book.codePoint) return Icons.menu_book;
    if (codePoint == Icons.history_edu.codePoint) return Icons.history_edu;
    if (codePoint == Icons.computer.codePoint) return Icons.computer;
    return Icons.book;
  }

  Future<void> _deleteSubject(SubjectModel subject) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Subject'),
        content: Text('Delete "${subject.name}" and all its topics?'),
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
      await widget.databaseService.deleteSubject(subject.id);
      _loadSubjects();
      if (_selectedSubject?.id == subject.id) {
        setState(() {
          _selectedSubject = null;
        });
      }
      widget.onRefresh();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (_selectedSubject != null) {
      return _buildTopicsView(theme);
    }

    return _buildSubjectsView(theme);
  }

  Widget _buildSubjectsView(ThemeData theme) {
    return Scaffold(
      body: _subjects.isEmpty
          ? _buildEmptyState(theme)
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _subjects.length,
              itemBuilder: (context, index) {
                final subject = _subjects[index];
                final topics = widget.databaseService.getTopicsForSubject(subject.id);
                final completed = topics.where((t) => t.done).length;
                final progress = topics.isEmpty ? 0.0 : completed / topics.length;

                return Dismissible(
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
                    await widget.databaseService.deleteSubject(subject.id);
                    _loadSubjects();
                    widget.onRefresh();
                  },
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 16),
                    color: theme.colorScheme.error,
                    child: Icon(Icons.delete, color: theme.colorScheme.onError),
                  ),
                  child: Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: theme.colorScheme.primaryContainer,
                        child: Icon(
                          _getIconFromCodePoint(subject.iconCodePoint),
                          color: theme.colorScheme.primary,
                        ),
                      ),
                      title: Text(subject.name),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('$completed/${topics.length} completed'),
                          const SizedBox(height: 4),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: progress,
                              minHeight: 4,
                            ),
                          ),
                        ],
                      ),
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () {
                        setState(() {
                          _selectedSubject = subject;
                        });
                      },
                      onLongPress: () => _deleteSubject(subject),
                    ),
                  ),
                );
              },
            ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addSubject,
        icon: const Icon(Icons.add),
        label: const Text('Add Subject'),
      ),
    );
  }

  Widget _buildEmptyState(ThemeData theme) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.library_books_outlined, size: 80, color: Colors.grey[300]),
          const SizedBox(height: 16),
          Text(
            'No subjects yet',
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.grey[500]),
          ),
          const SizedBox(height: 8),
          Text(
            'Add your first subject to get started',
            style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }

  Widget _buildTopicsView(ThemeData theme) {
    final topics = widget.databaseService.getTopicsForSubject(_selectedSubject!.id);
    final pending = topics.where((t) => !t.done).toList();
    final completed = topics.where((t) => t.done).toList();
    final sortedTopics = [...pending, ...completed];

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            setState(() {
              _selectedSubject = null;
            });
          },
        ),
        title: Text(_selectedSubject!.name),
        automaticallyImplyLeading: false,
      ),
      body: Column(
        children: [
          // Progress header
          Container(
            padding: const EdgeInsets.all(16),
            color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            child: Row(
              children: [
                Text(
                  '${completed.length}/${topics.length} completed',
                  style: theme.textTheme.titleMedium,
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: topics.isEmpty ? 0 : completed.length / topics.length,
                      minHeight: 8,
                    ),
                  ),
                ),
              ],
            ),
          ),
          // Topics list
          Expanded(
            child: sortedTopics.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.checklist, size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 16),
                        Text('No topics yet', style: theme.textTheme.titleMedium),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(8),
                    itemCount: sortedTopics.length,
                    itemBuilder: (context, index) {
                      final topic = sortedTopics[index];
                      return _buildTopicTile(topic, theme);
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addTopic(),
        icon: const Icon(Icons.add),
        label: const Text('Add Topic'),
      ),
    );
  }

  Widget _buildTopicTile(TopicModel topic, ThemeData theme) {
    return Dismissible(
      key: Key(topic.id),
      direction: DismissDirection.endToStart,
      confirmDismiss: (_) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Topic'),
            content: Text('Delete "${topic.title}"?'),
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
        await widget.databaseService.deleteTopic(topic.id);
        setState(() {});
        widget.onRefresh();
      },
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        margin: const EdgeInsets.symmetric(vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.error,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Icon(Icons.delete, color: theme.colorScheme.onError),
      ),
      child: Card(
        margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
        child: ListTile(
          leading: Checkbox(
            value: topic.done,
            onChanged: (_) async {
              if (topic.done) {
                topic.markIncomplete();
              } else {
                topic.markCompleted();
                await widget.databaseService.recordActivity(widget.exam.id);
                await widget.databaseService.logTopicCompleted(
                  widget.exam.id,
                  _selectedSubject!.id,
                );
              }
              await widget.databaseService.updateTopic(topic);
              setState(() {});
              widget.onRefresh();
            },
          ),
          title: Text(
            topic.title,
            style: TextStyle(
              decoration: topic.done ? TextDecoration.lineThrough : null,
              color: topic.done ? Colors.grey : null,
            ),
          ),
          subtitle: topic.completions > 0
              ? Text('Reviewed ${topic.completions} times')
              : null,
          onLongPress: () => _editTopic(topic),
        ),
      ),
    );
  }

  Future<void> _addTopic() async {
    final controller = TextEditingController();
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add Topic'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Topic Name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
          textCapitalization: TextCapitalization.sentences,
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
      await widget.databaseService.createTopic(
        subjectId: _selectedSubject!.id,
        title: result,
      );
      setState(() {});
      widget.onRefresh();
    }
  }

  Future<void> _editTopic(TopicModel topic) async {
    final controller = TextEditingController(text: topic.title);
    final result = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Edit Topic'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(
            labelText: 'Topic Name',
            border: OutlineInputBorder(),
          ),
          autofocus: true,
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

    if (result != null && result.isNotEmpty && result != topic.title) {
      topic.title = result;
      await widget.databaseService.updateTopic(topic);
      setState(() {});
    }
  }
}
