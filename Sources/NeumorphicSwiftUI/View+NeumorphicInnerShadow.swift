import SwiftUI

@available(iOS 16, macOS 13, *)
public extension View {
    /// Carves the view into a soft neumorphic well of the given shape, the inset mirror of
    /// ``SwiftUICore/View/neumorphicShadow()``. The shape is filled with the palette's
    /// `background`, or its opaque `gradientEnd` when `background` is `.clear` (its memberwise
    /// default), so the well still shows under the default palette. It then gets two inner
    /// shadows from the palette and metrics, using the same offsets as the raised shadow; as
    /// inner shadows they read inverted, the dark edge at the upper-left and the light edge at
    /// the lower-right, so the shape looks pressed in rather than raised.
    ///
    /// Size the well with it, then place content inside to sit it in the recess:
    /// ```swift
    /// Color.clear.frame(width: 120, height: 120).neumorphicInnerShadow(in: Circle())
    /// ```
    /// Inset that content from the well's edge, for example with `.padding`, so the
    /// recessed lip stays visible; a shape drawn to the edge can cover it.
    ///
    /// - Parameters:
    ///   - shape: The shape of the well, for example `Circle()` or
    ///     `RoundedRectangle(cornerRadius: 16)`.
    ///   - depth: How deep the recess reads. Defaults to the environment metric.
    ///   - radius: The blur of the inner shadows. Defaults to the environment metric.
    func neumorphicInnerShadow<S: Shape>(in shape: S, depth: CGFloat? = nil, radius: CGFloat? = nil) -> some View {
        modifier(NeumorphicInnerShadow(shape: shape, depth: depth, radius: radius))
    }
}

@available(iOS 16, macOS 13, *)
private struct NeumorphicInnerShadow<S: Shape>: ViewModifier {
    @Environment(\.neumorphicPalette) private var palette
    @Environment(\.neumorphicMetrics) private var metrics
    let shape: S
    let depth: CGFloat?
    let radius: CGFloat?

    func body(content: Content) -> some View {
        let depth = depth ?? metrics.depth
        let radius = radius ?? metrics.shadowRadius
        // The well needs an opaque fill for its inner shadows to show. `background` is that
        // surface when the palette is built from one, but its memberwise default is `.clear`,
        // which would draw nothing; fall back to the opaque `gradientEnd` in that case.
        let fill = palette.background == .clear ? palette.gradientEnd : palette.background
        let offsets = NeumorphicMetrics.raisedShadowOffsets(depth: depth)
        return content.background(
            shape.fill(
                fill
                    .shadow(.inner(color: palette.lowerShadow, radius: radius, x: offsets.dark, y: offsets.dark))
                    .shadow(.inner(color: palette.upperShadow, radius: radius, x: offsets.light, y: offsets.light))
            )
        )
    }
}

#if DEBUG
@available(iOS 16, macOS 13, *)
struct NeumorphicInnerShadow_Previews: PreviewProvider {
    static var previews: some View {
        HStack(spacing: 44) {
            Color.clear.frame(width: 120, height: 120)
                .neumorphicInnerShadow(in: Circle())
            Color.clear.frame(width: 150, height: 82)
                .neumorphicInnerShadow(in: RoundedRectangle(cornerRadius: 18))
        }
        .padding(64)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(white: 0.90))
        .neumorphicTheme(NeumorphicPalette(surface: Color(white: 0.90)))
    }
}
#endif
