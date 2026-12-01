import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import '../models/producto.dart';
import '../models/resena.dart';

class ProductosProvider extends ChangeNotifier {
  List<Producto> _productos = [];
  bool _cargando = false;
  String? _error;

  List<Producto> get productos => List.unmodifiable(_productos);
  bool get cargando => _cargando;
  String? get error => _error;

  // Consumo de la API REST
  Future<void> cargarProductos() async {
    _cargando = true;
    _error = null;
    notifyListeners();

    try {
      final respuesta = await http
          .get(Uri.parse('https://fakestoreapi.com/products?limit=10'))
          .timeout(const Duration(seconds: 15));

      if (respuesta.statusCode == 200) {
        final List<dynamic> datos = jsonDecode(respuesta.body);
        _productos = datos
            .map((json) => Producto.fromJson(json as Map<String, dynamic>))
            .toList();
      } else {
        _error = 'Error del servidor (${respuesta.statusCode})';
      }
    } catch (e) {
      _error = 'No se pudieron cargar los productos. Revisa tu conexión.';
    }

    _cargando = false;
    notifyListeners();
  }

  void agregarResena(Producto producto, Resena resena) {
    producto.resenas.add(resena);
    notifyListeners();
  }
}