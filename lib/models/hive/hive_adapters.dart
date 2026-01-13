// GENERATED CODE - Manually created Hive Type Adapters

import 'package:hive/hive.dart';
import 'exam_model.dart';
import 'subject_model.dart';
import 'topic_model.dart';
import 'streak_model.dart';
import 'study_log_model.dart';
import 'app_settings_model.dart';

// ExamModel Adapter
class ExamModelAdapter extends TypeAdapter<ExamModel> {
  @override
  final int typeId = 0;

  @override
  ExamModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ExamModel(
      id: fields[0] as String,
      name: fields[1] as String,
      date: fields[2] as DateTime?,
      themeColor: fields[3] as String? ?? '#6750A4',
      createdAt: fields[4] as DateTime?,
      updatedAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, ExamModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.date)
      ..writeByte(3)
      ..write(obj.themeColor)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ExamModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// SubjectModel Adapter
class SubjectModelAdapter extends TypeAdapter<SubjectModel> {
  @override
  final int typeId = 1;

  @override
  SubjectModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return SubjectModel(
      id: fields[0] as String,
      examId: fields[1] as String,
      name: fields[2] as String,
      iconCodePoint: fields[3] as int? ?? 0xe02f,
      createdAt: fields[4] as DateTime?,
      updatedAt: fields[5] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, SubjectModel obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.examId)
      ..writeByte(2)
      ..write(obj.name)
      ..writeByte(3)
      ..write(obj.iconCodePoint)
      ..writeByte(4)
      ..write(obj.createdAt)
      ..writeByte(5)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is SubjectModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// TopicModel Adapter
class TopicModelAdapter extends TypeAdapter<TopicModel> {
  @override
  final int typeId = 2;

  @override
  TopicModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return TopicModel(
      id: fields[0] as String,
      subjectId: fields[1] as String,
      title: fields[2] as String,
      done: fields[3] as bool? ?? false,
      lastReviewed: fields[4] as DateTime?,
      completions: fields[5] as int? ?? 0,
      createdAt: fields[6] as DateTime?,
      updatedAt: fields[7] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, TopicModel obj) {
    writer
      ..writeByte(8)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.subjectId)
      ..writeByte(2)
      ..write(obj.title)
      ..writeByte(3)
      ..write(obj.done)
      ..writeByte(4)
      ..write(obj.lastReviewed)
      ..writeByte(5)
      ..write(obj.completions)
      ..writeByte(6)
      ..write(obj.createdAt)
      ..writeByte(7)
      ..write(obj.updatedAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is TopicModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// StreakModel Adapter
class StreakModelAdapter extends TypeAdapter<StreakModel> {
  @override
  final int typeId = 3;

  @override
  StreakModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StreakModel(
      examId: fields[0] as String,
      current: fields[1] as int? ?? 0,
      best: fields[2] as int? ?? 0,
      lastCompletedDate: fields[3] as DateTime?,
    );
  }

  @override
  void write(BinaryWriter writer, StreakModel obj) {
    writer
      ..writeByte(4)
      ..writeByte(0)
      ..write(obj.examId)
      ..writeByte(1)
      ..write(obj.current)
      ..writeByte(2)
      ..write(obj.best)
      ..writeByte(3)
      ..write(obj.lastCompletedDate);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StreakModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// StudyLogModel Adapter
class StudyLogModelAdapter extends TypeAdapter<StudyLogModel> {
  @override
  final int typeId = 4;

  @override
  StudyLogModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return StudyLogModel(
      id: fields[0] as String,
      examId: fields[1] as String,
      subjectId: fields[2] as String?,
      date: fields[3] as DateTime,
      topicsCompleted: fields[4] as int? ?? 0,
      minutesStudied: fields[5] as int? ?? 0,
      pomodoroSessions: fields[6] as int? ?? 0,
    );
  }

  @override
  void write(BinaryWriter writer, StudyLogModel obj) {
    writer
      ..writeByte(7)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.examId)
      ..writeByte(2)
      ..write(obj.subjectId)
      ..writeByte(3)
      ..write(obj.date)
      ..writeByte(4)
      ..write(obj.topicsCompleted)
      ..writeByte(5)
      ..write(obj.minutesStudied)
      ..writeByte(6)
      ..write(obj.pomodoroSessions);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is StudyLogModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

// AppSettingsModel Adapter
class AppSettingsModelAdapter extends TypeAdapter<AppSettingsModel> {
  @override
  final int typeId = 5;

  @override
  AppSettingsModel read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return AppSettingsModel(
      themeColorIndex: fields[0] as int? ?? 0,
      reminderHour: fields[1] as int?,
      reminderMinute: fields[2] as int?,
      cloudSyncEnabled: fields[3] as bool? ?? false,
      userId: fields[4] as String?,
      userEmail: fields[5] as String?,
      onboardingCompleted: fields[6] as bool? ?? false,
      lastSyncTime: fields[7] as DateTime?,
      defaultExamId: fields[8] as String?,
    );
  }

  @override
  void write(BinaryWriter writer, AppSettingsModel obj) {
    writer
      ..writeByte(9)
      ..writeByte(0)
      ..write(obj.themeColorIndex)
      ..writeByte(1)
      ..write(obj.reminderHour)
      ..writeByte(2)
      ..write(obj.reminderMinute)
      ..writeByte(3)
      ..write(obj.cloudSyncEnabled)
      ..writeByte(4)
      ..write(obj.userId)
      ..writeByte(5)
      ..write(obj.userEmail)
      ..writeByte(6)
      ..write(obj.onboardingCompleted)
      ..writeByte(7)
      ..write(obj.lastSyncTime)
      ..writeByte(8)
      ..write(obj.defaultExamId);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is AppSettingsModelAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

/// Register all Hive adapters
void registerHiveAdapters() {
  Hive.registerAdapter(ExamModelAdapter());
  Hive.registerAdapter(SubjectModelAdapter());
  Hive.registerAdapter(TopicModelAdapter());
  Hive.registerAdapter(StreakModelAdapter());
  Hive.registerAdapter(StudyLogModelAdapter());
  Hive.registerAdapter(AppSettingsModelAdapter());
}
