import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';

/// Hace que [defaultTargetPlatform] devuelva [plataforma] durante la
/// prueba y la deja como estaba al terminar, aunque la prueba falle.
///
/// `debugDefaultTargetPlatformOverride` es global: si no se restaura, las
/// pruebas siguientes corren en esa plataforma sin saberlo.
void simularPlataforma(TargetPlatform plataforma) {
  debugDefaultTargetPlatformOverride = plataforma;
  addTearDown(() => debugDefaultTargetPlatformOverride = null);
}
