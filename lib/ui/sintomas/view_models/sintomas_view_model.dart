import 'package:flutter/foundation.dart';

import '../../../data/repositories/borrador_repository.dart';
import '../../../domain/models/borrador_sintomas.dart';

/// Estado y lógica de la pantalla Síntomas.
///
/// Guarda un borrador con cada cambio, lo recupera al volver y detecta los
/// signos de alarma para recomendar la guardia.
class SintomasViewModel extends ChangeNotifier {
  SintomasViewModel({required BorradorRepository borradorRepository})
      : _borradorRepository = borradorRepository {
    _cargarBorrador();
  }

  final BorradorRepository _borradorRepository;

  static const List<String> _sintomasDisponibles = [
    'Dolor de cabeza',
    'Fiebre',
    'Tos',
    'Dolor de garganta',
    'Dolor abdominal',
    'Mareos',
    'Náuseas',
    'Dolor muscular',
    'Dolor de pecho',
    'Falta de aire',
    'Pérdida de conocimiento',
    'Sangrado abundante',
    'Dificultad para hablar o mover un lado del cuerpo',
  ];

  static const Set<String> _sintomasAlarma = {
    'Dolor de pecho',
    'Falta de aire',
    'Pérdida de conocimiento',
    'Sangrado abundante',
    'Dificultad para hablar o mover un lado del cuerpo',
  };

  static const _duracionInicial = 'Hoy';
  static const _intensidadInicial = 1.0;

  /// Desde esta intensidad (escala de 1 a 10) se recomienda la guardia.
  static const _intensidadDeAlarma = 9;

  final Set<String> _sintomasSeleccionados = {};

  String _descripcion = '';
  String _duracion = _duracionInicial;
  double _intensidad = _intensidadInicial;
  bool _registrado = false;

  /// Si ya se llamó a [dispose]. Una lectura que termina después no debe
  /// avisar a la pantalla.
  bool _descartado = false;

  List<String> get sintomasDisponibles =>
      List.unmodifiable(_sintomasDisponibles);

  Set<String> get sintomasSeleccionados =>
      Set.unmodifiable(_sintomasSeleccionados);

  String get descripcion => _descripcion;
  String get duracion => _duracion;
  double get intensidad => _intensidad;
  bool get registrado => _registrado;

  bool get tieneSignosAlarma {
    return _sintomasSeleccionados.any(_sintomasAlarma.contains) ||
        _intensidad >= _intensidadDeAlarma;
  }

  /// Intensidad redondeada, para la etiqueta del control deslizante.
  String get intensidadEtiqueta => _intensidad.round().toString();

  /// Intensidad sobre 10, por ejemplo "Intensidad: 4 / 10".
  String get intensidadTexto => 'Intensidad: $intensidadEtiqueta / 10';

  /// Ya registrado y sin alarma: se recomienda pedir turno.
  bool get mostrarRecomendacionDeTurno => _registrado && !tieneSignosAlarma;

  /// Ya registrado y con alarma: solo se confirma el registro.
  bool get mostrarRegistroConAlarma => _registrado && tieneSignosAlarma;

  /// Con signos de alarma no se ofrece pedir turno: se indica la guardia.
  bool get puedeSolicitarTurno => !tieneSignosAlarma;

  /// Guarda el borrador actual al instante.
  ///
  /// El borrador es una ayuda: si no se puede guardar, el formulario sigue
  /// funcionando igual, así que el error no se propaga.
  Future<void> guardarBorrador() async {
    try {
      await _borradorRepository.guardarBorradorSintomas(
        BorradorSintomas(
          sintomas: _sintomasSeleccionados.toList(),
          descripcion: _descripcion,
          duracion: _duracion,
          intensidad: _intensidad,
        ),
      );
    } catch (_) {
      // Se pierde solo el borrador; lo cargado sigue en memoria.
    }
  }

  /// Carga el borrador guardado al abrir la pantalla.
  ///
  /// Si no se puede leer, el formulario queda con los valores por defecto.
  Future<void> _cargarBorrador() async {
    final BorradorSintomas borrador;
    try {
      borrador = await _borradorRepository.obtenerBorradorSintomas();
    } catch (_) {
      return;
    }
    if (_descartado) return;

    final sintomasGuardados = borrador.sintomas;
    final descripcionGuardada = borrador.descripcion;
    final duracionGuardada = borrador.duracion;
    final intensidadGuardada = borrador.intensidad;

    if (sintomasGuardados != null) {
      _sintomasSeleccionados
        ..clear()
        ..addAll(sintomasGuardados);
    }
    if (descripcionGuardada != null) {
      _descripcion = descripcionGuardada;
    }
    if (duracionGuardada != null) {
      _duracion = duracionGuardada;
    }
    if (intensidadGuardada != null) {
      _intensidad = intensidadGuardada;
    }
    notifyListeners();
  }

  /// Refresca o sincroniza datos al volver al frente (onResume)
  Future<void> refrescar() async {
    await _cargarBorrador();
  }

  void cambiarSintoma(String sintoma) {
    if (_sintomasSeleccionados.contains(sintoma)) {
      _sintomasSeleccionados.remove(sintoma);
    } else {
      _sintomasSeleccionados.add(sintoma);
    }

    _registrado = false;
    notifyListeners();
    guardarBorrador();
  }

  void cambiarDescripcion(String descripcion) {
    _descripcion = descripcion;
    _registrado = false;
    notifyListeners();
    guardarBorrador();
  }

  void cambiarDuracion(String duracion) {
    _duracion = duracion;
    _registrado = false;
    notifyListeners();
    guardarBorrador();
  }

  void cambiarIntensidad(double intensidad) {
    _intensidad = intensidad;
    _registrado = false;
    notifyListeners();
    guardarBorrador();
  }

  Future<void> registrarSintomas() async {
    _registrado = true;
    notifyListeners();

    await _borradorRepository.borrarBorradorSintomas();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
