class Resena {
  final String usuario;
  final String texto;
  final int estrellas;
  final String? fotoPath; // foto tomada con la cámara (opcional)
  final double? latitud; // ubicación donde se publicó (opcional)
  final double? longitud;

  const Resena({
    required this.usuario,
    required this.texto,
    required this.estrellas,
    this.fotoPath,
    this.latitud,
    this.longitud,
  });

  // Convierte la reseña a un mapa para guardarla como JSON
  Map<String, dynamic> toJson() {
    return {
      'usuario': usuario,
      'texto': texto,
      'estrellas': estrellas,
      'fotoPath': fotoPath,
      'latitud': latitud,
      'longitud': longitud,
    };
  }

  // Reconstruye la reseña a partir del JSON guardado
  factory Resena.fromJson(Map<String, dynamic> json) {
    return Resena(
      usuario: json['usuario'] as String,
      texto: json['texto'] as String,
      estrellas: json['estrellas'] as int,
      fotoPath: json['fotoPath'] as String?,
      latitud: (json['latitud'] as num?)?.toDouble(),
      longitud: (json['longitud'] as num?)?.toDouble(),
    );
  }
}