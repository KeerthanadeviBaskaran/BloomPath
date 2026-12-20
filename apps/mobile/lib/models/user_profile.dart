import 'package:flutter/foundation.dart';

/// Immutable profile and habit-tracking preferences for a BloomPath user.
@immutable
class UserProfile {
  const UserProfile({
    required this.id,
    this.displayName = '',
    this.email,
    this.focusCategories = const <String>[],
    this.experienceLevel = 'beginner',
    this.dailyAvailableMinutes = 15,
    this.preferredReminderTime,
    this.streakDays = 0,
    this.longestStreak = 0,
    this.completedTasksCount = 0,
    this.activeRoadmapIds = const <String>[],
    this.notificationsEnabled = true,
    this.createdAt,
    this.updatedAt,
  });

  final String id;
  final String displayName;
  final String? email;
  final List<String> focusCategories;
  final String experienceLevel;
  final int dailyAvailableMinutes;
  final String? preferredReminderTime;
  final int streakDays;
  final int longestStreak;
  final int completedTasksCount;
  final List<String> activeRoadmapIds;
  final bool notificationsEnabled;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      id: (json['id'] ?? json['uid'] ?? '').toString(),
      displayName: (json['displayName'] as String?) ?? '',
      email: _asNullableString(json['email']),
      focusCategories: _asStringList(json['focusCategories']),
      experienceLevel: (json['experienceLevel'] as String?) ?? 'beginner',
      dailyAvailableMinutes: _asInt(json['dailyAvailableMinutes']) ?? 15,
      preferredReminderTime: _asNullableString(json['preferredReminderTime']),
      streakDays: _asInt(json['streakDays']) ?? 0,
      longestStreak: _asInt(json['longestStreak']) ?? 0,
      completedTasksCount: _asInt(json['completedTasksCount']) ?? 0,
      activeRoadmapIds: _asStringList(json['activeRoadmapIds']),
      notificationsEnabled: json['notificationsEnabled'] as bool? ?? true,
      createdAt: _parseDateTime(json['createdAt']),
      updatedAt: _parseDateTime(json['updatedAt']),
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'displayName': displayName,
      if (email != null) 'email': email,
      'focusCategories': List<String>.from(focusCategories),
      'experienceLevel': experienceLevel,
      'dailyAvailableMinutes': dailyAvailableMinutes,
      if (preferredReminderTime != null)
        'preferredReminderTime': preferredReminderTime,
      'streakDays': streakDays,
      'longestStreak': longestStreak,
      'completedTasksCount': completedTasksCount,
      'activeRoadmapIds': List<String>.from(activeRoadmapIds),
      'notificationsEnabled': notificationsEnabled,
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
      if (updatedAt != null) 'updatedAt': updatedAt!.toIso8601String(),
    };
  }

  UserProfile copyWith({
    String? id,
    String? displayName,
    String? email,
    List<String>? focusCategories,
    String? experienceLevel,
    int? dailyAvailableMinutes,
    String? preferredReminderTime,
    bool clearPreferredReminderTime = false,
    int? streakDays,
    int? longestStreak,
    int? completedTasksCount,
    List<String>? activeRoadmapIds,
    bool? notificationsEnabled,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      email: email ?? this.email,
      focusCategories: List<String>.unmodifiable(
        focusCategories ?? this.focusCategories,
      ),
      experienceLevel: experienceLevel ?? this.experienceLevel,
      dailyAvailableMinutes:
          dailyAvailableMinutes ?? this.dailyAvailableMinutes,
      preferredReminderTime: clearPreferredReminderTime
          ? null
          : (preferredReminderTime ?? this.preferredReminderTime),
      streakDays: streakDays ?? this.streakDays,
      longestStreak: longestStreak ?? this.longestStreak,
      completedTasksCount: completedTasksCount ?? this.completedTasksCount,
      activeRoadmapIds: List<String>.unmodifiable(
        activeRoadmapIds ?? this.activeRoadmapIds,
      ),
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is UserProfile &&
        other.id == id &&
        other.displayName == displayName &&
        other.email == email &&
        listEquals(other.focusCategories, focusCategories) &&
        other.experienceLevel == experienceLevel &&
        other.dailyAvailableMinutes == dailyAvailableMinutes &&
        other.preferredReminderTime == preferredReminderTime &&
        other.streakDays == streakDays &&
        other.longestStreak == longestStreak &&
        other.completedTasksCount == completedTasksCount &&
        listEquals(other.activeRoadmapIds, activeRoadmapIds) &&
        other.notificationsEnabled == notificationsEnabled &&
        other.createdAt == createdAt &&
        other.updatedAt == updatedAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    displayName,
    email,
    Object.hashAll(focusCategories),
    experienceLevel,
    dailyAvailableMinutes,
    preferredReminderTime,
    streakDays,
    longestStreak,
    completedTasksCount,
    Object.hashAll(activeRoadmapIds),
    notificationsEnabled,
    createdAt,
    updatedAt,
  );
}

String? _asNullableString(Object? value) {
  if (value == null) return null;
  final str = value.toString();
  return str.isEmpty ? null : str;
}

int? _asInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}

List<String> _asStringList(Object? value) {
  if (value is Iterable) {
    return List<String>.unmodifiable(value.map((item) => item.toString()));
  }
  return const <String>[];
}

DateTime? _parseDateTime(Object? value) {
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return null;
}
