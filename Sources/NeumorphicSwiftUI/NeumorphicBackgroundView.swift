import SwiftUI

/// The gradient + dual-shadow backing shared by the neumorphic button and toggle
/// styles. Package-internal; call sites use ``NeumorphicButtonStyle`` / ``NeumorphicToggleStyle``.
struct NeumorphicBackgroundView<S: Shape>: View {
    @Environment(\.neumorphicPalette) private var palette
    @Environment(\.neumorphicMetrics) private var metrics
    @Environment(\.colorSchemeContrast) private var contrast
    var isHighlighted: Bool
    var shape: S

    var body: some View {
        let offsets = metrics.shadowOffsets(isHighlighted: isHighlighted)
        return shape
            .fill(fill)
            .overlay(shape.stroke(strokeStyle, lineWidth: metrics.strokeWidth))
            .background(shadowLayer(palette.upperShadow, offset: offsets.near))
            .background(shadowLayer(palette.lowerShadow, offset: offsets.far))
            .padding(5)
    }

    private var fill: LinearGradient {
        isHighlighted
            ? gradient(palette.gradientEnd, palette.gradientStart)
            : gradient(palette.gradientStart, palette.gradientEnd)
    }

    /// Each shadow is cast by its own copy of the shape. Chaining `.shadow` on one view
    /// would make the dark shadow also shade the light one, smudging the edges.
    private func shadowLayer(_ color: Color, offset: CGFloat) -> some View {
        shape
            .fill(fill)
            .shadow(color: color, radius: metrics.shadowRadius, x: offset, y: offset)
    }

    /// The stroke is a gradient when pressed and a solid `background` otherwise, so
    /// the two static styles are erased to a single type. The pressed and on outline fades from
    /// the accent to `contrastEdge`, which meets 3:1 against the surface, so the far end stays
    /// visible instead of sinking into the surface. With Increase Contrast on, the resting control
    /// takes `contrastEdge` too, so its edge is visible there, not only its soft shadow.
    private var strokeStyle: AnyShapeStyle {
        if isHighlighted {
            return AnyShapeStyle(gradient(palette.highlightStroke, palette.contrastEdge))
        }
        return contrast == .increased
            ? AnyShapeStyle(palette.contrastEdge)
            : AnyShapeStyle(palette.background)
    }

    private func gradient(_ first: Color, _ second: Color) -> LinearGradient {
        LinearGradient(
            gradient: Gradient(colors: [first, second]),
            startPoint: .topLeading,
            endPoint: .bottomTrailing)
    }
}

/// Wraps a control's label in the neumorphic surface: the shared background plus a
/// hit-test shape whose corner radius comes from the environment metrics. The button and
/// toggle styles both build on this so they stay consistent and pick up custom metrics.
struct NeumorphicSurface<Label: View>: View {
    @Environment(\.neumorphicMetrics) private var metrics
    @Environment(\.isEnabled) private var isEnabled
    private let isHighlighted: Bool
    private let label: Label

    init(isHighlighted: Bool, @ViewBuilder label: () -> Label) {
        self.isHighlighted = isHighlighted
        self.label = label()
    }

    var body: some View {
        let shape = RoundedRectangle(cornerRadius: metrics.cornerRadius)
        return label
            .padding(10)
            .contentShape(shape)
            .background(NeumorphicBackgroundView(isHighlighted: isHighlighted, shape: shape))
            // A disabled button or toggle would otherwise look identical to an active one.
            .opacity(isEnabled ? 1 : 0.5)
    }
}
