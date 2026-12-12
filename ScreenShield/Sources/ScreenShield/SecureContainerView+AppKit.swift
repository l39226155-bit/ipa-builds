//
//  SecureContainerView+AppKit.swift
//  ScreenShield
//
//  macOS implementation.
//
//  macOS does not expose the same secure-text-layer exclusion as iOS. The
//  documented, App-Store-safe mechanism is window-level: a window whose
//  `sharingType` is `.none` is omitted from screen recording, QuickTime capture,
//  AirPlay/screen sharing, and screenshots of that window.
//
//  Because the exclusion is per-*window*, the macOS `SecureContainerView`
//  protects the window it is installed into as soon as it joins the view
//  hierarchy. For finer control use ``ScreenShield/protect(window:)`` directly.
//

#if canImport(AppKit) && !targetEnvironment(macCatalyst)
import AppKit

/// A view that, once added to a window, marks that window as excluded from all
/// screen capture (`NSWindow.sharingType = .none`).
public final class SecureContainerView: PlatformView {

    /// Always `true` on macOS once attached to a window; window sharing is a
    /// fully supported public API.
    public private(set) var isProtected: Bool = false

    private var protectionEnabled = true
    private var previousSharingType: NSWindow.SharingType?

    public override init(frame frameRect: NSRect) {
        super.init(frame: frameRect)
        wantsLayer = true
    }

    public required init?(coder: NSCoder) {
        super.init(coder: coder)
        wantsLayer = true
    }

    public convenience init(content: NSView) {
        self.init(frame: .zero)
        setProtectedContent(content)
    }

    public override func viewDidMoveToWindow() {
        super.viewDidMoveToWindow()
        applyProtection()
    }

    private func applyProtection() {
        guard let window = window else { return }
        if previousSharingType == nil { previousSharingType = window.sharingType }
        window.sharingType = protectionEnabled ? .none : (previousSharingType ?? .readOnly)
        isProtected = protectionEnabled
    }

    /// Replaces the hosted content. The protection is window-level, so the
    /// content itself just needs to be displayed.
    public func setProtectedContent(_ view: NSView) {
        subviews.forEach { $0.removeFromSuperview() }
        view.translatesAutoresizingMaskIntoConstraints = false
        addSubview(view)
        NSLayoutConstraint.activate([
            view.topAnchor.constraint(equalTo: topAnchor),
            view.bottomAnchor.constraint(equalTo: bottomAnchor),
            view.leadingAnchor.constraint(equalTo: leadingAnchor),
            view.trailingAnchor.constraint(equalTo: trailingAnchor),
        ])
    }

    public func setProtectionEnabled(_ enabled: Bool) {
        protectionEnabled = enabled
        applyProtection()
    }
}
#endif
