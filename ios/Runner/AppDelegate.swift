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
    private var initialURL: URL?

    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        FirebaseApp.configure()
        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }

    override func application(
        _ application: UIApplication,
        configurationForConnecting session: UISceneSession,
        options: UIScene.ConnectionOptions
    ) -> UISceneConfiguration {
        initialURL = options.urlContexts.first?.url
        return UISceneConfiguration(name: "flutter", sessionRole: session.role)
    }

    func didInitializeImplicitFlutterEngine(_ engineBridge: FlutterImplicitEngineBridge) {
        GeneratedPluginRegistrant.register(with: engineBridge.pluginRegistry)
        let messenger = engineBridge.applicationRegistrar.messenger()
        scheduleActivityBridge = ScheduleActivityBridge(messenger: messenger)
        scheduleWidgetBridge = ScheduleWidgetBridge(messenger: messenger, initialURL: initialURL)
        paletteLinkBridge = PaletteLinkBridge(messenger: messenger, initialURL: initialURL)
        initialURL = nil
    }

    func handleURL(_ url: URL) -> Bool {
        scheduleWidgetBridge?.handleURL(url) == true || paletteLinkBridge?.handleURL(url) == true
    }
}
