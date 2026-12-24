import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'services/api_service.dart';
import 'services/database_helper.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final count = await DatabaseHelper.instance.countRecipes();
  debugPrint('Recepata u bazi: $count');
  await _testApi(); // PRIVREMENO
  runApp(const CookBookApp());
}

Future<void> _testApi() async {
  try {
    final results = await ApiService().searchByName('chicken');
    if (results.isNotEmpty) {
      final first = results.first;
      debugPrint(
        'API: ${results.length} recepata, prvi: ${first.name} '
            '(${first.ingredients.length} sastojaka)',
      );
      for (final i in first.ingredients.take(3)) {
        debugPrint('  ${i.quantity} ${i.unit} ${i.name}');
      }
    }
  } on ApiException catch (e) {
    debugPrint('API greška: ${e.message}');
  }
}

class CookBookApp extends StatelessWidget {
  const CookBookApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'CookBook',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      home: const HomeShell(),
    );
  }
}