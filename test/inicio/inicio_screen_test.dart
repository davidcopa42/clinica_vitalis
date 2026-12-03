import 'package:clinica_vitalis/domain/models/paciente.dart';
import 'package:clinica_vitalis/ui/conectividad/view_models/conectividad_view_model.dart';
import 'package:clinica_vitalis/ui/historia_clinica/widgets/historia_clinica_screen.dart';
import 'package:clinica_vitalis/ui/informacion/widgets/informacion_screen.dart';
import 'package:clinica_vitalis/ui/inicio/view_models/inicio_view_model.dart';
import 'package:clinica_vitalis/ui/inicio/widgets/inicio_screen.dart';
import 'package:clinica_vitalis/ui/perfil/view_models/perfil_view_model.dart';
import 'package:clinica_vitalis/ui/perfil/widgets/perfil_screen.dart';
import 'package:clinica_vitalis/ui/turnos/widgets/mis_turnos_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/dependencias_falsas.dart';
import '../fakes/fake_foto_perfil_repository.dart';
import '../fakes/fake_recordatorio_repository.dart';

const pacienteAna = Paciente(
  uid: 'uid-1',
  nombre: 'Ana',
  apellido: 'López',
  correo: 'ana@test.com',
);

void main() {
  Future<void> mostrarInicio(
    WidgetTester tester,
    Paciente paciente, {
    bool recordatorioTocado = false,
    Size tamanio = const Size(1080, 2400),
  }) async {
    // Superficie alta: el ListView no construye las tarjetas fuera de
    // pantalla y en 800x600 la ultima queda afuera.
    tester.view.physicalSize = tamanio;
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);

    final dependencias = crearDependenciasFalsas();
    (dependencias.recordatorioRepository as FakeRecordatorioRepository)
        .recordatorioTocadoPendiente = recordatorioTocado;
    final inicio = InicioViewModel(
      busDeEventos: dependencias.busDeEventos,
      authRepository: dependencias.authRepository,
      recordatorioRepository: dependencias.recordatorioRepository,
      fotoPerfilRepository: FakeFotoPerfilRepository(),
      paciente: paciente,
    );
    final perfil = PerfilViewModel(
      repository: dependencias.perfilRepository,
      authRepository: dependencias.authRepository,
      fotoPerfilRepository: FakeFotoPerfilRepository(),
    );
    final conectividad = ConectividadViewModel(
      repositorio: dependencias.conectividadRepository,
    );
    addTearDown(() {
      inicio.dispose();
      perfil.dispose();
      conectividad.dispose();
      dependencias.busDeEventos.dispose();
    });

    await tester.pumpWidget(
      MaterialApp(
        home: InicioScreen(
          paciente: paciente,
          dependencias: dependencias,
          inicioViewModel: inicio,
          perfilViewModel: perfil,
          conectividadViewModel: conectividad,
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('saluda al paciente y ofrece las cuatro acciones',
      (tester) async {
    await mostrarInicio(tester, pacienteAna);

    expect(find.text('Hola, Ana'), findsOneWidget);
    expect(find.text('Solicitar un turno'), findsOneWidget);
    expect(find.text('Mis turnos'), findsOneWidget);
    expect(find.text('Registrar síntomas'), findsOneWidget);
    expect(find.text('Historia clínica'), findsOneWidget);
  });

  testWidgets('un recordatorio tocado abre Mis turnos al entrar',
      (tester) async {
    await mostrarInicio(tester, pacienteAna, recordatorioTocado: true);

    expect(find.byType(MisTurnosScreen), findsOneWidget);
  });

  testWidgets('sin recordatorio tocado se queda en Inicio', (tester) async {
    await mostrarInicio(tester, pacienteAna);

    expect(find.byType(MisTurnosScreen), findsNothing);
  });

  testWidgets('sin nombre saluda como Paciente', (tester) async {
    await mostrarInicio(tester, pacienteAna.copyWith(nombre: ''));

    expect(find.text('Hola, Paciente'), findsOneWidget);
  });

  testWidgets('la tarjeta de Historia clinica abre esa pantalla',
      (tester) async {
    await mostrarInicio(tester, pacienteAna);

    await tester.tap(find.text('Historia clínica'));
    await tester.pumpAndSettle();

    expect(find.byType(HistoriaClinicaScreen), findsOneWidget);
  });

  testWidgets('la pestana Informacion muestra InformacionScreen',
      (tester) async {
    await mostrarInicio(tester, pacienteAna);

    await tester.tap(find.text('Información'));
    await tester.pumpAndSettle();

    expect(find.byType(InformacionScreen), findsOneWidget);
  });

  testWidgets('el avatar sin uid avisa que no hay usuario identificado',
      (tester) async {
    await mostrarInicio(tester, pacienteAna.copyWith(uid: ''));

    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();

    expect(find.text('Error: Usuario no identificado'), findsOneWidget);
  });

  testWidgets('Perfil no es una pestaña: se abre desde el avatar',
      (tester) async {
    await mostrarInicio(tester, pacienteAna);

    expect(find.byType(NavigationDestination), findsNWidgets(2));
    expect(
      find.widgetWithText(NavigationDestination, 'Perfil'),
      findsNothing,
    );

    await tester.tap(find.byType(CircleAvatar));
    await tester.pumpAndSettle();

    expect(find.byType(PerfilScreen), findsOneWidget);
  });

  testWidgets('en vertical la navegacion esta abajo', (tester) async {
    await mostrarInicio(tester, pacienteAna);

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.byType(AppBar), findsOneWidget);
  });

  group('en horizontal', () {
    const horizontal = Size(2400, 1080);

    testWidgets('la navegacion pasa al costado izquierdo', (tester) async {
      await mostrarInicio(tester, pacienteAna, tamanio: horizontal);

      expect(find.byType(NavigationRail), findsOneWidget);
      expect(find.byType(NavigationBar), findsNothing);
      expect(tester.getTopLeft(find.byType(NavigationRail)).dx, 0);
    });

    testWidgets('la pestana Informacion funciona desde el costado',
        (tester) async {
      await mostrarInicio(tester, pacienteAna, tamanio: horizontal);

      await tester.tap(find.text('Información'));
      await tester.pumpAndSettle();

      expect(find.byType(InformacionScreen), findsOneWidget);
      expect(find.byType(AppBar), findsNothing);
    });

    testWidgets('oculta la barra superior', (tester) async {
      await mostrarInicio(tester, pacienteAna, tamanio: horizontal);

      expect(find.byType(AppBar), findsNothing);
      expect(find.text('Clínica Vitalis'), findsNothing);
    });

    testWidgets('el avatar de la barra lateral abre el perfil', (tester) async {
      await mostrarInicio(tester, pacienteAna, tamanio: horizontal);

      final avatarLateral = find.descendant(
        of: find.byType(NavigationRail),
        matching: find.byType(CircleAvatar),
      );
      expect(avatarLateral, findsOneWidget);

      await tester.tap(avatarLateral);
      await tester.pumpAndSettle();

      expect(find.byType(PerfilScreen), findsOneWidget);
    });
  });
}
