import 'package:material_ui/material_ui.dart';

import 'home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const CheapHoursApp());
}

class CheapHoursApp extends StatelessWidget {
  const CheapHoursApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Cheap Hours: the best time to run your appliances',
      debugShowCheckedModeBanner: false,
      // Flutter picks one of these from the system setting.
      theme: lightTheme,
      darkTheme: darkTheme,
      // Keeps every screen as wide as an iPhone in a desktop browser.
      builder: (context, screen) => ColoredBox(
        color: Theme.of(context).colorScheme.surface,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: maxScreenWidth),
            child: screen,
          ),
        ),
      ),
      home: const HomeScreen(),
    );
  }
}
