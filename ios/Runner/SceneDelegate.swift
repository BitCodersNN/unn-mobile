// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Flutter
import UIKit

final class SceneDelegate: FlutterSceneDelegate {
    override func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        super.scene(scene, willConnectTo: session, options: connectionOptions)
        if let controller = window?.rootViewController as? FlutterViewController {
            WindowRegionsView.attach(to: controller)
        }
    }

    override func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
        let delegate = UIApplication.shared.delegate as? AppDelegate
        let remaining = contexts.filter { delegate?.handleURL($0.url) != true }
        if !remaining.isEmpty {
            super.scene(scene, openURLContexts: remaining)
        }
    }
}
