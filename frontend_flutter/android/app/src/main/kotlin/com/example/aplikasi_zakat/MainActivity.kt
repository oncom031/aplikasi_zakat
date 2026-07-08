package com.example.aplikasi_zakat

import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        
        // Handle Android 10+ (API 29+) edge-to-edge display
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            window.decorView.systemUiVisibility = (
                window.decorView.systemUiVisibility
                // Keep status bar and navigation bar visible but transparent
            )
        }
    }
}
