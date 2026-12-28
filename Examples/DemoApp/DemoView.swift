import SwiftUI
import NeumorphicSwiftUI
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif

// A dynamic blue: deep in light mode and bright in dark mode, so it keeps 3:1 contrast against
// the surface (WCAG 1.4.11) in both appearances. The demo tints the send icon with it and also
// passes it as the palette accent, so the pressed and on outline meets 3:1 too, not only the icon.
let demoAccent: Color = {
    #if canImport(UIKit)
    return Color(uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark
            ? UIColor(red: 0.40, green: 0.70, blue: 1.0, alpha: 1)
            : UIColor(red: 0.0, green: 0.29, blue: 0.60, alpha: 1)
    })
    #elseif canImport(AppKit)
    return Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            ? NSColor(red: 0.40, green: 0.70, blue: 1.0, alpha: 1)
            : NSColor(red: 0.0, green: 0.29, blue: 0.60, alpha: 1)
    })
    #else
    return Color(red: 0.0, green: 0.29, blue: 0.60)
    #endif
}()

// A one-screen tour of the button, toggle, and raised shadow. It injects one palette, then
// shows each of these once, each in its own small struct so you can see exactly how it is used.
// The recessed well and custom metrics are not shown here; see the package README.
//
// To run it, add NeumorphicSwiftUI to an iOS app via Swift Package Manager, drop this
// file in, and use `DemoView()` as the app's root view.
struct DemoView: View {
    // One surface color builds the whole palette. It is a dynamic color, light in light mode
    // and dark in dark mode, so the palette follows the system appearance on its own.
    private let surface: Color = {
        #if canImport(UIKit)
        return Color(uiColor: UIColor { traits in
            traits.userInterfaceStyle == .dark
                ? UIColor(red: 0.17, green: 0.18, blue: 0.21, alpha: 1)
                : UIColor(red: 0.878, green: 0.898, blue: 0.925, alpha: 1)
        })
        #elseif canImport(AppKit)
        return Color(nsColor: NSColor(name: nil) { appearance in
            appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
                ? NSColor(red: 0.17, green: 0.18, blue: 0.21, alpha: 1)
                : NSColor(red: 0.878, green: 0.898, blue: 0.925, alpha: 1)
        })
        #else
        return Color(red: 0.878, green: 0.898, blue: 0.925)
        #endif
    }()

    var body: some View {
        VStack(spacing: 44) {
            ButtonExample()
            ToggleExample()
            ShadowExample(surface: surface)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(surface)
        .neumorphicTheme(NeumorphicPalette(surface: surface, accent: demoAccent))
    }
}

// A normal SwiftUI Button with the neumorphic style. It presses in while your finger is
// down, then springs back. The label is yours, so tint the icon however you like.
struct ButtonExample: View {
    var body: some View {
        Button {
            // Put your action here.
        } label: {
            Image(systemName: "paperplane.fill")
                .font(.title)
                .foregroundStyle(demoAccent)
        }
        .buttonStyle(NeumorphicButtonStyle())
        .accessibilityLabel("Send")
    }
}

// A normal SwiftUI Toggle (an on/off switch) with the neumorphic style. Unlike the
// button, it stays pressed in while it is on, until you tap it again. Bind it to your
// own Bool state.
struct ToggleExample: View {
    @State private var isOn = false

    var body: some View {
        Toggle(isOn: $isOn) {
            Image(systemName: "moon.fill").font(.title)
        }
        .toggleStyle(NeumorphicToggleStyle())
        .labelsHidden()
        .accessibilityLabel("Dark mode")
    }
}

// Any view can get the soft raised shadow with neumorphicShadow().
struct ShadowExample: View {
    let surface: Color

    var body: some View {
        Circle()
            .fill(surface)
            .neumorphicShadow()
            .frame(width: 110, height: 110)
    }
}

struct DemoView_Previews: PreviewProvider {
    static var previews: some View {
        DemoView()
    }
}
