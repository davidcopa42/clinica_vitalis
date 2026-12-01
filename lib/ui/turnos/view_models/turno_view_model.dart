import 'package:clinica_vitalis/data/repositories/borrador_repository.dart';
import 'package:clinica_vitalis/data/repositories/recordatorio_repository.dart';
import 'package:clinica_vitalis/data/repositories/turno_repository.dart';
import 'package:clinica_vitalis/domain/models/borrador_turno.dart';
import 'package:clinica_vitalis/domain/models/paciente.dart';
import 'package:clinica_vitalis/domain/models/profesional.dart';
import 'package:clinica_vitalis/domain/models/turno.dart';
import 'package:clinica_vitalis/ui/core/estado_carga.dart';
import 'package:clinica_vitalis/ui/core/formato.dart';
import 'package:flutter/foundation.dart';

import '../../../data/services/bus_de_eventos.dart';
import '../../../domain/models/evento_de_app.dart';

/// Estado y lógica de la pantalla Solicitar turno.
class TurnoViewModel extends ChangeNotifier {
  TurnoViewModel({
    required TurnoRepository repositorio,
    required BorradorRepository borradorRepository,
    required RecordatorioRepository recordatorioRepository,
    required BusDeEventos busDeEventos,
    DateTime Function()? ahora,
  })  : _repositorio = repositorio,
        _borradorRepository = borradorRepository,
        _recordatorioRepository = recordatorioRepository,
        _busDeEventos = busDeEventos,
        _ahora = ahora ?? DateTime.now;

  /// Cuánto antes del turno llega el recordatorio.
  static const _anticipacionDelAviso = Duration(hours: 24);

  final TurnoRepository _repositorio;
  final BorradorRepository _borradorRepository;
  final RecordatorioRepository _recordatorioRepository;
  final BusDeEventos _busDeEventos;

  /// Devuelve la fecha y hora actual. Los tests pasan una fija.
  final DateTime Function() _ahora;

  EstadoCarga _estado = EstadoCarga.inicial;
  List<Profesional> _profesionales = [];
  String? _especialidadSeleccionada;
  String? _profesionalSeleccionado;
  DateTime? _fechaSeleccionada;
  String? _horarioSeleccionado;
  List<String> _horariosDisponibles = [];
  bool _cargandoHorarios = false;
  bool _guardando = false;
  String? _error;

  /// Si ya se llamó a [dispose]. Una carga o un guardado que termina después
  /// no debe avisar a la pantalla.
  bool _descartado = false;

  EstadoCarga get estado => _estado;
  String? get especialidadSeleccionada => _especialidadSeleccionada;
  String? get profesionalSeleccionado => _profesionalSeleccionado;
  DateTime? get fechaSeleccionada => _fechaSeleccionada;
  String? get horarioSeleccionado => _horarioSeleccionado;
  List<String> get horariosDisponibles =>
      List.unmodifiable(_horariosDisponibles);
  bool get cargandoHorarios => _cargandoHorarios;
  bool get guardando => _guardando;
  String? get error => _error;

  /// Especialidades sin repetir.
  List<String> get especialidades => List.unmodifiable(
        _profesionales.map((profesional) => profesional.especialidad).toSet(),
      );

  /// Profesionales de la especialidad elegida.
  List<Profesional> get profesionalesDisponibles => List.unmodifiable(
        _profesionales.where(
          (profesional) =>
              profesional.especialidad == _especialidadSeleccionada,
        ),
      );

  /// El horario se elige recién con profesional y fecha.
  bool get puedeElegirHorario =>
      _profesionalSeleccionado != null &&
      _fechaSeleccionada != null &&
      !_cargandoHorarios;

  /// El profesional se elige recién con especialidad.
  bool get puedeElegirProfesional => _especialidadSeleccionada != null;

  /// Fecha elegida con formato dd/mm/aaaa, o la invitación a elegirla.
  String get fechaTexto {
    final fecha = _fechaSeleccionada;
    return fecha == null ? 'Seleccionar fecha' : formatearFecha(fecha);
  }

