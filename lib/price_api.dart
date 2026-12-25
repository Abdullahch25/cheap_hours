import 'dart:convert';

import 'package:http/http.dart' as http;

import 'price_point.dart';

/// Loads prices from aWATTar. This is the only class that knows the source.
/// Another source only has to provide the same [attribution] and [loadPrices].
class PriceApi {
  /// Tests can pass in a fake client, so they need no internet.
  PriceApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const attribution = 'Data: aWATTar (EPEX Spot, hourly prices)';

  Future<List<PricePoint>> loadPrices() async {
    // Without start and end, aWATTar sends only 24 hours and can leave out
    // the end of tomorrow. Start one hour early to include the current hour.
    final now = DateTime.now();
    final start = now.subtract(const Duration(hours: 1));
    final end = now.add(const Duration(hours: 48));
    final url = Uri.https('api.awattar.de', '/v1/marketdata', {
      'start': '${start.millisecondsSinceEpoch}',
      'end': '${end.millisecondsSinceEpoch}',
    });

    final response = await _client
        .get(url)
        .timeout(const Duration(seconds: 10));
    if (response.statusCode != 200) {
      throw Exception('The price server answered ${response.statusCode}');
    }

    final json = jsonDecode(response.body) as Map<String, dynamic>;
    final prices = <PricePoint>[];

    for (final entry in json['data'] as List) {
      final end = _parseTime(entry['end_timestamp'] as int);
      final eurPerMwh = (entry['marketprice'] as num).toDouble();

      // aWATTar sends one price per hour, the app works in 15-minute steps.
      var start = _parseTime(entry['start_timestamp'] as int);
      while (start.isBefore(end)) {
        prices.add(PricePoint(start, _toCentsPerKwh(eurPerMwh)));
        start = start.add(const Duration(minutes: 15));
      }
    }

    prices.sort((a, b) => a.start.compareTo(b.start));
    return prices;
  }

  DateTime _parseTime(int milliseconds) =>
      DateTime.fromMillisecondsSinceEpoch(milliseconds, isUtc: true);

  /// 1 EUR = 100 ct and 1 MWh = 1000 kWh, so divide by 10.
  double _toCentsPerKwh(double eurPerMwh) => eurPerMwh / 10;
}
