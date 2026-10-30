package com.apexride.apex_dash

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var locationChannel: TencentLocationChannel? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        // The fixed drawing needs no device, media, location, or JNI plugins.
        // This must happen before super registers the generated plugin list.
        if (BuildConfig.REFERENCE_PREVIEW) return

        super.configureFlutterEngine(flutterEngine)
        locationChannel = TencentLocationChannel(
            context = applicationContext,
            messenger = flutterEngine.dartExecutor.binaryMessenger
        )
    }

    override fun onDestroy() {
        locationChannel?.dispose()
        locationChannel = null
        super.onDestroy()
    }
}
