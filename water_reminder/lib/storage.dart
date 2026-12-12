import 'package:shared_preferences/shared_preferences.dart';

/// Most reminders scheduled per day (keeps us far below the iOS limit of 64).
const int maxReminders = 40;

String formatMinutes(int minutes) {
  final h = minutes ~/ 60;
  final m = minutes % 60;
  final h12 = h % 12 == 0 ? 12 : h % 12;
  final suffix = h < 12 ? 'AM' : 'PM';
  return '$h12:${m.toString().padLeft(2, '0')} $suffix';
}

class Profile {
  const Profile({
    required this.gender,
    required this.age,
    required this.heightCm,
    required this.weightKg,
    required this.activity,
    required this.wakeMin,
    required this.sleepMin,
    required this.goalMl,
    required this.customGoal,
    required this.glassMl,
    required this.intervalMin,
    required this.remindersOn,
  });

  final String gender; // male | female | other
  final int age;
  final double heightCm;
  final double weightKg;
  final int activity; // 0 light, 1 moderate, 2 active
  final int wakeMin; // minutes after midnight
  final int sleepMin;
  final int goalMl;
  final bool customGoal;
  final int glassMl;
  final int intervalMin;
  final bool remindersOn;

  static const Profile defaults = Profile(
    gender: 'male',
    age: 25,
    heightCm: 170,
    weightKg: 65,
    activity: 1,
    wakeMin: 7 * 60,
    sleepMin: 22 * 60,
    goalMl: 2200,
    customGoal: false,
    glassMl: 250,
    intervalMin: 90,
    remindersOn: true,
  );

  Profile copyWith({bool? remindersOn}) => Profile(
        gender: gender,
        age: age,
        heightCm: heightCm,
        weightKg: weightKg,
        activity: activity,
        wakeMin: wakeMin,
        sleepMin: sleepMin,
        goalMl: goalMl,
        customGoal: customGoal,
        glassMl: glassMl,
        intervalMin: intervalMin,
        remindersOn: remindersOn ?? this.remindersOn,
      );

  /// Reminder times (minutes after midnight) from wake-up to bedtime.
  List<int> reminderMinutes() {
    final out = <int>[];
    for (var m = wakeMin; m <= sleepMin && out.length < maxReminders; m += intervalMin) {
      out.add(m);
    }
    return out;
  }
}

/// All data lives on the phone in SharedPreferences. No server, no login.
class WaterStore {
  WaterStore(this.prefs);
  final SharedPreferences prefs;

  /// Pass reload: true when another isolate (the notification button handler)
  /// may have changed the data since this isolate last read it.
  static Future<WaterStore> open({bool reload = false}) async {
    final p = await SharedPreferences.getInstance();
    if (reload) await p.reload();
    return WaterStore(p);
  }

  bool get onboarded => prefs.getBool('onboarded') ?? false;
  Future<void> setOnboarded() => prefs.setBool('onboarded', true);

  Profile get profile {
    const d = Profile.defaults;
    return Profile(
      gender: prefs.getString('gender') ?? d.gender,
      age: prefs.getInt('age') ?? d.age,
      heightCm: prefs.getDouble('heightCm') ?? d.heightCm,
      weightKg: prefs.getDouble('weightKg') ?? d.weightKg,
      activity: prefs.getInt('activity') ?? d.activity,
      wakeMin: prefs.getInt('wakeMin') ?? d.wakeMin,
      sleepMin: prefs.getInt('sleepMin') ?? d.sleepMin,
      goalMl: prefs.getInt('goalMl') ?? d.goalMl,
      customGoal: prefs.getBool('customGoal') ?? d.customGoal,
      glassMl: prefs.getInt('glassMl') ?? d.glassMl,
      intervalMin: prefs.getInt('intervalMin') ?? d.intervalMin,
      remindersOn: prefs.getBool('remindersOn') ?? d.remindersOn,
    );
  }

  Future<void> saveProfile(Profile p) async {
    await prefs.setString('gender', p.gender);
    await prefs.setInt('age', p.age);
    await prefs.setDouble('heightCm', p.heightCm);
    await prefs.setDouble('weightKg', p.weightKg);
    await prefs.setInt('activity', p.activity);
    await prefs.setInt('wakeMin', p.wakeMin);
    await prefs.setInt('sleepMin', p.sleepMin);
    await prefs.setInt('goalMl', p.goalMl);
    await prefs.setBool('customGoal', p.customGoal);
    await prefs.setInt('glassMl', p.glassMl);
    await prefs.setInt('intervalMin', p.intervalMin);
    await prefs.setBool('remindersOn', p.remindersOn);
  }

  String _key(DateTime d) =>
      'log_${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  List<int> entries(DateTime day) =>
      (prefs.getStringList(_key(day)) ?? const <String>[]).map(int.parse).toList();

  int totalFor(DateTime day) => entries(day).fold(0, (a, b) => a + b);

  Future<void> addEntry(int ml, [DateTime? day]) async {
    final d = day ?? DateTime.now();
    final list = prefs.getStringList(_key(d)) ?? <String>[];
    await prefs.setStringList(_key(d), [...list, ml.toString()]);
  }

  Future<void> undoLast([DateTime? day]) async {
    final d = day ?? DateTime.now();
    final list = [...(prefs.getStringList(_key(d)) ?? <String>[])];
    if (list.isEmpty) return;
    list.removeLast();
    await prefs.setStringList(_key(d), list);
  }
}
