//
//  SwiftUI.swift
//  ScreenShield
//
//  SwiftUI ergonomics: `SomeView().screenProtected()`.
//
//  On UIKit platforms the modified subtree is hosted inside the secure layer.
//  On macOS it marks the hosting window's `sharingType = .none`.
//

#if canImport(SwiftUI)
import SwiftUI

@available(iOS 13.0, macOS 11.0, tvOS 13.0, visionOS 1.0, *)
public extension View {
    /// Excludes this view (and its subtree) from all forms of screen capture.
    ///
    /// - Parameter isProtected: Toggle protection without removing the wrapper,
    ///   e.g. bind to a debug flag or user setting.
    @ViewBuilder
    func screenProtected(_ isProtected: Bool = true) -> some View {
        ScreenProtectedView(isProtected: isProtected) { self }
    }
}

// MARK: - UIKit-backed implementation (iOS / iPadOS / tvOS / visionOS)

#if canImport(UIKit)
@available(iOS 13.0, tvOS 13.0, visionOS 1.0, *)
struct ScreenProtectedView<Content: View>: UIViewControllerRepresentable {
    let isProtected: Bool
    let content: Content

    init(isProtected: Bool, @ViewBuilder content: () -> Content) {
        self.isProtected = isProtected
        self.content = content()
    }

    func makeUIViewController(context: Context) -> ProtectedHostingController<Content> {
        ProtectedHostingController(rootView: content)
    }

    func updateUIViewController(_ controller: ProtectedHostingController<Content>, context: Context) {
        controller.update(rootView: content, isProtected: isProtected)
    }
}

@available(iOS 13.0, tvOS 13.0, visionOS 1.0, *)
final class ProtectedHostingController<Content: View>: UIViewController {
    private let hosting: UIHostingController<Content>
    private let container = SecureContainerView()

    init(rootView: Content) {
        hosting = UIHostingController(rootView: rootView)
        super.init(nibName: nil, bundle: nil)
    }

    @available(*, unavailable)
    required init?(coder: NSCoder) { fatalError("init(coder:) is not supported") }

    override func viewDidLoad() {
        super.viewDidLoad()
        hosting.view.backgroundColor = .clear
        addChild(hosting)
        container.setProtectedContent(hosting.view)
        hosting.didMove(toParent: self)

        container.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(container)
        NSLayoutConstraint.activate([
            container.topAnchor.constraint(equalTo: view.topAnchor),
            container.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            container.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            container.trailingAnchor.constraint(equalTo: view.trailingAnchor),
        ])
    }

    func update(rootView: Content, isProtected: Bool) {
        hosting.rootView = rootView
        container.setProtectionEnabled(isProtected)
    }
}

// MARK: - AppKit-backed implementation (macOS)

#elseif canImport(AppKit)
@available(macOS 11.0, *)
struct ScreenProtectedView<Content: View>: View {
    let isProtected: Bool
    let content: Content

    init(isProtected: Bool, @ViewBuilder content: () -> Content) {
        self.isProtected = isProtected
        self.content = content()
    }

    var body: some View {
        content.background(WindowSharingConfigurator(isProtected: isProtected))
    }
}

@available(macOS 11.0, *)
private struct WindowSharingConfigurator: NSViewRepresentable {
    let isProtected: Bool

    func makeNSView(context: Context) -> NSView {
        ConfiguratorView()
    }

    func updateNSView(_ nsView: NSView, context: Context) {
        (nsView as? ConfiguratorView)?.isProtected = isProtected
    }

    private final class ConfiguratorView: NSView {
        var isProtected = true { didSet { apply() } }
        private var previous: NSWindow.SharingType?

        override func viewDidMoveToWindow() {
            super.viewDidMoveToWindow()
            apply()
        }

        private func apply() {
            guard let window = window else { return }
            if previous == nil { previous = window.sharingType }
            window.sharingType = isProtected ? .none : (previous ?? .readOnly)
        }
    }
}
#endif
#endif
