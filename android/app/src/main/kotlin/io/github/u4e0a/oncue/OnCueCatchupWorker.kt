package io.github.u4e0a.oncue

import android.content.Context
import androidx.work.CoroutineWorker
import androidx.work.WorkerParameters
import io.flutter.FlutterInjector
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.embedding.engine.dart.DartExecutor
import io.flutter.plugin.common.MethodChannel
import kotlinx.coroutines.CompletableDeferred
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.withContext
import kotlinx.coroutines.withTimeoutOrNull

/**
 * Periodic WorkManager fallback worker that launches a short-lived headless
 * FlutterEngine executing `onCueBackgroundCatchupMain` so Bearer tokens remain
 * inside Android Keystore / FlutterSecureStorage.
 */
class OnCueCatchupWorker(
    appContext: Context,
    params: WorkerParameters,
) : CoroutineWorker(appContext, params) {
    companion object {
        const val UNIQUE_WORK_NAME = "oncue_unread_catchup"
        private const val CHANNEL = "io.github.u4e0a.oncue/android_catchup_worker"
    }

    override suspend fun doWork(): Result {
        val completed = CompletableDeferred<Boolean>()
        var engine: FlutterEngine? = null

        try {
            withContext(Dispatchers.Main) {
                val loader = FlutterInjector.instance().flutterLoader()
                loader.startInitialization(applicationContext)
                loader.ensureInitializationComplete(applicationContext, null)

                val created = FlutterEngine(applicationContext)
                engine = created

                MethodChannel(created.dartExecutor.binaryMessenger, CHANNEL)
                    .setMethodCallHandler { call, result ->
                        if (call.method == "complete") {
                            result.success(null)
                            if (!completed.isCompleted) {
                                completed.complete(true)
                            }
                        } else {
                            result.notImplemented()
                        }
                    }

                val entrypoint = DartExecutor.DartEntrypoint(
                    loader.findAppBundlePath(),
                    "package:oncue_client/main.dart",
                    "onCueBackgroundCatchupMain",
                )
                created.dartExecutor.executeDartEntrypoint(entrypoint)
            }

            withTimeoutOrNull(25_000L) {
                completed.await()
            }
            return Result.success()
        } catch (_: Throwable) {
            return Result.retry()
        } finally {
            withContext(Dispatchers.Main) {
                engine?.destroy()
            }
        }
    }
}
