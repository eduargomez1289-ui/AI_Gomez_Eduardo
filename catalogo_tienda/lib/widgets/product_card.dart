import 'package:material_ui/material_ui.dart';
import '../models/product.dart';

// Tarjeta reutilizable para mostrar cada producto dentro de la lista
class ProductCard extends StatelessWidget {
  final Product product;
  final bool isFavorite;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const ProductCard({
    super.key,
    required this.product,
    required this.isFavorite,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    // Toma los colores del tema activo (claro u oscuro)
    final colorScheme = Theme.of(context).colorScheme;

    return Card(
      clipBehavior: Clip.antiAlias,
      elevation: 2,
      child: InkWell(
        onTap: onTap, // Abre la pantalla de detalle al tocar la tarjeta
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              // Fondo blanco fijo para que las fotos del producto se vean bien en modo oscuro
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  width: 78,
                  height: 78,
                  color: Colors.white,
                  padding: const EdgeInsets.all(6),
                  child: Image.network(
                    product.image,
                    fit: BoxFit.contain,
                    // Si falla la imagen, muestra un ícono en vez de romper la vista
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.broken_image_outlined),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              // Expanded evita que el texto largo se desborde a la derecha
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      product.category.toUpperCase(),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                            color: colorScheme.primary,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '\$${product.price.toStringAsFixed(2)}',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.bold,
                          ),
                    ),
                  ],
                ),
              ),
              // Botón de corazón para marcar o quitar de favoritos
              IconButton(
                onPressed: onToggleFavorite,
                icon: Icon(
                  isFavorite ? Icons.favorite : Icons.favorite_border,
                  color: isFavorite ? Colors.red : null,
                ),
                tooltip: 'Favorito',
              ),
            ],
          ),
        ),
      ),
    );
  }
}