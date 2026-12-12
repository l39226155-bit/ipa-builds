import XCTest
@testable import ScreenShield

#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

final class ScreenShieldTests: XCTestCase {

    func testProtectReturnsContainerHostingContent() {
        let content = PlatformView()
        let container = ScreenShield.protect(content)
        XCTAssertTrue(content.isDescendant(of: container),
                      "Protected content should live inside the secure container")
    }

    #if canImport(UIKit)
    func testSecureLayerObtainedOnUIKit() {
        // On a real iOS/tvOS runtime the secure subview exists; in case Apple
        // changes internals this guards against silent regressions.
        let container = SecureContainerView()
        XCTAssertTrue(container.isProtected,
                      "Secure layer should be available on this OS version")
    }
    #endif

    func testProtectionToggleDoesNotCrash() {
        let container = SecureContainerView()
        container.setProtectionEnabled(false)
        container.setProtectionEnabled(true)
    }

    func testMonitorStartStopIsIdempotent() {
        let monitor = CaptureMonitor()
        monitor.start()
        monitor.start()
        monitor.stop()
        monitor.stop()
    }
}
