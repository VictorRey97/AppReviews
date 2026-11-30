import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/resena.dart';

class ProductosProvider extends ChangeNotifier {
  final List<Producto> _productos = [
    Producto(
      titulo: 'Producto 1',
      informacion:
          'Información del producto: descripción, características y detalles.',
      resenas: [
        const Resena(
          usuario: 'Usuario 1',
          texto: 'Muy buen producto, cumple lo que promete.',
          estrellas: 5,
        ),
        const Resena(
          usuario: 'Usuario 2',
          texto: 'Está bien, aunque podría mejorar el empaque.',
          estrellas: 4,
        ),
      ],
    ),
    Producto(
      titulo: 'Producto 2',
      informacion:
          'Información del producto: descripción, características y detalles.',
      resenas: [
        const Resena(
          usuario: 'Usuario 3',
          texto: 'Cumple, pero esperaba algo más de calidad.',
          estrellas: 4,
        ),
      ],
    ),
  ];

  List<Producto> get productos => List.unmodifiable(_productos);

  void agregarProducto(Producto producto) {
    _productos.add(producto);
    notifyListeners();
  }

  void agregarResena(Producto producto, Resena resena) {
    producto.resenas.add(resena);
    notifyListeners();
  }
}