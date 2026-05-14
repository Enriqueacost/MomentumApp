import 'dart:async';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

class AppLocalizations {
  AppLocalizations(this.locale);

  final Locale locale;

  static const supportedLocales = [Locale('en'), Locale('es')];
  static const delegate = _AppLocalizationsDelegate();

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const _values = {
    'en': {
       'appName': 'Momentum',
       'home': 'Home',
       'stats': 'Stats',
       'settings': 'Settings',
      'productivity': 'My Productivity',
      'currentStreak': 'Current streak',
      'days': 'days',
      'goalProgress': '30-day goal - {percent}% reached',
      'today': 'Today',
      'habitsLeft': '{count} habits left',
      'addHabit': 'Add habit',
      'deleteHabit': 'Delete habit',
      'habitName': 'Habit name',
      'habitEmoji': 'Emoji',
      'todayOnly': 'You can only mark today.',
      'monthSummary': 'Month summary',
      'allDone': 'Perfect day completed. Streak updated!',
      'thisWeek': 'This week',
      'thisMonth': 'This month',
      'weeklyProgress': 'Weekly progress',
      'progressCalendar': 'Progress calendar',
      'achievements': 'Achievements',
      'quoteOfDay': 'Quote of the day',
      'average': 'Average',
      'week': 'Week',
      'perfectDays': 'Perfect days',
      'completed': 'Completed',
      'activeDays': 'Active days',
       'personalize': 'Personalize your experience',
       'motivationalPhrases': 'Motivational phrases',
       'add': 'Add',
       'notifications': 'Notifications',
       'dailyReminders': 'Daily reminders',
       'habitAlerts': 'Habit alerts',
       'reminderTime': 'Reminder time',
       'nightSummary': 'Night summary',
       'version': 'Version 1.0.0 - Built for your growth',
       'ready': 'ready to start',
      'running': 'stay with the rhythm',
      'paused': 'paused',
      'customPhrase': 'New motivational phrase',
      'firebasePending':
          'Firebase sync is prepared. Add google-services.json later.',
    },
    'es': {
      'appName': 'Momentum',
      'home': 'Inicio',

      'stats': 'Stats',
      'settings': 'Ajustes',
       'productivity': 'Mi Productividad',
       'currentStreak': 'Racha actual',
       'days': 'dias',
       'goalProgress': 'Meta: 30 dias - {percent}% alcanzado',
       'today': 'Hoy',
       'habitsLeft': 'Faltan {count} habitos',
       'addHabit': 'Agregar habito',
       'deleteHabit': 'Borrar habito',
       'habitName': 'Nombre del habito',
       'habitEmoji': 'Emoji',
       'todayOnly': 'Solo puedes marcar el dia de hoy.',
       'monthSummary': 'Resumen del mes',
       'allDone': 'Dia perfecto completado. Racha actualizada!',
       'thisWeek': 'Esta semana',
       'thisMonth': 'Este mes',
       'weeklyProgress': 'Progreso semanal',
       'progressCalendar': 'Calendario de progreso',
       'achievements': 'Logros',
       'quoteOfDay': 'Frase del dia',
       'average': 'Promedio',
       'week': 'Semana',
       'perfectDays': 'Dias perfectos',
       'completed': 'Completados',
       'activeDays': 'Dias activos',
       'personalize': 'Personaliza tu experiencia',
       'motivationalPhrases': 'Frases motivacionales',
       'add': 'Anadir',
       'notifications': 'Notificaciones',
       'dailyReminders': 'Recordatorios diarios',
       'habitAlerts': 'Alertas para tus habitos',
       'reminderTime': 'Hora de recordatorio',
       'nightSummary': 'Resumen nocturno',
       'version': 'Version 1.0.0 - creado por enriquedev',
       'ready': 'listo para empezar',
       'running': 'mantente en ritmo',
       'paused': 'pausado',
       'customPhrase': 'Nueva frase motivacional',
       'firebasePending':
           'Firebase sync esta preparado. Agrega google-services.json luego.',
    },
  };

  String get appName => _t('appName');
  String get home => _t('home');

  String get stats => _t('stats');
  String get settings => _t('settings');
  String get productivity => _t('productivity');
  String get currentStreak => _t('currentStreak');
  String get days => _t('days');
  String get today => _t('today');
  String get addHabit => _t('addHabit');
  String get deleteHabit => _t('deleteHabit');
  String get habitName => _t('habitName');
  String get habitEmoji => _t('habitEmoji');
  String get todayOnly => _t('todayOnly');
  String get monthSummary => _t('monthSummary');
  String get allDone => _t('allDone');
  String get thisWeek => _t('thisWeek');
  String get thisMonth => _t('thisMonth');
  String get weeklyProgress => _t('weeklyProgress');
  String get progressCalendar => _t('progressCalendar');
  String get achievements => _t('achievements');
  String get quoteOfDay => _t('quoteOfDay');
  String get average => _t('average');
  String get week => _t('week');
  String get perfectDays => _t('perfectDays');
  String get completed => _t('completed');
  String get activeDays => _t('activeDays');
  String get personalize => _t('personalize');
  String get ambientSounds => _t('ambientSounds');
  String get motivationalPhrases => _t('motivationalPhrases');
  String get add => _t('add');
  String get notifications => _t('notifications');
  String get dailyReminders => _t('dailyReminders');
  String get habitAlerts => _t('habitAlerts');
  String get reminderTime => _t('reminderTime');
  String get nightSummary => _t('nightSummary');
  String get version => _t('version');
  String get ready => _t('ready');
  String get running => _t('running');
  String get paused => _t('paused');
  String get customPhrase => _t('customPhrase');
  String get firebasePending => _t('firebasePending');

  String goalProgress(int percent) =>
      _withValue('goalProgress', 'percent', '$percent');
  String habitsLeft(int count) => _withValue('habitsLeft', 'count', '$count');
  String formatFullDate(DateTime date) =>
      DateFormat.yMMMMEEEEd(locale.languageCode).format(date);
  String formatMonth(DateTime date) =>
      DateFormat.MMMM(locale.languageCode).format(date);
  String formatWeekRange(DateTime start, DateTime end) {
    final formatter = DateFormat('d MMM', locale.languageCode);
    return '${formatter.format(start)} - ${formatter.format(end)}';
  }

  String soundName(String value) => _t(value);
  String soundDescription(String value) => _t('${value}Desc');

  String _withValue(String key, String token, String value) {
    return _t(key).replaceAll('{$token}', value);
  }

  String _t(String key) {
    final language = _values[locale.languageCode] ?? _values['en']!;
    return language[key] ?? _values['en']![key] ?? key;
  }
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return AppLocalizations.supportedLocales.any(
      (item) => item.languageCode == locale.languageCode,
    );
  }

  @override
  Future<AppLocalizations> load(Locale locale) {
    Intl.defaultLocale = locale.languageCode;
    return Future.value(AppLocalizations(locale));
  }

  @override
  bool shouldReload(covariant LocalizationsDelegate<AppLocalizations> old) =>
      false;
}

extension AppLocalizationsX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}
