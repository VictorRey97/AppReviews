import 'dart:async';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:geolocator/geolocator.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../models/producto.dart';
import '../models/resena.dart';
import '../providers/productos_provider.dart';
import '../services/ubicacion_service.dart';

class AgregarResenaScreen extends StatefulWidget {
  const AgregarResenaScreen({super.key});

  @override
  State<AgregarResenaScreen> createState() => _AgregarResenaScreenState();
}

class _AgregarResenaScreenState extends State<AgregarResenaScreen> {
  final _formKey = GlobalKey<FormState>();
  final _usuarioCtrl = TextEditingController();
  final _textoCtrl = TextEditingController();
  final _picker = ImagePicker();

  // Estado local del formulario
  Producto? _productoElegido;
  int _estrellas = 5;
  XFile? _foto;
  bool _inicializado = false;

  // Estado de la ubicación en tiempo real
  StreamSubscription<Position>? _suscripcion;
  Position? _posicion;
  String? _errorUbicacion;

  @override
  void initState() {
    super.initState();
    _iniciarUbicacion();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Si venimos desde el detalle, el producto llega como argumento
    if (!_inicializado) {
      final args = ModalRoute.of(context)?.settings.arguments;
      if (args is Producto) {
        _productoElegido = args;
      }
      _inicializado = true;
    }
  }

  @override
  void dispose() {
    _suscripcion?.cancel();
    _usuarioCtrl.dispose();
    _textoCtrl.dispose();
    super.dispose();
  }

  Future<void> _iniciarUbicacion() async {
    final error = await UbicacionService.verificarPermisos();
    if (!mounted) return;
    if (error != null) {
      setState(() {
        _errorUbicacion = error;
      });
      return;
    }

    setState(() {
      _errorUbicacion = null;
    });

    // Primera lectura rápida para no esperar a que se mueva el teléfono
    try {
      final inicial = await UbicacionService.posicionActual();
      if (mounted) {
        setState(() {
          _posicion = inicial;
        });
      }
    } catch (_) {
      // Si falla, el flujo en vivo lo intentará de nuevo
    }

    await _suscripcion?.cancel();
    _suscripcion = UbicacionService.posicionEnVivo().listen(
      (pos) {
        if (mounted) {
          setState(() {
            _posicion = pos;
          });
        }
      },
      onError: (_) {
        if (mounted) {
          setState(() {
            _errorUbicacion = 'No se pudo obtener la ubicación.';
          });
        }
      },
    );
  }

  Future<void> _tomarFoto() async {
    try {
      final foto = await _picker.pickImage(
        source: ImageSource.camera,
        imageQuality: 80,
      );
      if (foto != null) {
        setState(() {
          _foto = foto;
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
      context.read<ProductosProvider>().agregarResena(
            _productoElegido!,
            Resena(
              usuario: _usuarioCtrl.text.trim(),
              texto: _textoCtrl.text.trim(),
              estrellas: _estrellas,
              fotoPath: _foto?.path,
              latitud: _posicion?.latitude,
              longitud: _posicion?.longitude,
            ),
          );
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reseña publicada')),
      );
      Navigator.pop(context);
    }
  }

  Widget _tarjetaUbicacion() {
    String texto;
    if (_errorUbicacion != null) {
      texto = _errorUbicacion!;
    } else if (_posicion == null) {
      texto = 'Obteniendo ubicación…';
    } else {
      texto = 'Lat: ${_posicion!.latitude.toStringAsFixed(5)}\n'
          'Lng: ${_posicion!.longitude.toStringAsFixed(5)}';
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade500),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        children: [
          Icon(
            _errorUbicacion != null ? Icons.location_off : Icons.location_on,
            color: _errorUbicacion != null
                ? Colors.red
                : Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              texto,
              style: TextStyle(fontSize: 12, color: Colors.grey.shade800),
            ),
          ),
          if (_errorUbicacion != null)
            TextButton(
              onPressed: _iniciarUbicacion,
              child: const Text('Reintentar'),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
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
          ? const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Todavía no hay productos cargados. Regresa al inicio y espera a que carguen.',
                  textAlign: TextAlign.center,
                ),
              ),
            )
          : SingleChildScrollView(
              padding: const EdgeInsets.all(14),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Agregar reseña',
                      style:
                          TextStyle(fontSize: 18, fontWeight: FontWeight.w500),
                    ),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<Producto>(
                      value: _productoElegido,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Producto',
                        border: OutlineInputBorder(),
                      ),
                      items: productos
                          .map(
                            (p) => DropdownMenuItem<Producto>(
                              value: p,
                              child: Text(
                                p.titulo,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          )
                          .toList(),
                      onChanged: (p) {
                        setState(() {
                          _productoElegido = p;
                        });
                      },
                      validator: (p) => p == null ? 'Elige un producto' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _usuarioCtrl,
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
                    const SizedBox(height: 14),
                    const Text('Calificación', style: TextStyle(fontSize: 12)),
                    Row(
                      children: List.generate(5, (i) {
                        return IconButton(
                          icon: Icon(
                            i < _estrellas ? Icons.star : Icons.star_border,
                            color: Colors.amber,
                            size: 30,
                          ),
                          onPressed: () {
                            setState(() {
                              _estrellas = i + 1;
                            });
                          },
                        );
                      }),
                    ),
                    const SizedBox(height: 6),
                    TextFormField(
                      controller: _textoCtrl,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Tu reseña',
                        hintText: 'Cuéntanos qué te pareció…',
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
                    const Text('Foto (opcional)',
                        style: TextStyle(fontSize: 12)),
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
                        child: _foto == null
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
                                    'Tomar foto',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey.shade700,
                                    ),
                                  ),
                                ],
                              )
                            : Image.file(
                                File(_foto!.path),
                                width: double.infinity,
                                height: 140,
                                fit: BoxFit.cover,
                              ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    const Text('Ubicación', style: TextStyle(fontSize: 12)),
                    const SizedBox(height: 4),
                    _tarjetaUbicacion(),
                    const SizedBox(height: 18),
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: _guardar,
                        child: const Text('Publicar reseña'),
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