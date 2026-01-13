import 'dart:convert';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';
import '../models/hive/exam_model.dart';
import '../models/hive/subject_model.dart';
import '../models/hive/topic_model.dart';
import '../models/hive/streak_model.dart';
import '../models/hive/study_log_model.dart';
import '../models/hive/app_settings_model.dart';
import '../models/hive/hive_adapters.dart';

class DatabaseService {
  static const String _examsBox = 'exams';
  static const String _subjectsBox = 'subjects';
  static const String _topicsBox = 'topics';
  static const String _streaksBox = 'streaks';
  static const String _studyLogsBox = 'studyLogs';
  static const String _settingsBox = 'settings';
  static const String _settingsKey = 'appSettings';

  late Box<ExamModel> _examsBoxInstance;
  late Box<SubjectModel> _subjectsBoxInstance;
  late Box<TopicModel> _topicsBoxInstance;
  late Box<StreakModel> _streaksBoxInstance;
  late Box<StudyLogModel> _studyLogsBoxInstance;
  late Box<AppSettingsModel> _settingsBoxInstance;

  final _uuid = const Uuid();

  /// Initialize Hive and register adapters
  Future<void> init() async {
    await Hive.initFlutter();
    
    // Register adapters
    registerHiveAdapters();
    
    // Open boxes
    _examsBoxInstance = await Hive.openBox<ExamModel>(_examsBox);
    _subjectsBoxInstance = await Hive.openBox<SubjectModel>(_subjectsBox);
    _topicsBoxInstance = await Hive.openBox<TopicModel>(_topicsBox);
    _streaksBoxInstance = await Hive.openBox<StreakModel>(_streaksBox);
    _studyLogsBoxInstance = await Hive.openBox<StudyLogModel>(_studyLogsBox);
    _settingsBoxInstance = await Hive.openBox<AppSettingsModel>(_settingsBox);
    
    // Migrate from SharedPreferences if needed
    await _migrateFromSharedPreferences();
  }

  /// Migrate data from old SharedPreferences storage
  Future<void> _migrateFromSharedPreferences() async {
    final prefs = await SharedPreferences.getInstance();
    
    // Check if migration already done
    final migrated = prefs.getBool('hive_migrated') ?? false;
    if (migrated) return;
    
    try {
      // Migrate exam
      final examJson = prefs.getString('exam');
      if (examJson != null) {
        final examData = json.decode(examJson) as Map<String, dynamic>;
        final examId = _uuid.v4();
        
        final exam = ExamModel(
          id: examId,
          name: examData['name'] as String? ?? 'My Exam',
          date: examData['date'] != null 
              ? DateTime.tryParse(examData['date'] as String)
              : null,
        );
        await _examsBoxInstance.put(examId, exam);
        
        // Migrate subjects
        final subjectsJson = prefs.getString('subjects');
        if (subjectsJson != null) {
          final subjectsList = json.decode(subjectsJson) as List<dynamic>;
          
          for (final subjectData in subjectsList) {
            final subjectMap = subjectData as Map<String, dynamic>;
            final subjectId = subjectMap['id'] as String? ?? _uuid.v4();
            
            final subject = SubjectModel(
              id: subjectId,
              examId: examId,
              name: subjectMap['name'] as String? ?? 'Subject',
              iconCodePoint: subjectMap['iconCodePoint'] as int? ?? 0xe02f,
            );
            await _subjectsBoxInstance.put(subjectId, subject);
            
            // Migrate topics
            final topicsList = subjectMap['topics'] as List<dynamic>?;
            if (topicsList != null) {
              for (final topicData in topicsList) {
                final topicMap = topicData as Map<String, dynamic>;
                final topicId = topicMap['id'] as String? ?? _uuid.v4();
                
                final topic = TopicModel(
                  id: topicId,
                  subjectId: subjectId,
                  title: topicMap['name'] as String? ?? topicMap['title'] as String? ?? 'Topic',
                  done: topicMap['isCompleted'] as bool? ?? topicMap['done'] as bool? ?? false,
                  lastReviewed: topicMap['lastReviewed'] != null
                      ? DateTime.tryParse(topicMap['lastReviewed'] as String)
                      : null,
                  completions: topicMap['completions'] as int? ?? 0,
                );
                await _topicsBoxInstance.put(topicId, topic);
              }
            }
          }
        }
        
        // Migrate streak
        final streakJson = prefs.getString('streak');
        if (streakJson != null) {
          final streakData = json.decode(streakJson) as Map<String, dynamic>;
          final streak = StreakModel(
            examId: examId,
            current: streakData['currentStreak'] as int? ?? streakData['current'] as int? ?? 0,
            best: streakData['bestStreak'] as int? ?? streakData['best'] as int? ?? 0,
            lastCompletedDate: streakData['lastActiveDate'] != null
                ? DateTime.tryParse(streakData['lastActiveDate'] as String)
                : streakData['lastCompletedDate'] != null
                    ? DateTime.tryParse(streakData['lastCompletedDate'] as String)
                    : null,
          );
          await _streaksBoxInstance.put(examId, streak);
        }
        
        // Set as default exam
        final settings = getSettings();
        settings.defaultExamId = examId;
        await saveSettings(settings);
      }
      
      // Migrate reminder time
      final reminderHour = prefs.getInt('reminder_time_hour');
      final reminderMinute = prefs.getInt('reminder_time_minute');
      if (reminderHour != null && reminderMinute != null) {
        final settings = getSettings();
        settings.reminderHour = reminderHour;
        settings.reminderMinute = reminderMinute;
        await saveSettings(settings);
      }
      
      // Migrate theme color
      final themeIndex = prefs.getInt('theme_color');
      if (themeIndex != null) {
        final settings = getSettings();
        settings.themeColorIndex = themeIndex;
        await saveSettings(settings);
      }
      
      // Mark migration complete
      await prefs.setBool('hive_migrated', true);
    } catch (e) {
      // Migration failed, but don't block app
      print('Migration error: $e');
    }
  }

