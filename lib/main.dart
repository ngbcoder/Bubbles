import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/persistence_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  runApp(
    ProviderScope(
      overrides: [
        persistenceServiceProvider.overrideWithValue(PersistenceService(prefs)),
      ],
      child: const BubbleBreakerApp(),
    ),
  );
}

class BubbleBreakerApp extends StatelessWidget {
  const BubbleBreakerApp({super.key});

  @override
  Widget build(BuildContext context) {
    const slate900 = Color(0xFF0F172A);
    const slate800 = Color(0xFF1E293B);
    const slate700 = Color(0xFF334155);

    return MaterialApp(
      title: 'Bubble Breaker',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        scaffoldBackgroundColor: slate900,
        colorScheme: const ColorScheme.dark(
          surface: slate800,
          primary: Color(0xFF3B82F6),
          secondary: Color(0xFF06B6D4),
          outline: slate700,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: slate900,
          foregroundColor: Colors.white,
          elevation: 0,
        ),
      ),
      home: const Scaffold(
        body: Center(
          child: Text('Bubble Breaker'),
        ),
      ),
    );
  }
}
