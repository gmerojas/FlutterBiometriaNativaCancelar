package com.example.flutter_bio_2

import android.os.Bundle
import androidx.core.content.ContextCompat
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import io.flutter.plugin.common.EventChannel
import androidx.biometric.BiometricPrompt
import android.os.Handler
import android.os.Looper

class MainActivity : FlutterFragmentActivity() {
    private val METHOD_CHANNEL = "biometric_channel"
    private val EVENT_CHANNEL = "biometric_event_channel"

    private var eventSink: EventChannel.EventSink? = null
    private lateinit var biometricPrompt: BiometricPrompt


    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        // Método para iniciar la biometría
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, METHOD_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "startBiometric") {
                startBiometric(result)
            } else {
                result.notImplemented()
            }
        }

        // Canal para enviar eventos a Flutter (intento fallido)
        EventChannel(flutterEngine.dartExecutor.binaryMessenger, EVENT_CHANNEL).setStreamHandler(object: EventChannel.StreamHandler{
            override fun onListen(arguments: Any?, events: EventChannel.EventSink?) {
                eventSink = events
            }

            override fun onCancel(arguments: Any?) {
                eventSink = null
            }
        })
    }

    

    private fun startBiometric(result: MethodChannel.Result) {
        val executor = ContextCompat.getMainExecutor(this)

        biometricPrompt = BiometricPrompt(this, executor, object : BiometricPrompt.AuthenticationCallback() {
            
            override fun onAuthenticationError(errorCode: Int, errString: CharSequence) {
                result.error(errorCode.toString(), errString.toString(), null)
            }

            override fun onAuthenticationFailed() {
                eventSink?.success("onAuthFailed")
                //result.success("onAuthSuccess")

                //biometricPrompt.cancelAuthentication()
                // Reiniciar biometría con retraso
                Handler(Looper.getMainLooper()).postDelayed({
                    biometricPrompt.cancelAuthentication()
                    //startBiometric(result) // tu función que inicia el prompt
                }, 300)
            }

            override fun onAuthenticationSucceeded(authResult: BiometricPrompt.AuthenticationResult) {
                result.success("onAuthSuccess")
            }
        })

        val promptInfo = BiometricPrompt.PromptInfo.Builder()
            .setTitle("Autenticación Biométrica")
            .setSubtitle("Usa tu huella para continuar")
            .setNegativeButtonText("Cancelar")
            .build()

        biometricPrompt.authenticate(promptInfo)
    }
}
