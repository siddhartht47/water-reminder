import 'package:flutter/material.dart';

import '../controller.dart';
import '../theme.dart';
import 'profile_form.dart';

class OnboardingScreen extends StatelessWidget {
  const OnboardingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 32),
          children: [
            const Center(
              child: CircleAvatar(
                radius: 40,
                backgroundColor: kBluePale,
                child: Icon(Icons.water_drop, size: 44, color: kBlueDeep),
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Welcome to Water Reminder',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
            ),
            const SizedBox(height: 8),
            const Text(
              'Tell us a little about you and we will work out your daily water '
              'goal. Everything stays on your phone.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            ProfileForm(
              initial: controller.profile,
              submitLabel: 'Start staying hydrated',
              onSubmit: controller.completeOnboarding,
            ),
          ],
        ),
      ),
    );
  }
}
