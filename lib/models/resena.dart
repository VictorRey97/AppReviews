class Resena {
  final String usuario;
  final String texto;
  final int estrellas;
  final String? fotoPath; // foto tomada con la cámara (opcional)

  const Resena({
    required this.usuario,
    required this.texto,
    required this.estrellas,
    this.fotoPath,
  });
}