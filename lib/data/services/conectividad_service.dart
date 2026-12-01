import 'package:connectivity_plus/connectivity_plus.dart';

/// Define la interfaz o contrato para la conectividad
abstract class ConectividadService {
  Stream<bool> get cambios;
  Future<bool> hayRed();
}

/// Si alguna de las conexiones del teléfono (wifi, datos, etc.) está activa.
bool _hayAlgunaRed(List<ConnectivityResult> resultados) =>
    resultados.any((resultado) => resultado != ConnectivityResult.none);

/// Implementación de [ConectividadService] con el plugin connectivity_plus.
class ConectividadConPlus implements ConectividadService {
  final Connectivity _connectivity = Connectivity();

  @override
  Stream<bool> get cambios =>
      _connectivity.onConnectivityChanged.map(_hayAlgunaRed).distinct();

  @override
  Future<bool> hayRed() async =>
      _hayAlgunaRed(await _connectivity.checkConnectivity());
}
