import 'package:material_ui/material_ui.dart';

import 'appliance.dart';
import 'run_time_storage.dart';

const _changeBy = 5;
const _shortestRun = 15;
const _longestRun = 300;

class AppliancesScreen extends StatefulWidget {
  const AppliancesScreen({
    super.key,
    required this.runMinutes,
    required this.storage,
  });

  /// Shared with the home screen, so it sees changes made here.
  final Map<Appliance, int> runMinutes;
  final RunTimeStorage storage;

  @override
  State<AppliancesScreen> createState() => _AppliancesScreenState();
}

class _AppliancesScreenState extends State<AppliancesScreen> {
  Future<void> _change(Appliance appliance, int minutes) async {
    setState(() => widget.runMinutes[appliance] = minutes);
    try {
      await widget.storage.save(appliance, minutes);
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save the run time.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Appliances')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('How long does each appliance run?'),
          const SizedBox(height: 16),
          for (final appliance in Appliance.values) _buildCard(appliance),
        ],
      ),
    );
  }

  Widget _buildCard(Appliance appliance) {
    final minutes = widget.runMinutes[appliance]!;

    return Card(
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: Icon(appliance.icon),
        title: Text(appliance.label),
        subtitle: Text(formatRunTime(minutes)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.remove),
              tooltip: 'Shorter run time for ${appliance.label}',
              // A null onPressed disables the button.
              onPressed: minutes > _shortestRun
                  ? () => _change(appliance, minutes - _changeBy)
                  : null,
            ),
            IconButton(
              icon: const Icon(Icons.add),
              tooltip: 'Longer run time for ${appliance.label}',
              onPressed: minutes < _longestRun
                  ? () => _change(appliance, minutes + _changeBy)
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
