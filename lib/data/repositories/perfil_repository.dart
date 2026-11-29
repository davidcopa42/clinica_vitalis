import '../../domain/models/paciente.dart';

/// Contrato para leer y guardar el perfil del paciente.
abstract class PerfilRepository {
  /// Si el paciente [uid] ya tiene perfil guardado. Un documento vacío
  /// cuenta como que no existe.
  Future<bool> existePerfil(String uid);

  /// Perfil del paciente como [Paciente], o null si no existe.
  Future<Paciente?> obtenerPerfil(String uid);

  /// Guarda [paciente] en el perfil [uid], combinando con lo que ya había.
  Future<void> guardarPerfil(String uid, Paciente paciente);
}
