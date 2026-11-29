import 'package:clinica_vitalis/data/repositories/foto_perfil_repositorio_local.dart';
import 'package:clinica_vitalis/data/repositories/foto_perfil_repository.dart';
import 'package:clinica_vitalis/data/services/foto_perfil_service.dart';
import 'package:clinica_vitalis/domain/models/origen_foto.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

/// Service falso: simula la cámara, la galería, los archivos y las
/// preferencias en memoria.
class FakeFotoPerfilService implements FotoPerfilService {
  /// Ruta temporal que devuelven la cámara y la galería; null = canceló.
  String? rutaElegida = '/tmp/elegida.jpg';

  /// Si no es null, abrir la cámara o la galería lanza este error.
  Object? errorAlElegir;

  /// Si no es null, copiar la foto lanza este error.
  Object? errorAlCopiar;

  final Map<String, String> rutasGuardadas = {};
  final Set<String> archivos = {};
  final List<String> archivosBorrados = [];
  final List<String> llamadas = [];

  Future<String?> _elegir(String llamada) async {
    llamadas.add(llamada);
    final error = errorAlElegir;
    if (error != null) throw error;
    return rutaElegida;
  }

  @override
  Future<String?> tomarFoto() => _elegir('camara');

  @override
  Future<String?> elegirDeGaleria() => _elegir('galeria');

  @override
  Future<String> copiarALaApp(String rutaOrigen, String nombreArchivo) async {
    final error = errorAlCopiar;
    if (error != null) throw error;
    final copia = '/app/fotos_perfil/$nombreArchivo';
    archivos.add(copia);
    return copia;
  }

  @override
  Future<bool> existeArchivo(String ruta) async => archivos.contains(ruta);

  @override
  Future<void> borrarArchivo(String ruta) async {
    archivos.remove(ruta);
    archivosBorrados.add(ruta);
  }

  @override
  Future<String?> leerRuta(String clave) async => rutasGuardadas[clave];

  @override
  Future<void> guardarRuta(String clave, String ruta) async {
    rutasGuardadas[clave] = ruta;
  }
}

void main() {
  late FakeFotoPerfilService servicio;
  late FotoPerfilRepositorioLocal repositorio;

  setUp(() {
    servicio = FakeFotoPerfilService();
    repositorio = FotoPerfilRepositorioLocal(fotoPerfilService: servicio);
  });

  group('obtenerFoto', () {
    test('sin foto guardada devuelve null', () async {
      expect(await repositorio.obtenerFoto('uid-1'), isNull);
    });

    test('si el archivo ya no existe devuelve null', () async {
      servicio.rutasGuardadas['foto_perfil_uid-1'] = '/app/borrada.jpg';

      expect(await repositorio.obtenerFoto('uid-1'), isNull);
    });
  });

  group('cambiarFoto', () {
    test('con la camara copia la foto, la recuerda y la avisa', () async {
      final avisadas = <String>[];
      repositorio.fotosCambiadas.listen(avisadas.add);

      final ruta = await repositorio.cambiarFoto('uid-1', OrigenFoto.camara);
      await pumpEventQueue();

      expect(servicio.llamadas, ['camara']);
      expect(ruta, startsWith('/app/fotos_perfil/foto_uid-1_'));
      expect(await repositorio.obtenerFoto('uid-1'), ruta);
      expect(avisadas, [ruta]);
    });

    test('con la galeria usa la galeria', () async {
      await repositorio.cambiarFoto('uid-1', OrigenFoto.galeria);

      expect(servicio.llamadas, ['galeria']);
    });

    test('si el paciente cancela no guarda ni avisa nada', () async {
      servicio.rutaElegida = null;
      final avisadas = <String>[];
      repositorio.fotosCambiadas.listen(avisadas.add);

      final ruta = await repositorio.cambiarFoto('uid-1', OrigenFoto.camara);
      await pumpEventQueue();

      expect(ruta, isNull);
      expect(servicio.rutasGuardadas, isEmpty);
      expect(avisadas, isEmpty);
    });

    test('borra la foto anterior para no acumular archivos', () async {
      final primera = await repositorio.cambiarFoto('uid-1', OrigenFoto.camara);
      // Espera un milisegundo para que el nombre de la segunda sea distinto.
      await Future<void>.delayed(const Duration(milliseconds: 2));

      final segunda = await repositorio.cambiarFoto('uid-1', OrigenFoto.camara);

      expect(segunda, isNot(primera));
      expect(servicio.archivosBorrados, [primera]);
      expect(await repositorio.obtenerFoto('uid-1'), segunda);
    });

    test('sin permiso lanza un mensaje que explica como habilitarlo', () async {
      servicio.errorAlElegir = PlatformException(code: 'camera_access_denied');

      expect(
        () => repositorio.cambiarFoto('uid-1', OrigenFoto.camara),
        throwsA(
          isA<FotoPerfilException>().having(
            (error) => error.mensaje,
            'mensaje',
            contains('ajustes del teléfono'),
          ),
        ),
      );
    });

    test('sin camara en el dispositivo lo dice', () async {
      servicio.errorAlElegir = PlatformException(code: 'no_available_camera');

      expect(
        () => repositorio.cambiarFoto('uid-1', OrigenFoto.camara),
        throwsA(
          isA<FotoPerfilException>().having(
            (error) => error.mensaje,
            'mensaje',
            'Este dispositivo no tiene cámara.',
          ),
        ),
      );
    });

    test('si falla copiar la foto lanza un mensaje y no la recuerda', () async {
      servicio.errorAlCopiar = Exception('disco lleno');

      await expectLater(
        () => repositorio.cambiarFoto('uid-1', OrigenFoto.camara),
        throwsA(isA<FotoPerfilException>()),
      );
      expect(servicio.rutasGuardadas, isEmpty);
    });
  });
}
