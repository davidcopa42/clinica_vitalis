import 'package:clinica_vitalis/data/repositories/foto_perfil_repository.dart';
import 'package:clinica_vitalis/data/repositories/perfil_repository.dart';
import 'package:clinica_vitalis/domain/models/origen_foto.dart';
import 'package:clinica_vitalis/domain/models/paciente.dart';
import 'package:clinica_vitalis/plataforma/capacidades.dart';
import 'package:clinica_vitalis/ui/perfil/view_models/perfil_view_model.dart';
import 'package:clinica_vitalis/ui/perfil/widgets/perfil_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/fake_auth_repository.dart';
import '../fakes/fake_foto_perfil_repository.dart';
import '../fakes/plataforma_falsa.dart';

class FakePerfilRepository implements PerfilRepository {
  FakePerfilRepository(this.paciente);

  final Paciente? paciente;

  @override
  Future<Paciente?> obtenerPerfil(String uid) async => paciente;

  @override
  Future<bool> existePerfil(String uid) async =>
      await obtenerPerfil(uid) != null;

  @override
  Future<void> guardarPerfil(String uid, Paciente paciente) async {}
}

void main() {
  /// Pantalla de telefono de 360x800 puntos.
  const pantallaTelefono = Size(1080, 2400);

  Future<void> mostrarPerfil(
    WidgetTester tester,
    Paciente? paciente, {
    Size tamanioFisico = pantallaTelefono,
    FakeFotoPerfilRepository? fotos,
    Capacidades capacidades = const CapacidadesFalsas(),
  }) async {
    tester.view.physicalSize = tamanioFisico;
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);

    final viewModel = PerfilViewModel(
      repository: FakePerfilRepository(paciente),
      authRepository: FakeAuthRepository(),
      fotoPerfilRepository: fotos ?? FakeFotoPerfilRepository(),
    );
    addTearDown(viewModel.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: PerfilScreen(
          uid: 'uid-1',
          viewModel: viewModel,
          capacidades: capacidades,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('muestra los datos formateados del paciente', (tester) async {
    await mostrarPerfil(
      tester,
      Paciente(
        uid: 'uid-1',
        nombre: 'Ana',
        apellido: 'López',
        correo: 'ana@test.com',
        dni: '30111222',
        telefono: '2615551234',
        fechaNacimiento: DateTime(1990, 5, 12),
        obraSocial: 'OSDE',
        numeroAfiliado: '9876',
      ),
    );

    expect(find.text('Ana López'), findsOneWidget);
    expect(find.text('30111222'), findsOneWidget);
    expect(find.text('12/05/1990'), findsOneWidget);
    expect(find.text('2615551234'), findsOneWidget);
    expect(find.text('OSDE (Nº 9876)'), findsOneWidget);
    expect(find.text('Sin correo electrónico'), findsOneWidget);
  });

  testWidgets('los datos faltantes dicen No registrado', (tester) async {
    await mostrarPerfil(
      tester,
      const Paciente(uid: 'uid-1', nombre: 'Ana', apellido: '', correo: ''),
    );

    expect(find.text('Ana'), findsOneWidget);
    expect(find.text('No registrado'), findsNWidgets(4));
  });

  testWidgets(
      'en una pantalla baja no se desborda y el boton de editar '
      'se alcanza con scroll', (tester) async {
    await mostrarPerfil(
      tester,
      const Paciente(uid: 'uid-1', nombre: 'Ana', apellido: '', correo: ''),
      tamanioFisico: const Size(1080, 1440),
    );

    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Editar Información'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Editar Información'));
    await tester.pumpAndSettle();

    expect(find.text('Editar Perfil'), findsOneWidget);
  });

  testWidgets('sin perfil avisa que no hay datos', (tester) async {
    await mostrarPerfil(tester, null);

    expect(find.text('No hay datos de perfil.'), findsOneWidget);
  });

  group('foto de perfil', () {
    const ana = Paciente(
      uid: 'uid-1',
      nombre: 'Ana',
      apellido: 'López',
      correo: 'ana@test.com',
    );

    Future<void> elegirEnElMenu(WidgetTester tester, String opcion) async {
      await tester.tap(find.bySemanticsLabel('Cambiar foto de perfil'));
      await tester.pumpAndSettle();
      await tester.tap(find.text(opcion));
      await tester.pumpAndSettle();
    }

    testWidgets('al tocar la foto ofrece la camara y la galeria',
        (tester) async {
      await mostrarPerfil(tester, ana);

      await tester.tap(find.bySemanticsLabel('Cambiar foto de perfil'));
      await tester.pumpAndSettle();

      expect(find.text('Tomar foto'), findsOneWidget);
      expect(find.text('Elegir de la galería'), findsOneWidget);
    });

    testWidgets('sin camara solo ofrece la galeria', (tester) async {
      await mostrarPerfil(
        tester,
        ana,
        capacidades: const CapacidadesFalsas(tieneCamara: false),
      );

      await tester.tap(find.bySemanticsLabel('Cambiar foto de perfil'));
      await tester.pumpAndSettle();

      expect(find.text('Tomar foto'), findsNothing);
      expect(find.text('Elegir de la galería'), findsOneWidget);
    });

    testWidgets('Tomar foto le pide la camara al repositorio', (tester) async {
      // Sin foto devuelta, para no cargar un archivo que no existe.
      final fotos = FakeFotoPerfilRepository()..fotoAlCambiar = null;
      await mostrarPerfil(tester, ana, fotos: fotos);

      await elegirEnElMenu(tester, 'Tomar foto');

      expect(fotos.origenesPedidos, [OrigenFoto.camara]);
    });

    testWidgets('si falla muestra el mensaje para el paciente', (tester) async {
      final fotos = FakeFotoPerfilRepository()
        ..errorAlCambiar = const FotoPerfilException('Sin permiso.');
      await mostrarPerfil(tester, ana, fotos: fotos);

      await elegirEnElMenu(tester, 'Elegir de la galería');

      expect(fotos.origenesPedidos, [OrigenFoto.galeria]);
      expect(find.text('Sin permiso.'), findsOneWidget);
    });
  });
}
