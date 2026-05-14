import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';

import '../domain/models/momentum_models.dart';

class FirebaseSyncService {
  Future<bool> get isConfigured async => Firebase.apps.isNotEmpty;

  Future<void> pushSnapshot(MomentumSnapshot snapshot) async {
    if (!await isConfigured) return;

    final auth = FirebaseAuth.instance;
    final user = auth.currentUser ?? (await auth.signInAnonymously()).user;
    if (user == null) return;

    await FirebaseFirestore.instance.collection('users').doc(user.uid).set({
      'habits': snapshot.habits.map((habit) => habit.toMap()).toList(),
      'completions': snapshot.completions.toList(),
      'phrases': snapshot.phrases,
      'settings': {
        'sound': snapshot.settings.sound,
        'notificationsEnabled': snapshot.settings.notificationsEnabled,
        'reminderTime': snapshot.settings.reminderTime,
        'nightSummaryEnabled': snapshot.settings.nightSummaryEnabled,
      },
      'focusSessions': snapshot.focusSessions
          .map((date) => date.toIso8601String())
          .toList(),
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }
}
