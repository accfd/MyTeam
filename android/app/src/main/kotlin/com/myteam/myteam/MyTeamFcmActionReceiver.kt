package com.myteam.myteam

import android.app.ActivityManager
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import android.os.Build
import androidx.core.app.NotificationCompat
import androidx.core.app.RemoteInput

/**
 * Menangkap FCM data-only message untuk notifikasi interaktif (pengajuan_masuk & undangan_masuk)
 * agar tetap menampilkan tombol Terima / Tolak + input catatan langsung di notifikasi
 * meskipun aplikasi berada di background atau ditutup (terminated).
 */
class MyTeamFcmActionReceiver : BroadcastReceiver() {

    companion object {
        const val CHANNEL_ID = "myteam_interactive_channel"
        const val CHANNEL_NAME = "Notifikasi Interaktif MyTeam"
        const val KEY_REPLY_NOTE = "key_reply_note"
        const val EXTRA_NOTIF_ID = "extra_notif_id"
        const val EXTRA_ACTION_STATUS = "extra_action_status"
        const val EXTRA_TYPE = "type"
        const val EXTRA_APPLICATION_ID = "application_id"
        const val EXTRA_INVITATION_ID = "invitation_id"
        const val EXTRA_TEAM_ID = "team_id"
        const val EXTRA_TEAM_NAME = "team_name"
        const val EXTRA_FROM_INTERACTIVE_TAP = "from_interactive_tap"
    }

    override fun onReceive(context: Context, intent: Intent) {
        val extras = intent.extras ?: return
        if (extras.getString("interactive") != "true") return

        // Saat aplikasi di foreground, Dart FirebaseMessaging.onMessage sudah menampilkan SnackBar.
        if (isAppInForeground(context)) return

        val type = extras.getString("type") ?: return
        val title = extras.getString("title") ?: "Notifikasi MyTeam"
        val body = extras.getString("body") ?: "Ada pembaruan baru."
        val teamId = extras.getString("team_id") ?: ""
        val teamName = extras.getString("team_name") ?: ""
        val applicationId = extras.getString("application_id") ?: ""
        val invitationId = extras.getString("invitation_id") ?: ""

        if (applicationId.isEmpty() && invitationId.isEmpty()) return

        ensureChannel(context)

        val notifKey = if (applicationId.isNotEmpty()) applicationId else invitationId
        val notificationId = (notifKey.hashCode() and 0x7FFFFFFF)
        if (notificationId == 0) return

        val tapIntent = Intent(context, MainActivity::class.java).apply {
            flags = Intent.FLAG_ACTIVITY_NEW_TASK or Intent.FLAG_ACTIVITY_SINGLE_TOP or Intent.FLAG_ACTIVITY_CLEAR_TOP
            putExtra(EXTRA_FROM_INTERACTIVE_TAP, true)
            putExtra(EXTRA_TYPE, type)
            putExtra(EXTRA_TEAM_ID, teamId)
            putExtra(EXTRA_TEAM_NAME, teamName)
            putExtra(EXTRA_APPLICATION_ID, applicationId)
            putExtra(EXTRA_INVITATION_ID, invitationId)
        }

        val tapFlags = PendingIntent.FLAG_UPDATE_CURRENT or
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) PendingIntent.FLAG_IMMUTABLE else 0
        val contentPendingIntent = PendingIntent.getActivity(
            context,
            notificationId,
            tapIntent,
            tapFlags
        )

        val acceptAction = buildReplyAction(
            context = context,
            notificationId = notificationId,
            requestCode = notificationId + 1,
            label = "Terima",
            hint = "Tambah catatan (opsional)...",
            statusValue = "diterima",
            type = type,
            applicationId = applicationId,
            invitationId = invitationId,
            teamId = teamId,
            teamName = teamName
        )

        val rejectAction = buildReplyAction(
            context = context,
            notificationId = notificationId,
            requestCode = notificationId + 2,
            label = "Tolak",
            hint = "Alasan penolakan (opsional)...",
            statusValue = "ditolak",
            type = type,
            applicationId = applicationId,
            invitationId = invitationId,
            teamId = teamId,
            teamName = teamName
        )

        val notification = NotificationCompat.Builder(context, CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_HIGH)
            .setCategory(NotificationCompat.CATEGORY_MESSAGE)
            .setAutoCancel(true)
            .setContentIntent(contentPendingIntent)
            .addAction(acceptAction)
            .addAction(rejectAction)
            .build()

        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        manager.notify(notificationId, notification)
    }

    private fun buildReplyAction(
        context: Context,
        notificationId: Int,
        requestCode: Int,
        label: String,
        hint: String,
        statusValue: String,
        type: String,
        applicationId: String,
        invitationId: String,
        teamId: String,
        teamName: String
    ): NotificationCompat.Action {
        val remoteInput = RemoteInput.Builder(KEY_REPLY_NOTE)
            .setLabel(hint)
            .build()

        val actionIntent = Intent(context, NotificationActionReceiver::class.java).apply {
            action = "com.myteam.myteam.ACTION_$statusValue"
            putExtra(EXTRA_NOTIF_ID, notificationId)
            putExtra(EXTRA_ACTION_STATUS, statusValue)
            putExtra(EXTRA_TYPE, type)
            putExtra(EXTRA_APPLICATION_ID, applicationId)
            putExtra(EXTRA_INVITATION_ID, invitationId)
            putExtra(EXTRA_TEAM_ID, teamId)
            putExtra(EXTRA_TEAM_NAME, teamName)
        }

        val actionFlags = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_MUTABLE
        } else {
            PendingIntent.FLAG_UPDATE_CURRENT
        }

        val pendingIntent = PendingIntent.getBroadcast(
            context,
            requestCode,
            actionIntent,
            actionFlags
        )

        return NotificationCompat.Action.Builder(0, label, pendingIntent)
            .addRemoteInput(remoteInput)
            .setAllowGeneratedReplies(true)
            .build()
    }

    private fun ensureChannel(context: Context) {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
            if (manager.getNotificationChannel(CHANNEL_ID) == null) {
                val channel = NotificationChannel(
                    CHANNEL_ID,
                    CHANNEL_NAME,
                    NotificationManager.IMPORTANCE_HIGH
                ).apply {
                    description = "Notifikasi interaktif MyTeam dengan aksi langsung"
                    enableVibration(true)
                }
                manager.createNotificationChannel(channel)
            }
        }
    }

    private fun isAppInForeground(context: Context): Boolean {
        val manager = context.getSystemService(Context.ACTIVITY_SERVICE) as? ActivityManager
            ?: return false
        val appProcesses = manager.runningAppProcesses ?: return false
        val pkgName = context.packageName
        return appProcesses.any {
            it.processName == pkgName &&
                it.importance == ActivityManager.RunningAppProcessInfo.IMPORTANCE_FOREGROUND
        }
    }
}
