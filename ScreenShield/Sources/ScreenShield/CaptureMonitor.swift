//
//  CaptureMonitor.swift
//  ScreenShield
//
//  Detection layer: tells you when a screenshot is taken or when the screen is
//  being recorded / mirrored, so you can react (blur, warn, log, lock).
//
//  Note: detection is best-effort and iOS-centric. The *prevention* (the secure
//  layer / window sharing) does not depend on this — it works whether or not you
//  observe these signals. Use this for UX (e.g. "Recording detected") only.
//

import Foundation
#if canImport(Combine)
import Combine
#endif
#if canImport(UIKit)
import UIKit
#endif

/// Observes screen-capture state. Conforms to `ObservableObject`, so SwiftUI
/// views can react to ``isCaptured`` directly.
public final class CaptureMonitor: ObservableObject {

    /// Shared instance. You may also create your own.
    public static let shared = CaptureMonitor()

    /// `true` while the screen is being recorded, mirrored, or AirPlayed
    /// (iOS/iPadOS only; always `false` elsewhere).
    @Published public private(set) var isCaptured: Bool = false

    /// Called on the main thread when the user takes a screenshot (iOS only).
    public var onScreenshot: (() -> Void)?

    /// Called on the main thread whenever ``isCaptured`` changes.
    public var onCaptureChange: ((Bool) -> Void)?

    private var started = false

    public init() {}

    /// Begins observing. Safe to call more than once.
    public func start() {
        guard !started else { return }
        started = true

        #if os(iOS)
        let center = NotificationCenter.default
        center.addObserver(
            self,
            selector: #selector(handleScreenshot),
            name: UIApplication.userDidTakeScreenshotNotification,
            object: nil
        )
        center.addObserver(
            self,
            selector: #selector(handleCaptureChange),
            name: UIScreen.capturedDidChangeNotification,
            object: nil
        )
        refreshCaptured()
        #endif
    }

    /// Stops observing.
    public func stop() {
        guard started else { return }
        started = false
        NotificationCenter.default.removeObserver(self)
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    // MARK: iOS handlers

    #if os(iOS)
    @objc private func handleScreenshot() {
        onScreenshot?()
    }

    @objc private func handleCaptureChange() {
        refreshCaptured()
    }

    private func refreshCaptured() {
        let captured = UIScreen.main.isCaptured
        guard captured != isCaptured else { return }
        isCaptured = captured
        onCaptureChange?(captured)
    }
    #endif
}
