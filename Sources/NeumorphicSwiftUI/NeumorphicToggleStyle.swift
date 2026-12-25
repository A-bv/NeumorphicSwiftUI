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
        // Hand the accessibility system a real switch bound to the same state, so VoiceOver
        // reports the toggle role and the system's own translated on/off value on every
        // supported version instead of the wrapped button's.
        .accessibilityRepresentation {
            Toggle(isOn: configuration.$isOn) { configuration.label }
        }
    }
}

@available(*, deprecated, renamed: "NeumorphicToggleStyle")
public typealias DarkToggleStyle = NeumorphicToggleStyle
