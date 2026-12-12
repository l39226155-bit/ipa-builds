//
//  BackgroundProtector.swift
//  ScreenShield
//
//  App-switcher / background-snapshot protection for iOS.
//
//  The secure layer already blanks protected content in the app-switcher
//  snapshot. This adds a belt-and-suspenders full-screen cover so that the
//  *entire* app (including unprotected chrome) is hidden when it moves to the
//  background — matching the behaviour banking apps use.
//

#if os(iOS)
import UIKit

/// Installs a cover view over the key window while the app is backgrounded /
/// inactive, so the app-switcher snapshot reveals nothing sensitive.
public final class BackgroundProtector {

    public static let shared = BackgroundProtector()

    /// Builds the cover shown while inactive. Defaults to a blurred overlay.
    /// Assign your own (e.g. a branded splash) before calling ``enable()``.
    public var makeCoverView: () -> UIView = BackgroundProtector.defaultCover

    private var coverView: UIView?
    private var enabled = false

    public init() {}

    /// Starts covering the screen on resign-active.
    public func enable() {
        guard !enabled else { return }
        enabled = true
        let center = NotificationCenter.default
        center.addObserver(self, selector: #selector(hideContent),
                           name: UIApplication.willResignActiveNotification, object: nil)
        center.addObserver(self, selector: #selector(showContent),
                           name: UIApplication.didBecomeActiveNotification, object: nil)
    }

    /// Stops covering and removes any active cover.
    public func disable() {
        guard enabled else { return }
        enabled = false
        NotificationCenter.default.removeObserver(self)
        showContent()
    }

    deinit { NotificationCenter.default.removeObserver(self) }

    // MARK: Cover lifecycle

    @objc private func hideContent() {
        guard coverView == nil, let window = Self.activeWindow else { return }
        let cover = makeCoverView()
        cover.frame = window.bounds
        cover.autoresizingMask = [.flexibleWidth, .flexibleHeight]
        window.addSubview(cover)
        coverView = cover
    }

    @objc private func showContent() {
        coverView?.removeFromSuperview()
        coverView = nil
    }

    // MARK: Helpers

    private static var activeWindow: UIWindow? {
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first { $0.isKeyWindow } ??
        UIApplication.shared.connectedScenes
            .compactMap { $0 as? UIWindowScene }
            .flatMap { $0.windows }
            .first
    }

    private static func defaultCover() -> UIView {
        let blur = UIVisualEffectView(effect: UIBlurEffect(style: .systemMaterial))
        return blur
    }
}
#endif
