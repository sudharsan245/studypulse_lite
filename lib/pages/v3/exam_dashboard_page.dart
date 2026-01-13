import 'package:flutter/material.dart';
import '../../models/hive/exam_model.dart';
import '../../services/database_service.dart';
import 'tabs/dashboard_tab.dart';
import 'tabs/subjects_tab.dart';
import 'tabs/insights_tab.dart';
import 'tabs/tools_tab.dart';
import 'exam_settings_page.dart';

class ExamDashboardPage extends StatefulWidget {
  final DatabaseService databaseService;
  final ExamModel exam;

  const ExamDashboardPage({
    super.key,
    required this.databaseService,
    required this.exam,
  });

  @override
  State<ExamDashboardPage> createState() => _ExamDashboardPageState();
}

class _ExamDashboardPageState extends State<ExamDashboardPage> {
  int _currentIndex = 0;

  void _refreshState() {
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final tabs = [
      DashboardTab(
        databaseService: widget.databaseService,
        exam: widget.exam,
        onRefresh: _refreshState,
      ),
      SubjectsTab(
        databaseService: widget.databaseService,
        exam: widget.exam,
        onRefresh: _refreshState,
      ),
      InsightsTab(
        databaseService: widget.databaseService,
        exam: widget.exam,
      ),
      ToolsTab(
        databaseService: widget.databaseService,
        exam: widget.exam,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.exam.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ExamSettingsPage(
                    databaseService: widget.databaseService,
                    exam: widget.exam,
                  ),
                ),
              );
              _refreshState();
            },
          ),
        ],
      ),
      body: tabs[_currentIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _currentIndex,
        onDestinationSelected: (index) {
          setState(() {
            _currentIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Today',
          ),
          NavigationDestination(
            icon: Icon(Icons.library_books_outlined),
            selectedIcon: Icon(Icons.library_books),
            label: 'Subjects',
          ),
          NavigationDestination(
            icon: Icon(Icons.insights_outlined),
            selectedIcon: Icon(Icons.insights),
            label: 'Insights',
          ),
          NavigationDestination(
            icon: Icon(Icons.build_outlined),
            selectedIcon: Icon(Icons.build),
            label: 'Tools',
          ),
        ],
      ),
    );
  }
}
