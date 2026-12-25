/// The electricity price for one 15-minute step.
class PricePoint {
  const PricePoint(this.start, this.centsPerKwh);

  final DateTime start;
  final double centsPerKwh;
}

/// Example: "1.8 ct/kWh".
String formatPrice(double centsPerKwh) {
  final text = centsPerKwh.toStringAsFixed(1);
  // A price like -0.04 would be shown as "-0.0".
  return '${text == '-0.0' ? '0.0' : text} ct/kWh';
}