  /// Aviso cuando ya se puede elegir horario pero no queda ninguno libre.
  String? get avisoSinHorarios =>
      puedeElegirHorario && _horariosDisponibles.isEmpty
          ? 'No hay horarios libres ese día.'
          : null;

  /// Guarda los datos actuales de forma inmediata en el borrador.
  ///
  /// El borrador es una ayuda: si no se puede guardar, el formulario sigue
  /// funcionando igual, así que el error no se propaga.
  Future<void> guardarBorrador() async {
    try {
      await _borradorRepository.guardarBorradorTurno(
        BorradorTurno(
          especialidad: _especialidadSeleccionada,
          profesional: _profesionalSeleccionado,
          fecha: _fechaSeleccionada,
          horario: _horarioSeleccionado,
        ),
      );
    } catch (_) {
      // Se pierde solo el borrador; lo seleccionado sigue en memoria.
    }
  }

  /// Refresca los datos del servidor cuando la app vuelve al frente (onResume)
  Future<void> refrescar() async {
    await cargar();
  }

  /// Carga los profesionales al abrir la pantalla y recupera todo el borrador si existe.
  Future<void> cargar() async {
    _estado = EstadoCarga.cargando;
    notifyListeners();

    try {
      _profesionales = await _repositorio.obtenerProfesionales();
      final borrador = await _borradorRepository.obtenerBorradorTurno();
      await _restaurarBorrador(borrador);

      _estado = EstadoCarga.exito;
    } catch (_) {
      _estado = EstadoCarga.error;
    }

    if (_descartado) return;
    notifyListeners();
  }

  void seleccionarEspecialidad(String? especialidad) {
    _especialidadSeleccionada = especialidad;
    _profesionalSeleccionado = null;
    _horarioSeleccionado = null;
    _horariosDisponibles = [];
    _error = null;
    notifyListeners();
    guardarBorrador();
  }

  Future<void> seleccionarProfesional(String? profesional) async {
    _profesionalSeleccionado = profesional;
    _horarioSeleccionado = null;
    _error = null;
    await _cargarHorarios();
    if (!_descartado) notifyListeners();
    guardarBorrador();
  }

  Future<void> seleccionarFecha(DateTime fecha) async {
    _fechaSeleccionada = fecha;
    _horarioSeleccionado = null;
    _error = null;
    await _cargarHorarios();
    if (!_descartado) notifyListeners();
    guardarBorrador();
  }

  void seleccionarHorario(String? horario) {
    _horarioSeleccionado = horario;
    _error = null;
    notifyListeners();
    guardarBorrador();
  }

  /// Valida y guarda el turno.
  ///
  /// No programa el recordatorio: eso pasa solo si el paciente lo pide con
  /// [activarAvisos].
  ///
  /// Devuelve el turno guardado, o null si no se pudo guardar.
  Future<Turno?> confirmar(Paciente paciente) async {
    if (_especialidadSeleccionada == null ||
        _profesionalSeleccionado == null ||
        _fechaSeleccionada == null ||
        _horarioSeleccionado == null) {
      _error = 'Completá todos los datos del turno.';
      notifyListeners();
      return null;
    }

    _guardando = true;
    _error = null;
    notifyListeners();

    late final Turno turnoGuardado;
    try {
      turnoGuardado = await _repositorio.guardarTurno(
        Turno(
          pacienteUid: paciente.uid,
          especialidad: _especialidadSeleccionada!,
          profesional: _profesionalSeleccionado!,
          fecha: _fechaSeleccionada!,
          horario: _horarioSeleccionado!,
        ),
      );

      await _borradorRepository.borrarBorradorTurno();

      _busDeEventos.publicar(
        TurnoConfirmadoEvento(
          especialidad: _especialidadSeleccionada!,
          profesional: _profesionalSeleccionado!,
          fecha: _fechaSeleccionada!,
        ),
      );
    } on TurnoNoDisponibleException {
      _error = 'Ese horario se acaba de ocupar. Elegí otro.';
      _horarioSeleccionado = null;
      await _cargarHorarios();
      return null;
    } catch (_) {
      _error = 'No se pudo guardar el turno. Probá de nuevo.';
      return null;
    } finally {
      _guardando = false;
      if (!_descartado) notifyListeners();
    }

    return turnoGuardado;
  }

