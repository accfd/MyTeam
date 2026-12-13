package com.myteam.myteam

import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.os.Build
import android.os.Bundle
import androidx.core.app.NotificationCompat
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
                when (call.method) {
                    "getInitialTapData" -> {
                        result.success(pendingTapData)
                        pendingTapData = null
                    }
                    "showForegroundNotification" -> {
                        val args = call.arguments as? Map<*, *>
                        if (args != null) {
                            showHeadsUpNotification(args)
                        }
                        result.success(null)
                    }
                    else -> result.notImplemented()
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

    private fun showHeadsUpNotification(args: Map<*, *>) {
        val title = args["title"]?.toString()?.takeIf { it.isNotBlank() } ?: "Notifikasi MyTeam"
        val body = args["body"]?.toString()?.takeIf { it.isNotBlank() } ?: "Ada pembaruan terbaru pada tim Anda."
        val type = args["type"]?.toString() ?: ""
        val teamId = args["team_id"]?.toString() ?: ""
        val teamName = args["team_name"]?.toString() ?: ""
        val applicationId = args["application_id"]?.toString() ?: ""
        val invitationId = args["invitation_id"]?.toString() ?: ""

        MyTeamFcmActionReceiver.ensureChannel(this)

        val notifKey = "$type:$teamId:$applicationId:$invitationId:${System.currentTimeMillis()}"
        val notificationId = (notifKey.hashCode() and 0x7FFFFFFF).let { if (it == 0) 1001 else it }

        val tapIntent = Intent(this, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(MyTeamFcmActionReceiver.EXTRA_FROM_INTERACTIVE_TAP, true)
            if (type.isNotEmpty()) putExtra(MyTeamFcmActionReceiver.EXTRA_TYPE, type)
            if (teamId.isNotEmpty()) putExtra(MyTeamFcmActionReceiver.EXTRA_TEAM_ID, teamId)
            if (teamName.isNotEmpty()) putExtra(MyTeamFcmActionReceiver.EXTRA_TEAM_NAME, teamName)
            if (applicationId.isNotEmpty()) putExtra(MyTeamFcmActionReceiver.EXTRA_APPLICATION_ID, applicationId)
            if (invitationId.isNotEmpty()) putExtra(MyTeamFcmActionReceiver.EXTRA_INVITATION_ID, invitationId)
        }

        val tapFlags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
        val pendingIntent = PendingIntent.getActivity(this, notificationId, tapIntent, tapFlags)

        val notification = NotificationCompat.Builder(this, MyTeamFcmActionReceiver.CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setAutoCancel(true)
            .setContentIntent(pendingIntent)
            .build()

        val manager = getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(notificationId, notification)
    }
}
