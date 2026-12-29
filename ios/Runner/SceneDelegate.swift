// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Flutter
import UIKit

final class SceneDelegate: FlutterSceneDelegate {
    #if compiler(>=6.2)
    @available(iOS 26.0, *)
    override func preferredWindowingControlStyle(for windowScene: UIWindowScene) -> UIWindowScene.WindowingControlStyle {
        windowScene.traitCollection.userInterfaceIdiom == .pad ? .minimal : .automatic
    }
    #endif

    override func scene(
        _ scene: UIScene,
        willConnectTo session: UISceneSession,
        options connectionOptions: UIScene.ConnectionOptions
    ) {
        super.scene(scene, willConnectTo: session, options: connectionOptions)
        let delegate = UIApplication.shared.delegate as? AppDelegate
        delegate?.connect(
            window?.rootViewController as? FlutterViewController,
            urls: connectionOptions.urlContexts.map(\.url)
        )
    }

    override func scene(_ scene: UIScene, openURLContexts contexts: Set<UIOpenURLContext>) {
        let delegate = UIApplication.shared.delegate as? AppDelegate
        let remaining = contexts.filter { delegate?.handleURL($0.url) != true }
        if !remaining.isEmpty {
            super.scene(scene, openURLContexts: remaining)
        }
    }
}
