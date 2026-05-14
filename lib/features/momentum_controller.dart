import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';

import '../core/notifications/notification_service.dart';
import '../data/momentum_repository.dart';
import '../domain/models/momentum_models.dart';

final momentumRepositoryProvider = Provider<MomentumRepository>(
  (ref) => MomentumRepository(),
);

final momentumControllerProvider = ChangeNotifierProvider<MomentumController>((
  ref,
) {
  return MomentumController(ref.watch(momentumRepositoryProvider));
});

class MomentumController extends ChangeNotifier {
  MomentumController(this._repository) {
    unawaited(load());
  }

  final MomentumRepository _repository;
  MomentumSnapshot snapshot = MomentumSnapshot.empty();
  bool isLoading = true;
  int tabIndex = 0;
  int homeRangeIndex = 0;

  Future<void> load() async {
    isLoading = true;
    notifyListeners();
    snapshot = await _repository.load();
    isLoading = false;
    notifyListeners();
  }

  void setTab(int index) {
    tabIndex = index;
    notifyListeners();
  }

  void setHomeRange(int index) {
    homeRangeIndex = index;
    notifyListeners();
  }

  Future<void> toggleHabit(String habitId, DateTime date) async {
    if (!isToday(date)) return;
    snapshot = await _repository.toggleHabit(snapshot, habitId, date);
    notifyListeners();
  }

  Future<void> addHabit(String name, String emoji) async {
    snapshot = await _repository.addHabit(snapshot, name, emoji);
    notifyListeners();
  }

  Future<void> deleteHabit(String habitId) async {
    snapshot = await _repository.deleteHabit(snapshot, habitId);
    notifyListeners();
  }



  Future<void> setNotificationsEnabled(bool enabled) async {
    final next = snapshot.settings.copyWith(notificationsEnabled: enabled);
    snapshot = await _repository.saveSettings(snapshot, next);
    if (enabled) {
      await NotificationService.instance.scheduleDailyReminder(
        snapshot.settings.reminderTime,
      );
    } else {
      await NotificationService.instance.cancelAll();
    }
    notifyListeners();
  }

  Future<void> setNightSummary(bool enabled) async {
    final next = snapshot.settings.copyWith(nightSummaryEnabled: enabled);
    snapshot = await _repository.saveSettings(snapshot, next);
    notifyListeners();
  }

  Future<void> setReminderTime(String value) async {
    final next = snapshot.settings.copyWith(reminderTime: value);
    snapshot = await _repository.saveSettings(snapshot, next);
    if (snapshot.settings.notificationsEnabled) {
      await NotificationService.instance.scheduleDailyReminder(value);
    }
    notifyListeners();
  }

  Future<void> addPhrase(String phrase) async {
    snapshot = await _repository.addPhrase(snapshot, phrase);
    notifyListeners();
  }

  Future<void> deletePhrase(String phrase) async {
    snapshot = await _repository.deletePhrase(snapshot, phrase);
    notifyListeners();
  }

  Future<void> addFocusSession(int minutes) async {
    snapshot = await _repository.addFocusSession(
      snapshot,
      minutes,
      snapshot.settings.sound,
    );
    notifyListeners();
  }

  bool isCompleted(String habitId, DateTime date) {
    return snapshot.completions.contains(completionKey(habitId, date));
  }

  bool isToday(DateTime date) => dateKey(date) == dateKey(DateTime.now());

  int completedCount(DateTime date) {
    return snapshot.habits.where((habit) => isCompleted(habit.id, date)).length;
  }

  double completionRatio(DateTime date) {
    if (snapshot.habits.isEmpty) return 0;
    return completedCount(date) / snapshot.habits.length;
  }

  int get currentStreak {
    var streak = 0;
    var cursor = DateTime.now();
    while (completedCount(cursor) > 0) {
      streak++;
      cursor = cursor.subtract(const Duration(days: 1));
    }
    return streak;
  }

  int get perfectDays {
    final days = <String>{};
    for (final key in snapshot.completions) {
      days.add(key.split('|').last);
    }
    return days.where((day) {
      final date = DateTime.parse(day);
      return completedCount(date) == snapshot.habits.length;
    }).length;
  }

  int get activeDays {
    return snapshot.completions
        .map((key) => key.split('|').last)
        .toSet()
        .length;
  }

  int get monthCompletionPercent {
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final total = daysInMonth * snapshot.habits.length;
    if (total == 0) return 0;
    final completed = snapshot.completions.where((key) {
      final date = DateTime.parse(key.split('|').last);
      return date.year == now.year && date.month == now.month;
    }).length;
    return (completed / total * 100).round();
  }

  List<int> get weeklyCompletedCounts {
    final today = DateTime.now();
    final start = today.subtract(Duration(days: today.weekday - 1));
    return List.generate(
      7,
      (index) => completedCount(start.add(Duration(days: index))),
    );
  }

  List<int> get monthlyCompletedCounts {
    final today = DateTime.now();
    final days = DateTime(today.year, today.month + 1, 0).day;
    return List.generate(
      days,
      (index) => completedCount(DateTime(today.year, today.month, index + 1)),
    );
  }
}
