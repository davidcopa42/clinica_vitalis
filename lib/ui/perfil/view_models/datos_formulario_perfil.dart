/// Lo que el paciente escribió en el formulario de Editar perfil, tal como
/// está en los campos (sin recortar espacios).
///
/// El ViewModel es quien lo limpia y arma el `Paciente` a guardar.
class DatosFormularioPerfil {
  const DatosFormularioPerfil({
    required this.nombre,
    required this.apellido,
    required this.dni,
    required this.fechaNacimiento,
    required this.telefono,
    required this.obraSocial,
    required this.numeroAfiliado,
  });

  final String nombre;
  final String apellido;
  final String dni;

  /// Fecha elegida en el calendario, o null si no se eligió otra.
  final DateTime? fechaNacimiento;
  final String telefono;
  final String obraSocial;
  final String numeroAfiliado;
}
