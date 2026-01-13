import 'package:hive/hive.dart';

class AppSettingsModel extends HiveObject {
  int themeColorIndex;
  int? reminderHour;
  int? reminderMinute;
  bool cloudSyncEnabled;
  String? userId;
  String? userEmail;
  bool onboardingCompleted;
  DateTime? lastSyncTime;
  String? defaultExamId;

  AppSettingsModel({
    this.themeColorIndex = 0,
    this.reminderHour,
    this.reminderMinute,
    this.cloudSyncEnabled = false,
    this.userId,
    this.userEmail,
    this.onboardingCompleted = false,
    this.lastSyncTime,
    this.defaultExamId,
  });

  bool get hasReminder => reminderHour != null && reminderMinute != null;

  Map<String, dynamic> toJson() => {
        'themeColorIndex': themeColorIndex,
        'reminderHour': reminderHour,
        'reminderMinute': reminderMinute,
        'cloudSyncEnabled': cloudSyncEnabled,
        'userId': userId,
        'userEmail': userEmail,
        'onboardingCompleted': onboardingCompleted,
        'lastSyncTime': lastSyncTime?.toIso8601String(),
        'defaultExamId': defaultExamId,
      };

  factory AppSettingsModel.fromJson(Map<String, dynamic> json) =>
      AppSettingsModel(
        themeColorIndex: json['themeColorIndex'] as int? ?? 0,
        reminderHour: json['reminderHour'] as int?,
        reminderMinute: json['reminderMinute'] as int?,
        cloudSyncEnabled: json['cloudSyncEnabled'] as bool? ?? false,
        userId: json['userId'] as String?,
        userEmail: json['userEmail'] as String?,
        onboardingCompleted: json['onboardingCompleted'] as bool? ?? false,
        lastSyncTime: json['lastSyncTime'] != null
            ? DateTime.tryParse(json['lastSyncTime'] as String)
            : null,
        defaultExamId: json['defaultExamId'] as String?,
      );
}
