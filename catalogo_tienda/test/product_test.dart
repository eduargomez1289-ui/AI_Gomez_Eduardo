import 'package:catalogo_tienda/models/product.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parses an integer rating count', () {
    final product = Product.fromJson(_productJson(ratingCount: 12));

    expect(product.ratingCount, 12);
  });

  test('converts a numeric rating count to an integer', () {
    final product = Product.fromJson(_productJson(ratingCount: 12.0));

    expect(product.ratingCount, 12);
  });

  test('defaults a missing rating count to zero', () {
    final product = Product.fromJson({'id': 1, 'rating': {}});

    expect(product.ratingCount, 0);
  });
}

Map<String, dynamic> _productJson({required num? ratingCount}) => {
  'id': 1,
  'rating': {'count': ratingCount},
};
