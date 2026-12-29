// SPDX-License-Identifier: Apache-2.0
// Copyright 2026 BitCodersNN

import Flutter
import UIKit

fileprivate struct WindowRegions: Equatable {
    let size: CGSize
    let divisions: [CGRect]
    let occlusions: [CGRect]
}

/// Observes the reserved regions in the Flutter view's coordinate space.
final class WindowRegionsView: UIView {
    private var previous: WindowRegions?
    fileprivate var onChange: ((WindowRegions) -> Void)? {
        didSet {
            previous = nil
            guard onChange != nil else { return }
            // A new listener needs the current snapshot even if layout is stable.
            publishRegions()
            setNeedsUpdateConstraints()
        }
    }

    override func didMoveToWindow() {
        super.didMoveToWindow()
        previous = nil
        setNeedsUpdateConstraints()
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
        guard #available(iOS 27.1, *), let onChange, window != nil, !bounds.isEmpty else { return }
        let regions = WindowRegions(
            size: bounds.size,
            divisions: reservedRegions(kind: .division).map(\.frame),
            occlusions: reservedRegions(kind: .occlusion).map(\.frame)
        )
        guard regions != previous else { return }
        previous = regions
        onChange(regions)
        #endif
    }
}

// The default Flutter event channel dispatches callbacks on the platform thread.
@MainActor
final class WindowRegionsBridge: NSObject, @preconcurrency FlutterStreamHandler {
    private let view = WindowRegionsView(frame: .zero)

    func register(with messenger: FlutterBinaryMessenger) {
        FlutterEventChannel(
            name: "unn_mobile/window_regions",
            binaryMessenger: messenger
        ).setStreamHandler(self)
    }

    func attach(to container: UIView) {
        guard view.superview !== container else { return }
        view.isUserInteractionEnabled = false
        view.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        view.frame = container.bounds
        container.insertSubview(view, at: 0)
    }

    func onListen(withArguments arguments: Any?, eventSink events: @escaping FlutterEventSink) -> FlutterError? {
        view.onChange = { regions in
            events([
                "width": regions.size.width,
                "height": regions.size.height,
                "divisions": regions.divisions.map(Self.coordinates),
                "occlusions": regions.occlusions.map(Self.coordinates)
            ] as [String: Any])
        }
        return nil
    }

    func onCancel(withArguments arguments: Any?) -> FlutterError? {
        view.onChange = nil
        return nil
    }

    private static func coordinates(_ rect: CGRect) -> [CGFloat] {
        [rect.minX, rect.minY, rect.maxX, rect.maxY]
    }
}
