import 'package:flutter/material.dart';

import '../controller.dart';
import '../theme.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  Future<void> _customAmount(BuildContext context) async {
    final c = TextEditingController();
    final ml = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Add water'),
        content: TextField(
          controller: c,
          autofocus: true,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(suffixText: 'ml'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, int.tryParse(c.text.trim())),
            child: const Text('Add'),
          ),
        ],
      ),
    );
    c.dispose();
    if (ml != null && ml > 0 && ml <= 2000) await controller.addWater(ml);
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final p = controller.profile;
        final total = controller.todayTotal;
        final progress = (total / p.goalMl).clamp(0.0, 1.0).toDouble();
        final reached = total >= p.goalMl;
        final left = (p.goalMl - total).clamp(0, 100000);

        return Scaffold(
          appBar: AppBar(title: const Text('Today')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
            children: [
              if (!controller.notificationsOn)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Material(
                    color: const Color(0xFFFFF4E5),
                    borderRadius: BorderRadius.circular(16),
                    child: ListTile(
                      leading: const Icon(Icons.notifications_off_outlined),
                      title: const Text('Notifications are off'),
                      subtitle: const Text('Tap to turn on reminders'),
                      onTap: controller.askNotificationPermission,
                    ),
                  ),
                ),
              Center(child: _WaterCircle(progress: progress, total: total, goal: p.goalMl)),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  reached
                      ? 'Goal reached! 🎉 Reminders are paused until tomorrow.'
                      : '$left ml to go',
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 56,
                child: FilledButton.icon(
                  onPressed: () => controller.addWater(p.glassMl),
                  icon: const Icon(Icons.add),
                  label: Text('Drink a glass (${p.glassMl} ml)',
                      style: const TextStyle(fontSize: 17)),
                ),
              ),
              const SizedBox(height: 14),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: 8,
                children: [
                  for (final ml in const [100, 200, 300, 500])
                    ActionChip(
                      label: Text('+$ml ml'),
                      backgroundColor: kBluePale,
                      onPressed: () => controller.addWater(ml),
                    ),
                  ActionChip(
                    label: const Text('Custom'),
                    backgroundColor: kBluePale,
                    onPressed: () => _customAmount(context),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Center(
                child: TextButton.icon(
                  onPressed: controller.hasEntriesToday ? controller.undo : null,
                  icon: const Icon(Icons.undo),
                  label: const Text('Undo last'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _WaterCircle extends StatelessWidget {
  const _WaterCircle({required this.progress, required this.total, required this.goal});

  final double progress;
  final int total;
  final int goal;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 240,
      height: 240,
      padding: const EdgeInsets.all(6),
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        color: Colors.white,
        boxShadow: [BoxShadow(color: Color(0x330288D1), blurRadius: 24, offset: Offset(0, 10))],
      ),
      child: ClipOval(
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: kBluePale),
            Align(
              alignment: Alignment.bottomCenter,
              child: AnimatedFractionallySizedBox(
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeOutCubic,
                widthFactor: 1,
                heightFactor: progress,
                child: const ColoredBox(color: kBlueLight),
              ),
            ),
            Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('$total',
                      style: const TextStyle(fontSize: 52, fontWeight: FontWeight.w800)),
                  Text('of $goal ml', style: const TextStyle(fontSize: 16)),
                  const SizedBox(height: 4),
                  Text('${(progress * 100).round()}%',
                      style: const TextStyle(fontWeight: FontWeight.w700, color: kBlueDeep)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
