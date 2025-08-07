import 'package:flutter/material.dart';
import 'package:flutter_bio_2/biometric_provider/biometric_provider.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class MyHomePage extends ConsumerWidget {
  const MyHomePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final estado = ref.watch(biometricProvider);
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text('Demo'),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            ElevatedButton(
              onPressed: () async {
                ref.read(biometricProvider.notifier).iniciarBiometria();
              },
              child: Text("iniciarBiometria"),
            ),
            Text(
              "${estado.estado} - ${estado.mensaje}",
              style: TextStyle(fontSize: 14),
            ),
            Text(
              "Intentos fallidos: ${estado.fallos}",
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}
