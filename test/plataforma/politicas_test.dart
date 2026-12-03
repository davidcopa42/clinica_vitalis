import 'package:clinica_vitalis/plataforma/politicas.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'simular_plataforma.dart';

void main() {
  const politicas = Politicas();

  test('en Android se muestra el ingreso con Google', () {
    simularPlataforma(TargetPlatform.android);
    expect(politicas.muestraIngresoConGoogle, isTrue);
  });

  test('en Windows se muestra el ingreso con Google', () {
    simularPlataforma(TargetPlatform.windows);
    expect(politicas.muestraIngresoConGoogle, isTrue);
  });

  test('en iOS no se muestra el ingreso con Google', () {
    simularPlataforma(TargetPlatform.iOS);
    expect(politicas.muestraIngresoConGoogle, isFalse);
  });

  test('en macOS no se muestra el ingreso con Google', () {
    simularPlataforma(TargetPlatform.macOS);
    expect(politicas.muestraIngresoConGoogle, isFalse);
  });
}
