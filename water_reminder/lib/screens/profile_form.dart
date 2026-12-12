import 'package:flutter/material.dart';

import '../goal.dart';
import '../storage.dart';
import '../theme.dart';

/// The form used on first launch (onboarding) and again in Settings.
class ProfileForm extends StatefulWidget {
  const ProfileForm({
    super.key,
    required this.initial,
    required this.submitLabel,
    required this.onSubmit,
  });

  final Profile initial;
  final String submitLabel;
  final Future<void> Function(Profile) onSubmit;

  @override
  State<ProfileForm> createState() => _ProfileFormState();
}

String _fmt(double v) => v == v.roundToDouble() ? v.round().toString() : v.toStringAsFixed(1);

class _ProfileFormState extends State<ProfileForm> {
  final _formKey = GlobalKey<FormState>();
  late String gender;
  late int activity;
  late int wakeMin;
  late int sleepMin;
  late int glassMl;
  late int intervalMin;
  late bool custom;
  late int customGoal;
  late final TextEditingController ageC;
  late final TextEditingController heightC;
  late final TextEditingController weightC;
  bool saving = false;

  @override
  void initState() {
    super.initState();
    final p = widget.initial;
    gender = p.gender;
    activity = p.activity;
    wakeMin = p.wakeMin;
    sleepMin = p.sleepMin;
    glassMl = p.glassMl;
    intervalMin = p.intervalMin;
    custom = p.customGoal;
    customGoal = p.goalMl;
    ageC = TextEditingController(text: p.age.toString());
    heightC = TextEditingController(text: _fmt(p.heightCm));
    weightC = TextEditingController(text: _fmt(p.weightKg));
  }

  @override
  void dispose() {
    ageC.dispose();
    heightC.dispose();
    weightC.dispose();
    super.dispose();
  }

  int? get _age => int.tryParse(ageC.text.trim());
  double? get _height => double.tryParse(heightC.text.trim());
  double? get _weight => double.tryParse(weightC.text.trim());

  int? get _recommended {
    final w = _weight;
    if (w == null || w < 25 || w > 250) return null;
    return recommendedGoalMl(
      gender: gender,
      age: _age ?? 25,
      weightKg: w,
      activity: activity,
    );
  }

