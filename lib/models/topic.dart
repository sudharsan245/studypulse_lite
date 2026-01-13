class Topic {
  final String id;
  final String name;
  bool isCompleted;

  Topic({
    required this.id,
    required this.name,
    this.isCompleted = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isCompleted': isCompleted,
      };

  factory Topic.fromJson(Map<String, dynamic> json) => Topic(
        id: json['id'] as String,
        name: json['name'] as String,
        isCompleted: json['isCompleted'] as bool? ?? false,
      );
}
