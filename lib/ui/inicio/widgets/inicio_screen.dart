import 'package:flutter/material.dart';

import '../../../dependencias.dart';
import '../../../domain/models/paciente.dart';
import '../../conectividad/view_models/conectividad_view_model.dart';
import '../../core/duraciones.dart';
import '../../historia_clinica/view_models/historia_clinica_view_model.dart';
import '../../historia_clinica/widgets/historia_clinica_screen.dart';
import '../../informacion/widgets/informacion_screen.dart';
import '../../perfil/view_models/perfil_view_model.dart';
import '../../perfil/widgets/perfil_screen.dart';
import '../../sintomas/view_models/sintomas_view_model.dart';
import '../../sintomas/widgets/sintomas_screen.dart';
import '../../turnos/view_models/mis_turnos_view_model.dart';
import '../../turnos/view_models/turno_view_model.dart';
import '../../turnos/widgets/mis_turnos_screen.dart';
import '../../turnos/widgets/solicitar_turno_screen.dart';
import '../view_models/inicio_view_model.dart';
import 'avatar_usuario.dart';
import 'panel_inicio.dart';

/// Pantalla principal una vez lista la sesión, con la barra de navegación
/// inferior entre Inicio, Información y Perfil.
///
/// Abre Mis turnos cuando el paciente tocó un recordatorio.
class InicioScreen extends StatefulWidget {
  final Paciente paciente;
  final Dependencias dependencias;

  // Los crea y los descarta PuertaSesion.
  final InicioViewModel inicioViewModel;
  final PerfilViewModel perfilViewModel;
  final ConectividadViewModel conectividadViewModel;

  const InicioScreen({
    super.key,
    required this.paciente,
    required this.dependencias,
    required this.inicioViewModel,
    required this.perfilViewModel,
    required this.conectividadViewModel,
  });

  @override
  State<InicioScreen> createState() => _InicioScreenState();
}

class _InicioScreenState extends State<InicioScreen> {
  int _indiceSeleccionado = 0;

  InicioViewModel get _inicioViewModel => widget.inicioViewModel;
  PerfilViewModel get _perfilViewModel => widget.perfilViewModel;
  ConectividadViewModel get _conectividadViewModel =>
      widget.conectividadViewModel;

