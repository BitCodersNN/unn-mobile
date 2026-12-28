// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Flutter
import UIKit

/// Observes the reserved regions in the Flutter view's coordinate space.
final class WindowRegionsView: UIView, FlutterStreamHandler {
    private var send: FlutterEventSink?
    private struct Regions: Equatable {
        let size: CGSize
        let divisions: [CGRect]
        let occlusions: [CGRect]
    }

    private var previous: Regions?

    static func attach(to controller: FlutterViewController) {
        let view = WindowRegionsView(frame: controller.view.bounds)
        view.isUserInteractionEnabled = false
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        controller.view.insertSubview(view, at: 0)
        FlutterEventChannel(
            name: "unn_mobile/window_regions",
            binaryMessenger: controller.binaryMessenger
        ).setStreamHandler(view)
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        send = events
        setNeedsUpdateConstraints()
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        send = nil
        previous = nil
        return nil
    }

    override func updateConstraints() {
        // UIKit tracks region reads here, including posture changes at the same size.
        publishRegions()
        super.updateConstraints()
    }

    override func layoutSubviews() {
        super.layoutSubviews()
        publishRegions()
    }

    private func publishRegions() {
        #if compiler(>=6.4)
        guard #available(iOS 27.1, *), let send, !bounds.isEmpty else { return }
        let regions = Regions(
            size: bounds.size,
            divisions: reservedRegions(kind: .division).map(\.frame),
            occlusions: reservedRegions(kind: .occlusion).map(\.frame)
        )
        guard regions != previous else { return }
        previous = regions
        send([
            "width": bounds.width,
            "height": bounds.height,
            "divisions": regions.divisions.map(coordinates),
            "occlusions": regions.occlusions.map(coordinates)
        ] as [String: Any])
        #endif
    }

    private func coordinates(_ rect: CGRect) -> [CGFloat] {
        [rect.minX, rect.minY, rect.maxX, rect.maxY]
    }
}
