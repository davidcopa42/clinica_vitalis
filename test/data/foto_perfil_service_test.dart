import 'dart:io';

import 'package:clinica_vitalis/data/services/foto_perfil_service.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory temporal;
  late File original;
  late String carpetaDestino;

  setUp(() {
    temporal = Directory.systemTemp.createTempSync('foto_perfil_test_');
    original = File('${temporal.path}/elegida.jpg')
      ..writeAsBytesSync([1, 2, 3, 4]);
    carpetaDestino = '${temporal.path}/fotos_perfil';
  });

  tearDown(() => temporal.deleteSync(recursive: true));

  group('copiarFoto', () {
    test('crea la carpeta si no existe y copia la foto', () {
      final ruta = copiarFoto((
        rutaOrigen: original.path,
        carpetaDestino: carpetaDestino,
        nombreArchivo: 'foto_uid-1.jpg',
      ));

      expect(ruta, '$carpetaDestino/foto_uid-1.jpg');
      expect(File(ruta).readAsBytesSync(), [1, 2, 3, 4]);
    });

    test('funciona en otro isolate con compute', () async {
      final ruta = await compute(copiarFoto, (
        rutaOrigen: original.path,
        carpetaDestino: carpetaDestino,
        nombreArchivo: 'foto_uid-1.jpg',
      ));

      expect(ruta, '$carpetaDestino/foto_uid-1.jpg');
      expect(File(ruta).readAsBytesSync(), [1, 2, 3, 4]);
    });

    test('si la foto de origen no existe, el error llega al que llama',
        () async {
      await expectLater(
        compute(copiarFoto, (
          rutaOrigen: '${temporal.path}/no_existe.jpg',
          carpetaDestino: carpetaDestino,
          nombreArchivo: 'foto_uid-1.jpg',
        )),
        throwsA(isA<FileSystemException>()),
      );
    });
  });
}
