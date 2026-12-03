import 'data/repositories/auth_repository.dart';
import 'data/repositories/borrador_repository.dart';
import 'data/repositories/conectividad_repository.dart';
import 'data/repositories/foto_perfil_repository.dart';
import 'data/repositories/historia_clinica_repository.dart';
import 'data/repositories/perfil_repository.dart';
import 'data/repositories/recordatorio_repository.dart';
import 'data/repositories/turno_repository.dart';
import 'data/services/bus_de_eventos.dart';
import 'plataforma/capacidades.dart';
import 'plataforma/politicas.dart';

/// Repositorios, bus de eventos, capacidades y políticas compartidos por
/// toda la app.
///
/// Se arma una sola vez en `main.dart` y baja por constructor a quien
/// tenga que crear ViewModels. Expone solo contratos, nunca
/// implementaciones concretas.
class Dependencias {
  const Dependencias({
    required this.authRepository,
    required this.perfilRepository,
    required this.turnoRepository,
    required this.historiaClinicaRepository,
    required this.borradorRepository,
    required this.recordatorioRepository,
    required this.conectividadRepository,
    required this.fotoPerfilRepository,
    required this.busDeEventos,
    required this.capacidades,
    required this.politicas,
  });

  final AuthRepository authRepository;
  final PerfilRepository perfilRepository;
  final TurnoRepository turnoRepository;
  final HistoriaClinicaRepository historiaClinicaRepository;
  final BorradorRepository borradorRepository;
  final RecordatorioRepository recordatorioRepository;
  final ConectividadRepository conectividadRepository;
  final FotoPerfilRepository fotoPerfilRepository;
  final BusDeEventos busDeEventos;

  /// Lo que el dispositivo puede hacer (cámara, recordatorios, tareas en
  /// segundo plano).
  final Capacidades capacidades;

  /// Lo que la app debe hacer en cada plataforma (reglas de las tiendas).
  final Politicas politicas;
}
