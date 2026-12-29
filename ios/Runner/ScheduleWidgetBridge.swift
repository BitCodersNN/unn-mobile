// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Flutter
import WidgetKit

@MainActor
final class ScheduleWidgetBridge {
    private let channel: FlutterMethodChannel
    private var pendingLaunch = false
    private var dartReady = false
    private let snapshotProvider = ScheduleSnapshotProvider()

    init(messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(name: ScheduleConstants.widgetChannel,
                                       binaryMessenger: messenger)
        channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        if ["readCache", "writeCache", "writeCacheOrder"].contains(call.method) && !snapshotProvider.isAvailable {
            result(FlutterError(code: "APP_GROUP_UNAVAILABLE", message: "Schedule widget App Group is unavailable", details: nil))
            return
        }
        switch call.method {
        case "readCache":
            result(snapshotProvider.readJSON())
        case "writeCache", "writeCacheOrder":
            guard let value = call.arguments as? String, snapshotProvider.writeJSON(value) else {
                result(FlutterError(code: "INVALID_DATA", message: "Invalid schedule widget data", details: nil))
                return
            }
            if call.method == "writeCache" {
                reloadSchedule()
            }
            result(nil)
        case "writeAppearance":
            guard ScheduleAppGroup.resolve() != nil else {
                result(FlutterError(code: "APP_GROUP_UNAVAILABLE", message: "Schedule widget App Group is unavailable", details: nil))
                return
            }
            guard let value = call.arguments as? String,
                  let changed = ScheduleAppearanceStore().save(value) else {
                result(FlutterError(code: "INVALID_APPEARANCE", message: "Unable to store schedule appearance", details: nil))
                return
            }
            if changed { reloadSchedule() }
            result(nil)
        case "consumeLaunch":
            dartReady = true
            let launch = pendingLaunch
            pendingLaunch = false
            result(launch)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    private func reloadSchedule() {
        for kind in [ScheduleConstants.widgetKind, ScheduleConstants.lockScreenWidgetKind] {
            WidgetCenter.shared.reloadTimelines(ofKind: kind)
        }
        ScheduleActivityCoordinator.synchronize()
    }

    func handleURL(_ url: URL) -> Bool {
        guard ScheduleNavigation.isScheduleURL(url) else { return false }
        guard dartReady else {
            pendingLaunch = true
            return true
        }
        channel.invokeMethod("openSchedule", arguments: nil) { [weak self] result in
            self?.pendingLaunch = result is FlutterError || (result as? NSObject) == FlutterMethodNotImplemented
        }
        return true
    }
}
