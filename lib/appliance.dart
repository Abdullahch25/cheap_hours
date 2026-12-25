import 'package:material_ui/material_ui.dart';

enum Appliance {
  washingMachine('Washing machine', Icons.local_laundry_service, 120),
  dishwasher('Dishwasher', Icons.flatware, 180),
  dryer('Dryer', Icons.air, 90);

  const Appliance(this.label, this.icon, this.defaultRunMinutes);

  final String label;
  final IconData icon;
  final int defaultRunMinutes;
}
