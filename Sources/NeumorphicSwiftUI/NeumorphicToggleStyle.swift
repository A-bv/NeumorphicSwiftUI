import SwiftUI

/// A `ToggleStyle` that gives a SwiftUI `Toggle` the neumorphic look. Unlike the button, it
/// stays pressed in while it is on and springs back out when off, so the surface itself shows
/// the state. Reads the palette and metrics from the environment, like
/// ``NeumorphicButtonStyle``; inject a ``NeumorphicPalette`` with
/// ``SwiftUICore/View/neumorphicTheme(_:)`` above it, and bind the toggle to your own `Bool`.
public struct NeumorphicToggleStyle: ToggleStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        Button(action: { configuration.isOn.toggle() }) {
            NeumorphicSurface(isHighlighted: configuration.isOn) {
                configuration.label
            }
        }
        // Strip the default button tint and press-dim so the neumorphic background is
        // the only styling, matching how NeumorphicButtonStyle renders its label.
        .buttonStyle(.plain)
        // Switch state instantly, matching NeumorphicButtonStyle's crisp press instead
        // of letting the background fade between the on and off looks.
        .animation(nil, value: configuration.isOn)
        // Re-expose the switch semantics that wrapping the toggle in a Button would
        // otherwise drop: the on/off value everywhere, plus the toggle trait on iOS 17+.
        // "On"/"Off" are localized keys resolved in the host app's bundle, so an app can
        // translate them by adding those keys to its own strings.
        .accessibilityValue(configuration.isOn ? Text("On") : Text("Off"))
        .accessibilityAddTraits(toggleTraits)
    }

    private var toggleTraits: AccessibilityTraits {
        if #available(iOS 17.0, macOS 14.0, *) { .isToggle } else { [] }
    }
}

@available(*, deprecated, renamed: "NeumorphicToggleStyle")
public typealias DarkToggleStyle = NeumorphicToggleStyle
