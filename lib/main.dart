import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/productos_provider.dart';
import 'screens/home_screen.dart';
import 'screens/detalle_producto_screen.dart';
import 'screens/agregar_producto_screen.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ProductosProvider(),
      child: const ResenasFCApp(),
    ),
  );
}

class ResenasFCApp extends StatelessWidget {
  const ResenasFCApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'reseñasFC',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.blue,
        useMaterial3: true,
      ),
      initialRoute: '/',
      routes: {
        '/': (context) => const HomeScreen(),
        '/detalle': (context) => const DetalleProductoScreen(),
        '/agregar': (context) => const AgregarProductoScreen(),
      },
    );
  }
}