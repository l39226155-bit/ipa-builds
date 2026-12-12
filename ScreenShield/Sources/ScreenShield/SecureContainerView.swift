//
//  SecureContainerView.swift
//  ScreenShield
//
//  UIKit (iOS / iPadOS / tvOS / visionOS) implementation of the secure layer.
//
//  How it works
//  ------------
//  A `UITextField` configured with `isSecureTextEntry = true` owns an internal
//  subview whose `CALayer` is flagged by the OS as "do not capture". The render
//  server honours that flag across *every* capture path: screenshots, screen
//  recording, AirPlay mirroring, QuickTime device capture, Xcode device
//  screenshots, and the app-switcher snapshot.
//
//  We retain such a text field, lift its secure subview out, clear the field's
//  own glyph views, and host *your* content inside that protected subview. Your
//  content then inherits the capture exclusion. This is the same public-API
//  technique used by commercial screen-protection kits — no private API.
//
//  The internal view name has changed across OS versions
//  (`_UITextLayoutCanvasView`, `_UITextFieldCanvasView`, ...), so we never refer
//  to it by name; we just take the field's first subview, which has been the
//  secure container on every shipping release. If Apple ever removes it,
//  `isProtected` reports `false` and content is still displayed (fail-open on
//  visibility, not on crash).
//

#if canImport(UIKit)
import UIKit

/// A view whose contents are excluded from all forms of screen capture.
///
/// Add the content you want to protect with ``setProtectedContent(_:)`` (or pass
/// it to the convenience initializer). Anything inside is hidden from
/// screenshots, screen/QuickTime recordings, AirPlay mirroring, Xcode device
/// screenshots, and the app-switcher snapshot.
public final class SecureContainerView: PlatformView {

    private let secureTextField = UITextField()

    /// The OS-excluded view that actually hosts protected content.
    private weak var secureContainer: UIView?

    /// `true` when the secure layer was successfully obtained from the OS. When
    /// `false`, content is still shown but is **not** protected (e.g. a future
    /// OS removed the internal subview). Check this in your QA/telemetry.
    public private(set) var isProtected: Bool = false

    // MARK: Init

    public override init(frame: CGRect) {
        super.init(frame: frame)
        configureSecureLayer()
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        configureSecureLayer()
    }

    /// Creates a container already hosting `content`.
    public convenience init(content: UIView) {
        self.init(frame: .zero)
        setProtectedContent(content)
    }

    // MARK: Setup

    private func configureSecureLayer() {
        secureTextField.isSecureTextEntry = true
        secureTextField.isUserInteractionEnabled = false
        secureTextField.backgroundColor = .clear
        // Keep the field laid out so its secure subview keeps a valid size, but
        // never let it draw a cursor / placeholder of its own.
        secureTextField.textColor = .clear
        secureTextField.tintColor = .clear

        guard let container = secureTextField.subviews.first else {
            // Could not obtain the secure subview — display-only fallback.
            isProtected = false
            return
        }

        secureContainer = container
        isProtected = true

        // Strip the field's own glyph/cursor views; we only want our content.
        container.subviews.forEach { $0.removeFromSuperview() }
        container.isUserInteractionEnabled = true
        container.isHidden = false

        pin(container, into: self)
    }

    // MARK: Content

    /// Replaces the protected content with `view`.
    ///
    /// Pass a fully-configured view (e.g. a `UIHostingController.view`, an image
    /// view, or your own subtree). Auto Layout pins it to the container's edges.
    public func setProtectedContent(_ view: UIView) {
        let host = secureContainer ?? self // fallback: still visible, unprotected
        host.subviews.forEach { $0.removeFromSuperview() }
        pin(view, into: host)
    }

    /// Toggles protection on/off. When disabled the content remains visible but
    /// becomes capturable again (useful for debug builds or user opt-out).
    public func setProtectionEnabled(_ enabled: Bool) {
        secureTextField.isSecureTextEntry = enabled
    }

    // MARK: Layout helpers

    private func pin(_ child: UIView, into parent: UIView) {
        child.translatesAutoresizingMaskIntoConstraints = false
        parent.addSubview(child)
        NSLayoutConstraint.activate([
            child.topAnchor.constraint(equalTo: parent.topAnchor),
            child.bottomAnchor.constraint(equalTo: parent.bottomAnchor),
            child.leadingAnchor.constraint(equalTo: parent.leadingAnchor),
            child.trailingAnchor.constraint(equalTo: parent.trailingAnchor),
        ])
    }
}
#endif
