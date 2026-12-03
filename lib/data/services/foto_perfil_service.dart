import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Crea [datos.carpetaDestino] si no existe, copia ahí la foto de
/// [datos.rutaOrigen] con el nombre [datos.nombreArchivo] y devuelve la ruta
/// de la copia.
///
/// Es una función de nivel superior porque `compute()` la ejecuta en otro
/// isolate y solo acepta funciones de ese tipo. Recibe un único argumento:
/// un record con las dos rutas y el nombre del archivo.
String copiarFoto(
  ({String rutaOrigen, String carpetaDestino, String nombreArchivo}) datos,
) {
  Directory(datos.carpetaDestino).createSync(recursive: true);
  return File(datos.rutaOrigen)
      .copySync('${datos.carpetaDestino}/${datos.nombreArchivo}')
      .path;
}

/// Acceso directo a la cámara, la galería, los archivos y
/// [SharedPreferences] para la foto de perfil.
///
/// Devuelve datos crudos (rutas de archivo) y no guarda estado entre
/// llamadas. Los errores de los plugins llegan sin traducir.
class FotoPerfilService {
  /// Ancho máximo de la foto guardada, en píxeles. Alcanza para un avatar y
  /// evita guardar fotos de varios megas.
  static const _anchoMaximo = 600.0;

  /// Calidad de compresión JPEG, de 0 a 100.
  static const _calidadJpeg = 85;

  static const _carpetaFotos = 'fotos_perfil';

  final ImagePicker _selector = ImagePicker();

  /// Abre la cámara. Devuelve la ruta temporal de la foto, o null si el
  /// paciente canceló.
  Future<String?> tomarFoto() => _elegir(ImageSource.camera);

  /// Abre la galería. Devuelve la ruta temporal de la foto, o null si el
  /// paciente canceló.
  Future<String?> elegirDeGaleria() => _elegir(ImageSource.gallery);

  Future<String?> _elegir(ImageSource origen) async {
    final archivo = await _selector.pickImage(
      source: origen,
      maxWidth: _anchoMaximo,
      imageQuality: _calidadJpeg,
      preferredCameraDevice: CameraDevice.front,
    );
    return archivo?.path;
  }

  /// Copia la foto a la carpeta de la app, que no se borra como la temporal,
  /// y devuelve la ruta de la copia.
  ///
  /// La carpeta se busca en el isolate principal, porque `path_provider` usa
  /// un canal de plataforma; la copia se hace en otro isolate con
  /// [copiarFoto].
  Future<String> copiarALaApp(String rutaOrigen, String nombreArchivo) async {
    final documentos = await getApplicationDocumentsDirectory();
    // En un isolate aparte para no trabar la interfaz mientras se copia
    // la foto.
    return compute(copiarFoto, (
      rutaOrigen: rutaOrigen,
      carpetaDestino: '${documentos.path}/$_carpetaFotos',
      nombreArchivo: nombreArchivo,
    ));
  }

  Future<bool> existeArchivo(String ruta) => File(ruta).exists();

  Future<void> borrarArchivo(String ruta) async {
    final archivo = File(ruta);
    if (await archivo.exists()) await archivo.delete();
  }

  Future<String?> leerRuta(String clave) async {
    final preferencias = await SharedPreferences.getInstance();
    return preferencias.getString(clave);
  }

  Future<void> guardarRuta(String clave, String ruta) async {
    final preferencias = await SharedPreferences.getInstance();
    await preferencias.setString(clave, ruta);
  }
}
