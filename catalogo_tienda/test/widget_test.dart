import 'package:flutter_test/flutter_test.dart';
import 'package:catalogo_tienda/models/product.dart';

void main() {
  test('Product.fromJson convierte correctamente un mapa JSON', () {
    final json = {
      'id': 1,
      'title': 'Mochila de prueba',
      'price': 55,
      'description': 'Descripción de prueba',
      'category': 'electronics',
      'image': 'https://example.com/img.png',
      'rating': {'rate': 4.5, 'count': 120},
    };

    final product = Product.fromJson(json);

    expect(product.id, 1);
    expect(product.title, 'Mochila de prueba');
    expect(product.price, 55.0);
    expect(product.rating, 4.5);
  });
}