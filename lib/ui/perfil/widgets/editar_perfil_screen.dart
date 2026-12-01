import 'package:flutter/material.dart';

import '../../../domain/models/paciente.dart';
import '../../core/formato.dart';
import '../view_models/datos_formulario_perfil.dart';
import '../view_models/perfil_view_model.dart';
import 'formulario_perfil.dart';
import 'limites_fecha_nacimiento.dart';

/// Pantalla para editar los datos del perfil del paciente.
///
/// Solo maneja los campos del formulario; armar y guardar el perfil es
/// trabajo de [PerfilViewModel].
class EditarPerfilScreen extends StatefulWidget {
  final String uid;

  /// Perfil tal como está antes de editarlo.
  final Paciente paciente;
  final PerfilViewModel viewModel;

  const EditarPerfilScreen(
      {super.key,
      required this.uid,
      required this.paciente,
      required this.viewModel});

  @override
  State<EditarPerfilScreen> createState() => _EditarPerfilScreenState();
}

class _EditarPerfilScreenState extends State<EditarPerfilScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nombreController;
  late final TextEditingController _apellidoController;
  late final TextEditingController _dniController;
  late final TextEditingController _fechaNacimientoController;
  late final TextEditingController _telefonoController;
  late final TextEditingController _numeroAfiliadoController;

  late String _obraSocialSeleccionada;
  DateTime? _fechaSeleccionada;

  @override
  void initState() {
    super.initState();
    final paciente = widget.paciente;
    _nombreController = TextEditingController(text: paciente.nombre);
    _apellidoController = TextEditingController(text: paciente.apellido);
    _dniController = TextEditingController(text: paciente.dni);
    _telefonoController = TextEditingController(text: paciente.telefono);
    _numeroAfiliadoController =
        TextEditingController(text: paciente.numeroAfiliado ?? '');

    _obraSocialSeleccionada = widget.viewModel.obraSocialParaEditar(paciente);

    _fechaSeleccionada = paciente.fechaNacimiento;
    final fecha = _fechaSeleccionada;
    _fechaNacimientoController =
        TextEditingController(text: fecha == null ? '' : formatearFecha(fecha));
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _apellidoController.dispose();
    _dniController.dispose();
    _fechaNacimientoController.dispose();
    _telefonoController.dispose();
    _numeroAfiliadoController.dispose();
    super.dispose();
  }

  Future<void> _seleccionarFecha(BuildContext context) async {
    final DateTime? seleccion = await showDatePicker(
      context: context,
      initialDate: _fechaSeleccionada ??
          DateTime.now().subtract(antiguedadSugeridaNacimiento),
      firstDate: primeraFechaNacimiento,
      lastDate: DateTime.now(),
    );

    if (seleccion != null && seleccion != _fechaSeleccionada) {
      setState(() {
        _fechaSeleccionada = seleccion;
        _fechaNacimientoController.text = formatearFecha(seleccion);
      });
    }
  }

  Future<void> _guardarCambios() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final error = await widget.viewModel.guardarCambios(
      widget.uid,
      widget.paciente,
      DatosFormularioPerfil(
        nombre: _nombreController.text,
        apellido: _apellidoController.text,
        dni: _dniController.text,
        fechaNacimiento: _fechaSeleccionada,
        telefono: _telefonoController.text,
        obraSocial: _obraSocialSeleccionada,
        numeroAfiliado: _numeroAfiliadoController.text,
      ),
    );
    if (!mounted) return;

    final mensajero = ScaffoldMessenger.of(context);
    if (error != null) {
      mensajero.showSnackBar(SnackBar(content: Text(error)));
      return;
    }
    Navigator.pop(context);
    mensajero.showSnackBar(
      const SnackBar(content: Text('Perfil actualizado correctamente')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Editar Perfil')),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Center(
          child: SingleChildScrollView(
            child: ListenableBuilder(
              listenable: widget.viewModel,
              builder: (context, _) => FormularioPerfil(
                formKey: _formKey,
                nombreController: _nombreController,
                apellidoController: _apellidoController,
                dniController: _dniController,
                fechaNacimientoController: _fechaNacimientoController,
                telefonoController: _telefonoController,
                obraSocialValue: _obraSocialSeleccionada,
                onObraSocialChanged: (nuevoValor) {
                  if (nuevoValor != null) {
                    setState(() => _obraSocialSeleccionada = nuevoValor);
                  }
                },
                numeroAfiliadoController: _numeroAfiliadoController,
                onTapFecha: () => _seleccionarFecha(context),
                onGuardar: _guardarCambios,
                estaGuardando: widget.viewModel.estaGuardando,
                textoBoton: 'Guardar Cambios',
              ),
            ),
          ),
        ),
      ),
    );
  }
}
