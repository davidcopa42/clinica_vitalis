import 'dart:async';

import 'package:clinica_vitalis/data/repositories/recordatorio_repository.dart';
import 'package:clinica_vitalis/data/repositories/turno_repository.dart';
import 'package:clinica_vitalis/domain/models/turno.dart';
import 'package:clinica_vitalis/ui/core/estado_carga.dart';
import 'package:flutter/foundation.dart';

import '../../../data/services/bus_de_eventos.dart';
import '../../../domain/models/evento_de_app.dart';

/// Estado y lógica de la pantalla Mis turnos.
class MisTurnosViewModel extends ChangeNotifier {
  MisTurnosViewModel({
    required TurnoRepository repositorio,
    required RecordatorioRepository recordatorioRepository,
    required BusDeEventos busDeEventos,
    required this.pacienteUid,
  })  : _repositorio = repositorio,
        _recordatorioRepository = recordatorioRepository {
    _suscripcionEventos = busDeEventos.stream.listen(_manejarEventosApp);
  }

  final TurnoRepository _repositorio;
  final RecordatorioRepository _recordatorioRepository;
  final String pacienteUid;

  late final StreamSubscription<EventoDeApp> _suscripcionEventos;

  EstadoCarga _estado = EstadoCarga.inicial;
  List<Turno> _turnos = [];
  String? _error;
  int? _turnoCancelando;

  /// Si ya se llamó a [dispose]. Una carga o cancelación que termina después
  /// no debe avisar a la pantalla.
  bool _descartado = false;

  EstadoCarga get estado => _estado;
  List<Turno> get turnos => List.unmodifiable(_turnos);
  String? get error => _error;

  /// Si [turno] es el que se está cancelando en este momento.
  bool estaCancelando(Turno turno) =>
      turno.id != null && turno.id == _turnoCancelando;

  /// Recarga la lista cuando se confirma un turno nuevo.
  void _manejarEventosApp(EventoDeApp evento) {
    if (evento is TurnoConfirmadoEvento) {
      cargar(pacienteUid);
    }
  }

  @override
  void dispose() {
    _descartado = true;
    _suscripcionEventos.cancel();
    super.dispose();
  }

  /// Carga los turnos confirmados y futuros del paciente.
  Future<void> cargar(String pacienteUid) async {
    _estado = EstadoCarga.cargando;
    _error = null;
    notifyListeners();

    try {
      _turnos = await _repositorio.obtenerTurnos(pacienteUid);
      _estado = EstadoCarga.exito;
    } catch (_) {
      _turnos = [];
      _estado = EstadoCarga.error;
      _error = 'No se pudieron cargar tus turnos.';
    }

    if (_descartado) return;
    notifyListeners();
  }

  /// Cancela un turno, lo saca de la lista y quita su recordatorio.
  ///
  /// Devuelve true si el turno quedó cancelado en el repositorio.
  Future<bool> cancelar(Turno turno) async {
    final id = turno.id;
    if (id == null) return false;

    _turnoCancelando = id;
    _error = null;
    notifyListeners();

    try {
      await _repositorio.cancelarTurno(id);
      _turnos = _turnos.where((turnoActual) => turnoActual.id != id).toList();
    } catch (_) {
      _error = 'No se pudo cancelar el turno. Probá de nuevo.';
      return false;
    } finally {
      _turnoCancelando = null;
      if (!_descartado) notifyListeners();
    }

    await _cancelarRecordatorio(id);
    return true;
  }

  Future<void> _cancelarRecordatorio(int turnoId) async {
    try {
      await _recordatorioRepository.cancelarRecordatorio(turnoId);
    } catch (_) {
      // El turno ya quedó cancelado; un recordatorio sin quitar no lo revierte.
    }
  }
}
