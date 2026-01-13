import 'package:hive/hive.dart';

class StudyLogModel extends HiveObject {
  String id;
  String examId;
  String? subjectId;
  DateTime date;
  int topicsCompleted;
  int minutesStudied;
  int pomodoroSessions;

  StudyLogModel({
    required this.id,
    required this.examId,
    this.subjectId,
    required this.date,
    this.topicsCompleted = 0,
    this.minutesStudied = 0,
    this.pomodoroSessions = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'subjectId': subjectId,
        'date': date.toIso8601String(),
        'topicsCompleted': topicsCompleted,
        'minutesStudied': minutesStudied,
        'pomodoroSessions': pomodoroSessions,
      };

  factory StudyLogModel.fromJson(Map<String, dynamic> json) => StudyLogModel(
        id: json['id'] as String,
        examId: json['examId'] as String,
        subjectId: json['subjectId'] as String?,
        date: DateTime.tryParse(json['date'] as String) ?? DateTime.now(),
        topicsCompleted: json['topicsCompleted'] as int? ?? 0,
        minutesStudied: json['minutesStudied'] as int? ?? 0,
        pomodoroSessions: json['pomodoroSessions'] as int? ?? 0,
      );
}
