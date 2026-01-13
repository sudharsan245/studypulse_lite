import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam.dart';
import '../models/subject.dart';
import '../models/streak.dart';

class StorageService {
  static const String _examKey = 'exam';
  static const String _subjectsKey = 'subjects';
  static const String _reminderTimeKey = 'reminder_time';
  static const String _streakKey = 'streak';
  static const String _dataVersionKey = 'data_version';
  static const String _themeColorKey = 'theme_color';
  static const int _currentDataVersion = 2;

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    await _migrateDataIfNeeded();
  }

  /// Migrate data from older versions if needed
  Future<void> _migrateDataIfNeeded() async {
    final version = _prefs.getInt(_dataVersionKey) ?? 1;
    
    if (version < _currentDataVersion) {
      // Migrate subjects to ensure all topics have subjectId
      final subjects = await getSubjects();
      for (final subject in subjects) {
        for (final topic in subject.topics) {
          if (topic.subjectId.isEmpty) {
            // This will be fixed by the fromJson logic
          }
        }
      }
      await saveSubjects(subjects);
      await _prefs.setInt(_dataVersionKey, _currentDataVersion);
    }
  }

  // Exam
  Future<Exam> getExam() async {
    final jsonString = _prefs.getString(_examKey);
    if (jsonString == null) return Exam();
    return Exam.fromJson(json.decode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveExam(Exam exam) async {
    await _prefs.setString(_examKey, json.encode(exam.toJson()));
  }

  // Subjects
  Future<List<Subject>> getSubjects() async {
    final jsonString = _prefs.getString(_subjectsKey);
    if (jsonString == null) return [];
    final List<dynamic> jsonList = json.decode(jsonString) as List<dynamic>;
    return jsonList
        .map((j) => Subject.fromJson(j as Map<String, dynamic>))
        .toList();
  }

  Future<void> saveSubjects(List<Subject> subjects) async {
    final jsonList = subjects.map((s) => s.toJson()).toList();
    await _prefs.setString(_subjectsKey, json.encode(jsonList));
  }

  // Reminder Time
  Future<TimeOfDay?> getReminderTime() async {
    final hour = _prefs.getInt('${_reminderTimeKey}_hour');
    final minute = _prefs.getInt('${_reminderTimeKey}_minute');
    if (hour == null || minute == null) return null;
    return TimeOfDay(hour: hour, minute: minute);
  }

  Future<void> saveReminderTime(TimeOfDay time) async {
    await _prefs.setInt('${_reminderTimeKey}_hour', time.hour);
    await _prefs.setInt('${_reminderTimeKey}_minute', time.minute);
  }

  Future<void> clearReminderTime() async {
    await _prefs.remove('${_reminderTimeKey}_hour');
    await _prefs.remove('${_reminderTimeKey}_minute');
  }

  // Streak
  Future<Streak> getStreak() async {
    final jsonString = _prefs.getString(_streakKey);
    if (jsonString == null) return Streak();
    return Streak.fromJson(json.decode(jsonString) as Map<String, dynamic>);
  }

  Future<void> saveStreak(Streak streak) async {
    await _prefs.setString(_streakKey, json.encode(streak.toJson()));
  }

  /// Record that user completed a topic today
  Future<Streak> recordActivity() async {
    final streak = await getStreak();
    streak.recordActivity();
    await saveStreak(streak);
    return streak;
  }

  // JSON Export/Import
  Future<String> exportAllData() async {
    final exam = await getExam();
    final subjects = await getSubjects();
    final streak = await getStreak();
    final reminderTime = await getReminderTime();

    final exportData = {
      'version': _currentDataVersion,
      'exportDate': DateTime.now().toIso8601String(),
      'exam': exam.toJson(),
      'subjects': subjects.map((s) => s.toJson()).toList(),
      'streak': streak.toJson(),
      'reminderTime': reminderTime != null
          ? {'hour': reminderTime.hour, 'minute': reminderTime.minute}
          : null,
    };

    return const JsonEncoder.withIndent('  ').convert(exportData);
  }

  Future<bool> importAllData(String jsonString) async {
    try {
      final data = json.decode(jsonString) as Map<String, dynamic>;

      // Import exam
      if (data.containsKey('exam')) {
        final exam = Exam.fromJson(data['exam'] as Map<String, dynamic>);
        await saveExam(exam);
      }

      // Import subjects
      if (data.containsKey('subjects')) {
        final subjectsList = (data['subjects'] as List<dynamic>)
            .map((s) => Subject.fromJson(s as Map<String, dynamic>))
            .toList();
        await saveSubjects(subjectsList);
      }

      // Import streak
      if (data.containsKey('streak')) {
        final streak = Streak.fromJson(data['streak'] as Map<String, dynamic>);
        await saveStreak(streak);
      }

      // Import reminder time
      if (data.containsKey('reminderTime') && data['reminderTime'] != null) {
        final rt = data['reminderTime'] as Map<String, dynamic>;
        final time = TimeOfDay(
          hour: rt['hour'] as int,
          minute: rt['minute'] as int,
        );
        await saveReminderTime(time);
      }

      return true;
    } catch (e) {
      return false;
    }
  }

  /// Clear all data
  Future<void> clearAllData() async {
    await _prefs.clear();
  }

  // Theme Color
  Future<int> getThemeColorIndex() async {
    return _prefs.getInt(_themeColorKey) ?? 0;
  }

  Future<void> setThemeColorIndex(int index) async {
    await _prefs.setInt(_themeColorKey, index);
  }
}
