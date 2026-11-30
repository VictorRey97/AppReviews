import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../providers/productos_provider.dart';
import '../widgets/imagen_producto.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  // Estado local: pestaña seleccionada en la barra inferior
  int _indiceActual = 0;

  void _cambiarPestana(int indice) {
    if (indice == 2) {
      Navigator.pushNamed(context, '/agregar');
      return;
    }
    setState(() {
      _indiceActual = indice;
    });
  }

  @override
  Widget build(BuildContext context) {
    // Estado global: la lista de productos vive en el Provider
    final productos = context.watch<ProductosProvider>().productos;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'reseñasFC',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
      ),
      body: productos.isEmpty
          ? const Center(child: Text('Aún no hay productos. ¡Agrega el primero!'))
          : ListView.builder(
              padding: const EdgeInsets.all(14),
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final producto = productos[index];
                return _TarjetaProducto(
                  producto: producto,
                  onTap: () {
                    Navigator.pushNamed(
                      context,
                      '/detalle',
                      arguments: producto,
                    );
                  },
                );
              },
            ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _indiceActual,
        onTap: _cambiarPestana,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            activeIcon: Icon(Icons.home),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.list_alt),
            label: 'Producto',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.add),
            label: 'Agregar',
          ),
        ],
      ),
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  final Producto producto;
  final VoidCallback onTap;

  const _TarjetaProducto({required this.producto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ImagenProducto(path: producto.imagenPath),
            const SizedBox(height: 8),
            Text(
              producto.titulo,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              producto.informacion,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  '${producto.calificacion.toStringAsFixed(1)} · ${producto.numResenas} reseñas',
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}