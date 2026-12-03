import 'package:flutter/material.dart';

import '../../../domain/models/origen_foto.dart';

/// Menú inferior para elegir si la foto de perfil sale de la cámara o de la
/// galería.
class SelectorOrigenFoto {
  const SelectorOrigenFoto._();

  /// Muestra el menú y devuelve el origen elegido, o null si se cerró sin
  /// elegir.
  ///
  /// La opción "Tomar foto" aparece solo si [permiteCamara].
  static Future<OrigenFoto?> elegir(
    BuildContext context, {
    required bool permiteCamara,
  }) {
    return showModalBottomSheet<OrigenFoto>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (permiteCamara)
              ListTile(
                leading: const Icon(Icons.photo_camera),
                title: const Text('Tomar foto'),
                onTap: () => Navigator.pop(context, OrigenFoto.camara),
              ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, OrigenFoto.galeria),
            ),
          ],
        ),
      ),
    );
  }
}
