import 'package:flutter/foundation.dart';

/// Weekly progress milestone and optional reward badge within a [Roadmap].
@immutable
class Milestone {
  const Milestone({
    required this.weekNumber,
    this.title = '',
    this.rewardBadge = '',
    this.goal,
    this.isAchieved = false,
    this.achievedAt,
  });

  final int weekNumber;
  final String title;
  final String rewardBadge;
  final String? goal;
  final bool isAchieved;
  final DateTime? achievedAt;

  factory Milestone.fromJson(Map<String, dynamic> json) {
    final achievedAt = _parseDateTime(json['achievedAt']);
    final weekRaw = json['weekNumber'] ?? json['week'];

    return Milestone(
      weekNumber: weekRaw is num ? weekRaw.toInt() : 1,
      title: (json['title'] as String?) ?? '',
      rewardBadge: (json['rewardBadge'] as String?) ?? '',
      goal: json['goal'] as String?,
      isAchieved: json['isAchieved'] as bool? ?? achievedAt != null,
      achievedAt: achievedAt,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'weekNumber': weekNumber,
      'title': title,
      'rewardBadge': rewardBadge,
      if (goal != null) 'goal': goal,
      'isAchieved': isAchieved,
      if (achievedAt != null) 'achievedAt': achievedAt!.toIso8601String(),
    };
  }

  Milestone copyWith({
    int? weekNumber,
    String? title,
    String? rewardBadge,
    String? goal,
    bool? isAchieved,
    DateTime? achievedAt,
    bool clearAchievedAt = false,
  }) {
    return Milestone(
      weekNumber: weekNumber ?? this.weekNumber,
      title: title ?? this.title,
      rewardBadge: rewardBadge ?? this.rewardBadge,
      goal: goal ?? this.goal,
      isAchieved: isAchieved ?? this.isAchieved,
      achievedAt: clearAchievedAt ? null : (achievedAt ?? this.achievedAt),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Milestone &&
        other.weekNumber == weekNumber &&
        other.title == title &&
        other.rewardBadge == rewardBadge &&
        other.goal == goal &&
        other.isAchieved == isAchieved &&
        other.achievedAt == achievedAt;
  }

  @override
  int get hashCode =>
      Object.hash(weekNumber, title, rewardBadge, goal, isAchieved, achievedAt);
}

DateTime? _parseDateTime(Object? value) {
  if (value is DateTime) return value;
  if (value is String && value.isNotEmpty) return DateTime.tryParse(value);
  if (value is int) return DateTime.fromMillisecondsSinceEpoch(value);
  return null;
}
