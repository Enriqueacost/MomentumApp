import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../domain/models/momentum_models.dart';
import 'firebase_sync_service.dart';

class MomentumRepository {
  MomentumRepository({FirebaseSyncService? syncService})
    : _syncService = syncService ?? FirebaseSyncService();

  final FirebaseSyncService _syncService;
  Database? _db;
  MomentumSnapshot _memory = _seedSnapshot();

  Future<MomentumSnapshot> load() async {
    final db = await _databaseOrNull();
    if (db == null) return _memory;

    await _seedIfNeeded(db);

    final habits = (await db.query(
      'habits',
      orderBy: 'sort_order',
    )).map(Habit.fromMap).toList();
    final completions = (await db.query('habit_completions'))
        .map(
          (row) => completionKey(
            row['habit_id'] as String,
            DateTime.parse(row['date'] as String),
          ),
        )
        .toSet();
    final phrases = (await db.query(
      'phrases',
      orderBy: 'id',
    )).map((row) => row['text'] as String).toList();
    final settings = await _loadSettings(db);
    final focusSessions = (await db.query(
      'focus_sessions',
      orderBy: 'completed_at DESC',
    )).map((row) => DateTime.parse(row['completed_at'] as String)).toList();

    return MomentumSnapshot(
      habits: habits,
      completions: completions,
      phrases: phrases,
      settings: settings,
      focusSessions: focusSessions,
    );
  }

