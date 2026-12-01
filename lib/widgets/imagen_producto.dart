import 'package:flutter/material.dart';

// Muestra la imagen del producto desde la URL de la API
class ImagenProducto extends StatelessWidget {
  final String url;
  final double height;

  const ImagenProducto({super.key, required this.url, this.height = 130});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: Container(
        height: height,
        width: double.infinity,
        color: Colors.white,
        padding: const EdgeInsets.all(8),
        alignment: Alignment.center,
        child: Image.network(
          url,
          fit: BoxFit.contain,
          loadingBuilder: (context, child, progress) {
            if (progress == null) return child;
            return const Center(
              child: CircularProgressIndicator(strokeWidth: 2),
            );
          },
          errorBuilder: (context, error, stack) {
            return const Icon(Icons.broken_image, size: 36, color: Colors.grey);
          },
        ),
      ),
    );
  }
}