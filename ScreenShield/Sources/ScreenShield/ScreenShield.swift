//
//  ScreenShield.swift
//  ScreenShield
//
//  Public facade. Most apps only need this type plus the SwiftUI modifier.
//

import Foundation
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

/// Entry point for screen-capture protection.
///
/// ```swift
/// // UIKit
/// let shielded = ScreenShield.protect(myContentView)
/// view.addSubview(shielded)
///
/// // SwiftUI
/// SensitiveView().screenProtected()
///
/// // Background / app-switcher cover + recording detection (iOS)
/// ScreenShield.enableBackgroundProtection()
/// ScreenShield.monitor.onScreenshot = { print("captured!") }
/// ScreenShield.monitor.start()
/// ```
public enum ScreenShield {

    /// Shared capture-state monitor (screenshots + recording/mirroring).
    public static var monitor: CaptureMonitor { .shared }

    /// Wraps `content` in a ``SecureContainerView`` that excludes it from all
    /// screen capture, and returns the container for you to add to your
    /// hierarchy.
    @discardableResult
    public static func protect(_ content: PlatformView) -> SecureContainerView {
        SecureContainerView(content: content)
    }

    #if os(iOS)
    /// Starts hiding the app behind a cover view while it is backgrounded, so
    /// the app-switcher snapshot reveals nothing. Optionally provide a custom
    /// cover (defaults to a system blur).
    public static func enableBackgroundProtection(cover: (() -> UIView)? = nil) {
        if let cover { BackgroundProtector.shared.makeCoverView = cover }
        BackgroundProtector.shared.enable()
    }

    /// Stops background/app-switcher covering.
    public static func disableBackgroundProtection() {
        BackgroundProtector.shared.disable()
    }
    #endif

    #if canImport(AppKit) && !targetEnvironment(macCatalyst)
    /// Excludes an entire window from screen recording, QuickTime capture,
    /// AirPlay/screen sharing, and screenshots (`sharingType = .none`).
    public static func protect(window: NSWindow) {
        window.sharingType = .none
    }

    /// Re-enables capture of a previously protected window.
    public static func unprotect(window: NSWindow) {
        window.sharingType = .readOnly
    }
    #endif
}
