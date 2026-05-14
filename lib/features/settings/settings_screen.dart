import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../l10n/app_localizations.dart';
import '../momentum_controller.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(momentumControllerProvider);
    final l10n = context.l10n;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 28, 20, 24),
        children: [
          Text(
            l10n.settings,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
           Text(
            l10n.personalize,
            style: const TextStyle(color: MomentumTheme.textMuted),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              _SectionTitle(
                icon: Icons.chat_bubble_outline,
                title: l10n.motivationalPhrases,
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: () => _showAddPhraseDialog(context, ref),
                icon: const Icon(Icons.add),
                label: Text(l10n.add),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                for (final phrase in controller.snapshot.phrases)
                  ListTile(
                    leading: const Text(
                      '"',
                      style: TextStyle(color: MomentumTheme.textMuted),
                    ),
                    title: Text(phrase),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => ref
                          .read(momentumControllerProvider)
                          .deletePhrase(phrase),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          _SectionTitle(
            icon: Icons.notifications_none,
            title: l10n.notifications,
          ),
          const SizedBox(height: 10),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  value: controller.snapshot.settings.notificationsEnabled,
                  onChanged: (value) => ref
                      .read(momentumControllerProvider)
                      .setNotificationsEnabled(value),
                  title: Text(
                    l10n.dailyReminders,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: Text(l10n.habitAlerts),
                ),
                ListTile(
                  title: Text(
                    l10n.reminderTime,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Cada dia a esta hora'),
                  trailing: Text(
                    controller.snapshot.settings.reminderTime,
                    style: const TextStyle(fontWeight: FontWeight.w900),
                  ),
                  onTap: () => _pickTime(
                    context,
                    ref,
                    controller.snapshot.settings.reminderTime,
                  ),
                ),
                SwitchListTile(
                  value: controller.snapshot.settings.nightSummaryEnabled,
                  onChanged: (value) => ref
                      .read(momentumControllerProvider)
                      .setNightSummary(value),
                  title: Text(
                    l10n.nightSummary,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                  subtitle: const Text('Revision de habitos cada noche'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text(
                    'Momentum',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w900),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.version,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: MomentumTheme.textMuted),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    l10n.firebasePending,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: MomentumTheme.textMuted,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _showAddPhraseDialog(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final l10n = context.l10n;
    final value = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.customPhrase),
        content: TextField(controller: controller, autofocus: true),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, controller.text),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    controller.dispose();
    if (value != null) {
      await ref.read(momentumControllerProvider).addPhrase(value);
    }
  }

  Future<void> _pickTime(
    BuildContext context,
    WidgetRef ref,
    String current,
  ) async {
    final parts = current.split(':');
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: int.tryParse(parts.first) ?? 8,
        minute: int.tryParse(parts.last) ?? 0,
      ),
    );
    if (picked == null) return;
    final value =
        '${picked.hour.toString().padLeft(2, '0')}:${picked.minute.toString().padLeft(2, '0')}';
    await ref.read(momentumControllerProvider).setReminderTime(value);
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 16, color: MomentumTheme.textMuted),
        const SizedBox(width: 8),
        Text(
          title.toUpperCase(),
          style: const TextStyle(
            color: MomentumTheme.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w900,
            letterSpacing: 1.1,
          ),
        ),
      ],
    );
  }
}
