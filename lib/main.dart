import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:signals/signals_flutter.dart';
import 'core/routes/app_routes.dart';
import 'core/theme/theme_controller.dart';
import 'data/services/theme_service.dart';
import 'firebase_options.dart';

final _isDarkMode = signal<bool>(false);

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  } catch (error, stackTrace) {
    debugPrint('Falha ao inicializar Firebase: $error\n$stackTrace');
    runApp(MaterialApp(home: Scaffold(body: Center(
      child: SelectableText('Erro ao inicializar Firebase: $error'),
    ))));
    return;
  }
  try {
    _isDarkMode.value = await ThemeService().carregarTema();
  } catch (error) {
    debugPrint('Não foi possível carregar o tema: $error');
  }
  runApp(const PiramidGameApp());
}

class PiramidGameApp extends StatelessWidget {
  const PiramidGameApp({super.key});

  @override
  Widget build(BuildContext context) {
    return Watch((context) {
      return MaterialApp.router(
        title: 'PiramidGame IFPR',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        themeMode: _isDarkMode.value ? ThemeMode.dark : ThemeMode.light,
        routerConfig: appRouter,
      );
    });
  }
}

Signal<bool> get globalIsDarkMode => _isDarkMode;
