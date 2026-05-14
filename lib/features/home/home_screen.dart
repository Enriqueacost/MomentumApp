import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../core/ads/ad_banner.dart';
import '../../domain/models/momentum_models.dart';
import '../../l10n/app_localizations.dart';
import '../momentum_controller.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _lastCompleted = -1;
  bool _celebrateStreak = false;

  @override
  Widget build(BuildContext context) {
    final controller = ref.watch(momentumControllerProvider);
    final l10n = context.l10n;
    final today = DateTime.now();
    final completed = controller.completedCount(today);
    final total = controller.snapshot.habits.length;
    final percent = total == 0 ? 0 : (completed / total * 100).round();
    if (controller.isLoading || total == 0) {
      _lastCompleted = completed;
    } else if (_lastCompleted >= 0 &&
        _lastCompleted < total &&
        completed == total) {
      _celebrate();
      _lastCompleted = completed;
    } else {
      _lastCompleted = completed;
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.productivity,
                      style: const TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      l10n.formatFullDate(today),
                      style: const TextStyle(color: MomentumTheme.textMuted),
                    ),
                  ],
                ),
              ),
              IconButton.filled(
                onPressed: () => _showAddHabitDialog(context, ref),
                icon: const Icon(Icons.add),
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: Colors.black,
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          _StreakCard(
            streak: controller.currentStreak,
            percent: percent,
            celebrate: _celebrateStreak,
          ),
          const SizedBox(height: 16),
           _TodayProgress(completed: completed, total: total),
           const SizedBox(height: 24),
           _SegmentHeader(
             left: l10n.thisWeek,
             right: l10n.thisMonth,
             selectedIndex: controller.homeRangeIndex,
             onSelected: ref.read(momentumControllerProvider).setHomeRange,
           ),
          const SizedBox(height: 14),
          if (controller.homeRangeIndex == 0)
            _WeeklyHabitCard(controller: controller)
          else
            _MonthlyHabitCard(controller: controller),
          const SizedBox(height: 18),
          const AdBanner(),
        ],
      ),
    );
  }

  void _celebrate() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _celebrateStreak = true);
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(context.l10n.allDone)));
      Future.delayed(const Duration(milliseconds: 900), () {
        if (mounted) setState(() => _celebrateStreak = false);
      });
    });
  }

  Future<void> _showAddHabitDialog(BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final emojiController = TextEditingController(text: '✅');
    final l10n = context.l10n;
    final result = await showDialog<({String name, String emoji})>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.addHabit),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: InputDecoration(labelText: l10n.habitName),
            ),
            TextField(
              controller: emojiController,
              decoration: InputDecoration(labelText: l10n.habitEmoji),
              maxLength: 2,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, (
              name: nameController.text,
              emoji: emojiController.text,
            )),
            child: Text(l10n.add),
          ),
        ],
      ),
    );
    nameController.dispose();
    emojiController.dispose();
    if (result != null) {
      await ref
          .read(momentumControllerProvider)
          .addHabit(result.name, result.emoji);
    }
  }
}

class _StreakCard extends StatelessWidget {
  const _StreakCard({
    required this.streak,
    required this.percent,
    required this.celebrate,
  });

