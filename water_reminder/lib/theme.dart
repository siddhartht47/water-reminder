import 'package:flutter/material.dart';

const Color kBlue = Color(0xFF29B6F6);
const Color kBlueDeep = Color(0xFF0288D1);
const Color kBlueLight = Color(0xFF81D4FA);
const Color kBluePale = Color(0xFFE1F5FE);
const Color kBackground = Color(0xFFF0F9FF);
const Color kInk = Color(0xFF0B3C5D);

ThemeData buildTheme() {
  final scheme = ColorScheme.fromSeed(
    seedColor: kBlue,
    brightness: Brightness.light,
  ).copyWith(primary: kBlueDeep, surface: Colors.white);

  return ThemeData(
    useMaterial3: true,
    colorScheme: scheme,
    scaffoldBackgroundColor: kBackground,
    appBarTheme: const AppBarTheme(
      backgroundColor: kBackground,
      foregroundColor: kInk,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: true,
    ),
    navigationBarTheme: const NavigationBarThemeData(
      backgroundColor: Colors.white,
      indicatorColor: kBluePale,
    ),
    textTheme: Typography.material2021().black.apply(
          bodyColor: kInk,
          displayColor: kInk,
        ),
  );
}

/// White rounded card with a soft blue shadow.
class Panel extends StatelessWidget {
  const Panel({super.key, required this.child, this.padding = const EdgeInsets.all(16)});

  final Widget child;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: const [
          BoxShadow(color: Color(0x1A0288D1), blurRadius: 16, offset: Offset(0, 6)),
        ],
      ),
      child: child,
    );
  }
}
