import 'dart:convert';
import 'dart:io';

import 'package:bloompath/models/milestone.dart';
import 'package:bloompath/models/phase.dart';
import 'package:bloompath/models/roadmap.dart';
import 'package:bloompath/models/task.dart';
import 'package:bloompath/models/user_profile.dart';
import 'package:flutter_test/flutter_test.dart';

Directory _resolveTemplatesDir() {
  final candidates = <String>['../../content/templates', 'content/templates'];
  for (final path in candidates) {
    final dir = Directory(path);
    if (dir.existsSync()) return dir;
  }
  throw StateError(
    'Could not locate content/templates from ${Directory.current.path}',
  );
}

void main() {
  group('Roadmap & template JSON compatibility', () {
    test(
      'parses and round-trips every merged template in content/templates/',
      () {
        final templatesDir = _resolveTemplatesDir();
        final jsonFiles =
            templatesDir
                .listSync()
                .whereType<File>()
                .where((file) => file.path.endsWith('.json'))
                .toList()
              ..sort((a, b) => a.path.compareTo(b.path));

        expect(jsonFiles.length, greaterThanOrEqualTo(22));

        for (final file in jsonFiles) {
          final decoded =
              jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
          final roadmap = Roadmap.fromJson(decoded);

          expect(roadmap.id, isNotEmpty, reason: 'Missing id in ${file.path}');
          expect(
            roadmap.title,
            isNotEmpty,
            reason: 'Missing title in ${file.path}',
          );
          expect(
            roadmap.phases,
            isNotEmpty,
            reason: 'Missing phases in ${file.path}',
          );

          final serialized = roadmap.toJson();
          final roundTripped = Roadmap.fromJson(serialized);
          expect(
            roundTripped,
            equals(roadmap),
            reason: 'Round-trip mismatch for ${file.path}',
          );
        }
      },
    );

    test(
      'handles all known categories plus unknown/future category strings safely',
      () {
        const known = <String, RoadmapCategory>{
          'fitness': RoadmapCategory.fitness,
          'sleep': RoadmapCategory.sleep,
          'skincare': RoadmapCategory.skincare,
          'haircare': RoadmapCategory.haircare,
          'nutrition': RoadmapCategory.nutrition,
          'hydration': RoadmapCategory.hydration,
          'ergonomics': RoadmapCategory.ergonomics,
          'mental': RoadmapCategory.mental,
          'study': RoadmapCategory.study,
          'wellness': RoadmapCategory.wellness,
          'eyecare': RoadmapCategory.eyecare,
        };

        for (final entry in known.entries) {
          final roadmap = Roadmap.fromJson(<String, dynamic>{
            'id': 'cat-${entry.key}',
            'title': 'Category check',
            'category': entry.key.toUpperCase(),
          });
          expect(roadmap.categoryType, equals(entry.value));
        }

        final future = Roadmap.fromJson(<String, dynamic>{
          'id': 'future-1',
          'title': 'Future category',
          'category': 'chronobiology_v2',
        });
        expect(future.category, equals('chronobiology_v2'));
        expect(future.categoryType, equals(RoadmapCategory.other));
        expect(future.toJson()['category'], equals('chronobiology_v2'));
      },
    );
  });

  group('Safe defaults, copyWith, and round-trip serialization', () {
    test('Task handles missing optional fields and id fallback safely', () {
      final minimal = Task.fromJson(<String, dynamic>{
        'id': 'legacy-t1',
        'title': '20-20-20 Visual Rest',
      });

      expect(minimal.taskId, equals('legacy-t1'));
      expect(minimal.description, isEmpty);
      expect(minimal.durationMinutes, equals(0));
      expect(minimal.frequency, equals('daily'));
      expect(minimal.dayOfWeek, isEmpty);
      expect(minimal.recommendedTime, isNull);
      expect(minimal.equipmentNeeded, isEmpty);
      expect(minimal.customReminderTime, isNull);
      expect(minimal.completedAt, isNull);
      expect(minimal.isCompleted, isFalse);

      final completedTime = DateTime.utc(2026, 12, 20, 9, 30);
      final updated = minimal.copyWith(
        recommendedTime: '08:00',
        equipmentNeeded: const <String>['Mat'],
        customReminderTime: '08:15',
        completedAt: completedTime,
        isCompleted: true,
      );

      expect(Task.fromJson(updated.toJson()), equals(updated));
      final cleared = updated.copyWith(
        clearRecommendedTime: true,
        clearCustomReminderTime: true,
        clearCompletedAt: true,
        isCompleted: false,
      );
      expect(cleared.recommendedTime, isNull);
      expect(cleared.customReminderTime, isNull);
      expect(cleared.completedAt, isNull);
    });

    test(
      'Milestone, Phase, and UserProfile round-trip and copyWith cleanly',
      () {
        final milestone = Milestone.fromJson(<String, dynamic>{
          'week': 1,
          'goal': 'Build steady breaks',
        });
        expect(milestone.weekNumber, equals(1));
        expect(milestone.goal, equals('Build steady breaks'));
        expect(milestone.title, isEmpty);
        expect(milestone.rewardBadge, isEmpty);
        final achieved = milestone.copyWith(
          title: 'First Week',
          rewardBadge: 'Focus Star',
          isAchieved: true,
          achievedAt: DateTime.utc(2026, 12, 20),
        );
        expect(Milestone.fromJson(achieved.toJson()), equals(achieved));

        final phase = Phase.fromJson(<String, dynamic>{
          'phaseNumber': 2,
          'title': 'Phase Two',
          'weeks': 'Weeks 2-3',
          'tasks': <Map<String, dynamic>>[
            <String, dynamic>{'taskId': 't2', 'title': 'Hydrate'},
          ],
        });
        final updatedPhase = phase.copyWith(durationWeeks: 2);
        expect(Phase.fromJson(updatedPhase.toJson()), equals(updatedPhase));

        final profile = UserProfile.fromJson(<String, dynamic>{
          'uid': 'user-42',
          'displayName': 'Parv',
          'focusCategories': const <String>['sleep', 'study'],
          'activeRoadmapIds': const <String>['sleep-circadian-reset-v1'],
          'preferredReminderTime': '21:30',
          'createdAt': '2026-12-20T05:00:00.000Z',
        });
        expect(profile.id, equals('user-42'));
        expect(profile.experienceLevel, equals('beginner'));
        expect(profile.dailyAvailableMinutes, equals(15));
        expect(profile.notificationsEnabled, isTrue);

        final incremented = profile.copyWith(
          streakDays: 4,
          longestStreak: 4,
          completedTasksCount: 9,
          clearPreferredReminderTime: true,
        );
        expect(incremented.preferredReminderTime, isNull);
        expect(UserProfile.fromJson(incremented.toJson()), equals(incremented));
      },
    );
  });
}
