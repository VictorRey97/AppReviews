import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../providers/productos_provider.dart';

class AgregarProductoScreen extends StatefulWidget {
  const AgregarProductoScreen({super.key});

  @override
  State<AgregarProductoScreen> createState() => _AgregarProductoScreenState();
}

class _AgregarProductoScreenState extends State<AgregarProductoScreen> {
  final _formKey = GlobalKey<FormState>();
  final _tituloCtrl = TextEditingController();
  final _infoCtrl = TextEditingController();
  final _picker = ImagePicker();

  // Estado local: foto capturada con la cámara
  XFile? _imagen;

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _infoCtrl.dispose();
    super.dispose();
  }

  Future<void> _tomarFoto() async {
    try {
      final foto = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (foto != null) {
        setState(() {
          _imagen = foto;
        });
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo abrir la cámara')),
      );
    }
  }

  void _guardar() {
    if (_formKey.currentState!.validate()) {
      context.read<ProductosProvider>().agregarProducto(
            Producto(
              titulo: _tituloCtrl.text.trim(),
              informacion: _infoCtrl.text.trim(),
              imagenPath: _imagen?.path,
            ),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto guardado')),
      );
      // Regresa a la pantalla de inicio
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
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
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Agregar producto',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _tituloCtrl,
                decoration: const InputDecoration(
                  labelText: 'Título',
                  hintText: 'Nombre del producto',
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Escribe el título del producto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _infoCtrl,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Información',
                  hintText: 'Describe el producto…',
                  alignLabelWithHint: true,
                  border: OutlineInputBorder(),
                ),
                validator: (valor) {
                  if (valor == null || valor.trim().length < 10) {
                    return 'Escribe al menos 10 caracteres';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 14),
              const Text('Imagen', style: TextStyle(fontSize: 12)),
              const SizedBox(height: 4),
              InkWell(
                onTap: _tomarFoto,
                borderRadius: BorderRadius.circular(8),
                child: Container(
                  height: 140,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    border: Border.all(color: Colors.grey.shade500),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  clipBehavior: Clip.antiAlias,
                  alignment: Alignment.center,
                  child: _imagen == null
                      ? Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.add_a_photo_outlined,
                              size: 30,
                              color: Colors.grey.shade700,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Agregar imagen',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey.shade700,
                              ),
                            ),
                          ],
                        )
                      : Image.file(
                          File(_imagen!.path),
                          width: double.infinity,
                          height: 140,
                          fit: BoxFit.cover,
                        ),
                ),
              ),
              const SizedBox(height: 18),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  onPressed: _guardar,
                  child: const Text('Guardar producto'),
                ),
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: 2,
        onTap: (indice) {
          if (indice == 0) {
            Navigator.popUntil(context, (route) => route.isFirst);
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