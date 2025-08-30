package com.example.local_notif

import io.flutter.embedding.android.FlutterActivity

import io.flutter.plugin.common.MethodChannel
import java.util.TimeZone

class MainActivity: FlutterActivity() {
    private val CHANNEL = "app/timezone"

    override fun configureFlutterEngine(flutterEngine: io.flutter.embedding.engine.FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)

        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            if (call.method == "getLocalTimezone") {
                val tz = TimeZone.getDefault().id
                result.success(tz)
            } else {
                result.notImplemented()
            }
        }
    }
}