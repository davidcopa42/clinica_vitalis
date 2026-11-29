import 'package:firebase_core/firebase_core.dart';

import '../../domain/models/paciente.dart';
import '../services/perfil_service.dart';
import 'perfil_repository.dart';

/// Implementación de [PerfilRepository] que guarda el perfil en Firestore
/// mediante [PerfilService].
class PerfilRepositorioFirestore implements PerfilRepository {
  final PerfilService _perfilService;

  PerfilRepositorioFirestore({required PerfilService perfilService})
      : _perfilService = perfilService;

  /// Códigos de Firestore cuando no hay conexión o tarda demasiado.
  static const _codigosSinConexion = {'unavailable', 'deadline-exceeded'};

  /// Códigos de Firestore cuando las reglas de seguridad no lo permiten.
  static const _codigosSinPermiso = {'permission-denied', 'unauthenticated'};

  static const _mensajeSinConexion =
      'Sin conexión. Revisá internet e intentá de nuevo.';
  static const _mensajeSinPermiso =
      'No tenés permiso para ver o guardar este perfil.';
  static const _mensajeGenerico =
      'No se pudo acceder al perfil. Intentá de nuevo.';

  @override
  Future<bool> existePerfil(String uid) => _traducirErrores(() async {
        final datos = await _perfilService.obtenerPerfil(uid);
        return datos != null && datos.isNotEmpty;
      });

  @override
  Future<Paciente?> obtenerPerfil(String uid) => _traducirErrores(() async {
        final mapa = await _perfilService.obtenerPerfil(uid);
        if (mapa == null) return null;
        final datosConUid = Map<String, Object?>.from(mapa);
        final uidGuardado = datosConUid['uid'] as String?;
        if (uidGuardado == null || uidGuardado.isEmpty) {
          datosConUid['uid'] = uid;
        }
        return Paciente.fromMap(datosConUid);
      });

  @override
  Future<void> guardarPerfil(String uid, Paciente paciente) => _traducirErrores(
        () => _perfilService.guardarPerfil(uid, paciente.toMap()),
      );

  /// Ejecuta [operacion] y convierte cualquier error en [PerfilException].
  Future<T> _traducirErrores<T>(Future<T> Function() operacion) async {
    try {
      return await operacion();
    } on FirebaseException catch (error) {
      throw PerfilException(_mensajePara(error.code));
    } catch (_) {
      throw const PerfilException(_mensajeGenerico);
    }
  }

  String _mensajePara(String codigo) {
    if (_codigosSinConexion.contains(codigo)) return _mensajeSinConexion;
    if (_codigosSinPermiso.contains(codigo)) return _mensajeSinPermiso;
    return _mensajeGenerico;
  }
}
