import 'package:clinica_vitalis/plataforma/capacidades.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

import 'simular_plataforma.dart';

void main() {
  const capacidades = Capacidades();

  group('en Android', () {
    setUp(() => simularPlataforma(TargetPlatform.android));

    test('tiene camara', () {
      expect(capacidades.tieneCamara, isTrue);
    });

    test('admite recordatorios', () {
      expect(capacidades.admiteRecordatorios, isTrue);
    });

    test('admite tareas periodicas', () {
      expect(capacidades.admiteTareasPeriodicas, isTrue);
    });
  });

  group('en iOS', () {
    setUp(() => simularPlataforma(TargetPlatform.iOS));

    test('tiene camara', () {
      expect(capacidades.tieneCamara, isTrue);
    });

    test('todavia no admite recordatorios', () {
      expect(capacidades.admiteRecordatorios, isFalse);
    });

    test('todavia no admite tareas periodicas', () {
      expect(capacidades.admiteTareasPeriodicas, isFalse);
    });
  });

  group('en Windows', () {
    setUp(() => simularPlataforma(TargetPlatform.windows));

    test('no tiene camara', () {
      expect(capacidades.tieneCamara, isFalse);
    });

    test('no admite recordatorios ni tareas periodicas', () {
      expect(capacidades.admiteRecordatorios, isFalse);
      expect(capacidades.admiteTareasPeriodicas, isFalse);
    });
  });
}
