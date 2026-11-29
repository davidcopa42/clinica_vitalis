import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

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
  Future<String> copiarALaApp(String rutaOrigen, String nombreArchivo) async {
    final documentos = await getApplicationDocumentsDirectory();
    final carpeta = Directory('${documentos.path}/$_carpetaFotos');
    await carpeta.create(recursive: true);
    final copia = await File(rutaOrigen).copy('${carpeta.path}/$nombreArchivo');
    return copia.path;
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
