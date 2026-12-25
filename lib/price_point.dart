/// The electricity price for one 15-minute step.
class PricePoint {
  const PricePoint(this.start, this.centsPerKwh);

  final DateTime start;
  final double centsPerKwh;
}
