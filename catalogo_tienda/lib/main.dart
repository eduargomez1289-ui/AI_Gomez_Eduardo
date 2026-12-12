import 'package:material_ui/material_ui.dart';
import 'screens/catalog_screen.dart';
import 'services/preferences_service.dart';
import 'services/theme_controller.dart';

Future<void> main() async {
  // Necesario antes de usar plugins asíncronos (como shared_preferences) en main
  WidgetsFlutterBinding.ensureInitialized();

  // Carga el tema guardado antes de dibujar la app para evitar parpadeos
  final prefsService = PreferencesService();
  final isDark = await prefsService.loadIsDarkMode();
  final themeController = ThemeController(
    prefsService,
    initialMode: isDark ? ThemeMode.dark : ThemeMode.light,
  );

  runApp(
    StoreCatalogApp(
      themeController: themeController,
      prefsService: prefsService,
    ),
  );
}

class StoreCatalogApp extends StatelessWidget {
  final ThemeController themeController;
  final PreferencesService prefsService;

  const StoreCatalogApp({
    super.key,
    required this.themeController,
    required this.prefsService,
  });

  @override
  Widget build(BuildContext context) {
    // Reconstruye MaterialApp cada vez que ThemeController cambia entre claro y oscuro
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeController,
      builder: (context, currentMode, child) {
        return MaterialApp(
          title: 'Catálogo de Tienda',
          debugShowCheckedModeBanner: false,
          themeMode: currentMode,
          theme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.light,
            ),
          ),
          darkTheme: ThemeData(
            useMaterial3: true,
            colorScheme: ColorScheme.fromSeed(
              seedColor: Colors.teal,
              brightness: Brightness.dark,
            ),
          ),
          home: CatalogScreen(
            themeController: themeController,
            prefsService: prefsService,
          ),
        );
      },
    );
  }
}