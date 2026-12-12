// Modelo que representa un producto que viene de Fake Store API
class Product {
  final int id;
  final String title;
  final double price;
  final String description;
  final String category;
  final String image;
  final double rating;
  final int ratingCount;

  const Product({
    required this.id,
    required this.title,
    required this.price,
    required this.description,
    required this.category,
    required this.image,
    required this.rating,
    required this.ratingCount,
  });

  // Convierte el JSON de la API en un objeto Product de Dart
  factory Product.fromJson(Map<String, dynamic> json) {
     final ratingMap = (json['rating'] as Map?)?.cast<String, dynamic>();
    return Product(
      id: json['id'] as int,
      title: (json['title'] as String?) ?? 'Sin título',
      // Se usa num porque la API a veces manda enteros y a veces decimales
      price: (json['price'] as num?)?.toDouble() ?? 0.0,
      description: (json['description'] as String?) ?? '',
      category: (json['category'] as String?) ?? 'General',
      image: (json['image'] as String?) ?? '',
      rating: (ratingMap?['rate'] as num?)?.toDouble() ?? 0.0,
      ratingCount: (ratingMap?['count'] as num?)?.toInt() ?? 0,
    );
  }

  // Convierte el objeto de vuelta a mapa JSON por si se necesita guardar o enviar
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'price': price,
      'description': description,
      'category': category,
      'image': image,
      'rating': {
        'rate': rating,
        'count': ratingCount,
      },
    };
  }
}
