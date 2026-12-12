import 'package:flutter/foundation.dart';

import 'notifications.dart';
import 'storage.dart';

/// Holds the app state and talks to storage + notifications.
class AppController extends ChangeNotifier {
  AppController(this._store);

  WaterStore _store;
  bool notificationsOn = true;

  Profile get profile => _store.profile;
  bool get onboarded => _store.onboarded;
  int get todayTotal => _store.totalFor(DateTime.now());
  bool get hasEntriesToday => _store.entries(DateTime.now()).isNotEmpty;

  /// Totals for the last [n] days, oldest first.
  List<MapEntry<DateTime, int>> lastDays(int n) {
    final now = DateTime.now();
    return [
      for (var i = n - 1; i >= 0; i--)
        MapEntry(
          DateTime(now.year, now.month, now.day - i),
          _store.totalFor(DateTime(now.year, now.month, now.day - i)),
        ),
    ];
  }

  Future<void> init() async {
    notificationsOn = await notificationsEnabled();
    if (onboarded) await syncReminders(_store);
    notifyListeners();
  }

  /// Re-reads everything from disk (the notification buttons may have changed it).
  Future<void> refresh() async {
    _store = await WaterStore.open(reload: true);
    notificationsOn = await notificationsEnabled();
    notifyListeners();
  }

  Future<void> addWater(int ml) async {
    await _store.addEntry(ml);
    await syncReminders(_store);
    notifyListeners();
  }

  Future<void> undo() async {
    await _store.undoLast();
    await syncReminders(_store);
    notifyListeners();
  }

  Future<void> saveProfile(Profile p) async {
    await _store.saveProfile(p);
    await syncReminders(_store);
    notifyListeners();
  }

  Future<void> completeOnboarding(Profile p) async {
    await _store.saveProfile(p);
    await _store.setOnboarded();
    notificationsOn = await requestNotificationPermission();
    await syncReminders(_store);
    notifyListeners();
  }

  Future<void> askNotificationPermission() async {
    notificationsOn = await requestNotificationPermission();
    notifyListeners();
  }
}
