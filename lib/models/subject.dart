import 'package:flutter/material.dart';
import 'topic.dart';

class Subject {
  final String id;
  String name;
  List<Topic> topics;
  IconData icon;

  Subject({
    required this.id,
    required this.name,
    List<Topic>? topics,
    IconData? icon,
  })  : topics = topics ?? [],
        icon = icon ?? Icons.book;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'topics': topics.map((t) => t.toJson()).toList(),
        'iconCodePoint': icon.codePoint,
      };

  factory Subject.fromJson(Map<String, dynamic> json) {
    final subjectId = json['id'] as String;
    return Subject(
      id: subjectId,
      name: json['name'] as String,
      topics: (json['topics'] as List<dynamic>?)?.map((t) {
            final topicJson = t as Map<String, dynamic>;
            // Ensure subjectId is set for backward compatibility
            if (!topicJson.containsKey('subjectId') || topicJson['subjectId'] == '') {
              topicJson['subjectId'] = subjectId;
            }
            return Topic.fromJson(topicJson);
          }).toList() ??
          [],
      icon: json['iconCodePoint'] != null
          ? IconData(json['iconCodePoint'] as int, fontFamily: 'MaterialIcons')
          : Icons.book,
    );
  }

  int get completedTopicsCount => topics.where((t) => t.isCompleted).length;
  int get totalTopicsCount => topics.length;
  int get pendingTopicsCount => topics.where((t) => !t.isCompleted).length;

  List<Topic> get pendingTopics => topics.where((t) => !t.isCompleted).toList();
  List<Topic> get completedTopics => topics.where((t) => t.isCompleted).toList();
  
  /// Get topics sorted with pending first, then completed
  List<Topic> get sortedTopics {
    final pending = pendingTopics;
    final completed = completedTopics;
    return [...pending, ...completed];
  }

  /// Get topics that are due for review
  List<Topic> get topicsDueForReview => 
      topics.where((t) => t.isDueForReview).toList();

  double get progressPercentage => 
      topics.isEmpty ? 0.0 : completedTopicsCount / totalTopicsCount;

  /// Get a default icon based on subject name
  static IconData getIconForName(String name) {
    final lowerName = name.toLowerCase();
    if (lowerName.contains('math') || lowerName.contains('calculus') || lowerName.contains('algebra')) {
      return Icons.calculate;
    } else if (lowerName.contains('physics')) {
      return Icons.science;
    } else if (lowerName.contains('chemistry') || lowerName.contains('chem')) {
      return Icons.biotech;
    } else if (lowerName.contains('biology') || lowerName.contains('bio')) {
      return Icons.eco;
    } else if (lowerName.contains('english') || lowerName.contains('language') || lowerName.contains('literature')) {
      return Icons.menu_book;
    } else if (lowerName.contains('history')) {
      return Icons.history_edu;
    } else if (lowerName.contains('geography') || lowerName.contains('geo')) {
      return Icons.public;
    } else if (lowerName.contains('computer') || lowerName.contains('programming') || lowerName.contains('coding')) {
      return Icons.computer;
    } else if (lowerName.contains('art') || lowerName.contains('drawing')) {
      return Icons.palette;
    } else if (lowerName.contains('music')) {
      return Icons.music_note;
    } else if (lowerName.contains('economics') || lowerName.contains('business')) {
      return Icons.trending_up;
    } else if (lowerName.contains('psychology')) {
      return Icons.psychology;
    } else if (lowerName.contains('philosophy')) {
      return Icons.lightbulb;
    } else {
      return Icons.book;
    }
  }
}
