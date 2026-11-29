import 'package:flutter/material.dart';

import '../../core/imagen_perfil.dart';

/// Foto de perfil grande que se toca para cambiarla.
///
/// Muestra un ícono de cámara en la esquina y, mientras se guarda la foto
/// nueva, un indicador de carga encima.
class AvatarEditable extends StatelessWidget {
  const AvatarEditable({
    super.key,
    required this.rutaLocal,
    required this.fotoUrl,
    required this.estaCambiando,
    required this.alTocar,
  });

  static const _radio = 50.0;
  static const _radioInsignia = 16.0;

  /// Foto sacada o elegida en el teléfono; tiene prioridad sobre [fotoUrl].
  final String? rutaLocal;
  final String? fotoUrl;
  final bool estaCambiando;
  final VoidCallback alTocar;

  @override
  Widget build(BuildContext context) {
    final imagen = imagenDePerfil(rutaLocal: rutaLocal, url: fotoUrl);
    return Semantics(
      button: true,
      label: 'Cambiar foto de perfil',
      child: GestureDetector(
        onTap: estaCambiando ? null : alTocar,
        child: Stack(
          alignment: Alignment.center,
          children: [
            CircleAvatar(
              radius: _radio,
              backgroundColor: Colors.blue.shade100,
              backgroundImage: imagen,
              child: imagen == null
                  ? const Icon(Icons.person, size: _radio, color: Colors.blue)
                  : null,
            ),
            if (estaCambiando) const CircularProgressIndicator(),
            const Positioned(
              right: 0,
              bottom: 0,
              child: CircleAvatar(
                radius: _radioInsignia,
                backgroundColor: Colors.blue,
                child: Icon(
                  Icons.photo_camera,
                  size: _radioInsignia,
                  color: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
