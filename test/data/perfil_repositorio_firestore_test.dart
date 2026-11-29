import 'package:clinica_vitalis/data/repositories/perfil_repositorio_firestore.dart';
import 'package:clinica_vitalis/data/services/perfil_service.dart';
import 'package:clinica_vitalis/domain/models/paciente.dart';
import 'package:flutter_test/flutter_test.dart';

/// Servicio de perfil falso que guarda los documentos en memoria.
class FakePerfilService implements PerfilService {
  final Map<String, Map<String, dynamic>> documentos = {};

  @override
  Future<Map<String, dynamic>?> obtenerPerfil(String uid) async =>
      documentos[uid];

  @override
  Future<void> guardarPerfil(
    String uid,
    Map<String, dynamic> datosPerfil,
  ) async {
    documentos[uid] = {...?documentos[uid], ...datosPerfil};
  }
}

void main() {
  late FakePerfilService servicio;
  late PerfilRepositorioFirestore repositorio;

  setUp(() {
    servicio = FakePerfilService();
    repositorio = PerfilRepositorioFirestore(perfilService: servicio);
  });

  group('obtenerPerfil', () {
    test('sin documento devuelve null', () async {
      expect(await repositorio.obtenerPerfil('uid-1'), isNull);
    });

    test('convierte el documento en Paciente', () async {
      servicio.documentos['uid-1'] = {
        'uid': 'uid-1',
        'nombre': 'Ana',
        'apellido': 'López',
      };

      final paciente = await repositorio.obtenerPerfil('uid-1');

      expect(paciente!.nombre, 'Ana');
      expect(paciente.apellido, 'López');
    });

    test('completa el uid si el documento no lo tiene', () async {
      servicio.documentos['uid-1'] = {'nombre': 'Ana'};

      expect((await repositorio.obtenerPerfil('uid-1'))!.uid, 'uid-1');
    });

    test('completa el uid si viene null o vacio', () async {
      servicio.documentos['uid-1'] = {'uid': null, 'nombre': 'Ana'};
      servicio.documentos['uid-2'] = {'uid': '', 'nombre': 'Bea'};

      expect((await repositorio.obtenerPerfil('uid-1'))!.uid, 'uid-1');
      expect((await repositorio.obtenerPerfil('uid-2'))!.uid, 'uid-2');
    });

    test('respeta el uid guardado en el documento', () async {
      servicio.documentos['uid-1'] = {'uid': 'otro-uid', 'nombre': 'Ana'};

      expect((await repositorio.obtenerPerfil('uid-1'))!.uid, 'otro-uid');
    });

    test('no modifica el documento del servicio', () async {
      servicio.documentos['uid-1'] = {'nombre': 'Ana'};

      await repositorio.obtenerPerfil('uid-1');

      expect(servicio.documentos['uid-1']!.containsKey('uid'), isFalse);
    });
  });

  group('existePerfil', () {
    test('sin documento es false', () async {
      expect(await repositorio.existePerfil('uid-1'), isFalse);
    });

    test('un documento vacio cuenta como que no existe', () async {
      servicio.documentos['uid-1'] = {};

      expect(await repositorio.existePerfil('uid-1'), isFalse);
    });

    test('con datos es true', () async {
      servicio.documentos['uid-1'] = {'nombre': 'Ana'};

      expect(await repositorio.existePerfil('uid-1'), isTrue);
    });
  });

  group('guardarPerfil', () {
    const paciente = Paciente(
      uid: 'uid-1',
      nombre: 'Ana',
      apellido: 'López',
      correo: 'ana@test.com',
      dni: '2',
    );

    test('guarda el paciente convertido con toMap', () async {
      await repositorio.guardarPerfil('uid-1', paciente);

      expect(servicio.documentos['uid-1'], paciente.toMap());
    });

    test('combina con lo existente sin borrar otros campos', () async {
      servicio.documentos['uid-1'] = {'dni': '1', 'campoViejo': 'x'};

      await repositorio.guardarPerfil('uid-1', paciente);

      expect(servicio.documentos['uid-1']!['dni'], '2');
      expect(servicio.documentos['uid-1']!['campoViejo'], 'x');
    });

    test('usa el uid recibido aunque el paciente tenga otro', () async {
      await repositorio.guardarPerfil(
        'uid-documento',
        paciente.copyWith(uid: 'otro-uid'),
      );

      expect(servicio.documentos.keys, ['uid-documento']);
    });
  });
}
