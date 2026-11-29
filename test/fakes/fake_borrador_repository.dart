import 'dart:async';

import 'package:clinica_vitalis/data/repositories/borrador_repository.dart';
import 'package:clinica_vitalis/domain/models/borrador_sintomas.dart';
import 'package:clinica_vitalis/domain/models/borrador_turno.dart';

/// Repositorio de borradores falso: puede fallar o demorarse a pedido.
class FakeBorradorRepository implements BorradorRepository {
  /// Si no es null, leer el borrador de síntomas lanza este error.
  Object? errorAlObtener;

  /// Si no es null, guardar cualquier borrador lanza este error.
  Object? errorAlGuardar;

  /// Si no es null, leer el borrador de síntomas espera a que se complete.
  Completer<BorradorSintomas>? lecturaPendiente;

  @override
  Future<BorradorSintomas> obtenerBorradorSintomas() async {
    final error = errorAlObtener;
    if (error != null) throw error;
    final pendiente = lecturaPendiente;
    if (pendiente != null) return pendiente.future;
    return const BorradorSintomas();
  }

  @override
  Future<void> guardarBorradorSintomas(BorradorSintomas borrador) async {
    final error = errorAlGuardar;
    if (error != null) throw error;
  }

  @override
  Future<void> borrarBorradorSintomas() async {}

  @override
  Future<BorradorTurno> obtenerBorradorTurno() async => const BorradorTurno();

  @override
  Future<void> guardarBorradorTurno(BorradorTurno borrador) async {
    final error = errorAlGuardar;
    if (error != null) throw error;
  }

  @override
  Future<void> borrarBorradorTurno() async {}
}