  // ============ EXAMS ============
  
  List<ExamModel> getAllExams() {
    return _examsBoxInstance.values.toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  ExamModel? getExam(String id) {
    return _examsBoxInstance.get(id);
  }

  Future<ExamModel> createExam({
    required String name,
    DateTime? date,
    String themeColor = '#6750A4',
  }) async {
    final id = _uuid.v4();
    final exam = ExamModel(
      id: id,
      name: name,
      date: date,
      themeColor: themeColor,
    );
    await _examsBoxInstance.put(id, exam);
    
    // Create streak for this exam
    final streak = StreakModel(examId: id);
    await _streaksBoxInstance.put(id, streak);
    
    return exam;
  }

  Future<void> updateExam(ExamModel exam) async {
    exam.updatedAt = DateTime.now();
    await _examsBoxInstance.put(exam.id, exam);
  }

  Future<void> deleteExam(String examId) async {
    // Delete all related data
    final subjects = getSubjectsForExam(examId);
    for (final subject in subjects) {
      await deleteSubject(subject.id);
    }
    
    // Delete streak
    await _streaksBoxInstance.delete(examId);
    
    // Delete study logs
    final logs = _studyLogsBoxInstance.values.where((l) => l.examId == examId);
    for (final log in logs) {
      await _studyLogsBoxInstance.delete(log.id);
    }
    
    // Delete exam
    await _examsBoxInstance.delete(examId);
  }

  // ============ SUBJECTS ============
  
  List<SubjectModel> getSubjectsForExam(String examId) {
    return _subjectsBoxInstance.values
        .where((s) => s.examId == examId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  SubjectModel? getSubject(String id) {
    return _subjectsBoxInstance.get(id);
  }

  Future<SubjectModel> createSubject({
    required String examId,
    required String name,
    int iconCodePoint = 0xe02f,
  }) async {
    final id = _uuid.v4();
    final subject = SubjectModel(
      id: id,
      examId: examId,
      name: name,
      iconCodePoint: iconCodePoint,
    );
    await _subjectsBoxInstance.put(id, subject);
    return subject;
  }

  Future<void> updateSubject(SubjectModel subject) async {
    subject.updatedAt = DateTime.now();
    await _subjectsBoxInstance.put(subject.id, subject);
  }

  Future<void> deleteSubject(String subjectId) async {
    // Delete all topics in this subject
    final topics = getTopicsForSubject(subjectId);
    for (final topic in topics) {
      await _topicsBoxInstance.delete(topic.id);
    }
    
    // Delete subject
    await _subjectsBoxInstance.delete(subjectId);
  }

  // ============ TOPICS ============
  
  List<TopicModel> getTopicsForSubject(String subjectId) {
    return _topicsBoxInstance.values
        .where((t) => t.subjectId == subjectId)
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  List<TopicModel> getTopicsForExam(String examId) {
    final subjectIds = getSubjectsForExam(examId).map((s) => s.id).toSet();
    return _topicsBoxInstance.values
        .where((t) => subjectIds.contains(t.subjectId))
        .toList();
  }

  List<TopicModel> getPendingTopicsForExam(String examId) {
    return getTopicsForExam(examId).where((t) => !t.done).toList();
  }

  List<TopicModel> getReviewDueTopicsForExam(String examId) {
    return getTopicsForExam(examId).where((t) => t.isDueForReview).toList();
  }

  TopicModel? getTopic(String id) {
    return _topicsBoxInstance.get(id);
  }

  Future<TopicModel> createTopic({
    required String subjectId,
    required String title,
  }) async {
    final id = _uuid.v4();
    final topic = TopicModel(
      id: id,
      subjectId: subjectId,
      title: title,
    );
    await _topicsBoxInstance.put(id, topic);
    return topic;
  }

  Future<void> updateTopic(TopicModel topic) async {
    topic.updatedAt = DateTime.now();
    await _topicsBoxInstance.put(topic.id, topic);
  }

  Future<void> deleteTopic(String topicId) async {
    await _topicsBoxInstance.delete(topicId);
  }

  // ============ STREAKS ============
  
  StreakModel getStreakForExam(String examId) {
    return _streaksBoxInstance.get(examId) ?? StreakModel(examId: examId);
  }

  Future<StreakModel> recordActivity(String examId) async {
    var streak = _streaksBoxInstance.get(examId);
    if (streak == null) {
      streak = StreakModel(examId: examId);
    }
    streak.recordActivity();
    await _streaksBoxInstance.put(examId, streak);
    return streak;
  }

  // ============ STUDY LOGS ============
  
  List<StudyLogModel> getStudyLogsForExam(String examId, {int days = 30}) {
    final cutoff = DateTime.now().subtract(Duration(days: days));
    return _studyLogsBoxInstance.values
        .where((l) => l.examId == examId && l.date.isAfter(cutoff))
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  StudyLogModel? getTodayLog(String examId) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    
    try {
      return _studyLogsBoxInstance.values.firstWhere(
        (l) => l.examId == examId &&
            l.date.year == today.year &&
            l.date.month == today.month &&
            l.date.day == today.day,
      );
    } catch (_) {
      return null;
    }
  }

  Future<StudyLogModel> getOrCreateTodayLog(String examId) async {
    var log = getTodayLog(examId);
    if (log == null) {
      final now = DateTime.now();
      final id = _uuid.v4();
      log = StudyLogModel(
        id: id,
        examId: examId,
        date: DateTime(now.year, now.month, now.day),
      );
      await _studyLogsBoxInstance.put(id, log);
    }
    return log;
  }

  Future<void> logTopicCompleted(String examId, String? subjectId) async {
    final log = await getOrCreateTodayLog(examId);
    log.topicsCompleted++;
    await _studyLogsBoxInstance.put(log.id, log);
  }

  Future<void> logPomodoroSession(String examId, int minutes) async {
    final log = await getOrCreateTodayLog(examId);
    log.pomodoroSessions++;
    log.minutesStudied += minutes;
    await _studyLogsBoxInstance.put(log.id, log);
  }

  // ============ SETTINGS ============
  
  AppSettingsModel getSettings() {
    return _settingsBoxInstance.get(_settingsKey) ?? AppSettingsModel();
  }

  Future<void> saveSettings(AppSettingsModel settings) async {
    await _settingsBoxInstance.put(_settingsKey, settings);
  }

  // ============ ANALYTICS ============
  
  Map<String, dynamic> getExamStats(String examId) {
    final topics = getTopicsForExam(examId);
    final subjects = getSubjectsForExam(examId);
    final logs = getStudyLogsForExam(examId, days: 30);
    
    final totalTopics = topics.length;
    final completedTopics = topics.where((t) => t.done).length;
    final pendingTopics = totalTopics - completedTopics;
    final reviewDue = topics.where((t) => t.isDueForReview).length;
    
    // Topics per subject
    final subjectStats = <String, Map<String, int>>{};
    for (final subject in subjects) {
      final subjectTopics = topics.where((t) => t.subjectId == subject.id);
      subjectStats[subject.name] = {
        'total': subjectTopics.length,
        'completed': subjectTopics.where((t) => t.done).length,
      };
    }
    
    // Daily completions for chart
    final dailyCompletions = <DateTime, int>{};
    for (final log in logs) {
      dailyCompletions[log.date] = log.topicsCompleted;
    }
    
    return {
      'totalTopics': totalTopics,
      'completedTopics': completedTopics,
      'pendingTopics': pendingTopics,
      'reviewDue': reviewDue,
      'progressPercent': totalTopics > 0 ? (completedTopics / totalTopics * 100).round() : 0,
      'subjectStats': subjectStats,
      'dailyCompletions': dailyCompletions,
      'totalSubjects': subjects.length,
    };
  }

  // ============ EXPORT/IMPORT ============
  
  Future<String> exportAllData() async {
    final data = {
      'version': 3,
      'exportDate': DateTime.now().toIso8601String(),
      'exams': _examsBoxInstance.values.map((e) => e.toJson()).toList(),
      'subjects': _subjectsBoxInstance.values.map((s) => s.toJson()).toList(),
      'topics': _topicsBoxInstance.values.map((t) => t.toJson()).toList(),
      'streaks': _streaksBoxInstance.values.map((s) => s.toJson()).toList(),
      'studyLogs': _studyLogsBoxInstance.values.map((l) => l.toJson()).toList(),
      'settings': getSettings().toJson(),
    };
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  Future<bool> importAllData(String jsonString) async {
    try {
      final data = json.decode(jsonString) as Map<String, dynamic>;
      
      // Clear existing data
      await _examsBoxInstance.clear();
      await _subjectsBoxInstance.clear();
      await _topicsBoxInstance.clear();
      await _streaksBoxInstance.clear();
      await _studyLogsBoxInstance.clear();
      
      // Import exams
      if (data.containsKey('exams')) {
        for (final examData in data['exams'] as List) {
          final exam = ExamModel.fromJson(examData as Map<String, dynamic>);
          await _examsBoxInstance.put(exam.id, exam);
        }
      }
      
      // Import subjects
      if (data.containsKey('subjects')) {
        for (final subjectData in data['subjects'] as List) {
          final subject = SubjectModel.fromJson(subjectData as Map<String, dynamic>);
          await _subjectsBoxInstance.put(subject.id, subject);
        }
      }
      
      // Import topics
      if (data.containsKey('topics')) {
        for (final topicData in data['topics'] as List) {
          final topic = TopicModel.fromJson(topicData as Map<String, dynamic>);
          await _topicsBoxInstance.put(topic.id, topic);
        }
      }
      
      // Import streaks
      if (data.containsKey('streaks')) {
        for (final streakData in data['streaks'] as List) {
          final streak = StreakModel.fromJson(streakData as Map<String, dynamic>);
          await _streaksBoxInstance.put(streak.examId, streak);
        }
      }
      
      // Import study logs
      if (data.containsKey('studyLogs')) {
        for (final logData in data['studyLogs'] as List) {
          final log = StudyLogModel.fromJson(logData as Map<String, dynamic>);
          await _studyLogsBoxInstance.put(log.id, log);
        }
      }
      
      // Import settings
      if (data.containsKey('settings')) {
        final settings = AppSettingsModel.fromJson(data['settings'] as Map<String, dynamic>);
        await saveSettings(settings);
      }
      
      return true;
    } catch (e) {
      print('Import error: $e');
      return false;
    }
  }
}
