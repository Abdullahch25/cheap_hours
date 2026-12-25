import 'package:cheaphours/cheapest_window.dart';
import 'package:cheaphours/price_point.dart';
import 'package:flutter_test/flutter_test.dart';

final midnight = DateTime.utc(2026, 1, 1);

DateTime minutesAfterMidnight(int minutes) =>
    midnight.add(Duration(minutes: minutes));

/// Builds one price every 15 minutes, starting at midnight.
List<PricePoint> pricesFrom(List<double> cents) => [
  for (var i = 0; i < cents.length; i++)
    PricePoint(minutesAfterMidnight(i * 15), cents[i]),
];

void main() {
  test('finds the cheapest window and its average price', () {
    final result = findCheapestWindow(pricesFrom([30, 20, 10, 12, 40]), 30);

    expect(result!.start, minutesAfterMidnight(30));
    expect(result.averagePrice, closeTo(11, 0.001));
  });

  test('can choose the last possible window', () {
    final result = findCheapestWindow(pricesFrom([30, 20, 10, 5]), 30);

    expect(result!.start, minutesAfterMidnight(30));
  });

  test('looks at the whole run, not only the cheapest single step', () {
    final result = findCheapestWindow(pricesFrom([1, 50, 10, 10]), 30);

    expect(result!.start, minutesAfterMidnight(30));
  });

  test('the earliest start wins a tie', () {
    final result = findCheapestWindow(pricesFrom([20, 10, 20, 10]), 15);

    expect(result!.start, minutesAfterMidnight(15));
  });

  test('a tiny decimal rounding difference still counts as a tie', () {
    // In Dart, 0.1 + 0.2 + 0.3 is slightly more than 0.3 + 0.2 + 0.1.
    final prices = pricesFrom([0.1, 0.2, 0.3, 9, 0.3, 0.2, 0.1]);

    expect(findCheapestWindow(prices, 45)!.start, midnight);
  });

  test('rounds the run time up to the next 15 minutes', () {
    // 20 minutes needs two steps. With only one, 00:00 would win.
    final result = findCheapestWindow(pricesFrom([1, 50, 10, 10]), 20);

    expect(result!.start, minutesAfterMidnight(30));
  });

  test('works when the run needs every price', () {
    final result = findCheapestWindow(pricesFrom([10, 20]), 30);

    expect(result!.start, midnight);
  });

  test('returns null when there are too few prices', () {
    expect(findCheapestWindow(pricesFrom([10, 20]), 45), isNull);
    expect(findCheapestWindow([], 15), isNull);
  });

  test('returns null when the run time is zero', () {
    expect(findCheapestWindow(pricesFrom([10, 20]), 0), isNull);
  });

  test('skips windows that contain a gap', () {
    // 00:30 is missing, so the cheap prices at 00:15 and 00:45 are not
    // next to each other.
    final prices = [
      PricePoint(minutesAfterMidnight(0), 30),
      PricePoint(minutesAfterMidnight(15), 1),
      PricePoint(minutesAfterMidnight(45), 1),
      PricePoint(minutesAfterMidnight(60), 20),
    ];

    final result = findCheapestWindow(prices, 30);

    expect(result!.start, minutesAfterMidnight(45));
  });

  test('returns null when every window contains a gap', () {
    final prices = [
      PricePoint(minutesAfterMidnight(0), 10),
      PricePoint(minutesAfterMidnight(30), 10),
    ];

    expect(findCheapestWindow(prices, 30), isNull);
  });

  test('handles negative prices', () {
    final result = findCheapestWindow(pricesFrom([5, -2, -4, 3]), 30);

    expect(result!.start, minutesAfterMidnight(15));
    expect(result.averagePrice, closeTo(-3, 0.001));
  });
}
