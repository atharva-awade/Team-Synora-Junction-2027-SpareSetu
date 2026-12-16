/// Downtime maths. Plain code, fully tested.
const baselineHours = 5.0; // typical stop when buying by phone calls (assumption)

double downtimeCost(Duration elapsed, double costPerHour) =>
    elapsed.inMilliseconds / 3600000.0 * costPerHour;

/// Rupees saved against the phone-call baseline. Never negative.
double rupeesSaved(Duration actual, double costPerHour,
    {double baseline = baselineHours}) {
  final saved = (baseline - actual.inMilliseconds / 3600000.0) * costPerHour;
  return saved < 0 ? 0 : saved;
}
