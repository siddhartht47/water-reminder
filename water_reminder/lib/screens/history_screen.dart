import 'package:flutter/material.dart';

import '../controller.dart';
import '../theme.dart';

const List<String> _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final goal = controller.profile.goalMl;
        final days = controller.lastDays(7);
        final totalSum = days.fold<int>(0, (a, e) => a + e.value);
        final metGoal = days.where((e) => e.value >= goal).length;

        return Scaffold(
          appBar: AppBar(title: const Text('Last 7 days')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              Panel(
                child: Column(
                  children: [
                    SizedBox(
                      height: 190,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final e in days)
                            Expanded(child: _Bar(day: e.key, ml: e.value, goal: goal)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text('Goal: $goal ml per day',
                        style: const TextStyle(fontSize: 12, color: Color(0xFF4F7A94))),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: _Stat(label: 'Daily average', value: '${(totalSum / 7).round()} ml'),
                  ),
                  const SizedBox(width: 12),
                  Expanded(child: _Stat(label: 'Goal reached', value: '$metGoal / 7 days')),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Bar extends StatelessWidget {
  const _Bar({required this.day, required this.ml, required this.goal});

  final DateTime day;
  final int ml;
  final int goal;

  @override
  Widget build(BuildContext context) {
    const maxBar = 120.0;
    final fraction = (ml / goal).clamp(0.0, 1.0).toDouble();
    final reached = ml >= goal;
    return Column(
      mainAxisAlignment: MainAxisAlignment.end,
      children: [
        Text(ml == 0 ? '' : '${(ml / 1000).toStringAsFixed(1)}L',
            style: const TextStyle(fontSize: 11)),
        const SizedBox(height: 4),
        Container(
          width: 22,
          height: ml == 0 ? 4.0 : (maxBar * fraction).clamp(4.0, maxBar).toDouble(),
          decoration: BoxDecoration(
            color: reached ? kBlueDeep : kBlueLight,
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        const SizedBox(height: 6),
        Text(_weekdays[day.weekday - 1],
            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(fontSize: 12, color: Color(0xFF4F7A94))),
          const SizedBox(height: 4),
          Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800)),
        ],
      ),
    );
  }
}
