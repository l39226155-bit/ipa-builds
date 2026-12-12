//
//  ScreenShieldDemoApp.swift
//  ScreenShieldDemo
//
//  Sample app for exercising the ScreenShield library on a real device.
//

import SwiftUI
import ScreenShield

@main
struct ScreenShieldDemoApp: App {
    init() {
        // Hide the whole app in the app-switcher snapshot.
        ScreenShield.enableBackgroundProtection()
        ScreenShield.monitor.start()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
        }
    }
}
