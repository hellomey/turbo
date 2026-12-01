package app.heymey.heymey_mobile

import android.app.Activity
import android.app.AppOpsManager
import android.content.ActivityNotFoundException
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.CalendarContract
import android.provider.Settings
import android.view.WindowManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

/**
 * Study Timer app blocking (BOLT-0134, ADR 0015). Flutter talks to this over the "app.heymey/focus" channel:
 * permissions (Usage Access, Display over other apps), the list of launchable apps for the allow-list, and
 * start/stop of FocusGuardService. The allow-list never leaves the phone.
 */
class MainActivity : FlutterActivity() {
    private var channel: MethodChannel? = null
    private var secureChannel: MethodChannel? = null

    /** Android 14+: told when the screen is captured while a protected screen (Expo Challenge) is open. */
    private val captureCallback: Any? =
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            Activity.ScreenCaptureCallback { secureChannel?.invokeMethod("captured", null) }
        } else {
            null
        }
    private var captureRegistered = false

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        val ch = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL)
        channel = ch
        ch.setMethodCallHandler { call, result ->
            when (call.method) {
                "isSupported" -> result.success(true)
                "hasUsageAccess" -> result.success(hasUsageAccess())
                "openUsageAccess" -> {
                    startActivity(Intent(Settings.ACTION_USAGE_ACCESS_SETTINGS).addFlags(Intent.FLAG_ACTIVITY_NEW_TASK))
                    result.success(true)
                }
                "canDrawOverlays" -> result.success(Settings.canDrawOverlays(this))
                "openOverlaySettings" -> {
                    startActivity(
                        Intent(Settings.ACTION_MANAGE_OVERLAY_PERMISSION, Uri.parse("package:$packageName"))
                            .addFlags(Intent.FLAG_ACTIVITY_NEW_TASK),
                    )
                    result.success(true)
                }
                "installedApps" -> result.success(launchableApps())
                "start" -> {
                    val allowed = (call.argument<List<String>>("allowed") ?: emptyList()).toTypedArray()
                    val endsAt = call.argument<Number>("endsAt")?.toLong() ?: 0L
                    val subject = call.argument<String>("subject") ?: "Study"
                    if (!hasUsageAccess() || !Settings.canDrawOverlays(this)) {
                        result.success(false)
                    } else {
                        FocusGuardService.start(this, allowed, endsAt, subject)
                        result.success(true)
                    }
                }
                "stop" -> {
                    FocusGuardService.stop(this)
                    result.success(true)
                }
                "isRunning" -> result.success(FocusGuardService.running)
                else -> result.notImplemented()
            }
        }
        // "Add to calendar" (Phase 5): opens the phone's calendar app with the entry filled in. The user saves it
        // there, so HeyMey needs no calendar permission and never reads the calendar.
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CALENDAR_CHANNEL).setMethodCallHandler { call, result ->
            if (call.method != "insert") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val intent = Intent(Intent.ACTION_INSERT)
                .setData(CalendarContract.Events.CONTENT_URI)
                .putExtra(CalendarContract.Events.TITLE, call.argument<String>("title") ?: "Study")
                .putExtra(CalendarContract.Events.DESCRIPTION, call.argument<String>("description") ?: "")
                .putExtra(CalendarContract.EXTRA_EVENT_BEGIN_TIME, call.argument<Number>("begin")?.toLong() ?: 0L)
                .putExtra(CalendarContract.EXTRA_EVENT_END_TIME, call.argument<Number>("end")?.toLong() ?: 0L)
                .putExtra(CalendarContract.EXTRA_EVENT_ALL_DAY, call.argument<Boolean>("allDay") ?: false)
            try {
                startActivity(intent)
                result.success(true)
            } catch (e: ActivityNotFoundException) {
                result.success(false)
            }
        }
        // Expo Challenge (release 2.1): FLAG_SECURE blocks screenshots and screen recording while the challenge is
        // open; on Android 14+ a capture attempt is also reported to Flutter, which counts it for the server.
        val secure = MethodChannel(flutterEngine.dartExecutor.binaryMessenger, SECURE_CHANNEL)
        secureChannel = secure
        secure.setMethodCallHandler { call, result ->
            if (call.method != "setSecure") {
                result.notImplemented()
                return@setMethodCallHandler
            }
            val on = call.argument<Boolean>("on") ?: false
            runOnUiThread {
                if (on) {
                    window.addFlags(WindowManager.LayoutParams.FLAG_SECURE)
                } else {
                    window.clearFlags(WindowManager.LayoutParams.FLAG_SECURE)
                }
                setCaptureCallback(on)
                result.success(true)
            }
        }
        reportBlocked(intent)
    }

    private fun setCaptureCallback(on: Boolean) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.UPSIDE_DOWN_CAKE) return
        val cb = captureCallback as Activity.ScreenCaptureCallback
        if (on && !captureRegistered) {
            registerScreenCaptureCallback(mainExecutor, cb)
            captureRegistered = true
        } else if (!on && captureRegistered) {
            unregisterScreenCaptureCallback(cb)
            captureRegistered = false
        }
    }

    override fun onStop() {
        // The callback is registered only while the activity is started (Android requires it).
        if (captureRegistered && Build.VERSION.SDK_INT >= Build.VERSION_CODES.UPSIDE_DOWN_CAKE) {
            unregisterScreenCaptureCallback(captureCallback as Activity.ScreenCaptureCallback)
            captureRegistered = false
            restoreCapture = true
        }
        super.onStop()
    }

    private var restoreCapture = false

    override fun onStart() {
        super.onStart()
        if (restoreCapture) {
            restoreCapture = false
            setCaptureCallback(true)
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        reportBlocked(intent)
    }

    /** The guard brought us back from a blocked app: tell Flutter which one, so it can say "Back to focus". */
    private fun reportBlocked(intent: Intent?) {
        val pkg = intent?.getStringExtra(FocusGuardService.EXTRA_BLOCKED) ?: return
        intent.removeExtra(FocusGuardService.EXTRA_BLOCKED)
        val label = try {
            packageManager.getApplicationLabel(packageManager.getApplicationInfo(pkg, 0)).toString()
        } catch (e: PackageManager.NameNotFoundException) {
            pkg
        }
        channel?.invokeMethod("blocked", mapOf("package" to pkg, "label" to label))
    }

    private fun hasUsageAccess(): Boolean {
        val ops = getSystemService(Context.APP_OPS_SERVICE) as AppOpsManager
        val mode = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
            ops.unsafeCheckOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        } else {
            @Suppress("DEPRECATION")
            ops.checkOpNoThrow(AppOpsManager.OPSTR_GET_USAGE_STATS, Process.myUid(), packageName)
        }
        return mode == AppOpsManager.MODE_ALLOWED
    }

    private fun launchableApps(): List<Map<String, String>> {
        val pm = packageManager
        val main = Intent(Intent.ACTION_MAIN).addCategory(Intent.CATEGORY_LAUNCHER)
        return pm.queryIntentActivities(main, 0)
            .map { it.activityInfo.packageName to it.loadLabel(pm).toString() }
            .filter { it.first != packageName }
            .distinctBy { it.first }
            .sortedBy { it.second.lowercase() }
            .map { mapOf("package" to it.first, "label" to it.second) }
    }

    companion object {
        const val CHANNEL = "app.heymey/focus"
        const val CALENDAR_CHANNEL = "app.heymey/calendar"
        const val SECURE_CHANNEL = "app.heymey/secure"
    }
}
