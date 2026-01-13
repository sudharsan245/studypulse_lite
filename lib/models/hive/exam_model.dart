import 'package:hive/hive.dart';

class ExamModel extends HiveObject {
  String id;
  String name;
  DateTime? date;
  String themeColor;
  DateTime createdAt;
  DateTime updatedAt;

  ExamModel({
    required this.id,
    required this.name,
    this.date,
    this.themeColor = '#6750A4',
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  int? get daysLeft {
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(date!.year, date!.month, date!.day);
    return examDay.difference(today).inDays;
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'date': date?.toIso8601String(),
        'themeColor': themeColor,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory ExamModel.fromJson(Map<String, dynamic> json) => ExamModel(
        id: json['id'] as String,
        name: json['name'] as String,
        date: json['date'] != null ? DateTime.tryParse(json['date'] as String) : null,
        themeColor: json['themeColor'] as String? ?? '#6750A4',
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
            : DateTime.now(),
      );

  ExamModel copyWith({
    String? id,
    String? name,
    DateTime? date,
    String? themeColor,
  }) {
    return ExamModel(
      id: id ?? this.id,
      name: name ?? this.name,
      date: date ?? this.date,
      themeColor: themeColor ?? this.themeColor,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
