import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../models/resena.dart';
import '../providers/productos_provider.dart';
import '../widgets/imagen_producto.dart';

class DetalleProductoScreen extends StatefulWidget {
  const DetalleProductoScreen({super.key});

  @override
  State<DetalleProductoScreen> createState() => _DetalleProductoScreenState();
}

class _DetalleProductoScreenState extends State<DetalleProductoScreen> {
  // Dibuja 5 estrellas (llena, media o vacía) según la calificación
  Widget _estrellas(double calificacion, {double size = 18}) {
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

  void _mostrarDialogoResena(Producto producto) {
    final provider = context.read<ProductosProvider>();
    final formKey = GlobalKey<FormState>();
    final usuarioCtrl = TextEditingController();
    final textoCtrl = TextEditingController();
    int estrellasElegidas = 5;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Agregar reseña'),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      TextFormField(
                        controller: usuarioCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Tu nombre',
                          border: OutlineInputBorder(),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().isEmpty) {
                            return 'Escribe tu nombre';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(5, (i) {
                          return IconButton(
                            icon: Icon(
                              i < estrellasElegidas
                                  ? Icons.star
                                  : Icons.star_border,
                              color: Colors.amber,
                            ),
                            onPressed: () {
                              setDialogState(() {
                                estrellasElegidas = i + 1;
                              });
                            },
                          );
                        }),
                      ),
                      TextFormField(
                        controller: textoCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Tu reseña',
                          border: OutlineInputBorder(),
                        ),
                        validator: (valor) {
                          if (valor == null || valor.trim().length < 10) {
                            return 'Escribe al menos 10 caracteres';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () {
                    if (formKey.currentState!.validate()) {
                      provider.agregarResena(
                        producto,
                        Resena(
                          usuario: usuarioCtrl.text.trim(),
                          texto: textoCtrl.text.trim(),
                          estrellas: estrellasElegidas,
                        ),
                      );
                      Navigator.pop(dialogContext);
                    }
                  },
                  child: const Text('Guardar'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Escucha el Provider para redibujar cuando cambian las reseñas
    context.watch<ProductosProvider>();

    // Datos recibidos desde la pantalla de inicio
    final producto = ModalRoute.of(context)!.settings.arguments as Producto;

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          'reseñasFC',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              producto.titulo,
              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: 10),
            ImagenProducto(path: producto.imagenPath, height: 140),
            const SizedBox(height: 10),
            Text(
              producto.informacion,
              style: TextStyle(
                fontSize: 13,
                height: 1.5,
                color: Colors.grey.shade700,
              ),
            ),
            const Divider(height: 28),
            Row(
              children: [
                const Text(
                  'Reseñas',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                ),
                const SizedBox(width: 8),
                _estrellas(producto.calificacion),
                const SizedBox(width: 6),
                Text(
                  producto.calificacion.toStringAsFixed(1),
                  style: TextStyle(fontSize: 12, color: Colors.grey.shade700),
                ),
              ],
            ),
            const SizedBox(height: 8),
            if (producto.resenas.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(
                  'Aún no hay reseñas. ¡Sé el primero!',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              )
            else
              ...producto.resenas.map(
                (r) => Container(
                  width: double.infinity,
                  margin: const EdgeInsets.only(bottom: 8),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade400),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            r.usuario,
                            style: const TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          _estrellas(r.estrellas.toDouble(), size: 14),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        r.texto,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.grey.shade700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 6),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => _mostrarDialogoResena(producto),
                icon: const Icon(Icons.add),
                label: const Text('Agregar reseña'),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 1,
        onTap: (indice) {
          if (indice == 0) {
            Navigator.pop(context);
          } else if (indice == 2) {
            Navigator.pushNamed(context, '/agregar');
          }
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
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