import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../models/streak.dart';
import '../services/storage_service.dart';

class SubjectPage extends StatefulWidget {
  final Subject subject;
  final StorageService storageService;
  final List<Subject> allSubjects;
  final Function(Streak)? onStreakUpdate;

  const SubjectPage({
    super.key,
    required this.subject,
    required this.storageService,
    required this.allSubjects,
    this.onStreakUpdate,
  });

  @override
  State<SubjectPage> createState() => _SubjectPageState();
}

class _SubjectPageState extends State<SubjectPage> {
  Future<void> _saveSubjects() async {
    await widget.storageService.saveSubjects(widget.allSubjects);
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
      final topic = Topic(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        name: result,
        subjectId: widget.subject.id,
      );
      setState(() {
        widget.subject.topics.add(topic);
      });
      await _saveSubjects();
    }
  }

  Future<void> _deleteTopic(Topic topic, {bool showUndo = true}) async {
    final index = widget.subject.topics.indexOf(topic);
    
    setState(() {
      widget.subject.topics.removeWhere((t) => t.id == topic.id);
    });
    await _saveSubjects();

    if (showUndo && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Deleted "${topic.name}"'),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () async {
              setState(() {
                widget.subject.topics.insert(index, topic);
              });
              await _saveSubjects();
            },
          ),
        ),
      );
    }
  }

  Future<void> _toggleTopic(Topic topic) async {
    final wasCompleted = topic.isCompleted;
    
    setState(() {
      if (wasCompleted) {
        topic.markIncomplete();
      } else {
        topic.markCompleted();
      }
    });
    await _saveSubjects();

    // Record activity for streak if completing a topic
    if (!wasCompleted) {
      final updatedStreak = await widget.storageService.recordActivity();
      widget.onStreakUpdate?.call(updatedStreak);
    }
  }

  Future<void> _editTopicName(Topic topic) async {
    final controller = TextEditingController(text: topic.name);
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
          textCapitalization: TextCapitalization.sentences,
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

    if (result != null && result.isNotEmpty && result != topic.name) {
      setState(() {
        topic.name = result;
      });
      await _saveSubjects();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // Sort topics: pending first, then completed
    final sortedTopics = widget.subject.sortedTopics;
    final completedCount = widget.subject.completedTopicsCount;
    final totalCount = widget.subject.totalTopicsCount;
    final percentage = totalCount == 0 ? 0 : (completedCount * 100 / totalCount).toInt();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(widget.subject.icon, size: 24),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                widget.subject.name,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          // Progress indicator
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.3),
            ),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Row(
                      children: [
                        Text(
                          '$percentage%',
                          style: theme.textTheme.titleLarge?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '($completedCount/$totalCount)',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: LinearProgressIndicator(
                    value: widget.subject.progressPercentage,
                    minHeight: 12,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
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
                        Icon(
                          Icons.checklist,
                          size: 80,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No topics yet',
                          style: theme.textTheme.headlineSmall?.copyWith(
                            color: Colors.grey[500],
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Tap + to add your first topic',
                          style: theme.textTheme.bodyLarge?.copyWith(
                            color: Colors.grey[400],
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: sortedTopics.length,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    itemBuilder: (context, index) {
                      final topic = sortedTopics[index];
                      final isPending = !topic.isCompleted;
                      
                      // Show separator between pending and completed
                      Widget? separator;
                      if (index > 0 && isPending == false) {
                        final prevTopic = sortedTopics[index - 1];
                        if (!prevTopic.isCompleted == true) {
                          separator = Padding(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                const Expanded(child: Divider()),
                                Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Text(
                                    'Completed',
                                    style: theme.textTheme.labelSmall?.copyWith(
                                      color: Colors.grey,
                                    ),
                                  ),
                                ),
                                const Expanded(child: Divider()),
                              ],
                            ),
                          );
                        }
                      }

                      return Column(
                        children: [
                          if (separator != null) separator,
                          Dismissible(
                            key: Key(topic.id),
                            direction: DismissDirection.endToStart,
                            confirmDismiss: (_) async {
                              return await showDialog<bool>(
                                context: context,
                                builder: (context) => AlertDialog(
                                  title: const Text('Delete Topic'),
                                  content: Text('Delete "${topic.name}"?'),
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
                            onDismissed: (_) => _deleteTopic(topic),
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.error,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(
                                Icons.delete,
                                color: theme.colorScheme.onError,
                              ),
                            ),
                            child: Card(
                              margin: const EdgeInsets.symmetric(vertical: 4),
                              child: ListTile(
                                leading: Checkbox(
                                  value: topic.isCompleted,
                                  onChanged: (_) => _toggleTopic(topic),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(4),
                                  ),
                                ),
                                title: Text(
                                  topic.name,
                                  style: TextStyle(
                                    decoration: topic.isCompleted
                                        ? TextDecoration.lineThrough
                                        : null,
                                    color: topic.isCompleted ? Colors.grey : null,
                                  ),
                                ),
                                subtitle: topic.completions > 0
                                    ? Text(
                                        'Reviewed ${topic.completions} time${topic.completions == 1 ? '' : 's'}',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: Colors.grey,
                                        ),
                                      )
                                    : null,
                                trailing: PopupMenuButton<String>(
                                  onSelected: (value) async {
                                    if (value == 'edit') {
                                      await _editTopicName(topic);
                                    } else if (value == 'delete') {
                                      await _deleteTopic(topic);
                                    }
                                  },
                                  itemBuilder: (context) => [
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: Row(
                                        children: [
                                          Icon(Icons.edit, size: 20),
                                          SizedBox(width: 8),
                                          Text('Edit'),
                                        ],
                                      ),
                                    ),
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: Row(
                                        children: [
                                          Icon(Icons.delete, size: 20),
                                          SizedBox(width: 8),
                                          Text('Delete'),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                                onLongPress: () => _editTopicName(topic),
                              ),
                            ),
                          ),
                        ],
                      );
                    },
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addTopic,
        icon: const Icon(Icons.add),
        label: const Text('Add Topic'),
      ),
    );
  }
}
