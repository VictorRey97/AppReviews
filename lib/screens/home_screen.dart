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
  // Estado local: pestaña seleccionada y modo de visualización
  int _indiceActual = 0;
  bool _modoCuadricula = false;

  void _cambiarPestana(int indice) {
    if (indice == 2) {
      Navigator.pushNamed(context, '/agregar');
      return;
    }
    setState(() {
      _indiceActual = indice;
    });
  }

  void _abrirDetalle(Producto producto) {
    Navigator.pushNamed(context, '/detalle', arguments: producto);
  }

  Widget _construirCuerpo(ProductosProvider provider) {
    final productos = provider.productos;

    if (provider.cargando && productos.isEmpty) {
      return const Center(child: CircularProgressIndicator());
    }

    if (provider.error != null && productos.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(Icons.wifi_off, size: 40, color: Colors.grey),
              const SizedBox(height: 12),
              Text(provider.error!, textAlign: TextAlign.center),
              const SizedBox(height: 12),
              FilledButton.icon(
                onPressed: provider.cargarProductos,
                icon: const Icon(Icons.refresh),
                label: const Text('Reintentar'),
              ),
            ],
          ),
        ),
      );
    }

    // Vista en cuadrícula
    if (_modoCuadricula) {
      return GridView.builder(
        padding: const EdgeInsets.all(14),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 0.7,
        ),
        itemCount: productos.length,
        itemBuilder: (context, index) {
          final producto = productos[index];
          return _TarjetaProductoGrid(
            producto: producto,
            onTap: () => _abrirDetalle(producto),
          );
        },
      );
    }

    // Vista en lista
    return ListView.builder(
      padding: const EdgeInsets.all(14),
      itemCount: productos.length,
      itemBuilder: (context, index) {
        final producto = productos[index];
        return _TarjetaProducto(
          producto: producto,
          onTap: () => _abrirDetalle(producto),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductosProvider>();

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'reseñasFC',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
        actions: [
          IconButton(
            tooltip: _modoCuadricula ? 'Ver en lista' : 'Ver en cuadrícula',
            icon: Icon(_modoCuadricula ? Icons.view_list : Icons.grid_view),
            onPressed: () {
              setState(() {
                _modoCuadricula = !_modoCuadricula;
              });
            },
          ),
        ],
      ),
      body: _construirCuerpo(provider),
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

// Etiqueta con el precio que se dibuja encima de la imagen
class _PrecioChip extends StatelessWidget {
  final double precio;

  const _PrecioChip({required this.precio});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.primary,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '\$${precio.toStringAsFixed(2)}',
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.w500,
        ),
      ),
    );
  }
}

// Tarjeta para la vista en lista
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
            // Stack: el precio se dibuja encima de la imagen
            Stack(
              children: [
                ImagenProducto(
                  url: producto.imagenUrl,
                  heroTag: 'producto-${producto.id}',
                ),
                Positioned(
                  top: 8,
                  right: 8,
                  child: _PrecioChip(precio: producto.precio),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              producto.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 2),
            Text(
              producto.categoria,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
            ),
            const SizedBox(height: 4),
            Row(
              children: [
                const Icon(Icons.star, size: 14, color: Colors.amber),
                const SizedBox(width: 4),
                Text(
                  producto.numResenas == 0
                      ? 'Sin reseñas'
                      : '${producto.calificacion.toStringAsFixed(1)} · ${producto.numResenas} reseñas',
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

// Tarjeta compacta para la vista en cuadrícula
class _TarjetaProductoGrid extends StatelessWidget {
  final Producto producto;
  final VoidCallback onTap;

  const _TarjetaProductoGrid({required this.producto, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: Colors.grey.shade400),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                ImagenProducto(
                  url: producto.imagenUrl,
                  height: 110,
                  heroTag: 'producto-${producto.id}',
                ),
                Positioned(
                  top: 6,
                  right: 6,
                  child: _PrecioChip(precio: producto.precio),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              producto.titulo,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w500),
            ),
            const Spacer(),
            Row(
              children: [
                const Icon(Icons.star, size: 13, color: Colors.amber),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    producto.numResenas == 0
                        ? 'Sin reseñas'
                        : '${producto.calificacion.toStringAsFixed(1)} · ${producto.numResenas}',
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 11, color: Colors.grey.shade700),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}