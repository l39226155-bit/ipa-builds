//
//  ContentView.swift
//  ScreenShieldDemo
//
//  Walk through each row on a real device:
//   1. Take a screenshot           -> the PROTECTED card should be black.
//   2. Start a screen recording    -> protected card black; banner turns red.
//   3. QuickTime movie recording   -> protected card black.
//   4. Xcode > Debug > screenshot  -> protected card black.
//   5. AirPlay / mirror            -> protected card black.
//   6. Background the app          -> app-switcher shows a blur, not content.
//
//  The UNPROTECTED card is the control: it should appear normally in captures.
//

import SwiftUI
import ScreenShield

struct ContentView: View {
    @StateObject private var monitor = CaptureMonitor.shared
    @State private var screenshotCount = 0

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 24) {
                    captureBanner

                    SecretCard(title: "🔒 PROTECTED",
                               subtitle: "Should be BLACK in any capture",
                               color: .green)
                        .screenProtected()

                    SecretCard(title: "👁️ UNPROTECTED (control)",
                               subtitle: "Should appear normally in captures",
                               color: .orange)

                    Toggle("Screenshot detected", isOn: .constant(screenshotCount > 0))
                        .disabled(true)
                    Text("Screenshots taken this session: \(screenshotCount)")
                        .font(.footnote)
                        .foregroundColor(.secondary)
                }
                .padding()
            }
            .navigationTitle("ScreenShield")
        }
        .navigationViewStyle(.stack)
        .onAppear {
            ScreenShield.monitor.onScreenshot = { screenshotCount += 1 }
        }
    }

    private var captureBanner: some View {
        HStack {
            Image(systemName: monitor.isCaptured ? "record.circle.fill" : "checkmark.shield.fill")
            Text(monitor.isCaptured ? "Screen is being recorded / mirrored"
                                    : "No active screen capture")
                .fontWeight(.semibold)
        }
        .foregroundColor(.white)
        .frame(maxWidth: .infinity)
        .padding()
        .background(monitor.isCaptured ? Color.red : Color.blue)
        .cornerRadius(12)
    }
}

private struct SecretCard: View {
    let title: String
    let subtitle: String
    let color: Color

    var body: some View {
        VStack(spacing: 8) {
            Text(title).font(.title2.bold())
            Text(subtitle).font(.subheadline)
            Text("4111 1111 1111 1111")
                .font(.system(.title3, design: .monospaced))
                .padding(.top, 4)
        }
        .frame(maxWidth: .infinity)
        .padding(28)
        .background(color.opacity(0.25))
        .overlay(RoundedRectangle(cornerRadius: 16).stroke(color, lineWidth: 2))
        .cornerRadius(16)
    }
}

#Preview {
    ContentView()
}
