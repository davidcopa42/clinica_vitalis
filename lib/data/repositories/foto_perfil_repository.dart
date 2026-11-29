import '../../domain/models/origen_foto.dart';

/// Error al cambiar la foto de perfil, con un mensaje listo para mostrar.
class FotoPerfilException implements Exception {
  const FotoPerfilException(this.mensaje);

  final String mensaje;

  @override
  String toString() => mensaje;
}

/// Contrato para la foto de perfil que el paciente saca o elige.
abstract class FotoPerfilRepository {
  /// Ruta de la foto elegida por el paciente [uid], o null si no eligió
  /// ninguna o el archivo ya no existe.
  Future<String?> obtenerFoto(String uid);

  /// Abre la cámara o la galería según [origen] y guarda la foto elegida.
  ///
  /// Devuelve la ruta de la foto nueva, o null si el paciente canceló.
  /// Lanza [FotoPerfilException] si no se pudo abrir o guardar.
  Future<String?> cambiarFoto(String uid, OrigenFoto origen);

  /// Emite la ruta nueva cada vez que cambia la foto, para que todas las
  /// pantallas muestren la misma.
  Stream<String> get fotosCambiadas;
}
