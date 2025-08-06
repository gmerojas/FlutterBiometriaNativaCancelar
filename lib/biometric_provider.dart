import 'package:flutter_riverpod/flutter_riverpod.dart';

// Estados posibles
enum Estado { inicial, cargando, cargado, error }

class BiometricState {
  final Estado estado;
  final String mensaje;

  BiometricState({required this.estado, this.mensaje = ''});

  BiometricState copyWith({Estado? estado, String? mensaje}) {
    return BiometricState(
      estado: estado ?? this.estado,
      mensaje: mensaje ?? this.mensaje,
    );
  }
}

class BiometricNotifier extends StateNotifier<BiometricState> {
  BiometricNotifier() : super(BiometricState(estado: Estado.inicial));

  Future<void> cargarUsuarios() async {
    try {
      state = state.copyWith(estado: Estado.cargando);

      state = state.copyWith(estado: Estado.cargado);
    } catch (e) {
      state = state.copyWith(estado: Estado.error, mensaje: e.toString());
    }
  }
}

final usuarioProvider =
    StateNotifierProvider<BiometricNotifier, BiometricState>((ref) {
      return BiometricNotifier();
    });
