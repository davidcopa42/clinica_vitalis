import '../../domain/models/paciente.dart';
import '../services/perfil_service.dart';
import 'perfil_repository.dart';

/// Implementación de [PerfilRepository] que guarda el perfil en Firestore
/// mediante [PerfilService].
class PerfilRepositorioFirestore implements PerfilRepository {
  final PerfilService _perfilService;

  PerfilRepositorioFirestore({required PerfilService perfilService})
      : _perfilService = perfilService;

  @override
  Future<bool> existePerfil(String uid) async {
    final datos = await _perfilService.obtenerPerfil(uid);
    return datos != null && datos.isNotEmpty;
  }

  @override
  Future<Paciente?> obtenerPerfil(String uid) async {
    final mapa = await _perfilService.obtenerPerfil(uid);
    if (mapa == null) return null;
    final datosConUid = Map<String, Object?>.from(mapa);
    final uidGuardado = datosConUid['uid'] as String?;
    if (uidGuardado == null || uidGuardado.isEmpty) {
      datosConUid['uid'] = uid;
    }
    return Paciente.fromMap(datosConUid);
  }

  @override
  Future<void> guardarPerfil(
      String uid, Map<String, dynamic> datosPerfil) async {
    await _perfilService.guardarPerfil(uid, datosPerfil);
  }
}
