import 'package:flutter/foundation.dart';

/// Lo que la app **debe** hacer en cada plataforma: reglas de las tiendas
/// y decisiones de diseño.
///
/// Las reglas de las tiendas cambian con el tiempo y según el país: por
/// eso cada decisión vive en un solo lugar, con su motivo escrito.
///
/// La instancia verdadera se crea solo en `main.dart`; en las pruebas se
/// reemplaza por una falsa.
class Politicas {
  const Politicas();

  /// Si se ofrece el botón "Continuar con Google" en el login.
  ///
  /// En iOS y macOS no se ofrece: la regla 4.8 de la App Store exige que,
  /// si una app permite ingresar con una cuenta de otra empresa, también
  /// ofrezca "Iniciar sesión con Apple" o un equivalente, y la app todavía
  /// no lo tiene. Ahí se ingresa con correo y contraseña.
  bool get muestraIngresoConGoogle {
    if (kIsWeb) return true;
    return defaultTargetPlatform != TargetPlatform.iOS &&
        defaultTargetPlatform != TargetPlatform.macOS;
  }
}
