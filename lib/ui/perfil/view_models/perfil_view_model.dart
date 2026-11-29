import 'package:clinica_vitalis/data/repositories/auth_repository.dart';
import 'package:clinica_vitalis/data/repositories/foto_perfil_repository.dart';
import 'package:clinica_vitalis/data/repositories/perfil_repository.dart';
import 'package:clinica_vitalis/domain/models/obra_social.dart';
import 'package:clinica_vitalis/domain/models/origen_foto.dart';
import 'package:clinica_vitalis/domain/models/paciente.dart';
import 'package:clinica_vitalis/ui/core/formato.dart';
import 'package:flutter/foundation.dart';

/// Estado y lógica de la pantalla Mi perfil y de Editar perfil.
class PerfilViewModel extends ChangeNotifier {
  final PerfilRepository _perfilRepo;
  final AuthRepository _authRepo;
  final FotoPerfilRepository _fotoPerfilRepo;

  Paciente? _paciente;
  bool _estaCargando = false;
  String? _fotoLocal;
  bool _estaCambiandoFoto = false;

  /// Si ya se llamó a [dispose]. La cámara puede quedar abierta un rato, y
  /// al volver no hay que avisar a una pantalla que ya no existe.
  bool _descartado = false;

  PerfilViewModel({
    required PerfilRepository repository,
    required AuthRepository authRepository,
    required FotoPerfilRepository fotoPerfilRepository,
  })  : _perfilRepo = repository,
        _authRepo = authRepository,
        _fotoPerfilRepo = fotoPerfilRepository;

  /// Perfil cargado, o null si todavía no se cargó o no existe.
  Paciente? get paciente => _paciente;
  bool get estaCargando => _estaCargando;

  /// Foto de la cuenta, o null si no tiene.
  String? get fotoUrl => _authRepo.usuarioActual?.fotoUrl;

  /// Ruta de la foto que sacó o eligió el paciente, o null si no hay.
  /// Tiene prioridad sobre [fotoUrl].
  String? get fotoLocal => _fotoLocal;

  /// Si se está abriendo la cámara o guardando la foto.
  bool get estaCambiandoFoto => _estaCambiandoFoto;

  /// Correo de la cuenta para mostrar.
  String get correoActual =>
      _authRepo.usuarioActual?.correo ?? 'Sin correo electrónico';

  static const _sinDato = 'No registrado';

  String get nombreCompletoTexto =>
      _textoODefecto(_paciente?.nombreCompleto.trim());

  String get dniTexto => _textoODefecto(_paciente?.dni);

  String get telefonoTexto => _textoODefecto(_paciente?.telefono);

  /// Fecha de nacimiento con formato dd/mm/aaaa.
  String get fechaNacimientoTexto {
    final fecha = _paciente?.fechaNacimiento;
    return fecha == null ? _sinDato : formatearFecha(fecha);
  }

  /// Obra social; con el número de afiliado si no es Particular.
  String get obraSocialTexto {
    final obraSocial = _paciente?.obraSocial;
    final numeroAfiliado = _paciente?.numeroAfiliado;
    if (obraSocial == null || obraSocial.isEmpty) return _sinDato;
    if (obraSocial == obraSocialParticular ||
        numeroAfiliado == null ||
        numeroAfiliado.isEmpty) {
      return obraSocial;
    }
    return '$obraSocial (Nº $numeroAfiliado)';
  }

  String _textoODefecto(String? texto) =>
      (texto == null || texto.isEmpty) ? _sinDato : texto;

  Future<void> cargarPerfil(String uid) async {
    if (_paciente == null) {
      _estaCargando = true;
      notifyListeners();
    }

    try {
      _paciente = await _perfilRepo.obtenerPerfil(uid);
      _fotoLocal = await _fotoPerfilRepo.obtenerFoto(uid);
    } catch (_) {
      // Se conservan los datos anteriores; la pantalla no muestra error.
    } finally {
      _estaCargando = false;
      notifyListeners();
    }
  }

  /// Guarda el perfil actualizado en el documento [uid] y lo vuelve a cargar.
  Future<void> actualizarPerfil(String uid, Paciente actualizado) async {
    await _perfilRepo.guardarPerfil(uid, actualizado.toMap());
    await cargarPerfil(uid);
  }

  /// Abre la cámara o la galería y guarda la foto elegida.
  ///
  /// Devuelve null si salió bien o el paciente canceló, o el mensaje de
  /// error para mostrar.
  Future<String?> cambiarFoto(String uid, OrigenFoto origen) async {
    if (_estaCambiandoFoto) return null;
    _estaCambiandoFoto = true;
    notifyListeners();

    try {
      final rutaNueva = await _fotoPerfilRepo.cambiarFoto(uid, origen);
      if (rutaNueva != null) _fotoLocal = rutaNueva;
      return null;
    } on FotoPerfilException catch (error) {
      return error.mensaje;
    } finally {
      _estaCambiandoFoto = false;
      if (!_descartado) notifyListeners();
    }
  }

  Future<void> cerrarSesion() async {
    await _authRepo.cerrarSesion();
  }

  @override
  void dispose() {
    _descartado = true;
    super.dispose();
  }
}
