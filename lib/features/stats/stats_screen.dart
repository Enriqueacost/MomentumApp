import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../domain/models/momentum_models.dart';
import '../../l10n/app_localizations.dart';
import '../momentum_controller.dart';

class StatsScreen extends ConsumerWidget {
  const StatsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.watch(momentumControllerProvider);
    final l10n = context.l10n;
    final today = DateTime.now();
    final start = today.subtract(Duration(days: today.weekday - 1));
    final end = start.add(const Duration(days: 6));

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 22, 20, 24),
        children: [
          Text(
            l10n.stats,
            style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 5),
          Text(
            l10n.formatWeekRange(start, end),
            style: const TextStyle(color: MomentumTheme.textMuted),
          ),
          const SizedBox(height: 18),
           Row(
             children: [
               Expanded(
                 child: _MetricCard(
                   value: '${controller.currentStreak}d',
                   label: l10n.currentStreak,
                 ),
               ),
               const SizedBox(width: 12),
               Expanded(
                 child: _MetricCard(
                   value: '${controller.monthCompletionPercent}%',
                   label: l10n.average,
                 ),
               ),
             ],
           ),
          const SizedBox(height: 18),
          _WeeklyChart(values: controller.weeklyCompletedCounts),
          const SizedBox(height: 18),
          _CalendarCard(controller: controller),
          const SizedBox(height: 18),
          _AchievementsCard(controller: controller),
          const SizedBox(height: 18),
          _QuoteCard(phrases: controller.snapshot.phrases),
        ],
      ),
    );
  }
}

class _MetricCard extends StatelessWidget {
  const _MetricCard({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 18, horizontal: 10),
        child: Column(
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900),
            ),
            const SizedBox(height: 6),
            Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 11,
                color: MomentumTheme.textMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _WeeklyChart extends StatelessWidget {
  const _WeeklyChart({required this.values});

  final List<int> values;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final maxValue = values.fold<int>(
      1,
      (previous, item) => item > previous ? item : previous,
    );
    const labels = ['Lun', 'Mar', 'Mie', 'Jue', 'Vie', 'Sab', 'Dom'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.weeklyProgress,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 150,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  for (var index = 0; index < values.length; index++)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            Expanded(
                              child: Align(
                                alignment: Alignment.bottomCenter,
                                child: FractionallySizedBox(
                                  heightFactor: values[index] / maxValue,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: index == 3
                                          ? Colors.white
                                          : Colors.white30,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 9),
                            Text(
                              labels[index],
                              style: const TextStyle(
                                fontSize: 11,
                                color: MomentumTheme.textMuted,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarCard extends StatelessWidget {
  const _CalendarCard({required this.controller});

  final MomentumController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final now = DateTime.now();
    final daysInMonth = DateTime(now.year, now.month + 1, 0).day;
    const weekdays = ['L', 'M', 'X', 'J', 'V', 'S', 'D'];

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.progressCalendar,
              style: const TextStyle(fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Colors.white10,
                  child: Icon(Icons.chevron_left),
                ),
                Expanded(
                  child: Column(
                    children: [
                      Text(
                        l10n.formatMonth(now),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      Text(
                        '${now.year}',
                        style: const TextStyle(
                          color: MomentumTheme.textMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                const CircleAvatar(
                  backgroundColor: Colors.white10,
                  child: Icon(Icons.chevron_right),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                for (final day in weekdays)
                  Expanded(
                    child: Center(
                      child: Text(
                        day,
                        style: const TextStyle(color: MomentumTheme.textMuted),
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: daysInMonth,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 7,
                mainAxisSpacing: 10,
                crossAxisSpacing: 6,
              ),
              itemBuilder: (context, index) {
                final day = DateTime(now.year, now.month, index + 1);
                final ratio = controller.completionRatio(day);
                return _CalendarDay(
                  day: index + 1,
                  ratio: ratio,
                  isToday: index + 1 == now.day,
                );
              },
            ),
            const SizedBox(height: 18),
            const Divider(color: Colors.white12),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _SmallStat(
                    value: '${controller.perfectDays}',
                    label: l10n.perfectDays,
                  ),
                ),
                Expanded(
                  child: _SmallStat(
                    value: '${controller.monthCompletionPercent}%',
                    label: l10n.completed,
                  ),
                ),
                Expanded(
                  child: _SmallStat(
                    value: '${controller.activeDays}',
                    label: l10n.activeDays,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarDay extends StatelessWidget {
  const _CalendarDay({
    required this.day,
    required this.ratio,
    required this.isToday,
  });

  final int day;
  final double ratio;
  final bool isToday;

  @override
  Widget build(BuildContext context) {
    final color = ratio >= 1
        ? Colors.white
        : ratio >= .75
        ? Colors.white70
        : ratio > 0
        ? Colors.white30
        : Colors.white10;
    return Container(
      decoration: BoxDecoration(
        color: color,
        shape: BoxShape.circle,
        border: Border.all(
          color: isToday ? MomentumTheme.accent : Colors.transparent,
          width: 2,
        ),
      ),
      child: Center(
        child: Text(
          ratio >= .75 ? '✓' : '$day',
          style: TextStyle(
            color: ratio >= .75 ? Colors.black : Colors.white,
            fontWeight: FontWeight.w900,
          ),
        ),
      ),
    );
  }
}

class _SmallStat extends StatelessWidget {
  const _SmallStat({required this.value, required this.label});

  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w900),
        ),
        const SizedBox(height: 5),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: MomentumTheme.textMuted),
        ),
      ],
    );
  }
}

class _AchievementsCard extends StatelessWidget {
  const _AchievementsCard({required this.controller});

  final MomentumController controller;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
     final achievements = [
       Achievement(
         icon: '🔥',
         title: '7 dias seguidos',
         unlocked: controller.currentStreak >= 7,
       ),
       Achievement(
         icon: '⭐',
         title: 'Primera semana',
         unlocked: controller.activeDays >= 7,
       ),
       Achievement(
         icon: '💎',
         title: 'Dia perfecto',
         unlocked: controller.perfectDays > 0,
       ),
       Achievement(
         icon: '🏆',
         title: '30 dias maestro',
         unlocked: controller.currentStreak >= 30,
       ),
       Achievement(
         icon: '🚀',
         title: 'Imparable',
         unlocked: controller.monthCompletionPercent >= 90,
       ),
     ];
    final unlocked = achievements.where((item) => item.unlocked).length;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  l10n.achievements,
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
                const Spacer(),
                Chip(
                  label: Text('$unlocked/${achievements.length}'),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            const SizedBox(height: 14),
            GridView.count(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisCount: 3,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
              children: [
                for (final achievement in achievements)
                  _AchievementTile(achievement: achievement),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _AchievementTile extends StatelessWidget {
  const _AchievementTile({required this.achievement});

  final Achievement achievement;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: achievement.unlocked ? 1 : .28,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white10,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: Colors.white12),
        ),
        padding: const EdgeInsets.all(10),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(achievement.icon, style: const TextStyle(fontSize: 28)),
            const SizedBox(height: 8),
            Text(
              achievement.title,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuoteCard extends StatelessWidget {
  const _QuoteCard({required this.phrases});

  final List<String> phrases;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final phrase = phrases.isEmpty
        ? 'Momentum starts today.'
        : phrases[DateTime.now().day % phrases.length];
    return Card(
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(22),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              '"',
              style: TextStyle(fontSize: 30, color: MomentumTheme.textMuted),
            ),
            const SizedBox(height: 6),
            Text(
              phrase,
              style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 18),
            Text(
              l10n.quoteOfDay,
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
