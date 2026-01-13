class Streak {
  int currentStreak;
  int bestStreak;
  DateTime? lastActiveDate;

  Streak({
    this.currentStreak = 0,
    this.bestStreak = 0,
    this.lastActiveDate,
  });

  Map<String, dynamic> toJson() => {
        'currentStreak': currentStreak,
        'bestStreak': bestStreak,
        'lastActiveDate': lastActiveDate?.toIso8601String(),
      };

  factory Streak.fromJson(Map<String, dynamic> json) => Streak(
        currentStreak: json['currentStreak'] as int? ?? 0,
        bestStreak: json['bestStreak'] as int? ?? 0,
        lastActiveDate: json['lastActiveDate'] != null
            ? DateTime.tryParse(json['lastActiveDate'] as String)
            : null,
      );

  /// Record activity for today
  void recordActivity() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    if (lastActiveDate == null) {
      // First activity ever
      currentStreak = 1;
      bestStreak = 1;
      lastActiveDate = today;
      return;
    }

    final lastActive = DateTime(
      lastActiveDate!.year,
      lastActiveDate!.month,
      lastActiveDate!.day,
    );

    final daysDifference = today.difference(lastActive).inDays;

    if (daysDifference == 0) {
      // Already recorded today, do nothing
      return;
    } else if (daysDifference == 1) {
      // Consecutive day - increment streak
      currentStreak++;
      if (currentStreak > bestStreak) {
        bestStreak = currentStreak;
      }
    } else {
      // Streak broken - reset to 1
      currentStreak = 1;
    }

    lastActiveDate = today;
  }

  /// Check if user was active today
  bool get wasActiveToday {
    if (lastActiveDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActive = DateTime(
      lastActiveDate!.year,
      lastActiveDate!.month,
      lastActiveDate!.day,
    );
    return today.isAtSameMomentAs(lastActive);
  }

  /// Check if streak is at risk (not active today yet)
  bool get isAtRisk {
    if (lastActiveDate == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final lastActive = DateTime(
      lastActiveDate!.year,
      lastActiveDate!.month,
      lastActiveDate!.day,
    );
    final daysDifference = today.difference(lastActive).inDays;
    return daysDifference == 1;
  }
}
