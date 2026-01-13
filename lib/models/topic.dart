class Topic {
  final String id;
  String name;
  bool isCompleted;
  DateTime? lastReviewed;
  int completions;
  final String subjectId; // Reference to parent subject

  Topic({
    required this.id,
    required this.name,
    this.isCompleted = false,
    this.lastReviewed,
    this.completions = 0,
    required this.subjectId,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'isCompleted': isCompleted,
        'lastReviewed': lastReviewed?.toIso8601String(),
        'completions': completions,
        'subjectId': subjectId,
      };

  factory Topic.fromJson(Map<String, dynamic> json) => Topic(
        id: json['id'] as String,
        name: json['name'] as String? ?? json['title'] as String? ?? 'Untitled',
        isCompleted: json['isCompleted'] as bool? ?? json['done'] as bool? ?? false,
        lastReviewed: json['lastReviewed'] != null
            ? DateTime.tryParse(json['lastReviewed'] as String)
            : null,
        completions: json['completions'] as int? ?? 0,
        subjectId: json['subjectId'] as String? ?? '',
      );

  /// Check if this topic is due for review based on spaced repetition schedule
  /// Schedule: Day 1, Day 3, Day 7, Day 14 after completion
  bool get isDueForReview {
    if (!isCompleted || lastReviewed == null) return false;
    
    final now = DateTime.now();
    final daysSinceReview = now.difference(lastReviewed!).inDays;
    
    // Due on days 1, 3, 7, 14
    return daysSinceReview >= 1 && 
           (daysSinceReview == 1 || daysSinceReview == 3 || 
            daysSinceReview == 7 || daysSinceReview >= 14);
  }

  /// Get next review date
  DateTime? get nextReviewDate {
    if (!isCompleted || lastReviewed == null) return null;
    
    final daysSinceReview = DateTime.now().difference(lastReviewed!).inDays;
    
    if (daysSinceReview < 1) return lastReviewed!.add(const Duration(days: 1));
    if (daysSinceReview < 3) return lastReviewed!.add(const Duration(days: 3));
    if (daysSinceReview < 7) return lastReviewed!.add(const Duration(days: 7));
    if (daysSinceReview < 14) return lastReviewed!.add(const Duration(days: 14));
    return null; // Review complete
  }

  /// Mark topic as completed and update review tracking
  void markCompleted() {
    if (!isCompleted) {
      isCompleted = true;
      lastReviewed = DateTime.now();
      completions++;
    }
  }

  /// Mark topic as reviewed (for spaced repetition)
  void markReviewed() {
    lastReviewed = DateTime.now();
    completions++;
  }

  /// Unmark topic completion
  void markIncomplete() {
    isCompleted = false;
  }
}
