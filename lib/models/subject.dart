import 'topic.dart';

class Subject {
  final String id;
  String name;
  List<Topic> topics;

  Subject({
    required this.id,
    required this.name,
    List<Topic>? topics,
  }) : topics = topics ?? [];

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'topics': topics.map((t) => t.toJson()).toList(),
      };

  factory Subject.fromJson(Map<String, dynamic> json) => Subject(
        id: json['id'] as String,
        name: json['name'] as String,
        topics: (json['topics'] as List<dynamic>?)
                ?.map((t) => Topic.fromJson(t as Map<String, dynamic>))
                .toList() ??
            [],
      );

  int get completedTopicsCount => topics.where((t) => t.isCompleted).length;
}
