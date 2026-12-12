import 'package:flutter/material.dart';

import '../controller.dart';
import '../notifications.dart';
import '../storage.dart';
import '../theme.dart';
import 'profile_form.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final p = controller.profile;
        return Scaffold(
          appBar: AppBar(title: const Text('Settings')),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              Panel(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Water reminders',
                          style: TextStyle(fontWeight: FontWeight.w700)),
                      subtitle: Text(
                          'Every ${p.intervalMin} min, ${formatMinutes(p.wakeMin)} to ${formatMinutes(p.sleepMin)}'),
                      value: p.remindersOn,
                      onChanged: (v) => controller.saveProfile(p.copyWith(remindersOn: v)),
                    ),
                    Wrap(
                      spacing: 8,
                      children: [
                        OutlinedButton.icon(
                          onPressed: showTestNotification,
                          icon: const Icon(Icons.notifications_active_outlined),
                          label: const Text('Send a test'),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Tip: if reminders do not appear on time, allow this app to run in '
                      'the background (Settings > Apps > Water Reminder > Battery > '
                      'Unrestricted). Some phones stop apps to save battery.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF4F7A94)),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ProfileForm(
                initial: p,
                submitLabel: 'Save changes',
                onSubmit: (np) async {
                  await controller.saveProfile(np);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saved. Reminders updated.')),
                    );
                  }
                },
              ),
            ],
          ),
        );
      },
    );
  }
}
