# ScreenShield

A Swift package that prevents your app's content from being captured — screenshots, screen
recordings, QuickTime device recording, AirPlay/screen mirroring, Xcode device screenshots,
and the app-switcher background snapshot — on **iOS, iPadOS, tvOS, visionOS, and macOS**.

It is a from-scratch, public-API equivalent of ScreenShieldKit. No private API is used.

## How it works

| Threat | Mechanism |
|---|---|
| Screenshots, screen/QuickTime recording, AirPlay mirroring, Xcode device screenshots, app-switcher snapshot (iOS/tvOS/visionOS) | Content is hosted inside the OS-excluded secure layer of a `UITextField(isSecureTextEntry:)`. The render server omits that layer from **every** capture path. |
| Screen recording / QuickTime / mirroring (macOS) | `NSWindow.sharingType = .none` |
| Detecting a screenshot or active recording | `UIApplication.userDidTakeScreenshotNotification` + `UIScreen.isCaptured` |
| App-switcher / background snapshot (extra layer) | Full-screen cover overlay installed on `resignActive` |

The **prevention** is enforced by the OS — it does not depend on the detection layer. Detection is
for UX only (e.g. showing "Recording detected").

## Install

Swift Package Manager:

```swift
.package(url: "https://github.com/you/ScreenShield.git", from: "1.0.0")
```

## Usage

### SwiftUI (all platforms)

```swift
import ScreenShield

struct CardView: View {
    var body: some View {
        SensitiveContent()
            .screenProtected()        // excluded from all capture
    }
}
```

### UIKit / AppKit

```swift
let shielded = ScreenShield.protect(mySensitiveView)   // -> SecureContainerView
view.addSubview(shielded)
```

### App-switcher / background cover (iOS)

```swift
// In your SceneDelegate / App init:
ScreenShield.enableBackgroundProtection()              // system blur by default
// or a branded cover:
ScreenShield.enableBackgroundProtection { MySplashView() }
```

### macOS window-level

```swift
ScreenShield.protect(window: nsWindow)                 // sharingType = .none
```

### Detection (iOS)

```swift
ScreenShield.monitor.onScreenshot = { showWatermark() }
ScreenShield.monitor.onCaptureChange = { isRecording in blur(isRecording) }
ScreenShield.monitor.start()

// SwiftUI: CaptureMonitor is an ObservableObject
@StateObject private var monitor = CaptureMonitor.shared
// monitor.isCaptured updates live
```

## Important caveats — read before shipping

- **The iOS technique relies on an undocumented internal subview** of `UITextField`. It has been
  stable across every shipping iOS release and uses no private API, but Apple could change it. The
  library fails *open on visibility* (your content still shows) and exposes
  `SecureContainerView.isProtected` — wire this into QA/telemetry so a future OS regression is
  caught. **Always re-test capture exclusion on each new iOS beta.**
- **You must verify on a real device.** Capture exclusion cannot be unit-tested — the simulator and
  CI cannot exercise the render server's exclusion. Manually take a screenshot and start a screen
  recording on a device and confirm the protected region is black.
- **App Store:** these are public APIs and apps using this approach are accepted, but Apple has
  occasionally pushed back on hiding content from accessibility/screen-capture. Keep critical UX
  (not just protected content) usable.
- **macOS protection is window-level**, not view-level — `.screenProtected()` / `protect(window:)`
  excludes the whole window.
- **tvOS/visionOS** capture surfaces are narrower; the secure-layer wrapper applies but there is no
  screenshot/recording notification to observe.

## Verification checklist (manual, on-device)

- [ ] Screenshot → protected area is black
- [ ] Screen recording (Control Center) → protected area is black in the recording
- [ ] QuickTime "New Movie Recording" with device selected → protected area black
- [ ] Xcode → Debug → screenshot of device → protected area black
- [ ] AirPlay to Apple TV / mirror → protected area black
- [ ] Background the app → app-switcher card shows the cover, not your content

## License

Choose one (MIT recommended) and add a `LICENSE` file before distribution.