  Future<void> _pickTime(bool wake) async {
    final current = wake ? wakeMin : sleepMin;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current ~/ 60, minute: current % 60),
    );
    if (picked == null) return;
    setState(() {
      final m = picked.hour * 60 + picked.minute;
      if (wake) {
        wakeMin = m;
      } else {
        sleepMin = m;
      }
    });
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    if (sleepMin <= wakeMin) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Bedtime must be later than wake-up time.')),
      );
      return;
    }
    final rec = _recommended!;
    final p = Profile(
      gender: gender,
      age: _age!,
      heightCm: _height!,
      weightKg: _weight!,
      activity: activity,
      wakeMin: wakeMin,
      sleepMin: sleepMin,
      goalMl: custom ? customGoal : rec,
      customGoal: custom,
      glassMl: glassMl,
      intervalMin: intervalMin,
      remindersOn: widget.initial.remindersOn,
    );
    setState(() => saving = true);
    try {
      await widget.onSubmit(p);
    } finally {
      if (mounted) setState(() => saving = false);
    }
  }

  String? _range(String? v, double min, double max, String what) {
    final n = double.tryParse((v ?? '').trim());
    if (n == null || n < min || n > max) {
      return 'Enter $what between ${_fmt(min)} and ${_fmt(max)}';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final rec = _recommended;
    final goal = custom ? customGoal : (rec ?? widget.initial.goalMl);
    final h = _height;
    final w = _weight;
    final showBmi = h != null && w != null && h >= 100 && h <= 250 && w >= 25 && w <= 250;

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('About you',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 12),
                const Text('Gender'),
                const SizedBox(height: 6),
                SegmentedButton<String>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 'male', label: Text('Male')),
                    ButtonSegment(value: 'female', label: Text('Female')),
                    ButtonSegment(value: 'other', label: Text('Other')),
                  ],
                  selected: {gender},
                  onSelectionChanged: (s) => setState(() => gender = s.first),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: ageC,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Age',
                    suffixText: 'years',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _range(v, 10, 100, 'an age'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: heightC,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Height',
                    suffixText: 'cm',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _range(v, 100, 250, 'a height'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: weightC,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Weight',
                    suffixText: 'kg',
                    border: OutlineInputBorder(),
                  ),
                  validator: (v) => _range(v, 25, 250, 'a weight'),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),
                const Text('Daily activity'),
                const SizedBox(height: 6),
                SegmentedButton<int>(
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(value: 0, label: Text('Light')),
                    ButtonSegment(value: 1, label: Text('Moderate')),
                    ButtonSegment(value: 2, label: Text('Active')),
                  ],
                  selected: {activity},
                  onSelectionChanged: (s) => setState(() => activity = s.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Your daily goal',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                const SizedBox(height: 8),
                Text('$goal ml',
                    style: const TextStyle(
                        fontSize: 36, fontWeight: FontWeight.w800, color: kBlueDeep)),
                Text(rec == null
                    ? 'Fill in your details to get a recommendation.'
                    : 'Recommended for you: $rec ml'),
                if (showBmi) ...[
                  const SizedBox(height: 4),
                  Text('BMI ${bmi(h, w).toStringAsFixed(1)} · ${bmiLabel(bmi(h, w))}',
                      style: const TextStyle(color: Color(0xFF4F7A94))),
                ],
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text('Set my own goal'),
                  value: custom,
                  onChanged: (v) => setState(() {
                    custom = v;
                    if (v) customGoal = rec ?? customGoal;
                  }),
                ),
                if (custom)
                  Slider(
                    min: 1000,
                    max: 5000,
                    divisions: 80,
                    label: '$customGoal ml',
                    value: customGoal.clamp(1000, 5000).toDouble(),
                    onChanged: (v) => setState(() => customGoal = (v / 50).round() * 50),
                  ),
                const Text(
                  'A general estimate, not medical advice. If you have a kidney or '
                  'heart condition, are pregnant, or were told to limit fluids, '
                  'please ask your doctor.',
                  style: TextStyle(fontSize: 12, color: Color(0xFF4F7A94)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Reminders',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.wb_sunny_outlined, color: kBlueDeep),
                  title: const Text('I wake up at'),
                  trailing: Text(formatMinutes(wakeMin),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () => _pickTime(true),
                ),
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.nightlight_outlined, color: kBlueDeep),
                  title: const Text('I go to bed at'),
                  trailing: Text(formatMinutes(sleepMin),
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  onTap: () => _pickTime(false),
                ),
                const SizedBox(height: 8),
                const Text('Remind me every'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final m in const [30, 45, 60, 90, 120])
                      ChoiceChip(
                        label: Text('$m min'),
                        selected: intervalMin == m,
                        onSelected: (_) => setState(() => intervalMin = m),
                      ),
                  ],
                ),
                const SizedBox(height: 16),
                const Text('One glass is'),
                const SizedBox(height: 6),
                Wrap(
                  spacing: 8,
                  children: [
                    for (final g in const [150, 200, 250, 300, 500])
                      ChoiceChip(
                        label: Text('$g ml'),
                        selected: glassMl == g,
                        onSelected: (_) => setState(() => glassMl = g),
                      ),
                  ],
                ),
                const SizedBox(height: 6),
                const Text('The Done button on a reminder adds one glass.',
                    style: TextStyle(fontSize: 12, color: Color(0xFF4F7A94))),
              ],
            ),
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: saving ? null : _submit,
              child: saving
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white),
                    )
                  : Text(widget.submitLabel, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
