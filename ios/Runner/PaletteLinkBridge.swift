// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Flutter

@MainActor
final class PaletteLinkBridge {
    private let channel: FlutterMethodChannel
    private var pendingLink: String?
    private var dartReady = false
    private var launchEcho: (link: String, deadline: Date)?

    init(messenger: FlutterBinaryMessenger) {
        channel = FlutterMethodChannel(
            name: ScheduleConstants.paletteLinkChannel,
            binaryMessenger: messenger
        )
        channel.setMethodCallHandler { [weak self] call, result in
            self?.handle(call, result: result)
        }
    }

    private func handle(_ call: FlutterMethodCall, result: @escaping FlutterResult) {
        switch call.method {
        case "consumeInitialLink":
            dartReady = true
            let link = pendingLink
            pendingLink = nil
            result(link)
        default:
            result(FlutterMethodNotImplemented)
        }
    }

    func handleURL(_ url: URL) -> Bool {
        guard Self.isPaletteURL(url) else { return false }
        let link = url.absoluteString
        guard dartReady else {
            pendingLink = link
            launchEcho = (link, Date().addingTimeInterval(2))
            return true
        }
        let echo = launchEcho
        launchEcho = nil
        if let echo, echo.link == link, Date() < echo.deadline {
            return true
        }
        if pendingLink == link {
            return true
        }
        channel.invokeMethod("openPaletteLink", arguments: link) { [weak self] result in
            let failed = result is FlutterError || (result as? NSObject) == FlutterMethodNotImplemented
            if failed {
                self?.pendingLink = link
            } else if self?.pendingLink == link {
                self?.pendingLink = nil
            }
        }
        return true
    }

    private static let maxLinkLength = 8192
    private static let deepLinkScheme = "unnpalette"
    private static let deepLinkHost = "import"

    private static func isPaletteURL(_ url: URL?) -> Bool {
        guard let url, url.absoluteString.count <= maxLinkLength else { return false }
        return url.scheme?.lowercased() == deepLinkScheme &&
            url.host?.lowercased() == deepLinkHost
    }
}
