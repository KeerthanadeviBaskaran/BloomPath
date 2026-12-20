import 'package:flutter/foundation.dart';

import 'task.dart';

/// Ordered stage of a [Roadmap], grouping related [Task] items.
@immutable
class Phase {
  const Phase({
    required this.phaseNumber,
    required this.title,
    this.description,
    this.weeks,
    this.durationWeeks,
    this.tasks = const <Task>[],
  });

  final int phaseNumber;
  final String title;
  final String? description;
  final String? weeks;
  final int? durationWeeks;
  final List<Task> tasks;

  factory Phase.fromJson(Map<String, dynamic> json) {
    final rawTasks = json['tasks'];
    final tasks = rawTasks is Iterable
        ? List<Task>.unmodifiable(
            rawTasks.whereType<Map<String, dynamic>>().map(Task.fromJson),
          )
        : const <Task>[];

    final numberRaw = json['phaseNumber'];
    final durationRaw = json['durationWeeks'];

    return Phase(
      phaseNumber: numberRaw is num ? numberRaw.toInt() : 1,
      title: (json['title'] as String?) ?? '',
      description: json['description'] as String?,
      weeks: json['weeks'] as String?,
      durationWeeks: durationRaw is num ? durationRaw.toInt() : null,
      tasks: tasks,
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'phaseNumber': phaseNumber,
      'title': title,
      if (description != null) 'description': description,
      if (weeks != null) 'weeks': weeks,
      if (durationWeeks != null) 'durationWeeks': durationWeeks,
      'tasks': tasks.map((task) => task.toJson()).toList(),
    };
  }

  Phase copyWith({
    int? phaseNumber,
    String? title,
    String? description,
    String? weeks,
    int? durationWeeks,
    List<Task>? tasks,
  }) {
    return Phase(
      phaseNumber: phaseNumber ?? this.phaseNumber,
      title: title ?? this.title,
      description: description ?? this.description,
      weeks: weeks ?? this.weeks,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      tasks: List<Task>.unmodifiable(tasks ?? this.tasks),
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Phase &&
        other.phaseNumber == phaseNumber &&
        other.title == title &&
        other.description == description &&
        other.weeks == weeks &&
        other.durationWeeks == durationWeeks &&
        listEquals(other.tasks, tasks);
  }

  @override
  int get hashCode => Object.hash(
    phaseNumber,
    title,
    description,
    weeks,
    durationWeeks,
    Object.hashAll(tasks),
  );
}
