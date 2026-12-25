import 'package:shared_preferences/shared_preferences.dart';

import 'appliance.dart';

/// Saves the run time of each appliance on the device.
class RunTimeStorage {
  final _preferences = SharedPreferencesAsync();

  Future<Map<Appliance, int>> load() async {
    final runMinutes = <Appliance, int>{};
    for (final appliance in Appliance.values) {
      final saved = await _preferences.getInt(_key(appliance));
      runMinutes[appliance] = saved ?? appliance.defaultRunMinutes;
    }
    return runMinutes;
  }

  Future<void> save(Appliance appliance, int minutes) =>
      _preferences.setInt(_key(appliance), minutes);

  String _key(Appliance appliance) => 'runMinutes_${appliance.name}';
}
