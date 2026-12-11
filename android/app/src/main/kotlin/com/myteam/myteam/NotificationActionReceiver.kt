package com.myteam.myteam

import android.app.NotificationManager
import android.content.BroadcastReceiver
import android.content.Context
import android.content.Intent
import androidx.core.app.NotificationCompat
import androidx.core.app.RemoteInput
import org.json.JSONObject
import java.io.OutputStreamWriter
import java.net.HttpURLConnection
import java.net.URL
import java.util.concurrent.Executors

/**
 * Memproses aksi Terima / Tolak beserta input catatan (RemoteInput) langsung dari notifikasi
 * tanpa perlu membuka aplikasi MyTeam.
 */
class NotificationActionReceiver : BroadcastReceiver() {

    companion object {
        private const val BASE_API_URL = "https://my-team-chi-jade.vercel.app/api/v1"
        private const val FLUTTER_PREFS = "FlutterSharedPreferences"
        private const val KEY_TOKEN = "flutter.myteam_token"
        private val executor = Executors.newSingleThreadExecutor()
    }

    override fun onReceive(context: Context, intent: Intent) {
        val notificationId = intent.getIntExtra(MyTeamFcmActionReceiver.EXTRA_NOTIF_ID, 0)
        val status = intent.getStringExtra(MyTeamFcmActionReceiver.EXTRA_ACTION_STATUS) ?: return
        val type = intent.getStringExtra(MyTeamFcmActionReceiver.EXTRA_TYPE) ?: ""
        val applicationId = intent.getStringExtra(MyTeamFcmActionReceiver.EXTRA_APPLICATION_ID) ?: ""
        val invitationId = intent.getStringExtra(MyTeamFcmActionReceiver.EXTRA_INVITATION_ID) ?: ""

        val remoteResults = RemoteInput.getResultsFromIntent(intent)
        val note = remoteResults
            ?.getCharSequence(MyTeamFcmActionReceiver.KEY_REPLY_NOTE)
            ?.toString()
            ?.trim()
            ?: ""

        val pendingResult = goAsync()
        executor.execute {
            try {
                val prefs = context.getSharedPreferences(FLUTTER_PREFS, Context.MODE_PRIVATE)
                val token = prefs.getString(KEY_TOKEN, null)?.trim()

                if (token.isNullOrEmpty()) {
                    updateNotification(
                        context,
                        notificationId,
                        "Gagal memproses aksi",
                        "Sesi login tidak ditemukan. Silakan buka aplikasi MyTeam."
                    )
                    return@execute
                }

                val endpoint = when {
                    type == "pengajuan_masuk" && applicationId.isNotEmpty() ->
                        "$BASE_API_URL/applications/join-team/$applicationId/status"
                    type == "undangan_masuk" && invitationId.isNotEmpty() ->
                        "$BASE_API_URL/applications/received-invitations/$invitationId/status"
                    else -> null
                }

                if (endpoint == null) {
                    updateNotification(
                        context,
                        notificationId,
                        "Gagal memproses aksi",
                        "Data pengajuan tidak lengkap."
                    )
                    return@execute
                }

                val payload = JSONObject().apply {
                    put("status_pengajuan", status)
                    if (note.isNotEmpty()) {
                        put("catatan_respon", note)
                    }
                }

                val url = URL(endpoint)
                val conn = (url.openConnection() as HttpURLConnection).apply {
                    requestMethod = "PATCH"
                    connectTimeout = 10000
                    readTimeout = 10000
                    doOutput = true
                    setRequestProperty("Content-Type", "application/json; charset=UTF-8")
                    setRequestProperty("Accept", "application/json")
                    setRequestProperty("Authorization", "Bearer $token")
                }

                OutputStreamWriter(conn.outputStream, Charsets.UTF_8).use { writer ->
                    writer.write(payload.toString())
                    writer.flush()
                }

                val code = conn.responseCode
                val stream = if (code in 200..299) conn.inputStream else conn.errorStream
                val rawBody = stream?.bufferedReader(Charsets.UTF_8)?.use { it.readText() } ?: ""
                conn.disconnect()

                val serverMessage = try {
                    JSONObject(rawBody).optString("message", "")
                } catch (_: Exception) {
                    ""
                }

                if (code in 200..299) {
                    val resultTitle = if (status == "diterima") {
                        "Berhasil Diterima"
                    } else {
                        "Berhasil Ditolak"
                    }
                    val resultBody = if (note.isNotEmpty()) {
                        "Keputusan terkirim dengan catatan: \"$note\""
                    } else {
                        serverMessage.ifEmpty { "Keputusan Anda telah disimpan." }
                    }
                    updateNotification(context, notificationId, resultTitle, resultBody)
                } else {
                    updateNotification(
                        context,
                        notificationId,
                        "Gagal Memproses",
                        serverMessage.ifEmpty { "Terjadi kesalahan (HTTP $code)." }
                    )
                }
            } catch (e: Exception) {
                updateNotification(
                    context,
                    notificationId,
                    "Koneksi Gagal",
                    "Tidak dapat menghubungi server. Coba lagi dari aplikasi."
                )
            } finally {
                pendingResult.finish()
            }
        }
    }

    private fun updateNotification(
        context: Context,
        notificationId: Int,
        title: String,
        body: String
    ) {
        if (notificationId == 0) return
        val manager = context.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager
        val updated = NotificationCompat.Builder(context, MyTeamFcmActionReceiver.CHANNEL_ID)
            .setSmallIcon(R.mipmap.ic_launcher)
            .setContentTitle(title)
            .setContentText(body)
            .setStyle(NotificationCompat.BigTextStyle().bigText(body))
            .setPriority(NotificationCompat.PRIORITY_DEFAULT)
            .setAutoCancel(true)
            .setTimeoutAfter(5000)
            .build()
        manager.notify(notificationId, updated)
    }
}
