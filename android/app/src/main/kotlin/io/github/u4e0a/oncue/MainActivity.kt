package io.github.u4e0a.oncue

import android.content.ComponentName
import android.content.Context
import android.content.Intent
import android.net.Uri
import android.os.Build
import android.os.PowerManager
import android.provider.Settings
import androidx.core.content.ContextCompat
import androidx.work.Constraints
import androidx.work.ExistingPeriodicWorkPolicy
import androidx.work.NetworkType
import androidx.work.PeriodicWorkRequestBuilder
import androidx.work.WorkManager
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.TimeUnit
import kotlin.math.max

class MainActivity : FlutterActivity() {
    companion object {
        private const val KEEPALIVE_CHANNEL = "io.github.u4e0a.oncue/android_keepalive"
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, KEEPALIVE_CHANNEL)
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "startForegroundSync" -> {
                        val title = call.argument<String>("title") ?: "OnCue"
                        val text = call.argument<String>("text") ?: getString(R.string.sync_notification_default_text)
                        val intent = Intent(this, OnCueSyncForegroundService::class.java).apply {
                            putExtra(OnCueSyncForegroundService.EXTRA_TITLE, title)
                            putExtra(OnCueSyncForegroundService.EXTRA_TEXT, text)
                        }
                        ContextCompat.startForegroundService(this, intent)
                        result.success(true)
                    }
                    "stopForegroundSync" -> {
                        val intent = Intent(this, OnCueSyncForegroundService::class.java)
                        stopService(intent)
                        result.success(true)
                    }
                    "isForegroundSyncRunning" -> {
                        result.success(OnCueSyncForegroundService.isRunning)
                    }
                    "schedulePeriodicCatchup" -> {
                        val requested = call.argument<Int>("intervalMinutes") ?: 15
                        val interval = max(15, requested).toLong()
                        val constraints = Constraints.Builder()
                            .setRequiredNetworkType(NetworkType.CONNECTED)
                            .build()
                        val request = PeriodicWorkRequestBuilder<OnCueCatchupWorker>(
                            interval,
                            TimeUnit.MINUTES,
                        ).setConstraints(constraints).build()
                        WorkManager.getInstance(applicationContext).enqueueUniquePeriodicWork(
                            OnCueCatchupWorker.UNIQUE_WORK_NAME,
                            ExistingPeriodicWorkPolicy.UPDATE,
                            request,
                        )
                        result.success(true)
                    }
                    "cancelPeriodicCatchup" -> {
                        WorkManager.getInstance(applicationContext)
                            .cancelUniqueWork(OnCueCatchupWorker.UNIQUE_WORK_NAME)
                        result.success(true)
                    }
                    "isIgnoringBatteryOptimizations" -> {
                        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
                            val pm = getSystemService(Context.POWER_SERVICE) as? PowerManager
                            result.success(pm?.isIgnoringBatteryOptimizations(packageName) == true)
                        } else {
                            result.success(true)
                        }
                    }
                    "openBatteryOptimizationSettings" -> {
                        result.success(openBatterySettings())
                    }
                    "openAppNotificationSettings" -> {
                        result.success(openNotificationSettings())
                    }
                    "openAutostartSettings" -> {
                        result.success(openAutostartOrAppDetails())
                    }
                    else -> result.notImplemented()
                }
            }
    }

    private fun openBatterySettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.M) {
            val candidates = listOf(
                Intent(Settings.ACTION_IGNORE_BATTERY_OPTIMIZATION_SETTINGS),
                Intent(
                    Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
                    Uri.fromParts("package", packageName, null),
                ),
            )
            for (intent in candidates) {
                if (tryStartActivity(intent)) return true
            }
        }
        return openAppDetails()
    }

    private fun openNotificationSettings(): Boolean {
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            val intent = Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS).apply {
                putExtra(Settings.EXTRA_APP_PACKAGE, packageName)
            }
            if (tryStartActivity(intent)) return true
        }
        return openAppDetails()
    }

    private fun openAutostartOrAppDetails(): Boolean {
        val oemComponents = listOf(
            ComponentName(
                "com.miui.securitycenter",
                "com.miui.permcenter.autostart.AutoStartManagementActivity",
            ),
            ComponentName(
                "com.coloros.safecenter",
                "com.coloros.safecenter.permission.startup.StartupAppListActivity",
            ),
            ComponentName(
                "com.oplus.safecenter",
                "com.oplus.safecenter.startupapp.StartupAppListActivity",
            ),
            ComponentName(
                "com.vivo.permissionmanager",
                "com.vivo.permissionmanager.activity.BgStartUpManagerActivity",
            ),
            ComponentName(
                "com.huawei.systemmanager",
                "com.huawei.systemmanager.startupmgr.ui.StartupNormalAppListActivity",
            ),
            ComponentName(
                "com.samsung.android.lool",
                "com.samsung.android.sm.ui.battery.BatteryActivity",
            ),
        )
        for (component in oemComponents) {
            val intent = Intent().apply { this.component = component }
            if (tryStartActivity(intent)) return true
        }
        return openAppDetails()
    }

    private fun openAppDetails(): Boolean {
        val intent = Intent(
            Settings.ACTION_APPLICATION_DETAILS_SETTINGS,
            Uri.fromParts("package", packageName, null),
        )
        return tryStartActivity(intent)
    }

    private fun tryStartActivity(intent: Intent): Boolean {
        return try {
            intent.addFlags(Intent.FLAG_ACTIVITY_NEW_TASK)
            startActivity(intent)
            true
        } catch (_: Throwable) {
            false
        }
    }
}
