import 'package:flutter/material.dart';

/// Campo de contraseña con un botón de ojo para mostrar u ocultar la clave.
///
/// Arranca oculta. Que se vea o no es estado de la vista, no del
/// ViewModel: por eso el widget lo guarda él mismo.
class CampoContrasena extends StatefulWidget {
  const CampoContrasena({
    super.key,
    required this.controller,
    this.etiqueta = 'Contraseña',
    this.icono = Icons.lock,
    this.validator,
  });

  final TextEditingController controller;
  final String etiqueta;
  final IconData icono;
  final FormFieldValidator<String>? validator;

  @override
  State<CampoContrasena> createState() => _CampoContrasenaState();
}

class _CampoContrasenaState extends State<CampoContrasena> {
  bool _estaOculta = true;

  void _alternarVisibilidad() {
    setState(() => _estaOculta = !_estaOculta);
  }

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      controller: widget.controller,
      obscureText: _estaOculta,
      enableSuggestions: false,
      autocorrect: false,
      decoration: InputDecoration(
        labelText: widget.etiqueta,
        border: const OutlineInputBorder(),
        prefixIcon: Icon(widget.icono),
        suffixIcon: IconButton(
          icon: Icon(_estaOculta ? Icons.visibility : Icons.visibility_off),
          tooltip: _estaOculta ? 'Mostrar contraseña' : 'Ocultar contraseña',
          onPressed: _alternarVisibilidad,
        ),
      ),
      validator: widget.validator,
    );
  }
}
