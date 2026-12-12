import 'package:flutter/material.dart';

import 'controller.dart';
import 'notifications.dart';
import 'screens/onboarding_screen.dart';
import 'screens/shell.dart';
import 'storage.dart';
import 'theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initNotifications();
  final store = await WaterStore.open(reload: true);
  final controller = AppController(store);
  await controller.init();
  runApp(WaterApp(controller: controller));
}

class WaterApp extends StatefulWidget {
  const WaterApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<WaterApp> createState() => _WaterAppState();
}

class _WaterAppState extends State<WaterApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    externalChange.addListener(_onExternalChange);
  }

  @override
  void dispose() {
    externalChange.removeListener(_onExternalChange);
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  void _onExternalChange() => widget.controller.refresh();

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // The notification buttons may have logged water while the app was closed.
    if (state == AppLifecycleState.resumed) widget.controller.refresh();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Water Reminder',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      home: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) => widget.controller.onboarded
            ? Shell(controller: widget.controller)
            : OnboardingScreen(controller: widget.controller),
      ),
    );
  }
}
