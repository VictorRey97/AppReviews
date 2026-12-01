import 'resena.dart';

class Producto {
  final int id;
  final String titulo;
  final String descripcion;
  final String categoria;
  final double precio;
  final String imagenUrl;
  final List<Resena> resenas;

  Producto({
    required this.id,
    required this.titulo,
    required this.descripcion,
    required this.categoria,
    required this.precio,
    required this.imagenUrl,
    List<Resena>? resenas,
  }) : resenas = resenas ?? [];

  // Convierte el JSON de FakeStore API en un Producto
  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as int,
      titulo: json['title'] as String,
      descripcion: json['description'] as String,
      categoria: json['category'] as String,
      precio: (json['price'] as num).toDouble(),
      imagenUrl: json['image'] as String,
    );
  }

  int get numResenas => resenas.length;

  // Promedio calculado con un bucle sobre la lista de reseñas
  double get calificacion {
    if (resenas.isEmpty) return 0;
    double suma = 0;
    for (final r in resenas) {
      suma += r.estrellas;
    }
    return suma / resenas.length;
  }
}