  /// Programa el recordatorio de [turno] cuando el paciente lo pide, y
  /// devuelve el aviso para mostrar.
  ///
  /// Si faltan 24 horas o menos para el turno, no pide permiso ni programa
  /// nada, porque el aviso ya no llegaría un día antes. Si no hay permiso o
  /// no se puede programar, la app sigue funcionando sin recordatorio.
  Future<String> activarAvisos(Turno turno) async {
    final momentoDelAviso = turno.fechaHora.subtract(_anticipacionDelAviso);
    if (!momentoDelAviso.isAfter(_ahora())) {
      return 'Tu turno es en menos de 24 horas, así que no podemos avisarte '
          'un día antes. Lo podés ver en Mis turnos.';
    }

    bool otorgado;
    try {
      otorgado = await _recordatorioRepository.pedirPermiso();
    } catch (_) {
      otorgado = false;
    }
    if (!otorgado) {
      return 'Sin permiso no podemos avisarte. '
          'Igual podés ver el turno en Mis turnos.';
    }

    try {
      await _recordatorioRepository.programarRecordatorio(turno);
    } catch (_) {
      return 'No pudimos programar el aviso. '
          'Igual podés ver el turno en Mis turnos.';
    }
    return 'Listo, te avisamos un día antes del turno.';
  }

  /// Restaura del borrador lo que siga siendo válido, en orden:
  /// especialidad, profesional, fecha, horarios libres y horario.
  ///
  /// Si un paso no es válido, deja de restaurar los siguientes.
  Future<void> _restaurarBorrador(BorradorTurno borrador) async {
    final especialidadGuardada = borrador.especialidad;
    if (especialidadGuardada == null ||
        !especialidades.contains(especialidadGuardada)) {
      return;
    }
    _especialidadSeleccionada = especialidadGuardada;

    final profesionalGuardado = borrador.profesional;
    final profesionalEsValido = profesionalesDisponibles
        .any((profesional) => profesional.nombre == profesionalGuardado);
    if (profesionalGuardado == null || !profesionalEsValido) return;
    _profesionalSeleccionado = profesionalGuardado;

    final fechaGuardada = borrador.fecha;
    if (fechaGuardada != null) _fechaSeleccionada = fechaGuardada;

    // Usa la fecha ya elegida aunque el borrador no tenga una.
    final fecha = _fechaSeleccionada;
    if (fecha != null) {
      try {
        _horariosDisponibles =
            await _repositorio.horariosDisponibles(profesionalGuardado, fecha);
      } catch (_) {
        _horariosDisponibles = [];
      }
    }

    final horarioGuardado = borrador.horario;
    if (horarioGuardado != null &&
        _horariosDisponibles.contains(horarioGuardado)) {
      _horarioSeleccionado = horarioGuardado;
    }
  }

  /// Pide al repositorio los horarios libres del profesional en la fecha.
  Future<void> _cargarHorarios() async {
    // Puede llamarse después de un await en confirmar().
    if (_descartado) return;

    if (_profesionalSeleccionado == null || _fechaSeleccionada == null) {
      _horariosDisponibles = [];
      notifyListeners();
      return;
    }

    _cargandoHorarios = true;
    notifyListeners();

    try {
      _horariosDisponibles = await _repositorio.horariosDisponibles(
        _profesionalSeleccionado!,
        _fechaSeleccionada!,
      );
    } catch (_) {
      _horariosDisponibles = [];
      _error = 'No se pudieron cargar los horarios.';
    } finally {
      _cargandoHorarios = false;
      if (!_descartado) notifyListeners();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