  Future<MomentumSnapshot> toggleHabit(
    MomentumSnapshot current,
    String habitId,
    DateTime date,
  ) async {
    if (dateKey(date) != dateKey(DateTime.now())) return current;

    final key = completionKey(habitId, date);
    final next = Set<String>.from(current.completions);
    final db = await _databaseOrNull();
    if (next.contains(key)) {
      next.remove(key);
      await db?.delete(
        'habit_completions',
        where: 'habit_id = ? AND date = ?',
        whereArgs: [habitId, dateKey(date)],
      );
    } else {
      next.add(key);
      await db?.insert('habit_completions', {
        'habit_id': habitId,
        'date': dateKey(date),
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    }

    final snapshot = current.copyWith(completions: next);
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<MomentumSnapshot> addHabit(
    MomentumSnapshot current,
    String name,
    String emoji,
  ) async {
    final title = name.trim();
    if (title.isEmpty) return current;

    final habit = Habit(
      id: 'habit_${DateTime.now().microsecondsSinceEpoch}',
      nameEn: title,
      nameEs: title,
      emoji: emoji.trim().isEmpty ? '✅' : emoji.trim(),
      color: _habitColors[current.habits.length % _habitColors.length],
    );
    final db = await _databaseOrNull();
    if (db != null) {
      await db.insert('habits', {
        ...habit.toMap(),
        'sort_order': current.habits.length,
      });
    }

    final snapshot = current.copyWith(habits: [...current.habits, habit]);
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<MomentumSnapshot> deleteHabit(
    MomentumSnapshot current,
    String habitId,
  ) async {
    final db = await _databaseOrNull();
    if (db != null) {
      await db.delete(
        'habit_completions',
        where: 'habit_id = ?',
        whereArgs: [habitId],
      );
      await db.delete('habits', where: 'id = ?', whereArgs: [habitId]);
    }

    final snapshot = current.copyWith(
      habits: current.habits.where((habit) => habit.id != habitId).toList(),
      completions: current.completions
          .where((key) => !key.startsWith('$habitId|'))
          .toSet(),
    );
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<MomentumSnapshot> saveSettings(
    MomentumSnapshot current,
    AppSettings settings,
  ) async {
    final db = await _databaseOrNull();
    if (db != null) {
      await db.insert('settings', {
        'key': 'sound',
        'value': settings.sound,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await db.insert('settings', {
        'key': 'notifications',
        'value': settings.notificationsEnabled ? '1' : '0',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await db.insert('settings', {
        'key': 'reminder_time',
        'value': settings.reminderTime,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      await db.insert('settings', {
        'key': 'night_summary',
        'value': settings.nightSummaryEnabled ? '1' : '0',
      }, conflictAlgorithm: ConflictAlgorithm.replace);
    }

    final snapshot = current.copyWith(settings: settings);
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<MomentumSnapshot> addPhrase(
    MomentumSnapshot current,
    String phrase,
  ) async {
    final text = phrase.trim();
    if (text.isEmpty) return current;

    await (await _databaseOrNull())?.insert('phrases', {'text': text});
    final snapshot = current.copyWith(phrases: [...current.phrases, text]);
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<MomentumSnapshot> deletePhrase(
    MomentumSnapshot current,
    String phrase,
  ) async {
    await (await _databaseOrNull())?.delete(
      'phrases',
      where: 'text = ?',
      whereArgs: [phrase],
    );
    final snapshot = current.copyWith(
      phrases: current.phrases.where((item) => item != phrase).toList(),
    );
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<MomentumSnapshot> addFocusSession(
    MomentumSnapshot current,
    int minutes,
    String sound,
  ) async {
    final completedAt = DateTime.now();
    await (await _databaseOrNull())?.insert('focus_sessions', {
      'minutes': minutes,
      'sound': sound,
      'completed_at': completedAt.toIso8601String(),
    });
    final snapshot = current.copyWith(
      focusSessions: [completedAt, ...current.focusSessions],
    );
    _memory = snapshot;
    await _syncService.pushSnapshot(snapshot);
    return snapshot;
  }

  Future<Database?> _databaseOrNull() async {
    if (!Platform.isAndroid) return null;
    if (_db != null) return _db;

    final path = p.join(await getDatabasesPath(), 'momentum.db');
    _db = await openDatabase(path, version: 1, onCreate: _create);
    return _db;
  }

  Future<void> _create(Database db, int version) async {
    await db.execute('''
      CREATE TABLE habits(
        id TEXT PRIMARY KEY,
        name_en TEXT NOT NULL,
        name_es TEXT NOT NULL,
        emoji TEXT NOT NULL,
        color INTEGER NOT NULL,
        sort_order INTEGER NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE habit_completions(
        habit_id TEXT NOT NULL,
        date TEXT NOT NULL,
        PRIMARY KEY(habit_id, date)
      )
    ''');
    await db.execute(
      'CREATE TABLE phrases(id INTEGER PRIMARY KEY AUTOINCREMENT, text TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE settings(key TEXT PRIMARY KEY, value TEXT NOT NULL)',
    );
    await db.execute(
      'CREATE TABLE focus_sessions(id INTEGER PRIMARY KEY AUTOINCREMENT, minutes INTEGER NOT NULL, sound TEXT NOT NULL, completed_at TEXT NOT NULL)',
    );
  }

  Future<void> _seedIfNeeded(Database db) async {
    final count =
        Sqflite.firstIntValue(
          await db.rawQuery('SELECT COUNT(*) FROM habits'),
        ) ??
        0;
    if (count > 0) return;

    final batch = db.batch();
    for (var index = 0; index < _defaultHabits.length; index++) {
      batch.insert('habits', {
        ..._defaultHabits[index].toMap(),
        'sort_order': index,
      });
    }
    for (final phrase in _defaultPhrases) {
      batch.insert('phrases', {'text': phrase});
    }
    batch.insert('settings', {
      'key': 'sound',
      'value': AppSettings.defaults.sound,
    });
    batch.insert('settings', {'key': 'notifications', 'value': '1'});
    batch.insert('settings', {
      'key': 'reminder_time',
      'value': AppSettings.defaults.reminderTime,
    });
    batch.insert('settings', {'key': 'night_summary', 'value': '1'});
    await batch.commit(noResult: true);
  }

  Future<AppSettings> _loadSettings(Database db) async {
    final rows = await db.query('settings');
    final values = {
      for (final row in rows) row['key'] as String: row['value'] as String,
    };
    return AppSettings(
      sound: values['sound'] ?? AppSettings.defaults.sound,
      notificationsEnabled: values['notifications'] != '0',
      reminderTime:
          values['reminder_time'] ?? AppSettings.defaults.reminderTime,
      nightSummaryEnabled: values['night_summary'] != '0',
    );
  }

  static MomentumSnapshot _seedSnapshot() {
    return MomentumSnapshot(
      habits: _defaultHabits,
      completions: _demoCompletions(),
      phrases: _defaultPhrases,
      settings: AppSettings.defaults,
      focusSessions: [DateTime.now().subtract(const Duration(days: 1))],
    );
  }

  static Set<String> _demoCompletions() {
    final today = DateTime.now();
    final values = <String>{};
    for (var dayOffset = 0; dayOffset < 20; dayOffset++) {
      final date = today.subtract(Duration(days: dayOffset));
      for (var index = 0; index < _defaultHabits.length; index++) {
        if ((dayOffset + index) % 4 != 0) {
          values.add(completionKey(_defaultHabits[index].id, date));
        }
      }
    }
    return values;
  }
}

const _defaultHabits = [
  Habit(
    id: 'exercise',
    nameEn: 'Exercise',
    nameEs: 'Ejercicio',
    emoji: '🏃',
    color: 0xFFFFB84D,
  ),
  Habit(
    id: 'study',
    nameEn: 'Study 2h',
    nameEs: 'Estudio 2hs',
    emoji: '📚',
    color: 0xFF6DE3B3,
  ),
  Habit(
    id: 'meditation',
    nameEn: 'Meditation',
    nameEs: 'Meditacion',
    emoji: '🧘',
    color: 0xFFFFD166,
  ),
  Habit(
    id: 'reading',
    nameEn: 'Reading',
    nameEs: 'Lectura',
    emoji: '📖',
    color: 0xFF8FD1FF,
  ),
];

const _habitColors = [
  0xFFFFB84D,
  0xFF6DE3B3,
  0xFFFFD166,
  0xFF8FD1FF,
  0xFFFF8FA3,
  0xFFC5A3FF,
];

const _defaultPhrases = [
  'Eres mejor que el 0.1%',
  'Cada dia cuenta',
  'Sigue adelante, lo estas logrando!',
  'La constancia es la clave del exito',
  'Tu esfuerzo de hoy es tu orgullo de manana',
];
