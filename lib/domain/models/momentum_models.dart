class Habit {
  const Habit({
    required this.id,
    required this.nameEn,
    required this.nameEs,
    required this.emoji,
    required this.color,
  });

  final String id;
  final String nameEn;
  final String nameEs;
  final String emoji;
  final int color;

  String nameFor(String languageCode) => languageCode == 'es' ? nameEs : nameEn;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name_en': nameEn,
      'name_es': nameEs,
      'emoji': emoji,
      'color': color,
    };
  }

  factory Habit.fromMap(Map<String, Object?> map) {
    return Habit(
      id: map['id'] as String,
      nameEn: map['name_en'] as String,
      nameEs: map['name_es'] as String,
      emoji: map['emoji'] as String,
      color: map['color'] as int,
    );
  }
}

class AppSettings {
  const AppSettings({
    required this.sound,
    required this.notificationsEnabled,
    required this.reminderTime,
    required this.nightSummaryEnabled,
  });

  final String sound;
  final bool notificationsEnabled;
  final String reminderTime;
  final bool nightSummaryEnabled;

  AppSettings copyWith({
    String? sound,
    bool? notificationsEnabled,
    String? reminderTime,
    bool? nightSummaryEnabled,
  }) {
    return AppSettings(
      sound: sound ?? this.sound,
      notificationsEnabled: notificationsEnabled ?? this.notificationsEnabled,
      reminderTime: reminderTime ?? this.reminderTime,
      nightSummaryEnabled: nightSummaryEnabled ?? this.nightSummaryEnabled,
    );
  }

  static const defaults = AppSettings(
    sound: 'rain',
    notificationsEnabled: true,
    reminderTime: '08:00',
    nightSummaryEnabled: true,
  );
}

class MomentumSnapshot {
  const MomentumSnapshot({
    required this.habits,
    required this.completions,
    required this.phrases,
    required this.settings,
    required this.focusSessions,
  });

  final List<Habit> habits;
  final Set<String> completions;
  final List<String> phrases;
  final AppSettings settings;
  final List<DateTime> focusSessions;

  MomentumSnapshot copyWith({
    List<Habit>? habits,
    Set<String>? completions,
    List<String>? phrases,
    AppSettings? settings,
    List<DateTime>? focusSessions,
  }) {
    return MomentumSnapshot(
      habits: habits ?? this.habits,
      completions: completions ?? this.completions,
      phrases: phrases ?? this.phrases,
      settings: settings ?? this.settings,
      focusSessions: focusSessions ?? this.focusSessions,
    );
  }

  static MomentumSnapshot empty() {
    return const MomentumSnapshot(
      habits: [],
      completions: {},
      phrases: [],
      settings: AppSettings.defaults,
      focusSessions: [],
    );
  }
}

class Achievement {
  const Achievement({
    required this.icon,
    required this.title,
    required this.unlocked,
  });

  final String icon;
  final String title;
  final bool unlocked;
}

String dateKey(DateTime date) {
  final normalized = DateTime(date.year, date.month, date.day);
  final month = normalized.month.toString().padLeft(2, '0');
  final day = normalized.day.toString().padLeft(2, '0');
  return '${normalized.year}-$month-$day';
}

String completionKey(String habitId, DateTime date) =>
    '$habitId|${dateKey(date)}';