  @override
  void initState() {
    super.initState();
    _inicioViewModel.addListener(_mostrarAvisoPendiente);
    _inicioViewModel.addListener(_abrirMisTurnosSiCorresponde);
    // Por si el recordatorio se tocó antes de que existiera esta pantalla.
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _abrirMisTurnosSiCorresponde());
  }

  /// Abre Mis turnos cuando el paciente tocó un recordatorio.
  ///
  /// Vuelve primero a Inicio para no apilar Mis turnos dos veces.
  void _abrirMisTurnosSiCorresponde() {
    if (!mounted || !_inicioViewModel.debeAbrirMisTurnos) return;
    _inicioViewModel.descartarAperturaMisTurnos();

    Navigator.of(context).popUntil((ruta) => ruta.isFirst);
    _abrirMisTurnos();
  }

  /// Crea el ViewModel de Solicitar turno y abre la pantalla.
  void _abrirSolicitarTurno() {
    final dependencias = widget.dependencias;
    final viewModel = TurnoViewModel(
      repositorio: dependencias.turnoRepository,
      borradorRepository: dependencias.borradorRepository,
      recordatorioRepository: dependencias.recordatorioRepository,
      busDeEventos: dependencias.busDeEventos,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SolicitarTurnoScreen(
          paciente: widget.paciente,
          viewModel: viewModel,
          capacidades: dependencias.capacidades,
        ),
      ),
    );
  }

  /// Crea el ViewModel de Mis turnos y abre la pantalla.
  void _abrirMisTurnos() {
    final dependencias = widget.dependencias;
    final viewModel = MisTurnosViewModel(
      repositorio: dependencias.turnoRepository,
      recordatorioRepository: dependencias.recordatorioRepository,
      busDeEventos: dependencias.busDeEventos,
      pacienteUid: widget.paciente.uid,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => MisTurnosScreen(
          paciente: widget.paciente,
          viewModel: viewModel,
        ),
      ),
    );
  }

  /// Crea el ViewModel de Registro de síntomas y abre la pantalla.
  void _abrirSintomas() {
    final viewModel = SintomasViewModel(
      borradorRepository: widget.dependencias.borradorRepository,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SintomasScreen(
          viewModel: viewModel,
          onSolicitarTurno: _abrirSolicitarTurno,
        ),
      ),
    );
  }

  /// Crea el ViewModel de Historia clínica y abre la pantalla.
  void _abrirHistoriaClinica() {
    final viewModel = HistoriaClinicaViewModel(
      repositorio: widget.dependencias.historiaClinicaRepository,
    );
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => HistoriaClinicaScreen(
          paciente: widget.paciente,
          viewModel: viewModel,
        ),
      ),
    );
  }

  /// Abre el perfil, o avisa si el paciente no está identificado.
  void _abrirPerfil() {
    if (!_inicioViewModel.puedeAbrirPerfil) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Error: Usuario no identificado')),
      );
      return;
    }
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => PerfilScreen(
          uid: widget.paciente.uid,
          viewModel: _perfilViewModel,
          capacidades: widget.dependencias.capacidades,
        ),
      ),
    );
  }

  /// Muestra el SnackBar verde cuando el ViewModel deja un aviso.
  void _mostrarAvisoPendiente() {
    final aviso = _inicioViewModel.avisoPendiente;
    if (aviso == null || !mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(aviso),
        backgroundColor: Colors.green,
        duration: duracionAvisoLargo,
      ),
    );
    _inicioViewModel.descartarAviso();
  }

  @override
  void dispose() {
    _inicioViewModel.removeListener(_mostrarAvisoPendiente);
    _inicioViewModel.removeListener(_abrirMisTurnosSiCorresponde);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Con el celular girado la altura es escasa: la navegación pasa al
    // costado izquierdo y se oculta la barra superior para no quitarle
    // espacio al contenido. El avatar del perfil pasa a la barra lateral.
    final enHorizontal =
        MediaQuery.orientationOf(context) == Orientation.landscape;

    final List<Widget> pantallas = [
      // Se redibuja cuando cambia la foto de perfil.
      ListenableBuilder(
        listenable: _inicioViewModel,
        builder: (context, _) => PanelInicio(
          saludo: _inicioViewModel.saludo,
          fotoLocal: _inicioViewModel.fotoLocal,
          fotoUrl: _inicioViewModel.fotoParaMostrar,
          conectividadViewModel: _conectividadViewModel,
          alTocarAvatar: _abrirPerfil,
          alSolicitarTurno: _abrirSolicitarTurno,
          alAbrirMisTurnos: _abrirMisTurnos,
          alRegistrarSintomas: _abrirSintomas,
          alAbrirHistoriaClinica: _abrirHistoriaClinica,
          mostrarBarraSuperior: !enHorizontal,
        ),
      ),
      InformacionScreen(mostrarBarraSuperior: !enHorizontal),
    ];
    final pantalla = pantallas[_indiceSeleccionado];

    if (enHorizontal) {
      return Scaffold(
        body: Row(
          children: [
            SafeArea(
              right: false,
              child: NavigationRail(
                selectedIndex: _indiceSeleccionado,
                onDestinationSelected: _seleccionarPestana,
                labelType: NavigationRailLabelType.all,
                leading: _avatarLateral(),
                destinations: [
                  for (final destino in _destinos)
                    NavigationRailDestination(
                      icon: Icon(destino.icono),
                      label: Text(destino.etiqueta),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: pantalla),
          ],
        ),
      );
    }

    return Scaffold(
      body: pantalla,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceSeleccionado,
        onDestinationSelected: _seleccionarPestana,
        destinations: [
          for (final destino in _destinos)
            NavigationDestination(
              icon: Icon(destino.icono),
              label: destino.etiqueta,
            ),
        ],
      ),
    );
  }

  /// Avatar para la barra lateral, que reemplaza al de la barra superior
  /// cuando el celular está girado. Se redibuja cuando cambia la foto.
  Widget _avatarLateral() {
    return ListenableBuilder(
      listenable: _inicioViewModel,
      builder: (context, _) => Tooltip(
        message: 'Mi perfil',
        child: AvatarUsuario(
          rutaLocal: _inicioViewModel.fotoLocal,
          fotoUrl: _inicioViewModel.fotoParaMostrar,
          alTocar: _abrirPerfil,
          margen: const EdgeInsets.symmetric(vertical: 8),
        ),
      ),
    );
  }

  void _seleccionarPestana(int indice) {
    setState(() => _indiceSeleccionado = indice);
  }
}

/// Pestañas de la navegación principal, en el mismo orden que las
/// pantallas de [_InicioScreenState.build].
///
/// Mi perfil no es una pestaña: se abre desde el avatar de la barra
/// superior, o de la barra lateral con el celular girado.
const _destinos = [
  (icono: Icons.home, etiqueta: 'Inicio'),
  (icono: Icons.info_outline, etiqueta: 'Información'),
];
