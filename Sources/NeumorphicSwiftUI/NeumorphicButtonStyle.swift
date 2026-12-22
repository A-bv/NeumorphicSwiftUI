import SwiftUI

/// A `ButtonStyle` that gives a SwiftUI `Button` the neumorphic look: a soft raised surface
/// that presses in while held, then springs back. Reads the palette and metrics from the
/// environment, so inject a ``NeumorphicPalette`` with ``SwiftUICore/View/neumorphicTheme(_:)``
/// above it. The button's label is yours; tint it with `.foregroundStyle(...)`.
public struct NeumorphicButtonStyle: ButtonStyle {
    public init() {}

    public func makeBody(configuration: Configuration) -> some View {
        NeumorphicSurface(isHighlighted: configuration.isPressed) {
            configuration.label
        }
        .animation(nil, value: configuration.isPressed)
    }
}

@available(*, deprecated, renamed: "NeumorphicButtonStyle")
public typealias ColorfulButtonStyle = NeumorphicButtonStyle
