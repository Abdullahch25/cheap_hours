import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'appliance.dart';
import 'appliances_screen.dart';
import 'berlin_time.dart';
import 'cheapest_window.dart';
import 'price_api.dart';
import 'price_point.dart';
import 'run_time_storage.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _api = PriceApi();
  final _storage = RunTimeStorage();

  bool _isLoading = true;
  bool _hasError = false;
  List<PricePoint> _prices = [];
  Map<Appliance, int> _runMinutes = {};
  Appliance _selected = Appliance.washingMachine;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _load();
    // Redraws every minute so the current price and start time stay correct.
    _timer = Timer.periodic(const Duration(minutes: 1), (_) => setState(() {}));
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _isLoading = true;
      _hasError = false;
    });
    try {
      final runMinutes = await _storage.load();
      final prices = await _api.loadPrices();
      if (!mounted) return;
      setState(() {
        _runMinutes = runMinutes;
        _prices = prices;
        _isLoading = false;
      });
    } catch (_) {
      // Any failure (offline, timeout, unexpected data) gets the same message.
      if (!mounted) return;
      setState(() {
        _hasError = true;
        _isLoading = false;
      });
    }
  }

  Future<void> _openAppliances() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) =>
            AppliancesScreen(runMinutes: _runMinutes, storage: _storage),
      ),
    );
    // The run times may have changed, so calculate the start time again.
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final isReady = !_isLoading && !_hasError;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cheap Hours'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh_outlined),
            tooltip: 'Reload prices',
            onPressed: _isLoading ? null : _load,
          ),
          IconButton(
            icon: const Icon(Icons.tune_outlined),
            tooltip: 'Edit appliances',
            onPressed: isReady ? _openAppliances : null,
          ),
        ],
      ),
      body: SafeArea(child: _buildBody()),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }
    if (_hasError) {
      return _buildError();
    }

    final now = DateTime.now().toUtc();
    // Keep the current 15-minute step and everything after it.
    final upcoming = _prices.where((price) {
      final end = price.start.add(const Duration(minutes: stepMinutes));
      return end.isAfter(now);
    }).toList();

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        _buildRecommendation(upcoming, now),
        const SizedBox(height: 16),
        for (final appliance in Appliance.values)
          _buildApplianceTile(appliance),
        const SizedBox(height: 16),
        _buildCurrentPrice(upcoming, now),
        const SizedBox(height: 16),
        const Text(
          'Wholesale price for Germany, without taxes and grid fees.\n'
          'Times are Berlin time.\n'
          '${PriceApi.attribution}',
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'Could not load the prices. Check your connection and try again.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }

  Widget _buildApplianceTile(Appliance appliance) {
    return Card(
      // Keeps the tap highlight inside the rounded corners.
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        leading: Icon(appliance.icon),
        title: Text(appliance.label),
        subtitle: Text(formatRunTime(_runMinutes[appliance]!)),
        selected: appliance == _selected,
        trailing: appliance == _selected
            ? const Icon(Icons.check_outlined)
            : null,
        onTap: () => setState(() => _selected = appliance),
      ),
    );
  }

  Widget _buildCurrentPrice(List<PricePoint> upcoming, DateTime now) {
    final hasCurrentPrice =
        upcoming.isNotEmpty && !upcoming.first.start.isAfter(now);

    return Card(
      child: ListTile(
        title: const Text('Current price'),
        trailing: Text(
          hasCurrentPrice
              ? '${upcoming.first.centsPerKwh.toStringAsFixed(1)} ct/kWh'
              : 'Not available',
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
    );
  }

  Widget _buildRecommendation(List<PricePoint> upcoming, DateTime now) {
    final colors = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final (title, details) = _recommendation(upcoming, now);

    return Card(
      color: colors.primaryContainer,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            Text(
              title,
              textAlign: TextAlign.center,
              style: textTheme.headlineMedium,
            ),
            const SizedBox(height: 8),
            Text(
              details,
              textAlign: TextAlign.center,
              style: textTheme.titleMedium,
            ),
          ],
        ),
      ),
    );
  }

  /// Returns the headline and the line below it.
  (String, String) _recommendation(List<PricePoint> upcoming, DateTime now) {
    final runMinutes = _runMinutes[_selected]!;
    final best = findCheapestWindow(upcoming, runMinutes);
    if (best == null) {
      return ('No start time found', 'There are not enough prices yet.');
    }
    if (!best.start.isAfter(now)) {
      return ('Start now', 'This is the cheapest time we know of.');
    }

    final title = 'Start ${formatBerlinTime(best.start, now: now)}';

    // With only enough prices for one run, the only window is "start now".
    final startNow = findCheapestWindow(
      upcoming.take(stepsNeeded(runMinutes)).toList(),
      runMinutes,
    );
    if (startNow == null || startNow.start.isAfter(now)) {
      return (title, 'The cheapest time we know of.');
    }
    return (title, _savingText(startNow.averagePrice, best.averagePrice));
  }

  String _savingText(double nowPrice, double bestPrice) {
    // A percentage makes no sense when a price is zero or negative.
    if (nowPrice <= 0 || bestPrice < 0) {
      final cents = (nowPrice - bestPrice).toStringAsFixed(1);
      return 'About $cents ct/kWh cheaper than now';
    }
    final percent = ((nowPrice - bestPrice) / nowPrice * 100).round();
    if (percent < 1) return 'Only slightly cheaper than now';
    return 'About $percent% cheaper than now';
  }
}
