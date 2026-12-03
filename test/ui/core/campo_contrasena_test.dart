import 'package:clinica_vitalis/ui/core/campo_contrasena.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<TextEditingController> mostrarCampo(WidgetTester tester) async {
    final controller = TextEditingController(text: 'secreta1');
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(body: CampoContrasena(controller: controller)),
      ),
    );
    return controller;
  }

  bool estaOculta(WidgetTester tester) =>
      tester.widget<TextField>(find.byType(TextField)).obscureText;

  testWidgets('arranca con la contraseña oculta', (tester) async {
    await mostrarCampo(tester);

    expect(estaOculta(tester), isTrue);
    expect(find.byTooltip('Mostrar contraseña'), findsOneWidget);
  });

  testWidgets('el ojo muestra y vuelve a ocultar la contraseña',
      (tester) async {
    await mostrarCampo(tester);

    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();
    expect(estaOculta(tester), isFalse);
    expect(find.byIcon(Icons.visibility_off), findsOneWidget);

    await tester.tap(find.byTooltip('Ocultar contraseña'));
    await tester.pump();
    expect(estaOculta(tester), isTrue);
  });

  testWidgets('mostrarla no cambia lo escrito', (tester) async {
    final controller = await mostrarCampo(tester);

    await tester.tap(find.byTooltip('Mostrar contraseña'));
    await tester.pump();

    expect(controller.text, 'secreta1');
  });
}
