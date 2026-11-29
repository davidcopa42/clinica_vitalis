import 'dart:async';

import 'package:flutter/services.dart';

import '../../domain/models/origen_foto.dart';
import '../services/foto_perfil_service.dart';
import 'foto_perfil_repository.dart';

/// Implementación de [FotoPerfilRepository] que guarda la foto en el
/// teléfono, con [FotoPerfilService].
///
/// La foto no se sube a la nube: queda en la carpeta de la app y su ruta en
/// `shared_preferences`, una por paciente.
class FotoPerfilRepositorioLocal implements FotoPerfilRepository {
  FotoPerfilRepositorioLocal({required FotoPerfilService fotoPerfilService})
      : _servicio = fotoPerfilService;

  final FotoPerfilService _servicio;
  final StreamController<String> _fotosCambiadas =
      StreamController<String>.broadcast();

  /// Códigos de error de `image_picker` cuando falta un permiso.
  static const _codigosSinPermiso = {
    'camera_access_denied',
    'photo_access_denied',
  };

  static const _mensajeSinPermiso =
      'La app no tiene permiso para usar la cámara o las fotos. '
      'Podés habilitarlo en los ajustes del teléfono.';
  static const _mensajeSinCamara = 'Este dispositivo no tiene cámara.';
  static const _mensajeNoSeAbrio =
      'No se pudo abrir la cámara ni la galería. Intentá de nuevo.';
  static const _mensajeNoSeGuardo =
      'No se pudo guardar la foto. Intentá de nuevo.';

  @override
  Stream<String> get fotosCambiadas => _fotosCambiadas.stream;

  @override
  Future<String?> obtenerFoto(String uid) async {
    final ruta = await _servicio.leerRuta(_clave(uid));
    if (ruta == null || !await _servicio.existeArchivo(ruta)) return null;
    return ruta;
  }

  @override
  Future<String?> cambiarFoto(String uid, OrigenFoto origen) async {
    final rutaTemporal = await _abrirSelector(origen);
    if (rutaTemporal == null) return null;

    final String rutaNueva;
    final String? rutaAnterior;
    try {
      rutaAnterior = await _servicio.leerRuta(_clave(uid));
      // Un nombre distinto en cada cambio: si se reusara el mismo, Flutter
      // seguiría mostrando la imagen vieja que tiene en memoria.
      final nombre = 'foto_${uid}_${DateTime.now().millisecondsSinceEpoch}.jpg';
      rutaNueva = await _servicio.copiarALaApp(rutaTemporal, nombre);
      await _servicio.guardarRuta(_clave(uid), rutaNueva);
    } catch (_) {
      throw const FotoPerfilException(_mensajeNoSeGuardo);
    }

    await _borrarFotoAnterior(rutaAnterior, rutaNueva);
    _fotosCambiadas.add(rutaNueva);
    return rutaNueva;
  }

  Future<String?> _abrirSelector(OrigenFoto origen) async {
    try {
      return switch (origen) {
        OrigenFoto.camara => await _servicio.tomarFoto(),
        OrigenFoto.galeria => await _servicio.elegirDeGaleria(),
      };
    } on PlatformException catch (error) {
      throw FotoPerfilException(_traducirError(error.code));
    } catch (_) {
      throw const FotoPerfilException(_mensajeNoSeAbrio);
    }
  }

  String _traducirError(String codigo) {
    if (_codigosSinPermiso.contains(codigo)) return _mensajeSinPermiso;
    if (codigo == 'no_available_camera') return _mensajeSinCamara;
    return _mensajeNoSeAbrio;
  }

  /// Borra la foto anterior para no acumular archivos. Si falla, no importa:
  /// la foto nueva ya quedó guardada.
  Future<void> _borrarFotoAnterior(
      String? rutaAnterior, String rutaNueva) async {
    if (rutaAnterior == null || rutaAnterior == rutaNueva) return;
    try {
      await _servicio.borrarArchivo(rutaAnterior);
    } catch (_) {
      // El archivo viejo queda en la carpeta de la app.
    }
  }

  String _clave(String uid) => 'foto_perfil_$uid';
}
