import 'package:flutter/services.dart';

class BiometricService {
  static const _methodChannel = MethodChannel('biometric_channel');
  static const _eventChannel = EventChannel('biometric_event_channel');

  static Stream<String> get events =>
      _eventChannel.receiveBroadcastStream().map((e) => e as String);

  static Future<String> authenticate() async {
    try {
      final result = await _methodChannel.invokeMethod('startBiometric');
      if (result == 'onAuthSuccess') {
        return '0';
      } else {
        return '-1';
      }
    } on PlatformException catch (e) {
      return e.message ?? '-1';
    }
  }

  static String traduceError(String? codeError) {
    String mensaje = 'Error desconocido';
    switch (codeError) {
      case '-2':
        mensaje =
            'La funcionalidad biométrica no está soportada en el dispositivo para la operación requerida.';
        break;
      case '-1':
        mensaje = 'El estado biométrico no se puede determinar.';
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
