import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';

void main() {
  runApp(const CheapHoursApp());
}

class CheapHoursApp extends StatelessWidget {
  const CheapHoursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cheap Hours',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(colorSchemeSeed: Colors.green),
      // Keeps every screen as wide as an iPhone in a desktop browser.
      builder: (context, screen) => ColoredBox(
        color: Colors.green.shade50,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 430),
            child: screen,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
