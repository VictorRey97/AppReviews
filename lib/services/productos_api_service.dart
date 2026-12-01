import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/producto.dart';

// Servicio que se encarga de hablar con FakeStore API
class ProductosApiService {
  static const String _url = 'https://fakestoreapi.com/products?limit=10';

  static Future<List<Producto>> obtenerProductos() async {
    final respuesta =
        await http.get(Uri.parse(_url)).timeout(const Duration(seconds: 15));

    if (respuesta.statusCode != 200) {
      throw Exception('Error del servidor (${respuesta.statusCode})');
    }

    final List<dynamic> datos = jsonDecode(respuesta.body);
    return datos
        .map((json) => Producto.fromJson(json as Map<String, dynamic>))
        .toList();
  }
}