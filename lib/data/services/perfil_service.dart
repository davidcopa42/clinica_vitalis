import 'package:cloud_firestore/cloud_firestore.dart';

/// Acceso directo a la colección de perfiles de Firestore.
///
/// Devuelve datos crudos y no guarda estado entre llamadas. Los errores de
/// Firestore llegan sin traducir: los traduce [PerfilRepositorioFirestore].
class PerfilService {
  static const _coleccionPerfiles = 'perfiles';

  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Datos del documento [uid], o null si no existe.
  Future<Map<String, dynamic>?> obtenerPerfil(String uid) async {
    final documento =
        await _firestore.collection(_coleccionPerfiles).doc(uid).get();
    return documento.data();
  }

  /// Guarda [datosPerfil] en el documento [uid], combinando con lo que ya
  /// había.
  Future<void> guardarPerfil(
    String uid,
    Map<String, dynamic> datosPerfil,
  ) async {
    await _firestore
        .collection(_coleccionPerfiles)
        .doc(uid)
        .set(datosPerfil, SetOptions(merge: true));
  }
}
