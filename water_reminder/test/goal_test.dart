import 'package:flutter_test/flutter_test.dart';
import 'package:water_reminder/goal.dart';
import 'package:water_reminder/storage.dart';

void main() {
  group('recommendedGoalMl', () {
    test('moderate male 70 kg', () {
      expect(
        recommendedGoalMl(gender: 'male', age: 30, weightKg: 70, activity: 1),
        2600,
      );
    });

    test('moderate female 60 kg', () {
      expect(
        recommendedGoalMl(gender: 'female', age: 30, weightKg: 60, activity: 1),
        2100,
      );
    });

    test('older adults get a slightly lower goal', () {
      expect(
        recommendedGoalMl(gender: 'male', age: 60, weightKg: 70, activity: 0),
        2150,
      );
    });

    test('result is clamped to 1500-4000 ml', () {
      expect(recommendedGoalMl(gender: 'other', age: 30, weightKg: 30, activity: 0), 1500);
      expect(recommendedGoalMl(gender: 'male', age: 30, weightKg: 200, activity: 2), 4000);
    });
  });

  group('reminders', () {
    test('every 90 min from 7:00 to 22:00', () {
      final times = Profile.defaults.reminderMinutes();
      expect(times.first, 7 * 60);
      expect(times.last, 22 * 60);
      expect(times.length, 11);
    });

    test('formatMinutes', () {
      expect(formatMinutes(0), '12:00 AM');
      expect(formatMinutes(7 * 60 + 5), '7:05 AM');
      expect(formatMinutes(13 * 60), '1:00 PM');
    });
  });
}
