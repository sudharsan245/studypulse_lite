import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam.dart';
import '../models/subject.dart';

class StorageService {
  static const String _examKey = 'exam';
  static const String _subjectsKey = 'subjects';
  static const String _reminderTimeKey = 'reminder_time';

  late SharedPreferences _prefs;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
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
}
