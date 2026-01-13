import 'package:hive/hive.dart';

class TopicModel extends HiveObject {
  String id;
  String subjectId;
  String title;
  bool done;
  DateTime? lastReviewed;
  int completions;
  DateTime createdAt;
  DateTime updatedAt;

  TopicModel({
    required this.id,
    required this.subjectId,
    required this.title,
    this.done = false,
    this.lastReviewed,
    this.completions = 0,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  bool get isDueForReview {
    if (!done || lastReviewed == null) return false;
    final now = DateTime.now();
    final daysSinceReview = now.difference(lastReviewed!).inDays;
    return daysSinceReview >= 1 &&
        (daysSinceReview == 1 || daysSinceReview == 3 ||
            daysSinceReview == 7 || daysSinceReview >= 14);
  }

  DateTime? get nextReviewDate {
    if (!done || lastReviewed == null) return null;
    final daysSinceReview = DateTime.now().difference(lastReviewed!).inDays;
    if (daysSinceReview < 1) return lastReviewed!.add(const Duration(days: 1));
    if (daysSinceReview < 3) return lastReviewed!.add(const Duration(days: 3));
    if (daysSinceReview < 7) return lastReviewed!.add(const Duration(days: 7));
    if (daysSinceReview < 14) return lastReviewed!.add(const Duration(days: 14));
    return null;
  }

  void markCompleted() {
    if (!done) {
      done = true;
      lastReviewed = DateTime.now();
      completions++;
      updatedAt = DateTime.now();
    }
  }

  void markReviewed() {
    lastReviewed = DateTime.now();
    completions++;
    updatedAt = DateTime.now();
  }

  void markIncomplete() {
    done = false;
    updatedAt = DateTime.now();
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'subjectId': subjectId,
        'title': title,
        'done': done,
        'lastReviewed': lastReviewed?.toIso8601String(),
        'completions': completions,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory TopicModel.fromJson(Map<String, dynamic> json) => TopicModel(
        id: json['id'] as String,
        subjectId: json['subjectId'] as String,
        title: json['title'] as String? ?? json['name'] as String? ?? 'Untitled',
        done: json['done'] as bool? ?? json['isCompleted'] as bool? ?? false,
        lastReviewed: json['lastReviewed'] != null
            ? DateTime.tryParse(json['lastReviewed'] as String)
            : null,
        completions: json['completions'] as int? ?? 0,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
            : DateTime.now(),
      );

  TopicModel copyWith({
    String? id,
    String? subjectId,
    String? title,
    bool? done,
    DateTime? lastReviewed,
    int? completions,
  }) {
    return TopicModel(
      id: id ?? this.id,
      subjectId: subjectId ?? this.subjectId,
      title: title ?? this.title,
      done: done ?? this.done,
      lastReviewed: lastReviewed ?? this.lastReviewed,
      completions: completions ?? this.completions,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
