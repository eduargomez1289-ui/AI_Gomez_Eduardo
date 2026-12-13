# Catálogo de Tienda — Flutter

Aplicación móvil desarrollada en Flutter que consume el catálogo de **Fake Store API**, permite consultar el detalle de cada producto, guardar favoritos localmente, validar sugerencias en un formulario y alternar entre **tema claro y oscuro persistente**.

---

## Datos del autor

| Campo | Detalle |
| :--- | :--- |
| **Estudiante** | Eduardo Jesús Gómez Saltos |
| **Usuario de GitHub** | [@eduargomez1289-ui](https://github.com/eduargomez1289-ui/AI_Gomez_Eduardo) |
| **Asignatura** | Programación para Dispositivos Móviles (Programación IV) |
| **Docente** | Gregorio Cruz |
| **Institución** | Universidad Ecotec |
| **Colaboradores** | [@MTDEV2312](https://github.com/MTDEV2312), [@jaime-valencia20](https://github.com/jaime-valencia20)|

---

## Capturas de pantalla
| Catálogo (Modo Claro) | Catálogo (Modo Oscuro) | Detalle del Producto |
| :---: | :---: | :---: |
| [catalogo_tienda/screenshots/tema_claro.png] | [catalogo_tienda/screenshots/tema_oscuro.png] | [catalogo_tienda/screenshots/descripcion_producto.png] |
---

## Funcionalidades implementadas

 **Navegación multipantalla :** Tres pantallas (`CatalogScreen`, `ProductDetailScreen` y `SettingsScreen`) conectadas mediante `Navigator` con paso de parámetros (`Product`).
- **Consumo de API REST :** Peticiones asíncronas (`async`/`await`) con el paquete `http` hacia `https://fakestoreapi.com/products`, control de código de estado HTTP y *timeout* de 10 segundos.
- **Modelado de datos :** Clase `Product` con `fromJson`, `toJson`, *null safety* y soporte para valores numéricos mixtos (`int`/`double`).
- **Listas dinámicas :** `ListView.builder` renderizando tarjetas reutilizables mediante el widget `ProductCard`.
- **Estados de carga y error:** Gestión de estados con `FutureBuilder`, indicador `CircularProgressIndicator`, mensaje de error ante pérdida de conexión y botón **Reintentar**.
- **Persistencia local :** Almacenamiento de productos favoritos y preferencia de tema en el dispositivo mediante `shared_preferences`.
- **Formulario con validación :** Formulario en `SettingsScreen` con `Form` y `TextFormField` que valida nombre obligatorio (mínimo 3 caracteres) y presupuesto numérico mayor a `0`.
- **Arquitectura modular :** Código organizado en `models/`, `services/`, `screens/` y `widgets/`, con pantallas menores a 250 líneas y `flutter analyze` sin advertencias.

---

## Tecnologías y paquetes utilizados

- **Flutter** (SDK 3.50+) y **Dart** (Null Safety)
- `material_ui`: componentes Material Design 3
- `http`: consumo de servicios REST
- `shared_preferences`: persistencia local clave-valor
- **API pública:** [Fake Store API](https://fakestoreapi.com/)
- **Control de versiones:** Git, GitHub Desktop y GitHub (Conventional Commits y Pull Requests)

---

## Instrucciones para clonar y ejecutar el proyecto

1. Clona el repositorio y entra a la carpeta del proyecto Flutter:
   ```bash
   git clone https://github.com/eduargomez1289-ui/AI_Gomez_Eduardo.git
   cd AI_Gomez_Eduardo/catalogo_tienda
   ```
2. Instala las dependencias del proyecto:
   ```bash
   flutter pub get
   ```
3. Verifica el análisis estático y ejecuta las pruebas unitarias:
   ```bash
   flutter analyze
   flutter test
   ```
4. Inicia la aplicación en un emulador Android o dispositivo físico conectado:
   ```bash
   flutter run
   ```

---

## Investigación aplicada: Tema claro/oscuro persistente

### ¿Qué problema resuelve?
Si el cambio de tema se maneja únicamente con `setState` dentro de una pantalla, la preferencia se pierde al cerrar la aplicación y requiere propagar callbacks por todo el árbol de widgets. Al combinar `ThemeData` / `ThemeMode`, `ValueNotifier` y `shared_preferences`, el usuario cambia entre modo claro y oscuro con un interruptor (`SwitchListTile`) en tiempo real y la aplicación recuerda su elección al reabrirse.

### Instalación y configuración
1. Se instala el paquete de persistencia local:
   ```bash
   flutter pub add shared_preferences
   ```
2. Se implementa `PreferencesService` (`lib/services/preferences_service.dart`) para leer y guardar la clave booleana `is_dark_mode`.
3. Se crea `ThemeController` (`lib/services/theme_controller.dart`) extendiendo `ValueNotifier<ThemeMode>` para notificar cambios directamente a `MaterialApp`.
4. En `lib/main.dart`, se ejecuta `WidgetsFlutterBinding.ensureInitialized()` y se lee el tema guardado antes de llamar a `runApp()`, conectando el `ThemeController` mediante `ValueListenableBuilder<ThemeMode>`.

### Fragmento de código clave explicado

```dart
// lib/services/theme_controller.dart
class ThemeController extends ValueNotifier<ThemeMode> {
  final PreferencesService _prefsService;

  ThemeController(
    this._prefsService, {
    ThemeMode initialMode = ThemeMode.light,
  }) : super(initialMode);

  bool get isDarkMode => value == ThemeMode.dark;

  // Actualiza el tema en pantalla y guarda la elección en el dispositivo
  Future<void> toggleTheme(bool enableDark) async {
    value = enableDark ? ThemeMode.dark : ThemeMode.light;
    await _prefsService.saveIsDarkMode(enableDark);
  }
}
```

```dart
// lib/main.dart (arranque asíncrono sin parpadeo inicial)
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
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
```

Cuando el usuario cambia el `SwitchListTile`, `toggleTheme()` actualiza `value` y dispara automáticamente el `ValueListenableBuilder<ThemeMode>` que envuelve `MaterialApp`, alternando entre `theme` y `darkTheme` sin reiniciar la navegación.

### Dificultades encontradas y soluciones
- **Parpadeo visual al arrancar la app:** Leer `SharedPreferences` dentro de `initState` provocaba que la app iniciara en modo claro antes de pasar a oscuro. Se resolvió cargando la preferencia de forma asíncrona en `main()` antes de `runApp()`.
- **Deprecación de `package:flutter/material.dart` en Flutter 3.50+:** `flutter analyze` reportó 6 avisos de `deprecated_member_use`. Se añadió `material_ui` (`flutter pub add material_ui`) y se ejecutó `dart fix --apply --code=migrate_design_widgets`, logrando cero advertencias.
- **Error de NDK en Android Studio:** Gradle solicitó `NDK 28.2.13676358` al compilar; se instaló desde *Android Studio → SDK Manager → SDK Tools → NDK (Side by side)* y se aceptaron las licencias con `flutter doctor --android-licenses`.

### Fuentes consultadas
1. Flutter Documentation. *Use themes to share colors and font styles*. https://docs.flutter.dev/cookbook/design/themes
2. Pub.dev (Flutter Team). *shared_preferences package*. https://pub.dev/packages/shared_preferences
3. Flutter API Reference. *ValueNotifier class*. https://api.flutter.dev/flutter/foundation/ValueNotifier-class.html
4. Flutter Documentation. *Migrate to standalone material_ui and cupertino_ui packages*. https://docs.flutter.dev/release/breaking-changes/material-ui-and-cupertino-ui

---

## Colaboración (Pull Requests recibidos)

| Autor | Tipo de mejora | Descripción | PR | Estado |
| :--- | :--- | :--- | :---: | :---: |
| [@MTDEV2312](https://github.com/MTDEV2312) | Calidad | Conversión numérica de `rating.count`, tolerancia de mapas sin tipar en `Product.fromJson` y pruebas unitarias en `test/product_test.dart`. | PR #2 | Merged |


---

## Uso de IA

Se utilizó **Google Gemini** como herramienta de apoyo durante el desarrollo para estructurar la arquitectura modular, generar fragmentos base comentados de modelos, servicios y pantallas, diagnosticar errores del entorno en Windows (NDK `28.2.13676358` y migración a `material_ui`) y revisar la redacción del `README.md` y del informe de evidencias.

Todo el código fue revisado, integrado, probado y comprendido. Las revisiones de Pull Requests y aportes colaborativos fueron realizados de manera propia. La declaración completa y firmada se incluye en la última página del informe PDF.

---

## Enlaces al APK / Video demo

- [Descargar APK v1.0.0](https://github.com/eduargomez1289-ui/AI_Gomez_Eduardo/releases/tag/v1.0.0)
