import 'dart:async';

import 'package:flutter_bio_2/biometric_service.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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

class BiometricNotifier extends StateNotifier<BiometricState> {
  StreamSubscription<String>? _subscription;

  /*
   * constructor
   */
  BiometricNotifier() : super(BiometricState(estado: Estado.inicial)) {
    _subscription = BiometricService.events.listen((event) {
      // Aquí puedes manejar los eventos del stream
      // Por ejemplo, actualizar el estado según el evento
      if (event == "onAuthFailed") {
        state = state.copyWith(fallos: state.fallos + 1);
      }
    });
  }

  /*
   * Inicio de biometria 
   */
  Future<void> iniciarBiometria() async {
    try {
      state = state.copyWith(estado: Estado.inicial, mensaje: '');

      final result = await BiometricService.authenticate();
      print('Biometria: $result');
      switch (result) {
        case '0':
          state = state.copyWith(
            estado: Estado.success,
            mensaje: traduceError(result),
            fallos: 0,
          );
          break;
        case '5':
        case '10':
        case '13':
          state = state.copyWith(
            estado: Estado.cancel,
            mensaje: traduceError(result),
          );
          break;
        default:
          state = state.copyWith(
            estado: Estado.error,
            mensaje: traduceError(result),
          );
      }
    } catch (e) {
      state = state.copyWith(estado: Estado.error, mensaje: e.toString());
    }
  }

  /*
   * Limpieza de recursos
   */
  @override
  void dispose() {
    _subscription?.cancel();
    super.dispose();
  }

  String traduceError(String? codeError) {
    String mensaje = 'Error desconocido';
    switch (codeError) {
      case '-2':
        mensaje =
            'La funcionalidad biométrica no está soportada en el dispositivo para la operación requerida.';
        break;
      case '-1':
        mensaje = 'El estado biométrico no se puede determinar.';
        break;
      case '0':
        mensaje = 'Proceso exitoso.';
        break;
      case '1':
        mensaje =
            'El hardware biométrico no está disponible actualmente (ocupado o fallando).';
        break;
      case '5':
        mensaje = 'Se canceló la operación de huella dactilar.';
        break;
      case '7':
      case '9':
        mensaje =
            'Demasiados intentos. Utiliza el bloqueo de pantalla en su lugar.';
        break;
      case '10':
      case '13':
        mensaje = 'Proceso cancelado.';
        break;
      case '11':
        mensaje = 'No se tiene ningún dato biométrico registrado.';
        break;
      case '12':
        mensaje = 'El dispositivo no tiene hardware biométrico.';
        break;
      case '15':
        mensaje =
            'El hardware requiere actualización de seguridad para poder usar biometría.';
        break;
      default:
        mensaje = 'Error desconocido $codeError';
    }
    return mensaje;
  }
}

/*
 * Provider
 */
final biometricProvider =
    StateNotifierProvider.autoDispose<BiometricNotifier, BiometricState>((ref) {
      return BiometricNotifier();
    });
