import 'dart:async';

import 'package:clinica_vitalis/data/repositories/foto_perfil_repository.dart';
import 'package:clinica_vitalis/domain/models/origen_foto.dart';

/// Repositorio de foto de perfil falso, controlado desde el test.
class FakeFotoPerfilRepository implements FotoPerfilRepository {
  FakeFotoPerfilRepository({this.fotoGuardada});

  /// Foto que devuelve [obtenerFoto].
  String? fotoGuardada;

  /// Ruta que devuelve [cambiarFoto]; null simula que el paciente canceló.
  String? fotoAlCambiar = '/fotos/nueva.jpg';

  /// Si no es null, [cambiarFoto] lanza este error.
  Object? errorAlCambiar;

  /// Orígenes pedidos a [cambiarFoto], en orden.
  final List<OrigenFoto> origenesPedidos = [];

  final StreamController<String> controladorFotos =
      StreamController<String>.broadcast();

  @override
  Stream<String> get fotosCambiadas => controladorFotos.stream;

  @override
  Future<String?> obtenerFoto(String uid) async => fotoGuardada;

  @override
  Future<String?> cambiarFoto(String uid, OrigenFoto origen) async {
    origenesPedidos.add(origen);
    final error = errorAlCambiar;
    if (error != null) throw error;
    final ruta = fotoAlCambiar;
    if (ruta != null) {
      fotoGuardada = ruta;
      controladorFotos.add(ruta);
    }
    return ruta;
  }
}
