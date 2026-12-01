import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/producto.dart';
import '../models/resena.dart';

// Servicio que guarda y lee las reseñas en el teléfono
class AlmacenamientoService {
  static const String _clave = 'resenas_por_producto';

  // Regresa las reseñas guardadas, agrupadas por id de producto
  static Future<Map<int, List<Resena>>> cargarResenas() async {
    final prefs = await SharedPreferences.getInstance();
    final texto = prefs.getString(_clave);
    if (texto == null) return {};

    final Map<String, dynamic> datos = jsonDecode(texto);
    final resultado = <int, List<Resena>>{};

    datos.forEach((id, lista) {
      resultado[int.parse(id)] = (lista as List<dynamic>)
          .map((json) => Resena.fromJson(json as Map<String, dynamic>))
          .toList();
    });

    return resultado;
  }

  // Guarda las reseñas de todos los productos
  static Future<void> guardarResenas(List<Producto> productos) async {
    final prefs = await SharedPreferences.getInstance();
    final datos = <String, dynamic>{};

    for (final producto in productos) {
      if (producto.resenas.isNotEmpty) {
        datos[producto.id.toString()] =
            producto.resenas.map((r) => r.toJson()).toList();
      }
    }

    await prefs.setString(_clave, jsonEncode(datos));
  }
}