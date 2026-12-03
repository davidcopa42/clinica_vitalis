import 'package:flutter/foundation.dart';

/// Lo que el dispositivo o la plataforma **puede** hacer.
///
/// Las pantallas preguntan con estos nombres en lugar de usar
/// `Platform.isAndroid` y similares: así se lee el motivo de cada decisión
/// y, si cambia, se cambia en un solo lugar. Se usa
/// [defaultTargetPlatform] y no `dart:io`, que no existe en la web.
///
/// La instancia verdadera se crea solo en `main.dart`; en las pruebas se
/// reemplaza por una falsa.
class Capacidades {
  const Capacidades();

  /// Si el dispositivo tiene cámara para sacar la foto de perfil.
  ///
  /// Simplificación: decide según la plataforma. Una app más completa le
  /// preguntaría al plugin de cámara, porque hay tablets sin cámara y
  /// computadoras con cámara web.
  bool get tieneCamara => _esCelular;

  /// Si se pueden programar los recordatorios de turno.
  ///
  /// `NotificacionesService` solo configura Android (el canal y
  /// `AndroidInitializationSettings`). Para iOS falta configurar
  /// `DarwinInitializationSettings` y pedir el permiso propio de iOS.
  bool get admiteRecordatorios => _esAndroid;

  /// Si se pueden registrar tareas periódicas en segundo plano, como la
  /// limpieza diaria de turnos vencidos.
  ///
  /// En iOS las tareas periódicas necesitan configurar BGTaskScheduler en
  /// Xcode, y el proyecto todavía no lo tiene.
  bool get admiteTareasPeriodicas => _esAndroid;

  bool get _esAndroid =>
      !kIsWeb && defaultTargetPlatform == TargetPlatform.android;

  bool get _esCelular {
    if (kIsWeb) return false;
    return defaultTargetPlatform == TargetPlatform.android ||
        defaultTargetPlatform == TargetPlatform.iOS;
  }
}
