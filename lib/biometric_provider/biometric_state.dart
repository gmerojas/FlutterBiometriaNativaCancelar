// Estados posibles
enum Estado { inicial, success, failed, cancel, error }

class BiometricState {
  final Estado estado;
  final String mensaje;
  final int fallos;

  BiometricState({
    required this.estado,
    this.mensaje = 'Inicio',
    this.fallos = 0,
  });

  BiometricState copyWith({Estado? estado, String? mensaje, int? fallos}) {
    return BiometricState(
      estado: estado ?? this.estado,
      mensaje: mensaje ?? this.mensaje,
      fallos: fallos ?? this.fallos,
    );
  }
}