  final int streak;
  final int percent;
  final bool celebrate;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    return AnimatedScale(
      scale: celebrate ? 1.045 : 1,
      duration: const Duration(milliseconds: 260),
      curve: Curves.easeOutBack,
      child: Card(
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 260),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(26),
            boxShadow: celebrate
                ? [
                    BoxShadow(
                      color: MomentumTheme.accent.withValues(alpha: 0.28),
                      blurRadius: 30,
                      spreadRadius: 4,
                    ),
                  ]
                : null,
          ),
          padding: const EdgeInsets.all(22),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.local_fire_department,
                          size: celebrate ? 23 : 17,
                          color: MomentumTheme.accent,
                        ),
                        const SizedBox(width: 6),
                        Text(
                          l10n.currentStreak,
                          style: const TextStyle(
                            color: MomentumTheme.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text: '$streak',
                            style: const TextStyle(
                              fontSize: 46,
                              fontWeight: FontWeight.w900,
                            ),
                          ),
                          TextSpan(
                            text: ' ${l10n.days}',
                            style: const TextStyle(color: Colors.white70),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      l10n.goalProgress(percent),
                      style: const TextStyle(
                        color: MomentumTheme.textMuted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 82,
                width: 82,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    CircularProgressIndicator(
                      value: percent / 100,
                      strokeWidth: 6,
                      backgroundColor: Colors.white12,
                      color: celebrate ? MomentumTheme.accent : Colors.white,
                    ),
                    Center(
                      child: Text(
                        '$percent%',
                        style: const TextStyle(fontWeight: FontWeight.w900),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayProgress extends StatelessWidget {
  const _TodayProgress({required this.completed, required this.total});

  final int completed;
  final int total;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final left = (total - completed).clamp(0, total);
    final percent = total == 0 ? 0.0 : completed / total;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.today,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  '$completed/$total - ${(percent * 100).round()}%',
                  style: const TextStyle(color: MomentumTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(99),
              child: LinearProgressIndicator(
                value: percent,
                minHeight: 6,
                backgroundColor: Colors.white12,
                color: Colors.white,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              l10n.habitsLeft(left),
              style: const TextStyle(
                color: MomentumTheme.textMuted,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SegmentHeader extends StatelessWidget {
  const _SegmentHeader({
    required this.left,
    required this.right,
    required this.selectedIndex,
    required this.onSelected,
  });

  final String left;
  final String right;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: MomentumTheme.surface,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: [
          _SegmentButton(
            label: left,
            selected: selectedIndex == 0,
            onTap: () => onSelected(0),
          ),
          _SegmentButton(
            label: right,
            selected: selectedIndex == 1,
            onTap: () => onSelected(1),
          ),
        ],
      ),
    );
  }
}

class _SegmentButton extends StatelessWidget {
  const _SegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            color: selected ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(15),
          ),
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: TextStyle(
              color: selected ? Colors.black : MomentumTheme.textMuted,
              fontWeight: selected ? FontWeight.w800 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyHabitCard extends ConsumerWidget {
  const _WeeklyHabitCard({required this.controller});

  final MomentumController controller;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final today = DateTime.now();
    final start = today.subtract(Duration(days: today.weekday - 1));
    final days = List.generate(7, (index) => start.add(Duration(days: index)));
    const labels = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          children: [
            Row(
              children: [
                const SizedBox(width: 104),
                for (var index = 0; index < labels.length; index++)
                  Expanded(
                    child: Center(
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: index + 1 == today.weekday
                              ? Colors.white
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          labels[index],
                          style: TextStyle(
                            color: index + 1 == today.weekday
                                ? Colors.black
                                : MomentumTheme.textMuted,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 8),
            for (final habit in controller.snapshot.habits)
              _HabitWeekRow(habit: habit, days: days),
          ],
        ),
      ),
    );
  }
}

class _HabitWeekRow extends ConsumerWidget {
  const _HabitWeekRow({required this.habit, required this.days});

  final Habit habit;
  final List<DateTime> days;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(momentumControllerProvider);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          SizedBox(
            width: 104,
            child: Row(
              children: [
                Text(habit.emoji),
                const SizedBox(width: 5),
                Expanded(
                  child: Text(
                    habit.nameFor(Localizations.localeOf(context).languageCode),
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
                InkWell(
                  onTap: () => _confirmDelete(context, ref),
                  borderRadius: BorderRadius.circular(12),
                  child: const Padding(
                    padding: EdgeInsets.all(3),
                    child: Icon(
                      Icons.close,
                      size: 14,
                      color: MomentumTheme.textMuted,
                    ),
                  ),
                ),
              ],
            ),
          ),
          for (final day in days)
            Expanded(
              child: Center(
                child: GestureDetector(
                  onTap: () {
                    if (!controller.isToday(day)) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(context.l10n.todayOnly)),
                      );
                      return;
                    }
                    ref
                        .read(momentumControllerProvider)
                        .toggleHabit(habit.id, day);
                  },
                  child: _CompletionDot(
                    done: controller.isCompleted(habit.id, day),
                    enabled: controller.isToday(day),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref) async {
    final l10n = context.l10n;
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.deleteHabit),
        content: Text(
          habit.nameFor(Localizations.localeOf(context).languageCode),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l10n.deleteHabit),
          ),
        ],
      ),
    );
    if (confirm == true) {
      await ref.read(momentumControllerProvider).deleteHabit(habit.id);
    }
  }
}

class _MonthlyHabitCard extends StatelessWidget {
  const _MonthlyHabitCard({required this.controller});

  final MomentumController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    final values = controller.monthlyCompletedCounts;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.monthSummary,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Text(
                  '${controller.monthCompletionPercent}%',
                  style: const TextStyle(color: MomentumTheme.textMuted),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 10,
                crossAxisSpacing: 8,
              ),
              itemBuilder: (context, index) {
                final count = values[index];
                final ratio = controller.snapshot.habits.isEmpty
                    ? 0.0
                    : count / controller.snapshot.habits.length;
                final isToday = index + 1 == now.day;
                return Container(
                  decoration: BoxDecoration(
                    color: ratio >= 1
                        ? Colors.white
                        : ratio > 0
                        ? Colors.white30
                        : Colors.white10,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isToday
                          ? MomentumTheme.accent
                          : Colors.transparent,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${index + 1}',
                      style: TextStyle(
                        color: ratio >= 1 ? Colors.black : Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}

class _CompletionDot extends StatelessWidget {
  const _CompletionDot({required this.done, required this.enabled});

  final bool done;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.38,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        height: 40,
        width: 40,
        decoration: BoxDecoration(
          color: done ? MomentumTheme.accent : Colors.transparent,
          shape: BoxShape.circle,
          border: Border.all(
            color: done ? Colors.white : Colors.white24,
            width: 3,
          ),
        ),
        child: done
            ? const Icon(Icons.check, size: 24, color: Colors.white)
            : null,
      ),
    );
  }
}
