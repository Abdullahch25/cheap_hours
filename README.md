# Cheap Hours

**When should I start my washing machine?**

With a dynamic electricity tariff in Germany, the price changes during the day. To save money, people have to read a price chart and work out the best time themselves. Cheap Hours gives the answer directly: choose an appliance and see when to start it.

**Live app: https://abdullahch25.github.io/cheap_hours/**

| Light | Dark |
|---|---|
| <img src="screenshots/home_light.png" width="300" alt="Home screen in light mode with the best start time in large text"> | <img src="screenshots/home_dark.png" width="300" alt="Home screen in dark mode with the best start time in large text"> |

## What it does

- Shows the best start time and the average price for a washing machine, dishwasher and dryer.
- Compares that price with the price of starting now.
- Lets you change the run time of each appliance and saves it on your device.

It needs no login and has no backend.

## How the cheapest time is found

The code is in [`lib/cheapest_window.dart`](lib/cheapest_window.dart).

1. The prices are split into 15-minute steps.
2. The run time is rounded up to the next 15 minutes. A run of 50 minutes needs 4 steps.
3. For every possible start time, the app calculates the average price of the whole run.
4. The lowest average wins. If two are equal, the earlier start wins.
5. Runs with a missing price are skipped. If there are too few prices, the app says so.

Both prices on the result card are averages over the whole run: one for the best time, one for starting now. The percentage compares these two.

## Run it yourself

You need [Flutter](https://docs.flutter.dev/get-started/install) (built with 3.50.4) and Chrome.

```
git clone https://github.com/Abdullahch25/cheap_hours.git
cd cheap_hours
flutter pub get
flutter run -d chrome
```

Run the tests with `flutter test`.

Built with Flutter, `setState`, `http` and `shared_preferences`.

## Data

Prices come from the free [aWATTar API](https://www.awattar.at/services/api) (EPEX Spot, Germany). All code for the data source is in [`lib/price_api.dart`](lib/price_api.dart), so it can be replaced without changing the rest of the app.

## Known limits

- These are wholesale prices without taxes and grid fees. They can be negative. The saving on a real bill is a smaller percentage.
- aWATTar provides hourly prices, so the four 15-minute steps in an hour all have the same price.
- Tomorrow's prices are published in the early afternoon. Before that, the app only knows today's prices.
- The app assumes that an appliance uses the same power during the whole run. A real washing machine uses most of its electricity while heating the water.
- The project includes an iOS version, but it has not been built or tested yet.

## What I would improve next

A "finish by" time. The cheapest start can be in the middle of the night, but people may need clean clothes by 7:00. The app would then only suggest runs that finish in time.
