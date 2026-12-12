import 'package:material_ui/material_ui.dart';
import '../services/theme_controller.dart';

// Pantalla 3: switch del tema persistente y formulario con validación
class SettingsScreen extends StatefulWidget {
  final ThemeController themeController;
  final int favoritesCount;

  const SettingsScreen({
    super.key,
    required this.themeController,
    required this.favoritesCount,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  // Llave para disparar las validaciones del Form
  final _formKey = GlobalKey<FormState>();
  final _productNameController = TextEditingController();
  final _maxBudgetController = TextEditingController();
  final List<String> _requests = [];

  @override
  void dispose() {
    // Libera memoria de los campos de texto al cerrar la pantalla
    _productNameController.dispose();
    _maxBudgetController.dispose();
    super.dispose();
  }

  // Valida los campos y agrega la solicitud a la lista si todo está correcto
  void _submitRequest() {
    if (_formKey.currentState?.validate() ?? false) {
      final name = _productNameController.text.trim();
      final budget = double.parse(_maxBudgetController.text.trim());
      setState(() {
        _requests.add('$name (máx. \$${budget.toStringAsFixed(2)})');
      });
      _productNameController.clear();
      _maxBudgetController.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Solicitud registrada en la sesión')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes y Solicitudes')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Escucha los cambios del ThemeController para mover el switch
          ValueListenableBuilder<ThemeMode>(
            valueListenable: widget.themeController,
            builder: (context, mode, child) {
              final isDark = mode == ThemeMode.dark;
              return SwitchListTile(
                title: const Text('Tema oscuro persistente'),
                subtitle: Text(
                  isDark
                      ? 'Activado (se recuerda al reabrir la app)'
                      : 'Desactivado (modo claro activo)',
                ),
                secondary: Icon(isDark ? Icons.dark_mode : Icons.light_mode),
                value: isDark,
                onChanged: (value) => widget.themeController.toggleTheme(value),
              );
            },
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text('Productos guardados en favoritos'),
            trailing: Text('${widget.favoritesCount}'),
          ),
          const SizedBox(height: 16),
          Text(
            'Sugerir un producto para la tienda',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 12),
          // Formulario con 2 campos y sus reglas de validación
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _productNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre del producto',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa el nombre del producto';
                    }
                    if (value.trim().length < 3) {
                      return 'Debe tener al menos 3 caracteres';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _maxBudgetController,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Presupuesto máximo (USD)',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Ingresa un presupuesto';
                    }
                    final parsed = double.tryParse(value.trim());
                    if (parsed == null || parsed <= 0) {
                      return 'Ingresa un número mayor a 0';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 14),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _submitRequest,
                    child: const Text('Enviar sugerencia'),
                  ),
                ),
              ],
            ),
          ),
          // Muestra las sugerencias enviadas durante la sesión
          if (_requests.isNotEmpty) ...[
            const SizedBox(height: 20),
            Text(
              'Solicitudes enviadas',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            ..._requests.map(
              (item) => ListTile(
                dense: true,
                leading: const Icon(Icons.check_circle_outline),
                title: Text(item),
              ),
            ),
          ],
        ],
      ),
    );
  }
}