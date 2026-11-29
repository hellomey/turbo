package app.heymey.heymey_mobile

import android.app.AppOpsManager
import android.content.Context
import android.content.Intent
import android.content.pm.PackageManager
import android.net.Uri
import android.os.Build
import android.os.Process
import android.provider.Settings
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
        reportBlocked(intent)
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
    }
}
