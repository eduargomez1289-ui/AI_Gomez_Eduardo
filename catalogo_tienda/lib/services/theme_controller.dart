import 'package:material_ui/material_ui.dart';
import 'preferences_service.dart';

// Controla el tema actual de la app y avisa a MaterialApp cuando cambia
class ThemeController extends ValueNotifier<ThemeMode> {
  final PreferencesService _prefsService;

  ThemeController(
    this._prefsService, {
    ThemeMode initialMode = ThemeMode.light,
  }) : super(initialMode);

  // Atajo para saber rápido si el tema activo es oscuro
  bool get isDarkMode => value == ThemeMode.dark;

  // Cambia el tema en pantalla al instante y lo guarda en el dispositivo
  Future<void> toggleTheme(bool enableDark) async {
    value = enableDark ? ThemeMode.dark : ThemeMode.light;
    await _prefsService.saveIsDarkMode(enableDark);
  }
}