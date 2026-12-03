import 'package:clinica_vitalis/plataforma/politicas.dart';
import 'package:clinica_vitalis/ui/auth/view_models/login_view_model.dart';
import 'package:clinica_vitalis/ui/auth/widgets/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import '../fakes/dependencias_falsas.dart';
import '../fakes/plataforma_falsa.dart';

void main() {
  Future<void> mostrarLogin(WidgetTester tester, Politicas politicas) async {
    final dependencias = crearDependenciasFalsas(politicas: politicas);
    final viewModel = LoginViewModel(
      authRepository: dependencias.authRepository,
      perfilRepository: dependencias.perfilRepository,
    );
    addTearDown(viewModel.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: LoginScreen(
          viewModel: viewModel,
          dependencias: dependencias,
          politicas: politicas,
        ),
      ),
    );
  }

  testWidgets('si la politica lo permite ofrece el ingreso con Google',
      (tester) async {
    await mostrarLogin(tester, const PoliticasFalsas());

    expect(find.text('Continuar con Google'), findsOneWidget);
  });

  testWidgets('si la politica no lo permite no hay boton de Google',
      (tester) async {
    await mostrarLogin(
      tester,
      const PoliticasFalsas(muestraIngresoConGoogle: false),
    );

    expect(find.text('Continuar con Google'), findsNothing);
    expect(find.text('Ingresar'), findsOneWidget);
  });
}
