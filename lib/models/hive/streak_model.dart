import 'package:hive/hive.dart';

class StreakModel extends HiveObject {
  String examId;
  int current;
  int best;
  DateTime? lastCompletedDate;

  StreakModel({
    required this.examId,
    this.current = 0,
    this.best = 0,
    this.lastCompletedDate,
  });

  void recordActivity() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastCompletedDate == null) {
      current = 1;
      best = 1;
      lastCompletedDate = today;
      return;
    }

    final lastActive = DateTime(
      lastCompletedDate!.year,
      lastCompletedDate!.month,
      lastCompletedDate!.day,
    );

    final daysDifference = today.difference(lastActive).inDays;

    if (daysDifference == 0) {
      return;
    } else if (daysDifference == 1) {
      current++;
      if (current > best) {
        best = current;
      }
    } else {
      current = 1;
    }

    lastCompletedDate = today;
  }

  bool get wasActiveToday {
    if (lastCompletedDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActive = DateTime(
      lastCompletedDate!.year,
      lastCompletedDate!.month,
      lastCompletedDate!.day,
    );
    return today.isAtSameMomentAs(lastActive);
  }

  bool get isAtRisk {
    if (lastCompletedDate == null || current == 0) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActive = DateTime(
      lastCompletedDate!.year,
      lastCompletedDate!.month,
      lastCompletedDate!.day,
    );
    final daysDifference = today.difference(lastActive).inDays;
    return daysDifference == 1;
  }

  Map<String, dynamic> toJson() => {
        'examId': examId,
        'current': current,
        'best': best,
        'lastCompletedDate': lastCompletedDate?.toIso8601String(),
      };

  factory StreakModel.fromJson(Map<String, dynamic> json) => StreakModel(
        examId: json['examId'] as String,
        current: json['current'] as int? ?? 0,
        best: json['best'] as int? ?? 0,
        lastCompletedDate: json['lastCompletedDate'] != null
            ? DateTime.tryParse(json['lastCompletedDate'] as String)
            : null,
      );
}
