import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth_repository.dart';
import '../../../data/repositories/perfil_repository.dart';
import '../../../domain/models/obra_social.dart';
import '../../../domain/models/paciente.dart';
import '../../core/estado_carga.dart';

/// Estado y lógica de la pantalla Crear cuenta.
///
/// Registra la cuenta con correo y contraseña, guarda el nombre visible y
/// crea el perfil inicial del paciente.
class CrearCuentaViewModel extends ChangeNotifier {
  CrearCuentaViewModel({
    required AuthRepository authRepository,
    required PerfilRepository perfilRepository,
  })  : _authRepo = authRepository,
        _perfilRepo = perfilRepository;

  EstadoCarga _estadoCarga = EstadoCarga.inicial;
  String? _mensajeError;

  EstadoCarga get estadoCarga => _estadoCarga;
  String? get mensajeError => _mensajeError;

  final AuthRepository _authRepo;
  final PerfilRepository _perfilRepo;

  Future<void> registrarUsuario({
    required String nombre,
    required String apellido,
    required String correo,
    required String contrasena,
  }) async {
    _estadoCarga = EstadoCarga.cargando;
    _mensajeError = null;
    notifyListeners();

    try {
      await _authRepo.registrarConCorreo(correo, contrasena);

      await _authRepo
          .actualizarNombreVisible('${nombre.trim()} ${apellido.trim()}');

      final uid = _authRepo.uidActual;

      if (uid != null) {
        final pacienteNuevo = Paciente(
          uid: uid,
          nombre: nombre.trim(),
          apellido: apellido.trim(),
          correo: correo.trim(),
          obraSocial: obraSocialParticular,
          numeroAfiliado: '',
          fotoUrl: '',
        );
        await _perfilRepo.guardarPerfil(uid, pacienteNuevo);

        await _authRepo.enviarVerificacion();
      }

      _estadoCarga = EstadoCarga.exito;
    } on AuthException catch (error) {
      _estadoCarga = EstadoCarga.error;
      _mensajeError = error.mensaje;
    } catch (error) {
      _estadoCarga = EstadoCarga.error;
      _mensajeError = 'Ocurrió un error inesperado al registrarse.';
    } finally {
      notifyListeners();
    }
  }
}
