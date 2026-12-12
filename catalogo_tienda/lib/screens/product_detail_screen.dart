import 'package:material_ui/material_ui.dart';
import '../models/product.dart';

// Pantalla 2: muestra toda la información del producto seleccionado
class ProductDetailScreen extends StatefulWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onToggleFavorite;

  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onToggleFavorite,
  });

  @override
  State<ProductDetailScreen> createState() => _ProductDetailScreenState();
}

class _ProductDetailScreenState extends State<ProductDetailScreen> {
  // Estado local para que el ícono del corazón cambie visualmente en esta pantalla
  late bool _isFavorite;

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  // Avisa al catálogo para guardar el cambio y actualiza el ícono aquí
  void _handleFavoriteTap() {
    widget.onToggleFavorite();
    setState(() => _isFavorite = !_isFavorite);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.product;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del producto'),
        actions: [
          IconButton(
            onPressed: _handleFavoriteTap,
            icon: Icon(
              _isFavorite ? Icons.favorite : Icons.favorite_border,
              color: _isFavorite ? Colors.red : null,
            ),
          ),
        ],
      ),
      // SingleChildScrollView permite hacer scroll si la descripción es larga
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              height: 240,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),
              padding: const EdgeInsets.all(16),
              child: Image.network(p.image, fit: BoxFit.contain),
            ),
            const SizedBox(height: 16),
            Chip(label: Text(p.category.toUpperCase())),
            const SizedBox(height: 8),
            Text(p.title, style: textTheme.headlineSmall),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '\$${p.price.toStringAsFixed(2)}',
                  style: textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                ),
                Row(
                  children: [
                    const Icon(Icons.star, color: Colors.amber, size: 20),
                    const SizedBox(width: 4),
                    Text('${p.rating} (${p.ratingCount} reseñas)'),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            Text('Descripción', style: textTheme.titleMedium),
            const SizedBox(height: 6),
            Text(p.description, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}