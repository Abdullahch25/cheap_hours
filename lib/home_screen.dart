import 'dart:async';

import 'package:material_ui/material_ui.dart';

import 'appliance.dart';
import 'appliances_screen.dart';
import 'berlin_time.dart';
import 'cheapest_window.dart';
import 'motion.dart';
import 'price_api.dart';
import 'price_point.dart';
import 'result_card.dart';
import 'run_time_storage.dart';
import 'theme.dart';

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
      if (!mounted) return;
      setState(() => _runMinutes = runMinutes);

      final prices = await _api.loadPrices();
      if (!mounted) return;
      setState(() {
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
      InstantPageRoute<void>(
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
      padding: const EdgeInsets.all(Spacing.medium),
      children: [
        if (_isLoading)
          const ResultPlaceholder()
        else
          _buildResult(upcoming, now),
        const SizedBox(height: Spacing.medium),
        // Empty until the saved run times are loaded.
        for (final appliance in _runMinutes.keys) _buildApplianceRow(appliance),
        const SizedBox(height: Spacing.medium),
        if (!_isLoading) _buildCurrentPrice(upcoming, now),
        const SizedBox(height: Spacing.medium),
        _buildNote(),
      ],
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(Spacing.large),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'The prices could not be loaded.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: Spacing.medium),
            FilledButton(onPressed: _load, child: const Text('Try again')),
          ],
        ),
      ),
    );
  }

  Widget _buildApplianceRow(Appliance appliance) {
    final isSelected = appliance == _selected;

    return ListTile(
      leading: Icon(appliance.icon),
      title: Text(appliance.label),
      subtitle: Text(formatRunTime(_runMinutes[appliance]!)),
      selected: isSelected,
      trailing: isSelected ? const DrawnCheckmark() : null,
      onTap: () => setState(() => _selected = appliance),
    );
  }

  Widget _buildCurrentPrice(List<PricePoint> upcoming, DateTime now) {
    final hasCurrentPrice =
        upcoming.isNotEmpty && !upcoming.first.start.isAfter(now);

    return ListTile(
      title: const Text('Current price'),
      trailing: Text(
        hasCurrentPrice
            ? '${upcoming.first.centsPerKwh.toStringAsFixed(1)} ct/kWh'
            : 'Not available',
        style: Theme.of(context).textTheme.titleLarge,
      ),
    );
  }

  Widget _buildNote() {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.medium),
      child: Text(
        'Wholesale price for Germany, without taxes and grid fees\n'
        '${PriceApi.attribution}',
        style: theme.textTheme.bodySmall!.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }

  /// The best window for this appliance, and the one that starts right now.
  ({PriceWindow? best, PriceWindow? startNow}) _findWindows(
    Appliance appliance,
    List<PricePoint> upcoming,
    DateTime now,
  ) {
    final runMinutes = _runMinutes[appliance]!;
    final best = findCheapestWindow(upcoming, runMinutes);

    // With only enough prices for one run, the only window is "start now".
    final first = findCheapestWindow(
      upcoming.take(stepsNeeded(runMinutes)).toList(),
      runMinutes,
    );
    final canStartNow = first != null && !first.start.isAfter(now);

    return (best: best, startNow: canStartNow ? first : null);
  }

  Widget _buildResult(List<PricePoint> upcoming, DateTime now) {
    final (:best, :startNow) = _findWindows(_selected, upcoming, now);
    if (best == null) {
      return const ResultCard(
        label: 'No start time yet',
        time: '–',
        details: 'There are not enough prices',
      );
    }

    final bestPrice = formatPrice(best.averagePrice);
    if (!best.start.isAfter(now)) {
      return ResultCard(
        label: 'Start',
        time: 'Now',
        price: bestPrice,
        details: 'This is the cheapest time',
      );
    }

    return ResultCard(
      label: isSameBerlinDay(best.start, now)
          ? 'Start at'
          : 'Start tomorrow at',
      time: formatBerlinTime(best.start),
      price: startNow == null
          ? bestPrice
          : '$bestPrice instead of ${formatPrice(startNow.averagePrice)} now',
      details: startNow == null
          ? 'This is the cheapest time'
          : _savingText(startNow.averagePrice, best.averagePrice),
    );
  }

  String _savingText(double nowPrice, double bestPrice) {
    // A percentage makes no sense when a price is zero or negative.
    if (nowPrice <= 0 || bestPrice < 0) {
      return 'About ${formatPrice(nowPrice - bestPrice)} cheaper';
    }
    final percent = ((nowPrice - bestPrice) / nowPrice * 100).round();
    if (percent < 1) return 'Only slightly cheaper';
    return 'About $percent% cheaper';
  }
}
