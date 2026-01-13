import 'package:hive/hive.dart';

class SubjectModel extends HiveObject {
  String id;
  String examId;
  String name;
  int iconCodePoint;
  DateTime createdAt;
  DateTime updatedAt;

  SubjectModel({
    required this.id,
    required this.examId,
    required this.name,
    this.iconCodePoint = 0xe02f, // Icons.book
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();

  Map<String, dynamic> toJson() => {
        'id': id,
        'examId': examId,
        'name': name,
        'iconCodePoint': iconCodePoint,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory SubjectModel.fromJson(Map<String, dynamic> json) => SubjectModel(
        id: json['id'] as String,
        examId: json['examId'] as String,
        name: json['name'] as String,
        iconCodePoint: json['iconCodePoint'] as int? ?? 0xe02f,
        createdAt: json['createdAt'] != null
            ? DateTime.tryParse(json['createdAt'] as String) ?? DateTime.now()
            : DateTime.now(),
        updatedAt: json['updatedAt'] != null
            ? DateTime.tryParse(json['updatedAt'] as String) ?? DateTime.now()
            : DateTime.now(),
      );

  SubjectModel copyWith({
    String? id,
    String? examId,
    String? name,
    int? iconCodePoint,
  }) {
    return SubjectModel(
      id: id ?? this.id,
      examId: examId ?? this.examId,
      name: name ?? this.name,
      iconCodePoint: iconCodePoint ?? this.iconCodePoint,
      createdAt: createdAt,
      updatedAt: DateTime.now(),
    );
  }
}
