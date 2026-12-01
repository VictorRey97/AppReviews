import 'package:geolocator/geolocator.dart';

// Servicio que se encarga del GPS
class UbicacionService {
  // Revisa que el GPS esté activo y que haya permiso.
  // Regresa null si todo está bien, o un mensaje con el problema.
  static Future<String?> verificarPermisos() async {
    final servicioActivo = await Geolocator.isLocationServiceEnabled();
    if (!servicioActivo) {
      return 'Activa el GPS del teléfono para publicar con ubicación.';
    }

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
    }
    if (permiso == LocationPermission.denied) {
      return 'Permiso de ubicación denegado.';
    }
    if (permiso == LocationPermission.deniedForever) {
      return 'El permiso de ubicación está bloqueado. Habilítalo en los ajustes del teléfono.';
    }
    return null;
  }

  // Primera lectura rápida
  static Future<Position> posicionActual() {
    return Geolocator.getCurrentPosition(
      locationSettings: const LocationSettings(accuracy: LocationAccuracy.high),
    );
  }

  // Flujo de ubicaciones en tiempo real
  static Stream<Position> posicionEnVivo() {
    return Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 5, // metros mínimos para emitir una nueva posición
      ),
    );
  }
}