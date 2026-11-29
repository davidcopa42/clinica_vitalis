import 'dart:io';

import 'package:flutter/widgets.dart';

/// Imagen para el avatar del paciente, o null si no hay ninguna.
///
/// La foto que sacó o eligió en el teléfono ([rutaLocal]) tiene prioridad
/// sobre la de su cuenta ([url]).
ImageProvider? imagenDePerfil({String? rutaLocal, String? url}) {
  if (rutaLocal != null && rutaLocal.isNotEmpty) {
    return FileImage(File(rutaLocal));
  }
  if (url != null && url.isNotEmpty) return NetworkImage(url);
  return null;
}
