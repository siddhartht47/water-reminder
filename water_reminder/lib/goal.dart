/// Estimates a daily drinking-water goal in millilitres.
///
/// This is a rough, general-purpose estimate (not medical advice):
///   weight x a per-kg amount (depends on gender) + extra for activity,
///   slightly lower for older adults, rounded to 50 ml and kept in 1500-4000 ml.
int recommendedGoalMl({
  required String gender,
  required int age,
  required double weightKg,
  required int activity, // 0 = light, 1 = moderate, 2 = active
}) {
  final perKg = switch (gender) {
    'male' => 32.0,
    'female' => 29.0,
    _ => 30.5,
  };
  const extra = [0, 350, 700];
  var ml = weightKg * perKg + extra[activity.clamp(0, 2).toInt()];
  if (age >= 55) ml *= 0.95;
  final rounded = (ml / 50).round() * 50;
  return rounded.clamp(1500, 4000).toInt();
}

double bmi(double heightCm, double weightKg) {
  final m = heightCm / 100;
  return weightKg / (m * m);
}

String bmiLabel(double value) {
  if (value < 18.5) return 'Below the usual range';
  if (value < 25) return 'In the healthy range';
  if (value < 30) return 'Above the usual range';
  return 'Well above the usual range';
}
