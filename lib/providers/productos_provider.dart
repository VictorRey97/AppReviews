import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/resena.dart';
import '../services/almacenamiento_service.dart';
import '../services/productos_api_service.dart';

class ProductosProvider extends ChangeNotifier {
  List<Producto> _productos = [];
  bool _cargando = false;
  String? _error;

  List<Producto> get productos => List.unmodifiable(_productos);
  bool get cargando => _cargando;
  String? get error => _error;

  Future<void> cargarProductos() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final productos = await ProductosApiService.obtenerProductos();

      // Devuelve a cada producto las reseñas guardadas en el teléfono
      try {
        final guardadas = await AlmacenamientoService.cargarResenas();
        for (final producto in productos) {
          producto.resenas.addAll(guardadas[producto.id] ?? []);
        }
      } catch (_) {
        // Si los datos guardados están dañados, se continúa sin ellos
      }

      _productos = productos;
    } catch (e) {
      _error = 'No se pudieron cargar los productos. Revisa tu conexión.';
    }

    _cargando = false;
    notifyListeners();
  }

  Future<void> agregarResena(Producto producto, Resena resena) async {
    producto.resenas.add(resena);
    notifyListeners();

    // Persistencia: se guardan todas las reseñas en el teléfono
    try {
      await AlmacenamientoService.guardarResenas(_productos);
    } catch (_) {
      // Si falla el guardado, la reseña sigue visible mientras la app esté abierta
    }
  }
}