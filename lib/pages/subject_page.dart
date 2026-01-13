import 'package:flutter/material.dart';
import '../models/subject.dart';
import '../models/topic.dart';
import '../services/storage_service.dart';

class SubjectPage extends StatefulWidget {
  final Subject subject;
  final StorageService storageService;
  final List<Subject> allSubjects;

  const SubjectPage({
    super.key,
    required this.subject,
    required this.storageService,
    required this.allSubjects,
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
      );
      setState(() {
        widget.subject.topics.add(topic);
      });
      await _saveSubjects();
    }
  }

  Future<void> _deleteTopic(Topic topic) async {
    setState(() {
      widget.subject.topics.removeWhere((t) => t.id == topic.id);
    });
    await _saveSubjects();
  }

  Future<void> _toggleTopic(Topic topic) async {
    setState(() {
      topic.isCompleted = !topic.isCompleted;
    });
    await _saveSubjects();
  }

  @override
  Widget build(BuildContext context) {
    final topics = widget.subject.topics;
    final completedCount = topics.where((t) => t.isCompleted).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.subject.name),
      ),
      body: Column(
        children: [
          // Progress indicator
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Progress',
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                    Text(
                      '$completedCount/${topics.length} completed',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                LinearProgressIndicator(
                  value: topics.isEmpty ? 0 : completedCount / topics.length,
                  minHeight: 8,
                  borderRadius: BorderRadius.circular(4),
                ),
              ],
            ),
          ),
          const Divider(),
          // Topics list
          Expanded(
            child: topics.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.checklist,
                          size: 64,
                          color: Colors.grey[400],
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'No topics yet.\nTap + to add one.',
                          textAlign: TextAlign.center,
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    itemCount: topics.length,
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    itemBuilder: (context, index) {
                      final topic = topics[index];
                      return Card(
                        margin: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        child: ListTile(
                          leading: Checkbox(
                            value: topic.isCompleted,
                            onChanged: (_) => _toggleTopic(topic),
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
                          trailing: IconButton(
                            icon: const Icon(Icons.delete_outline),
                            onPressed: () => _deleteTopic(topic),
                          ),
                        ),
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
