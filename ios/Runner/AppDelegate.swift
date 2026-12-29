// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Firebase
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate, FlutterImplicitEngineDelegate {
    private var scheduleActivityBridge: ScheduleActivityBridge?
    private var scheduleWidgetBridge: ScheduleWidgetBridge?
    private var paletteLinkBridge: PaletteLinkBridge?
    private var pendingURLs: [URL] = []
    private let windowRegions = WindowRegionsBridge()

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        FirebaseApp.configure()
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        let messenger = engineBridge.applicationRegistrar.messenger()
        scheduleActivityBridge = ScheduleActivityBridge(messenger: messenger)
        scheduleWidgetBridge = ScheduleWidgetBridge(messenger: messenger)
        paletteLinkBridge = PaletteLinkBridge(messenger: messenger)
        windowRegions.register(with: messenger)
        deliverPendingURLs()
    }

    func connect(_ controller: FlutterViewController?, urls: [URL]) {
        if let controller {
            windowRegions.attach(to: controller.view)
        }
        pendingURLs.append(contentsOf: urls)
        deliverPendingURLs()
    }

    private func deliverPendingURLs() {
        // The storyboard and the implicit engine can become ready in either order.
        guard scheduleWidgetBridge != nil, paletteLinkBridge != nil else { return }
        for url in pendingURLs {
            _ = handleURL(url)
        }
        pendingURLs.removeAll()
    }

    func handleURL(_ url: URL) -> Bool {
        scheduleWidgetBridge?.handleURL(url) == true || paletteLinkBridge?.handleURL(url) == true
    }
}
