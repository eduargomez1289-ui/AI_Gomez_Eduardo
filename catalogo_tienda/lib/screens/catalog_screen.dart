import 'package:flutter/material.dart';
import '../models/product.dart';
import '../services/api_service.dart';
import '../services/preferences_service.dart';
import '../services/theme_controller.dart';
import '../widgets/product_card.dart';
import 'product_detail_screen.dart';
import 'settings_screen.dart';

class CatalogScreen extends StatefulWidget {
  final ThemeController themeController;
  final PreferencesService prefsService;

  const CatalogScreen({
    super.key,
    required this.themeController,
    required this.prefsService,
  });

  @override
  State<CatalogScreen> createState() => _CatalogScreenState();
}

class _CatalogScreenState extends State<CatalogScreen> {
  final ApiService _apiService = ApiService();
  late Future<List<Product>> _productsFuture;
  Set<int> _favoriteIds = {};
  bool _onlyFavorites = false;

  @override
  void initState() {
    super.initState();
    _productsFuture = _apiService.fetchProducts();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    final saved = await widget.prefsService.loadFavoriteIds();
    if (!mounted) return;
    setState(() => _favoriteIds = saved);
  }

  Future<void> _toggleFavorite(int productId) async {
    setState(() {
      if (_favoriteIds.contains(productId)) {
        _favoriteIds.remove(productId);
      } else {
        _favoriteIds.add(productId);
      }
    });
    await widget.prefsService.saveFavoriteIds(_favoriteIds);
  }

  void _retryFetch() {
    setState(() {
      _productsFuture = _apiService.fetchProducts();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Catálogo de Tienda'),
        actions: [
          IconButton(
            tooltip: 'Filtrar favoritos',
            icon: Icon(
              _onlyFavorites ? Icons.favorite : Icons.favorite_border,
            ),
            onPressed: () {
              setState(() => _onlyFavorites = !_onlyFavorites);
            },
          ),
          IconButton(
            tooltip: 'Ajustes y solicitud',
            icon: const Icon(Icons.tune),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute<void>(
                  builder: (_) => SettingsScreen(
                    themeController: widget.themeController,
                    favoritesCount: _favoriteIds.length,
                  ),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Product>>(
        future: _productsFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(Icons.wifi_off, size: 52),
                    const SizedBox(height: 12),
                    Text(
                      'No se pudo cargar el catálogo.\n${snapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    FilledButton.icon(
                      onPressed: _retryFetch,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Reintentar'),
                    ),
                  ],
                ),
              ),
            );
          }

          final allProducts = snapshot.data ?? [];
          final visibleProducts = _onlyFavorites
              ? allProducts.where((p) => _favoriteIds.contains(p.id)).toList()
              : allProducts;

          if (visibleProducts.isEmpty) {
            return const Center(
              child: Text('No hay productos para mostrar.'),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: visibleProducts.length,
            itemBuilder: (context, index) {
              final product = visibleProducts[index];
              final isFav = _favoriteIds.contains(product.id);
              return ProductCard(
                product: product,
                isFavorite: isFav,
                onToggleFavorite: () => _toggleFavorite(product.id),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute<void>(
                      builder: (_) => ProductDetailScreen(
                        product: product,
                        isFavorite: isFav,
                        onToggleFavorite: () => _toggleFavorite(product.id),
                      ),
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}