import 'package:flutter/material.dart';

import '../../core/imagen_perfil.dart';

/// Foto del usuario en la barra superior o en la barra lateral; sin foto
/// muestra un ícono.
class AvatarUsuario extends StatelessWidget {
  const AvatarUsuario({
    super.key,
    this.rutaLocal,
    required this.fotoUrl,
    required this.alTocar,
    this.margen = const EdgeInsets.only(right: 16.0),
  });

  /// Foto sacada o elegida en el teléfono; tiene prioridad sobre [fotoUrl].
  final String? rutaLocal;

  /// Foto de la cuenta, o null para el ícono genérico.
  final String? fotoUrl;
  final VoidCallback alTocar;

  /// Espacio alrededor del avatar; por defecto, el de la barra superior.
  final EdgeInsetsGeometry margen;

  @override
  Widget build(BuildContext context) {
    final imagen = imagenDePerfil(rutaLocal: rutaLocal, url: fotoUrl);
    return Padding(
      padding: margen,
      child: GestureDetector(
        onTap: alTocar,
        child: CircleAvatar(
          radius: 18,
          backgroundColor: Colors.blue.shade100,
          backgroundImage: imagen,
          child: imagen == null
              ? const Icon(Icons.person, color: Colors.blue, size: 20)
              : null,
        ),
      ),
    );
  }
}
