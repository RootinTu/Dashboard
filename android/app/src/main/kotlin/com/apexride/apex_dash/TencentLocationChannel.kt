package com.apexride.apex_dash

import android.content.Context
import android.os.Looper
import android.util.Log
import com.tencent.map.geolocation.TencentLocation
import com.tencent.map.geolocation.TencentLocationListener
import com.tencent.map.geolocation.TencentLocationManager
import com.tencent.map.geolocation.TencentLocationRequest
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

class TencentLocationChannel(
    context: Context,
    messenger: BinaryMessenger
) : MethodChannel.MethodCallHandler, TencentLocationListener {
    private val appContext = context.applicationContext
    private val channel = MethodChannel(messenger, CHANNEL_NAME)
    private var locationManager: TencentLocationManager? = null
    private var started = false

    init {
        channel.setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "start" -> result.success(start())
            "stop" -> {
                stop()
                result.success(null)
            }
            else -> result.notImplemented()
        }
    }

    private fun start(): Boolean {
        if (started) return true
        // Keep an optional SDK out of Activity startup. Load it only when the
        // Dart telemetry source actually requests location.
        val manager = locationManager ?: try {
            TencentLocationManager.setUserAgreePrivacy(true)
            TencentLocationManager.getInstance(appContext).also { locationManager = it }
        } catch (error: RuntimeException) {
            Log.e(TAG, "Tencent location initialization failed", error)
            return false
        } catch (error: LinkageError) {
            Log.e(TAG, "Tencent location native library unavailable", error)
            return false
        }
        val request = TencentLocationRequest.create().apply {
            interval = 3000
            requestLevel = TencentLocationRequest.REQUEST_LEVEL_ADMIN_AREA
            isAllowGPS = true
            isIndoorLocationMode = true
            locMode = TencentLocationRequest.HIGH_ACCURACY_MODE
        }

        val error = manager.requestLocationUpdates(request, this, Looper.getMainLooper())
        started = error == 0
        if (!started) {
            Log.e(TAG, "Tencent location start failed: $error")
        }
        return started
    }

    private fun stop() {
        locationManager?.removeUpdates(this)
        started = false
    }

    override fun onLocationChanged(location: TencentLocation?, error: Int, reason: String?) {
        if (error != TencentLocation.ERROR_OK || location == null) {
            Log.e(TAG, "Tencent location failed: error=$error, reason=$reason")
            return
        }

        channel.invokeMethod(
            "onLocationChanged",
            mapOf(
                "latitude" to location.latitude,
                "longitude" to location.longitude,
                "accuracy" to location.accuracy,
                "bearing" to location.bearing,
                "provider" to location.provider,
                "city" to location.city,
                "address" to location.address,
                "timestamp" to System.currentTimeMillis()
            )
        )
    }

    override fun onStatusUpdate(name: String?, status: Int, desc: String?) {
        Log.d(TAG, "Tencent location status: name=$name, status=$status, desc=$desc")
    }

    fun dispose() {
        stop()
        channel.setMethodCallHandler(null)
    }

    companion object {
        private const val CHANNEL_NAME = "com.apexride.apex_dash/location"
        private const val TAG = "TencentLocationChannel"
    }
}
