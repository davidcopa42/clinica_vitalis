import 'package:clinica_vitalis/plataforma/capacidades.dart';
import 'package:clinica_vitalis/plataforma/politicas.dart';

/// Cumple el mismo contrato que [Capacidades], pero cada respuesta la
/// decide la prueba. Un campo final alcanza para implementar un getter.
class CapacidadesFalsas implements Capacidades {
  const CapacidadesFalsas({
    this.tieneCamara = true,
    this.admiteRecordatorios = true,
    this.admiteTareasPeriodicas = true,
  });

  @override
  final bool tieneCamara;

  @override
  final bool admiteRecordatorios;

  @override
  final bool admiteTareasPeriodicas;
}

/// Cumple el mismo contrato que [Politicas], pero cada respuesta la decide
/// la prueba.
class PoliticasFalsas implements Politicas {
  const PoliticasFalsas({this.muestraIngresoConGoogle = true});

  @override
  final bool muestraIngresoConGoogle;
}
