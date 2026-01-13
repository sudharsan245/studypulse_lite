import 'package:flutter/material.dart';
import '../models/exam.dart';
import '../models/subject.dart';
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
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final exam = await widget.storageService.getExam();
    final subjects = await widget.storageService.getSubjects();
    setState(() {
      _exam = exam;
      _subjects = subjects;
      _isLoading = false;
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
        content: Text('Are you sure you want to delete "${subject.name}"?'),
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
      setState(() {
        _subjects.removeWhere((s) => s.id == subject.id);
      });
      await widget.storageService.saveSubjects(_subjects);
    }
  }

  @override
  Widget build(BuildContext context) {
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
                  // Exam Info Card
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            _exam.name.isEmpty ? 'No Exam Set' : _exam.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                          const SizedBox(height: 8),
                          if (_exam.date != null) ...[
                            Text(
                              'Date: ${_formatDate(_exam.date!)}',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _getDaysLeftText(_exam.daysLeft),
                              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                    color: _getDaysLeftColor(_exam.daysLeft),
                                    fontWeight: FontWeight.bold,
                                  ),
                            ),
                          ] else
                            Text(
                              'No date set',
                              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: Colors.grey,
                                  ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                  // Subjects Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Subjects (${_subjects.length})',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  // Subjects List
                  if (_subjects.isEmpty)
                    const Card(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: Text(
                            'No subjects yet.\nTap + to add one.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                    )
                  else
                    ...(_subjects.map((subject) => Card(
                          margin: const EdgeInsets.only(bottom: 8),
                          child: ListTile(
                            title: Text(subject.name),
                            subtitle: Text(
                              '${subject.completedTopicsCount}/${subject.topics.length} topics completed',
                            ),
                            trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () => _deleteSubject(subject),
                            ),
                            onTap: () async {
                              await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => SubjectPage(
                                    subject: subject,
                                    storageService: widget.storageService,
                                    allSubjects: _subjects,
                                  ),
                                ),
                              );
                              setState(() {});
                            },
                          ),
                        ))),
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

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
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
