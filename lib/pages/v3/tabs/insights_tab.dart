import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../../models/hive/exam_model.dart';
import '../../../services/database_service.dart';

class InsightsTab extends StatefulWidget {
  final DatabaseService databaseService;
  final ExamModel exam;

  const InsightsTab({
    super.key,
    required this.databaseService,
    required this.exam,
  });

  @override
  State<InsightsTab> createState() => _InsightsTabState();
}

class _InsightsTabState extends State<InsightsTab> {
  late Map<String, dynamic> _stats;
  int _chartDays = 7;

  @override
  void initState() {
    super.initState();
    _loadStats();
  }

  void _loadStats() {
    _stats = widget.databaseService.getExamStats(widget.exam.id);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    _loadStats();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Summary Stats
        _buildSummaryCard(theme),
        const SizedBox(height: 16),

        // Daily Completion Chart
        _buildCompletionChartCard(theme),
        const SizedBox(height: 16),

        // Subject Breakdown
        _buildSubjectBreakdownCard(theme),
        const SizedBox(height: 16),

        // Streak Stats
        _buildStreakCard(theme),
      ],
    );
  }

  Widget _buildSummaryCard(ThemeData theme) {
    final total = _stats['totalTopics'] as int;
    final completed = _stats['completedTopics'] as int;
    final pending = _stats['pendingTopics'] as int;
    final review = _stats['reviewDue'] as int;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Study Overview',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(child: _buildStatTile(theme, 'Total', total, Icons.library_books, Colors.blue)),
                Expanded(child: _buildStatTile(theme, 'Done', completed, Icons.check_circle, Colors.green)),
                Expanded(child: _buildStatTile(theme, 'Pending', pending, Icons.pending, Colors.orange)),
                Expanded(child: _buildStatTile(theme, 'Review', review, Icons.replay, Colors.purple)),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStatTile(ThemeData theme, String label, int value, IconData icon, Color color) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: color.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(icon, color: color, size: 24),
        ),
        const SizedBox(height: 8),
        Text(
          '$value',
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

  Widget _buildCompletionChartCard(ThemeData theme) {
    final logs = widget.databaseService.getStudyLogsForExam(widget.exam.id, days: _chartDays);
    
    // Create data points for last N days
    final now = DateTime.now();
    final spots = <FlSpot>[];
    final labels = <String>[];
    
    for (int i = _chartDays - 1; i >= 0; i--) {
      final date = now.subtract(Duration(days: i));
      final dayStart = DateTime(date.year, date.month, date.day);
      
      final log = logs.where((l) =>
          l.date.year == dayStart.year &&
          l.date.month == dayStart.month &&
          l.date.day == dayStart.day).firstOrNull;
      
      spots.add(FlSpot((_chartDays - 1 - i).toDouble(), (log?.topicsCompleted ?? 0).toDouble()));
      labels.add('${date.day}/${date.month}');
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Topics Completed',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                ToggleButtons(
                  isSelected: [_chartDays == 7, _chartDays == 14, _chartDays == 30],
                  onPressed: (index) {
                    setState(() {
                      _chartDays = [7, 14, 30][index];
                    });
                  },
                  borderRadius: BorderRadius.circular(8),
                  constraints: const BoxConstraints(minWidth: 48, minHeight: 32),
                  children: const [
                    Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('7d')),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('14d')),
                    Padding(padding: EdgeInsets.symmetric(horizontal: 8), child: Text('30d')),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 24),
            SizedBox(
              height: 200,
              child: spots.every((s) => s.y == 0)
                  ? Center(
                      child: Text(
                        'No activity data yet',
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: Colors.grey,
                        ),
                      ),
                    )
                  : LineChart(
                      LineChartData(
                        gridData: FlGridData(
                          show: true,
                          drawVerticalLine: false,
                          horizontalInterval: 1,
                          getDrawingHorizontalLine: (value) => FlLine(
                            color: Colors.grey.withValues(alpha: 0.2),
                            strokeWidth: 1,
                          ),
                        ),
                        titlesData: FlTitlesData(
                          leftTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 30,
                              getTitlesWidget: (value, meta) {
                                if (value == value.roundToDouble()) {
                                  return Text(
                                    value.toInt().toString(),
                                    style: const TextStyle(fontSize: 10),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                          bottomTitles: AxisTitles(
                            sideTitles: SideTitles(
                              showTitles: true,
                              reservedSize: 22,
                              interval: (_chartDays / 5).ceilToDouble(),
                              getTitlesWidget: (value, meta) {
                                final index = value.toInt();
                                if (index >= 0 && index < labels.length) {
                                  return Text(
                                    labels[index],
                                    style: const TextStyle(fontSize: 10),
                                  );
                                }
                                return const SizedBox();
                              },
                            ),
                          ),
                          topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                        ),
                        borderData: FlBorderData(show: false),
                        lineBarsData: [
                          LineChartBarData(
                            spots: spots,
                            isCurved: true,
                            color: theme.colorScheme.primary,
                            barWidth: 3,
                            isStrokeCapRound: true,
                            dotData: FlDotData(
                              show: true,
                              getDotPainter: (spot, percent, barData, index) {
                                return FlDotCirclePainter(
                                  radius: 4,
                                  color: theme.colorScheme.primary,
                                  strokeWidth: 2,
                                  strokeColor: Colors.white,
                                );
                              },
                            ),
                            belowBarData: BarAreaData(
                              show: true,
                              color: theme.colorScheme.primary.withValues(alpha: 0.1),
                            ),
                          ),
                        ],
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSubjectBreakdownCard(ThemeData theme) {
    final subjectStats = _stats['subjectStats'] as Map<String, Map<String, int>>;
    
    if (subjectStats.isEmpty) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Center(
            child: Text(
              'Add subjects to see breakdown',
              style: theme.textTheme.bodyMedium?.copyWith(color: Colors.grey),
            ),
          ),
        ),
      );
    }

    final sections = <PieChartSectionData>[];
    final colors = [
      Colors.blue,
      Colors.green,
      Colors.orange,
      Colors.purple,
      Colors.red,
      Colors.teal,
      Colors.pink,
      Colors.indigo,
    ];

    int colorIndex = 0;
    subjectStats.forEach((name, stats) {
      final completed = stats['completed'] ?? 0;
      if (completed > 0) {
        sections.add(PieChartSectionData(
          value: completed.toDouble(),
          title: '$completed',
          color: colors[colorIndex % colors.length],
          radius: 60,
          titleStyle: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ));
      }
      colorIndex++;
    });

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Completion by Subject',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                SizedBox(
                  width: 140,
                  height: 140,
                  child: sections.isEmpty
                      ? Center(
                          child: Text('No data', style: TextStyle(color: Colors.grey[400])),
                        )
                      : PieChart(
                          PieChartData(
                            sections: sections,
                            centerSpaceRadius: 30,
                            sectionsSpace: 2,
                          ),
                        ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ...subjectStats.entries.take(5).map((entry) {
                        final index = subjectStats.keys.toList().indexOf(entry.key);
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Container(
                                width: 12,
                                height: 12,
                                decoration: BoxDecoration(
                                  color: colors[index % colors.length],
                                  borderRadius: BorderRadius.circular(2),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  entry.key,
                                  style: theme.textTheme.bodySmall,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ),
                              Text(
                                '${entry.value['completed']}/${entry.value['total']}',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStreakCard(ThemeData theme) {
    final streak = widget.databaseService.getStreakForExam(widget.exam.id);
    
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Streak Stats',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text('🔥', style: TextStyle(fontSize: 32)),
                        const SizedBox(height: 8),
                        Text(
                          '${streak.current}',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Current Streak', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondaryContainer,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      children: [
                        const Text('🏆', style: TextStyle(fontSize: 32)),
                        const SizedBox(height: 8),
                        Text(
                          '${streak.best}',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text('Best Streak', style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
