import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/foto_perfil_repository.dart';
import '../../../data/repositories/recordatorio_repository.dart';
import '../../../data/services/bus_de_eventos.dart';
import '../../../domain/models/evento_de_app.dart';
import '../../../domain/models/paciente.dart';

/// Estado y lógica de la pantalla Inicio.
///
/// Escucha el bus de eventos y deja un aviso pendiente para que la
/// pantalla lo muestre cuando se confirma un turno. También avisa cuando
/// hay que abrir Mis turnos porque el paciente tocó un recordatorio.
class InicioViewModel extends ChangeNotifier {
  InicioViewModel({
    required BusDeEventos busDeEventos,
    required AuthRepository authRepository,
    required RecordatorioRepository recordatorioRepository,
    required FotoPerfilRepository fotoPerfilRepository,
    required Paciente paciente,
  })  : _authRepo = authRepository,
        _recordatorioRepository = recordatorioRepository,
        _fotoPerfilRepository = fotoPerfilRepository,
        _paciente = paciente {
    _suscripcionEventos = busDeEventos.stream.listen(_manejarEvento);
    _suscripcionRecordatorios = recordatorioRepository.recordatoriosTocados
        .listen((_) => _revisarRecordatorioTocado());
    _suscripcionFotos =
        fotoPerfilRepository.fotosCambiadas.listen(_actualizarFotoLocal);
    _revisarRecordatorioTocado();
    _cargarFotoLocal();
  }

  final AuthRepository _authRepo;
  final RecordatorioRepository _recordatorioRepository;
  final FotoPerfilRepository _fotoPerfilRepository;
  final Paciente _paciente;
  late final StreamSubscription<EventoDeApp> _suscripcionEventos;
  late final StreamSubscription<void> _suscripcionRecordatorios;
  late final StreamSubscription<String> _suscripcionFotos;

  String? _avisoPendiente;
  bool _debeAbrirMisTurnos = false;
  bool _descartado = false;
  String? _fotoLocal;

  /// Si la pantalla tiene que abrir Mis turnos porque el paciente tocó
  /// un recordatorio.
  bool get debeAbrirMisTurnos => _debeAbrirMisTurnos;

  /// Mensaje que la pantalla tiene que mostrar, o null si no hay ninguno.
  String? get avisoPendiente => _avisoPendiente;

  /// Nombre para el saludo; 'Paciente' si todavía no tiene nombre.
  String get nombreUsuario =>
      _paciente.nombre.isNotEmpty ? _paciente.nombre : 'Paciente';

  /// Saludo de la pantalla, por ejemplo "Hola, Ana".
  String get saludo => 'Hola, $nombreUsuario';

  /// Foto de la cuenta; si no tiene, la del perfil del paciente.
  String? get fotoUrl => _authRepo.usuarioActual?.fotoUrl ?? _paciente.fotoUrl;

  /// Ruta de la foto que sacó o eligió el paciente, o null si no hay.
  /// Tiene prioridad sobre [fotoParaMostrar].
  String? get fotoLocal => _fotoLocal;

  /// Foto para el avatar, o null si no hay ninguna que mostrar.
  String? get fotoParaMostrar {
    final foto = fotoUrl;
    return (foto == null || foto.isEmpty) ? null : foto;
  }

  /// El perfil se puede abrir solo si el paciente está identificado.
  bool get puedeAbrirPerfil => _paciente.uid.isNotEmpty;

  /// La pantalla lo llama después de mostrar el aviso.
  void descartarAviso() {
    _avisoPendiente = null;
  }

  /// La pantalla lo llama después de abrir Mis turnos.
  void descartarAperturaMisTurnos() {
    _debeAbrirMisTurnos = false;
  }

  Future<void> _revisarRecordatorioTocado() async {
    final bool tocado;
    try {
      tocado = await _recordatorioRepository.consumirRecordatorioTocado();
    } catch (_) {
      return;
    }
    if (!tocado || _descartado) return;

    _debeAbrirMisTurnos = true;
    notifyListeners();
  }

  Future<void> _cargarFotoLocal() async {
    final String? ruta;
    try {
      ruta = await _fotoPerfilRepository.obtenerFoto(_paciente.uid);
    } catch (_) {
      return;
    }
    // Si mientras se leía ya llegó una foto nueva por el stream, gana esa.
    if (ruta != null && _fotoLocal == null) _actualizarFotoLocal(ruta);
  }

  void _actualizarFotoLocal(String ruta) {
    if (_descartado) return;
    _fotoLocal = ruta;
    notifyListeners();
  }

  void _manejarEvento(EventoDeApp evento) {
    if (evento is TurnoConfirmadoEvento) {
      _avisoPendiente = '¡Éxito! Turno de ${evento.especialidad} registrado.';
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _descartado = true;
    _suscripcionEventos.cancel();
    _suscripcionRecordatorios.cancel();
    _suscripcionFotos.cancel();
    super.dispose();
  }
}
