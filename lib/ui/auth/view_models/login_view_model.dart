import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/perfil_repository.dart';
import '../../../domain/models/paciente.dart';
import '../../core/estado_carga.dart';

/// Estado y lógica de la pantalla de inicio de sesión.
///
/// Inicia sesión con correo y contraseña o con Google; con Google, si la
/// cuenta es nueva, le crea el perfil inicial.
class LoginViewModel extends ChangeNotifier {
  /// Nombre del perfil cuando la cuenta de Google no informa uno.
  static const _nombrePorDefecto = 'Sin nombre';

  LoginViewModel({
    required AuthRepository authRepository,
    required PerfilRepository perfilRepository,
  })  : _authRepo = authRepository,
        _perfilRepo = perfilRepository;

  EstadoCarga _estadoCarga = EstadoCarga.inicial;
  String? _mensajeError;
  bool _esNuevoUsuario = false;

  EstadoCarga get estadoCarga => _estadoCarga;
  String? get mensajeError => _mensajeError;
  bool get esNuevoUsuario => _esNuevoUsuario;

  final AuthRepository _authRepo;
  final PerfilRepository _perfilRepo;

  Future<void> iniciarSesion(String correo, String contrasena) async {
    _estadoCarga = EstadoCarga.cargando;
    _mensajeError = null;
    notifyListeners();

    try {
      await _authRepo.iniciarConCorreo(correo, contrasena);

      _estadoCarga = EstadoCarga.exito;
    } on AuthException catch (error) {
      _estadoCarga = EstadoCarga.error;
      _mensajeError = error.mensaje;
    } catch (_) {
      _estadoCarga = EstadoCarga.error;
      _mensajeError = 'Ocurrió un error inesperado. Probá de nuevo.';
    } finally {
      notifyListeners();
    }
  }

  Future<void> iniciarSesionConGoogle() async {
    _estadoCarga = EstadoCarga.cargando;
    _mensajeError = null;
    notifyListeners();

    try {
      final usuario = await _authRepo.iniciarConGoogle();
      if (usuario == null) {
        _estadoCarga = EstadoCarga.inicial;
        notifyListeners();
        return;
      }

      final tienePerfil = await _perfilRepo.existePerfil(usuario.uid);

      if (!tienePerfil) {
        _esNuevoUsuario = true;
        final pacienteNuevo = Paciente(
          uid: usuario.uid,
          nombre: usuario.nombreVisible ?? _nombrePorDefecto,
          apellido: '',
          correo: usuario.correo ?? '',
          telefono: usuario.telefono ?? '',
          obraSocial: '',
        );
        await _perfilRepo.guardarPerfil(usuario.uid, pacienteNuevo);
      } else {
        _esNuevoUsuario = false;
      }

      _estadoCarga = EstadoCarga.exito;
    } on AuthException catch (error) {
      _estadoCarga = EstadoCarga.error;
      _mensajeError = 'No se pudo iniciar sesión con Google: ${error.mensaje}';
    } catch (_) {
      _estadoCarga = EstadoCarga.error;
      _mensajeError = 'No se pudo iniciar sesión con Google. Probá de nuevo.';
    } finally {
      notifyListeners();
    }
  }
}
