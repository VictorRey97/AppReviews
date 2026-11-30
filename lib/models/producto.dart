import 'resena.dart';

class Producto {
  final String titulo;
  final String informacion;
  final String? imagenPath; // ruta de la foto tomada con la cámara
  final List<Resena> resenas;

  Producto({
    required this.titulo,
    required this.informacion,
    this.imagenPath,
    List<Resena>? resenas,
  }) : resenas = resenas ?? [];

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