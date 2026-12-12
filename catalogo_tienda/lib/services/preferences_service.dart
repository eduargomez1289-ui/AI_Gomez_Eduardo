import 'package:shared_preferences/shared_preferences.dart';

// Maneja el guardado local en el teléfono usando shared_preferences
class PreferencesService {
  // Claves fijas para evitar errores de escritura al leer o guardar
  static const String _themeKey = 'is_dark_mode';
  static const String _favoritesKey = 'favorite_ids';

  // Lee si el usuario dejó activo el modo oscuro (por defecto false = claro)
  Future<bool> loadIsDarkMode() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_themeKey) ?? false;
  }

  // Guarda la elección del tema para recordarla al reabrir la app
  Future<void> saveIsDarkMode(bool isDark) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_themeKey, isDark);
  }

  // Recupera los IDs de productos favoritos guardados como lista de texto
  Future<Set<int>> loadFavoriteIds() async {
    final prefs = await SharedPreferences.getInstance();
    final stored = prefs.getStringList(_favoritesKey) ?? [];
    return stored.map(int.parse).toSet();
  }

  // Guarda los IDs de favoritos convirtiendo los enteros a texto
  Future<void> saveFavoriteIds(Set<int> ids) async {
    final prefs = await SharedPreferences.getInstance();
    final stringIds = ids.map((id) => id.toString()).toList();
    await prefs.setStringList(_favoritesKey, stringIds);
  }
}