import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'screens/pokedex_screen.dart';
import 'screens/team_builder_screen.dart';
import 'services/isar_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Open Isar DB early
  await IsarService().db;
  runApp(const ProviderScope(child: AlphaDexApp()));
}

class AlphaDexApp extends StatelessWidget {
  const AlphaDexApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'AlphaDex',
      theme: ThemeData(primarySwatch: Colors.red),
      routes: {
        '/': (context) => const PokedexScreen(),
        '/team': (context) => const TeamBuilderScreen(),
      },
    );
  }
}
