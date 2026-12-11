package com.myteam.myteam

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

class MainActivity : FlutterActivity() {

    private val channelName = "com.myteam.myteam/interactive_notif"
    private var methodChannel: MethodChannel? = null
    private var pendingTapData: Map<String, String>? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        pendingTapData = extractTapData(intent)

        methodChannel = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, channelName).apply {
            setMethodCallHandler { call, result ->
                if (call.method == "getInitialTapData") {
                    result.success(pendingTapData)
                    pendingTapData = null
                } else {
                    result.notImplemented()
                }
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        val data = extractTapData(intent) ?: return
        if (methodChannel != null) {
            methodChannel?.invokeMethod("onNotificationTap", data)
        } else {
            pendingTapData = data
        }
    }

    private fun extractTapData(intent: Intent?): Map<String, String>? {
        val extras: Bundle = intent?.extras ?: return null
        if (!extras.getBoolean(MyTeamFcmActionReceiver.EXTRA_FROM_INTERACTIVE_TAP, false)) {
            return null
        }
        val map = HashMap<String, String>()
        listOf(
            MyTeamFcmActionReceiver.EXTRA_TYPE,
            MyTeamFcmActionReceiver.EXTRA_TEAM_ID,
            MyTeamFcmActionReceiver.EXTRA_TEAM_NAME,
            MyTeamFcmActionReceiver.EXTRA_APPLICATION_ID,
            MyTeamFcmActionReceiver.EXTRA_INVITATION_ID
        ).forEach { key ->
            val value = extras.getString(key)
            if (!value.isNullOrEmpty()) {
                map[key] = value
            }
        }
        return if (map.isEmpty()) null else map
    }
}
