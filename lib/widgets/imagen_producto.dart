import 'dart:io';
import 'package:flutter/material.dart';

// Muestra la foto del producto o un ícono si todavía no tiene imagen
class ImagenProducto extends StatelessWidget {
  final String? path;
  final double height;

  const ImagenProducto({super.key, this.path, this.height = 110});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: height,
        width: double.infinity,
        color: Colors.grey.shade200,
        alignment: Alignment.center,
        child: path == null
            ? const Icon(Icons.photo, size: 36, color: Colors.grey)
            : Image.file(
                File(path!),
                width: double.infinity,
                height: height,
                fit: BoxFit.cover,
              ),
      ),
    );
  }
}