/// Cantidad mínima de caracteres de una contraseña.
///
/// Es la misma al iniciar sesión y al crear la cuenta.
const longitudMinimaContrasena = 8;

/// Devuelve el mensaje de error si [contrasena] es más corta que
/// [longitudMinimaContrasena], o null si alcanza.
String? validarLongitudContrasena(String contrasena) {
  if (contrasena.length >= longitudMinimaContrasena) return null;
  return 'Debe tener al menos $longitudMinimaContrasena caracteres';
}
