//
//  Platform.swift
//  ScreenShield
//
//  Cross-platform type aliases so the rest of the library can be written once.
//

#if canImport(UIKit)
import UIKit

/// `UIView` on UIKit platforms (iOS, iPadOS, tvOS, visionOS).
public typealias PlatformView = UIView
/// `UIColor` on UIKit platforms.
public typealias PlatformColor = UIColor
#elseif canImport(AppKit)
import AppKit

/// `NSView` on macOS.
public typealias PlatformView = NSView
/// `NSColor` on macOS.
public typealias PlatformColor = NSColor
#endif
