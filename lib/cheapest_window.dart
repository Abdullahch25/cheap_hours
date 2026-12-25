import 'price_point.dart';

const stepMinutes = 15;

/// A possible time to run an appliance, with its average price.
class PriceWindow {
  const PriceWindow(this.start, this.averagePrice);

  final DateTime start;
  final double averagePrice;
}

/// How many 15-minute steps a run needs, rounded up: 50 minutes needs 4.
int stepsNeeded(int runMinutes) => (runMinutes / stepMinutes).ceil();

/// Finds the start time with the lowest average price for one run.
///
/// [prices] must be sorted by start time. Returns null if no window fits.
PriceWindow? findCheapestWindow(List<PricePoint> prices, int runMinutes) {
  final steps = stepsNeeded(runMinutes);
  if (steps <= 0) return null;

  PriceWindow? cheapest;

  for (var first = 0; first + steps <= prices.length; first++) {
    final window = prices.sublist(first, first + steps);
    if (_hasGap(window)) continue;

    var sum = 0.0;
    for (final price in window) {
      sum += price.centsPerKwh;
    }
    final average = sum / steps;

    // Decimal sums can differ by a tiny amount. The margin keeps such windows
    // tied, so the earliest one wins.
    if (cheapest == null || average < cheapest.averagePrice - 0.000001) {
      cheapest = PriceWindow(window.first.start, average);
    }
  }

  return cheapest;
}

bool _hasGap(List<PricePoint> window) {
  for (var i = 1; i < window.length; i++) {
    final difference = window[i].start.difference(window[i - 1].start);
    if (difference != const Duration(minutes: stepMinutes)) return true;
  }
  return false;
}
