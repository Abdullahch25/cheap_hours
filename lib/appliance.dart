import 'package:material_ui/material_ui.dart';

enum Appliance {
  washingMachine('Washing machine', Icons.local_laundry_service_outlined, 120),
  dishwasher('Dishwasher', Icons.flatware_outlined, 180),
  dryer('Dryer', Icons.air_outlined, 90);

  const Appliance(this.label, this.icon, this.defaultRunMinutes);

  final String label;
  final IconData icon;
  final int defaultRunMinutes;
}

/// Examples: "45 min", "2 h", "1 h 30 min".
String formatRunTime(int runMinutes) {
  final hours = runMinutes ~/ 60;
  final minutes = runMinutes % 60;

  if (hours == 0) return '$minutes min';
  if (minutes == 0) return '$hours h';
  return '$hours h $minutes min';
}
