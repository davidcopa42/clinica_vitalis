import 'package:clinica_vitalis/ui/core/regla_contrasena.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el minimo de la contrasena es 8 caracteres', () {
    expect(longitudMinimaContrasena, 8);
  });

  test('con menos de 8 caracteres devuelve el mensaje con el minimo', () {
    expect(
      validarLongitudContrasena('clave12'),
      'Debe tener al menos 8 caracteres',
    );
  });

  test('con 8 caracteres o mas no hay error', () {
    expect(validarLongitudContrasena('clave123'), isNull);
    expect(validarLongitudContrasena('claveLarga123'), isNull);
  });
}
