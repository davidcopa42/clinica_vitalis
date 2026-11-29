import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/conectividad_repository.dart';

/// Estado de la conexión a internet, para mostrar el aviso de sin conexión.
class ConectividadViewModel extends ChangeNotifier {
  ConectividadViewModel({required ConectividadRepository repositorio})
      : _repositorio = repositorio {
    _suscripcion = _repositorio.cambiosDeConexion.listen(_actualizar);
    _verificarConexionInicial();
  }

  final ConectividadRepository _repositorio;
  StreamSubscription<bool>? _suscripcion;
  bool _hayConexion = true;

  /// Si ya se llamó a [dispose]. Una verificación que termina después no
  /// debe avisar a la pantalla.
  bool _descartado = false;

  bool get hayConexion => _hayConexion;

  /// Consulta la conexión al abrir la app.
  ///
  /// Si no se puede consultar, se supone que hay conexión, para no mostrar
  /// un aviso falso; los cambios del stream lo corrigen después.
  Future<void> _verificarConexionInicial() async {
    final bool conectado;
    try {
      conectado = await _repositorio.verificarConexion();
    } catch (_) {
      return;
    }
    _actualizar(conectado);
  }

  void _actualizar(bool conectado) {
    if (_descartado || conectado == _hayConexion) return;
    _hayConexion = conectado;
    notifyListeners();
  }

  @override
  void dispose() {
    _descartado = true;
    _suscripcion?.cancel();
    super.dispose();
  }
}
