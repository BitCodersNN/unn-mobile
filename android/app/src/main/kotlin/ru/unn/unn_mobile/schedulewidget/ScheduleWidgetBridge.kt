// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

package ru.bitcodersnn.unnstudenthub.schedulewidget

import android.content.Context
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import ru.bitcodersnn.unnstudenthub.BridgeChannels
import ru.bitcodersnn.unnstudenthub.schedule.ScheduleAppearance
import ru.bitcodersnn.unnstudenthub.schedule.ScheduleSnapshotProvider
import ru.bitcodersnn.unnstudenthub.scheduleactivity.ScheduleLiveUpdate

internal class ScheduleWidgetBridge(
    context: Context,
    engine: FlutterEngine,
    private val launch: ScheduleLaunch,
) {
    private val context = context.applicationContext
    private val channel = MethodChannel(engine.dartExecutor.binaryMessenger, BridgeChannels.SCHEDULE_WIDGET)

    init {
        channel.setMethodCallHandler { call, result ->
            try {
                handle(call, result)
            } catch (error: Exception) {
                result.error("SCHEDULE_WIDGET_ERROR", error.message, null)
            }
        }
    }

    private fun handle(call: MethodCall, result: MethodChannel.Result) {
        val provider = ScheduleSnapshotProvider(context)
        when (call.method) {
            "readCache" -> result.success(provider.readJson())
            "writeCache", "writeCacheOrder" -> {
                val value = requireNotNull(call.arguments as? String)
                provider.writeJson(value)
                if (call.method == "writeCache") {
                    ScheduleWidgetProvider.updateAll(context)
                    ScheduleLiveUpdate.update(context)
                }
                result.success(null)
            }
            "writeAppearance" -> {
                val value = requireNotNull(call.arguments as? String)
                if (ScheduleAppearance(context).save(value)) {
                    ScheduleWidgetProvider.updateAll(context)
                    ScheduleLiveUpdate.update(context)
                }
                result.success(null)
            }
            "consumeLaunch" -> result.success(launch.consume())
            else -> result.notImplemented()
        }
    }

    fun openSchedule() {
        if (!launch.requestOpen()) return
        channel.invokeMethod("openSchedule", null, object : MethodChannel.Result {
            override fun success(result: Any?) = launch.complete(delivered = true)
            override fun error(code: String, message: String?, details: Any?) = launch.complete(delivered = false)
            override fun notImplemented() = launch.complete(delivered = false)
        })
    }

    fun dispose() {
        channel.setMethodCallHandler(null)
    }
}
