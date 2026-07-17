package com.apexride.apex_dash

import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import com.tencent.map.geolocation.TencentLocationManager

class MainActivity : FlutterActivity() {
    private var locationChannel: TencentLocationChannel? = null

    override fun onCreate(savedInstanceState: Bundle?) {
        TencentLocationManager.setUserAgreePrivacy(true)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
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
