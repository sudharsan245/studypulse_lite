class Exam {
  String name;
  DateTime? date;

  Exam({
    this.name = '',
    this.date,
  });

  Map<String, dynamic> toJson() => {
        'name': name,
        'date': date?.toIso8601String(),
      };

  factory Exam.fromJson(Map<String, dynamic> json) => Exam(
        name: json['name'] as String? ?? '',
        date: json['date'] != null ? DateTime.parse(json['date'] as String) : null,
      );

  int? get daysLeft {
    if (date == null) return null;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final examDay = DateTime(date!.year, date!.month, date!.day);
    return examDay.difference(today).inDays;
  }
}
