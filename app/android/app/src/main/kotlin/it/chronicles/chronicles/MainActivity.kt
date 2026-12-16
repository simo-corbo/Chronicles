package it.chronicles.chronicles

import android.Manifest
import android.content.ContentUris
import android.content.Intent
import android.net.Uri
import android.provider.Settings
import android.content.pm.PackageManager
import android.provider.CalendarContract
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import androidx.core.content.FileProvider
import java.io.File

/**
 * Calendar read on the device through CalendarContract. Nothing is stored or sent.
 * Android has no system reminders store: reminders come from other providers.
 */
class MainActivity : FlutterActivity() {
    private var pendingAccess: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        // Updates: the downloaded APK goes to the system installer, which asks first.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chronicles/update").setMethodCallHandler { call, result ->
            if (call.method != "installApk") return@setMethodCallHandler result.notImplemented()
            val path = call.argument<String>("path") ?: return@setMethodCallHandler result.error("args", null, null)
            if (!packageManager.canRequestPackageInstalls()) {
                startActivity(Intent(Settings.ACTION_MANAGE_UNKNOWN_APP_SOURCES, Uri.parse("package:$packageName")))
                return@setMethodCallHandler result.error("permission", "allow installs from this app", null)
            }
            val apk = File(cacheDir, "updates/chronicles.apk").apply { parentFile?.mkdirs() }
            File(path).copyTo(apk, overwrite = true)
            val uri = FileProvider.getUriForFile(this, "$packageName.updates", apk)
            startActivity(Intent(Intent.ACTION_VIEW).setDataAndType(uri, "application/vnd.android.package-archive").addFlags(Intent.FLAG_GRANT_READ_URI_PERMISSION or Intent.FLAG_ACTIVITY_NEW_TASK))
            result.success(null)
        }
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "chronicles/device_agenda").setMethodCallHandler { call, result ->
            val reminders = call.argument<String>("kind") == "reminders"
            when (call.method) {
                "status" -> result.success(if (reminders) "unsupported" else if (granted()) "granted" else "unknown")
                "requestAccess" -> when {
                    reminders -> result.success(false)
                    granted() -> result.success(true)
                    else -> {
                        pendingAccess = result
                        requestPermissions(arrayOf(Manifest.permission.READ_CALENDAR), REQUEST_CALENDAR)
                    }
                }
                "calendars" -> result.success(if (reminders || !granted()) emptyList<Map<String, Any>>() else calendars())
                "events" -> {
                    val from = call.argument<Number>("from")?.toLong()
                    val to = call.argument<Number>("to")?.toLong()
                    if (from == null || to == null) result.error("args", null, null)
                    else result.success(if (granted()) events(from, to, call.argument<List<String>>("calendarIds")) else emptyList<Map<String, Any?>>())
                }
                "reminders" -> result.success(emptyList<Map<String, Any?>>())
                "openSettings" -> {
                    startActivity(Intent(Settings.ACTION_APPLICATION_DETAILS_SETTINGS, Uri.fromParts("package", packageName, null)))
                    result.success(null)
                }
                else -> result.notImplemented()
            }
        }
    }

    private fun granted() = checkSelfPermission(Manifest.permission.READ_CALENDAR) == PackageManager.PERMISSION_GRANTED

    override fun onRequestPermissionsResult(requestCode: Int, permissions: Array<out String>, grantResults: IntArray) {
        super.onRequestPermissionsResult(requestCode, permissions, grantResults)
        if (requestCode == REQUEST_CALENDAR) {
            pendingAccess?.success(grantResults.firstOrNull() == PackageManager.PERMISSION_GRANTED)
            pendingAccess = null
        }
    }

    private fun calendars(): List<Map<String, Any>> {
        val out = mutableListOf<Map<String, Any>>()
        contentResolver.query(
            CalendarContract.Calendars.CONTENT_URI,
            arrayOf(CalendarContract.Calendars._ID, CalendarContract.Calendars.CALENDAR_DISPLAY_NAME),
            null, null, null,
        )?.use { c ->
            while (c.moveToNext()) out.add(mapOf("id" to c.getLong(0).toString(), "name" to (c.getString(1) ?: "")))
        }
        return out
    }

    private fun events(from: Long, to: Long, calendarIds: List<String>?): List<Map<String, Any?>> {
        val uri = CalendarContract.Instances.CONTENT_URI.buildUpon().also {
            ContentUris.appendId(it, from)
            ContentUris.appendId(it, to)
        }.build()
        val out = mutableListOf<Map<String, Any?>>()
        contentResolver.query(
            uri,
            arrayOf(
                CalendarContract.Instances.TITLE,
                CalendarContract.Instances.BEGIN,
                CalendarContract.Instances.END,
                CalendarContract.Instances.ALL_DAY,
                CalendarContract.Instances.EVENT_LOCATION,
                CalendarContract.Instances.CALENDAR_ID,
                CalendarContract.Instances.CALENDAR_DISPLAY_NAME,
            ),
            null, null, CalendarContract.Instances.BEGIN,
        )?.use { c ->
            while (c.moveToNext()) {
                if (!calendarIds.isNullOrEmpty() && c.getLong(5).toString() !in calendarIds) continue
                val allDay = c.getInt(3) == 1
                out.add(
                    mapOf(
                        "title" to (c.getString(0) ?: ""),
                        "start" to c.getLong(1),
                        "end" to c.getLong(2),
                        "allDay" to allDay,
                        // All-day instances are stored at UTC midnight on Android.
                        "allDayUtc" to allDay,
                        "location" to c.getString(4)?.takeIf { it.isNotBlank() },
                        "calendar" to c.getString(6),
                    ),
                )
            }
        }
        return out
    }

    companion object {
        private const val REQUEST_CALENDAR = 4201
    }
}
