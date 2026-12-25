import 'dart:convert';

import 'package:cheaphours/cheapest_window.dart';
import 'package:cheaphours/price_api.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const hour = Duration(hours: 1);

void main() {
  test('finds a cheapest window that is more than 24 hours away', () async {
    final now = DateTime.now().toUtc();
    final currentHour = DateTime.utc(now.year, now.month, now.day, now.hour);
    final cheapStart = currentHour.add(hour * 24);

    // Acts like aWATTar: 26 hours are published, but without an "end" in the
    // request it only sends the first 24. The last two hours are the cheapest.
    final fakeServer = MockClient((request) async {
      final end = request.url.queryParameters['end'];
      final lastTime = end == null
          ? cheapStart.millisecondsSinceEpoch
          : int.parse(end);

      final data = <Map<String, num>>[];
      for (var i = 0; i < 26; i++) {
        final start = currentHour.add(hour * i);
        if (start.millisecondsSinceEpoch >= lastTime) break;
        data.add({
          'start_timestamp': start.millisecondsSinceEpoch,
          'end_timestamp': start.add(hour).millisecondsSinceEpoch,
          'marketprice': i < 24 ? 100 : 10,
        });
      }
      return http.Response(jsonEncode({'data': data}), 200);
    });

    final prices = await PriceApi(client: fakeServer).loadPrices();

    expect(findCheapestWindow(prices, 120)!.start, cheapStart);
  });
}
