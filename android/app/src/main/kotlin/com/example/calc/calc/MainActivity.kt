package com.example.calc.calc

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        flutterEngine.plugins.add(CasAdPlugin())
        // Voice input intentionally removed.
        // Reasons:
        // - Huawei devices without GMS
        // - APK size constraints
        // - Runtime download not allowed
        // Decision: product does NOT support voice input.
    }
}
