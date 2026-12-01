import 'package:flutter/material.dart';

// Dibuja 5 estrellas (llena, media o vacía) según la calificación
class Estrellas extends StatelessWidget {
  final double calificacion;
  final double size;

  const Estrellas({super.key, required this.calificacion, this.size = 18});

  @override
  Widget build(BuildContext context) {
    final iconos = <Widget>[];
    for (int i = 1; i <= 5; i++) {
      IconData icono;
      if (calificacion >= i) {
        icono = Icons.star;
      } else if (calificacion >= i - 0.5) {
        icono = Icons.star_half;
      } else {
        icono = Icons.star_border;
      }
      iconos.add(Icon(icono, size: size, color: Colors.amber));
    }
    return Row(mainAxisSize: MainAxisSize.min, children: iconos);
  }
}