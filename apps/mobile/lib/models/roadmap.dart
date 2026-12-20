import 'package:flutter/foundation.dart';

import 'milestone.dart';
import 'phase.dart';

/// Known roadmap wellness/habit categories, with [other] for future strings.
enum RoadmapCategory {
  fitness,
  sleep,
  skincare,
  haircare,
  nutrition,
  hydration,
  ergonomics,
  mental,
  study,
  wellness,
  eyecare,
  other,
}

/// Parses a category string into [RoadmapCategory] without throwing on unknown values.
RoadmapCategory parseRoadmapCategory(String? raw) {
  switch (raw?.trim().toLowerCase()) {
    case 'fitness':
      return RoadmapCategory.fitness;
    case 'sleep':
      return RoadmapCategory.sleep;
    case 'skincare':
      return RoadmapCategory.skincare;
    case 'haircare':
      return RoadmapCategory.haircare;
    case 'nutrition':
      return RoadmapCategory.nutrition;
    case 'hydration':
      return RoadmapCategory.hydration;
    case 'ergonomics':
      return RoadmapCategory.ergonomics;
    case 'mental':
      return RoadmapCategory.mental;
    case 'study':
      return RoadmapCategory.study;
    case 'wellness':
      return RoadmapCategory.wellness;
    case 'eyecare':
      return RoadmapCategory.eyecare;
    default:
      return RoadmapCategory.other;
  }
}

/// Complete habit or wellness roadmap matching `content/templates/*.json`.
@immutable
class Roadmap {
  const Roadmap({
    required this.id,
    required this.title,
    this.category = 'wellness',
    this.description = '',
    this.targetAudience = '',
    this.estimatedDurationWeeks = 1,
    this.safetyDisclaimer = '',
    this.milestones = const <Milestone>[],
    this.phases = const <Phase>[],
    this.weeklySchedule,
    this.createdAt,
  });

  final String id;
  final String title;

  /// Raw category string preserved for lossless JSON serialization.
  final String category;
  final String description;
  final String targetAudience;
  final int estimatedDurationWeeks;
  final String safetyDisclaimer;
  final List<Milestone> milestones;
  final List<Phase> phases;
  final Map<String, dynamic>? weeklySchedule;
  final DateTime? createdAt;

  /// Strongly typed category enum with safe fallback to [RoadmapCategory.other].
  RoadmapCategory get categoryType => parseRoadmapCategory(category);

  factory Roadmap.fromJson(Map<String, dynamic> json) {
    final rawMilestones = json['milestones'];
    final milestones = rawMilestones is Iterable
        ? List<Milestone>.unmodifiable(
            rawMilestones.whereType<Map<String, dynamic>>().map(
              Milestone.fromJson,
            ),
          )
        : const <Milestone>[];

    final rawPhases = json['phases'];
    final phases = rawPhases is Iterable
        ? List<Phase>.unmodifiable(
            rawPhases.whereType<Map<String, dynamic>>().map(Phase.fromJson),
          )
        : const <Phase>[];

    final rawSchedule = json['weeklySchedule'];
    final schedule = rawSchedule is Map<String, dynamic>
        ? Map<String, dynamic>.unmodifiable(rawSchedule)
        : null;

    final weeksRaw = json['estimatedDurationWeeks'];
    final createdRaw = json['createdAt'];

    return Roadmap(
      id: (json['id'] as String?) ?? '',
      title: (json['title'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'wellness',
      description: (json['description'] as String?) ?? '',
      targetAudience: (json['targetAudience'] as String?) ?? '',
      estimatedDurationWeeks: weeksRaw is num ? weeksRaw.toInt() : 1,
      safetyDisclaimer: (json['safetyDisclaimer'] as String?) ?? '',
      milestones: milestones,
      phases: phases,
      weeklySchedule: schedule,
      createdAt: createdRaw is String && createdRaw.isNotEmpty
          ? DateTime.tryParse(createdRaw)
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'title': title,
      'category': category,
      'description': description,
      'targetAudience': targetAudience,
      'estimatedDurationWeeks': estimatedDurationWeeks,
      'safetyDisclaimer': safetyDisclaimer,
      'milestones': milestones.map((m) => m.toJson()).toList(),
      'phases': phases.map((p) => p.toJson()).toList(),
      if (weeklySchedule != null)
        'weeklySchedule': Map<String, dynamic>.from(weeklySchedule!),
      if (createdAt != null) 'createdAt': createdAt!.toIso8601String(),
    };
  }

  Roadmap copyWith({
    String? id,
    String? title,
    String? category,
    String? description,
    String? targetAudience,
    int? estimatedDurationWeeks,
    String? safetyDisclaimer,
    List<Milestone>? milestones,
    List<Phase>? phases,
    Map<String, dynamic>? weeklySchedule,
    DateTime? createdAt,
  }) {
    return Roadmap(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      description: description ?? this.description,
      targetAudience: targetAudience ?? this.targetAudience,
      estimatedDurationWeeks:
          estimatedDurationWeeks ?? this.estimatedDurationWeeks,
      safetyDisclaimer: safetyDisclaimer ?? this.safetyDisclaimer,
      milestones: List<Milestone>.unmodifiable(milestones ?? this.milestones),
      phases: List<Phase>.unmodifiable(phases ?? this.phases),
      weeklySchedule: weeklySchedule != null
          ? Map<String, dynamic>.unmodifiable(weeklySchedule)
          : this.weeklySchedule,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Roadmap &&
        other.id == id &&
        other.title == title &&
        other.category == category &&
        other.description == description &&
        other.targetAudience == targetAudience &&
        other.estimatedDurationWeeks == estimatedDurationWeeks &&
        other.safetyDisclaimer == safetyDisclaimer &&
        listEquals(other.milestones, milestones) &&
        listEquals(other.phases, phases) &&
        mapEquals(other.weeklySchedule, weeklySchedule) &&
        other.createdAt == createdAt;
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    category,
    description,
    targetAudience,
    estimatedDurationWeeks,
    safetyDisclaimer,
    Object.hashAll(milestones),
    Object.hashAll(phases),
    weeklySchedule == null
        ? null
        : Object.hashAllUnordered(weeklySchedule!.keys),
    createdAt,
  );
}
