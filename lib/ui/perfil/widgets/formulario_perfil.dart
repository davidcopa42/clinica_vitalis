import 'package:flutter/material.dart';

import '../../../domain/models/obra_social.dart';

/// Formulario con los datos personales del paciente y sus validaciones.
///
/// Lo comparten Completar perfil y Editar perfil; los controladores y el
/// guardado los maneja cada pantalla.
class FormularioPerfil extends StatelessWidget {
  static final _patronDni = RegExp(r'^\d{7,8}$');
  static final _patronTelefono = RegExp(r'^\d{8,15}$');

  final GlobalKey<FormState> formKey;
  final TextEditingController nombreController;
  final TextEditingController apellidoController;
  final TextEditingController dniController;
  final TextEditingController fechaNacimientoController;
  final TextEditingController telefonoController;
  final String obraSocialValue;
  final ValueChanged<String?> onObraSocialChanged;
  final TextEditingController numeroAfiliadoController;
  final VoidCallback onTapFecha;
  final VoidCallback onGuardar;
  final bool estaGuardando;
  final String textoBoton;

  const FormularioPerfil({
    super.key,
    required this.formKey,
    required this.nombreController,
    required this.apellidoController,
    required this.dniController,
    required this.fechaNacimientoController,
    required this.telefonoController,
    required this.obraSocialValue,
    required this.onObraSocialChanged,
    required this.numeroAfiliadoController,
    required this.onTapFecha,
    required this.onGuardar,
    this.estaGuardando = false,
    this.textoBoton = 'Guardar Cambios',
  });

  @override
  Widget build(BuildContext context) {
    return Form(
      key: formKey,
      child: Column(
        children: [
          TextFormField(
            controller: nombreController,
            decoration: const InputDecoration(
              labelText: 'Nombre',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person),
            ),
            validator: (valor) =>
                valor == null || valor.isEmpty ? 'Requerido' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: apellidoController,
            decoration: const InputDecoration(
              labelText: 'Apellido',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.person_outline),
            ),
            validator: (valor) =>
                valor == null || valor.isEmpty ? 'Requerido' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: dniController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              labelText: 'DNI',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.badge),
            ),
            validator: (valor) {
              if (valor == null || valor.isEmpty) {
                return 'Ingrese su DNI';
              }
              if (!_patronDni.hasMatch(valor)) {
                return 'Debe tener 7 u 8 dígitos';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: fechaNacimientoController,
            readOnly: true,
            onTap: onTapFecha,
            decoration: const InputDecoration(
              labelText: 'Fecha de Nacimiento',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.calendar_today),
            ),
            validator: (valor) =>
                valor == null || valor.isEmpty ? 'Requerido' : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: telefonoController,
            keyboardType: TextInputType.phone,
            decoration: const InputDecoration(
              labelText: 'Teléfono de contacto',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.phone),
            ),
            validator: (valor) {
              if (valor == null || valor.isEmpty) {
                return 'Ingrese su teléfono';
              }
              if (!_patronTelefono.hasMatch(valor)) {
                return 'Debe tener entre 8 y 15 dígitos';
              }
              return null;
            },
          ),
          const SizedBox(height: 16),
          DropdownButtonFormField<String>(
            initialValue: obraSocialValue,
            decoration: const InputDecoration(
              labelText: 'Obra Social / Prepaga',
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.medical_services),
            ),
            items: [
              for (final obraSocial in obrasSocialesDisponibles)
                DropdownMenuItem(value: obraSocial, child: Text(obraSocial)),
            ],
            onChanged: onObraSocialChanged,
          ),
          const SizedBox(height: 16),
          if (obraSocialValue != obraSocialParticular)
            Padding(
              padding: const EdgeInsets.only(bottom: 16.0),
              child: TextFormField(
                controller: numeroAfiliadoController,
                decoration: const InputDecoration(
                  labelText: 'Número de Afiliado',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.credit_card),
                ),
                validator: (valor) =>
                    valor == null || valor.isEmpty ? 'Requerido' : null,
              ),
            ),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: estaGuardando ? null : onGuardar,
              child: estaGuardando
                  ? const CircularProgressIndicator(color: Colors.white)
                  : Text(textoBoton, style: const TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
