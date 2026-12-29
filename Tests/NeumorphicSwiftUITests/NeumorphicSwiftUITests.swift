import Testing
import SwiftUI
import CoreGraphics
#if canImport(UIKit)
import UIKit
#elseif canImport(AppKit)
import AppKit
#endif
@testable import NeumorphicSwiftUI

@MainActor
struct NeumorphicSwiftUITests {
    @Test func paletteDefaultsAreSensible() {
        let palette = NeumorphicPalette()
        // The two gradient shades differ so the neumorphic depth shows without a theme.
        #expect(palette.gradientStart == Color(white: 0.97))
        #expect(palette.gradientEnd == Color(white: 0.86))
        #expect(palette.gradientStart != palette.gradientEnd)
        #expect(palette.background == .clear)
        #expect(palette.highlightStroke == .accentColor)
    }

    @Test func environmentDefaultsToThePaletteDefaults() {
        let palette = EnvironmentValues().neumorphicPalette
        #expect(palette.gradientStart == Color(white: 0.97))
        #expect(palette.background == .clear)
    }

    @Test func settingThePaletteEnvironmentValueStoresIt() {
        // The `.neumorphicTheme(_:)` modifier writes this same key; reading back the modified
        // view's environment needs a host, so this covers the key the modifier sets.
        var environment = EnvironmentValues()
        environment.neumorphicPalette = NeumorphicPalette(gradientStart: .red, background: .black)

        #expect(environment.neumorphicPalette.gradientStart == .red)
        #expect(environment.neumorphicPalette.background == .black)
    }

    @Test func surfaceInitDerivesDistinctShadesFromOneColor() {
        let surface = Color(white: 0.9)
        let palette = NeumorphicPalette(surface: surface)
        #expect(palette.highlightStroke == .accentColor)
        #if canImport(AppKit) || canImport(UIKit)
        // gradientStart is the lighter shade and gradientEnd the darker one. Comparing the two
        // Color values directly only proves they are different objects, because the derived shades
        // are dynamic colors that never compare equal; resolve each and check the brightness order
        // instead, so the test fails if both shades are derived with the same brightness shift.
        for appearance in testAppearances {
            // This surface is inside the brightness limits, so background keeps its brightness.
            #expect(abs(resolvedBrightness(of: palette.background, in: appearance) - 0.9) < 0.01)
            #expect(resolvedRedComponent(of: palette.gradientStart, in: appearance)
                > resolvedRedComponent(of: palette.gradientEnd, in: appearance))
        }
        #endif
    }

    @Test func surfaceInitUsesTheGivenAccent() {
        let palette = NeumorphicPalette(surface: Color(white: 0.9), accent: .red)
        #expect(palette.highlightStroke == .red)
    }

    @Test func aCustomBaseStrokeIsKept() {
        // Deriving baseStroke happens only in init(surface:). A color set through the memberwise
        // initializer must reach the drawing unchanged, so an app keeps control of its outline.
        let palette = NeumorphicPalette(baseStroke: .red)
        #expect(palette.baseStroke == .red)
    }

#if canImport(AppKit) || canImport(UIKit)
    @available(macOS 12.0, *)
    @Test func aPaletteFromADynamicSurfaceKeepsItsShadesDynamic() {
        // A surface that differs between light and dark should yield derived shades that do too.
        let surface = dynamicGraySurface(light: 0.90, dark: 0.17)
        let shade = NeumorphicPalette(surface: surface).gradientEnd
        let light = resolvedRedComponent(of: shade, in: testAppearances[0])
        let dark = resolvedRedComponent(of: shade, in: testAppearances[1])
        #expect(abs(light - dark) > 0.1)
    }

    @available(macOS 12.0, *)
    @Test func theContrastEdgeMeetsThreeToOneOnLightAndDarkSurfaces() {
        // The Increase Contrast edge must clear WCAG 1.4.11 (3:1) against the surface it outlines,
        // for a light and a dark surface, in both appearances.
        for surface in [Color(white: 0.90), Color(white: 0.15)] {
            let palette = NeumorphicPalette(surface: surface)
            for appearance in testAppearances {
                #expect(resolvedContrast(palette.contrastEdge, palette.background, in: appearance) >= 3.0)
            }
        }
    }

    @Test func theDerivedPressedOutlineMeetsThreeToOneOnLightDarkAndVividSurfaces() {
        // The pressed and on outline fades to baseStroke, so a palette derived from one surface
        // must give a baseStroke that clears 3:1 against the surface, on light, dark and vivid.
        let surfaces: [Color] = [Color(white: 0.90), Color(white: 0.15), Color(red: 0, green: 0.45, blue: 1.0)]
        for surface in surfaces {
            let palette = NeumorphicPalette(surface: surface)
            for appearance in testAppearances {
                #expect(resolvedContrast(palette.baseStroke, palette.background, in: appearance) >= 3.0)
            }
        }
    }

    @available(macOS 12.0, *)
    @Test func extremeSurfacesKeepBothRaisedShadows() {
        // A white, black or vivid surface used to collapse one shadow onto the surface, losing half
        // the raised look. Each derived shadow must now sit a clear step above and below the surface.
        let surfaces: [Color] = [Color(white: 1.0), Color(white: 0.0), Color(red: 0, green: 0.45, blue: 1.0)]
        for surface in surfaces {
            let palette = NeumorphicPalette(surface: surface)
            for appearance in testAppearances {
                let base = resolvedBrightness(of: palette.background, in: appearance)
                #expect(resolvedBrightness(of: palette.upperShadow, in: appearance) - base >= 0.06)
                #expect(base - resolvedBrightness(of: palette.lowerShadow, in: appearance) >= 0.06)
            }
        }
    }
#endif

    @Test func metricsDefaultsMatchTheBuiltInLook() {
        let metrics = NeumorphicMetrics()
        #expect(metrics.cornerRadius == 10)
        #expect(metrics.shadowRadius == 10)
        #expect(metrics.strokeWidth == 4)
        #expect(metrics.depth == 10)
        #expect(metrics.lightShadowReach == 0.5)
    }

    @Test func raisedShadowOffsetsCastOutward() {
        let offsets = NeumorphicMetrics().shadowOffsets(isHighlighted: false)
        #expect(offsets.near == -10)
        #expect(offsets.far == 10)
    }

    @Test func pressedShadowOffsetsPullInward() {
        let offsets = NeumorphicMetrics().shadowOffsets(isHighlighted: true)
        #expect(offsets.near == 5)
        #expect(offsets.far == -5)
    }

    @Test func depthScalesTheShadowOffsets() {
        let deep = NeumorphicMetrics(depth: 24)
        #expect(deep.shadowOffsets(isHighlighted: false) == (near: -24, far: 24))
        #expect(deep.shadowOffsets(isHighlighted: true) == (near: 12, far: -12))
    }

    @Test func settingTheMetricsEnvironmentValueStoresIt() {
        // As above: `.neumorphicMetrics(_:)` and `.neumorphicTheme(_:metrics:)` write this key.
        var environment = EnvironmentValues()
        environment.neumorphicMetrics = NeumorphicMetrics(cornerRadius: 20, depth: 6)
        #expect(environment.neumorphicMetrics.cornerRadius == 20)
        #expect(environment.neumorphicMetrics.depth == 6)
    }

    @Test func environmentDefaultsToTheMetricsDefaults() {
        #expect(EnvironmentValues().neumorphicMetrics.cornerRadius == 10)
    }

    @Test func raisedModifierOffsetsCastDarkOutAndLightHalfBack() {
        // The pair shared by neumorphicShadow() and neumorphicInnerShadow(in:). The default
        // reach 0.5 keeps the light shadow half the distance of the dark one.
        let offsets = NeumorphicMetrics().raisedShadowOffsets(depth: 12)
        #expect(offsets.dark == 12)
        #expect(offsets.light == -6)
    }

    @Test func lightShadowReachScalesOnlyTheLightOffset() {
        // A full reach casts the light shadow as far as the dark one; the dark side is untouched.
        let even = NeumorphicMetrics(lightShadowReach: 1).raisedShadowOffsets(depth: 12)
        #expect(even == (dark: 12, light: -12))
        // A smaller reach pulls only the light shadow in.
        let shallow = NeumorphicMetrics(lightShadowReach: 0.25).raisedShadowOffsets(depth: 12)
        #expect(shallow == (dark: 12, light: -3))
    }

    @Test func lightShadowReachLeavesTheButtonAndToggleUnchanged() {
        // The button and toggle cast their raised shadows through shadowOffsets(isHighlighted:),
        // not raisedShadowOffsets, so lightShadowReach must never reach them. Even a full reach
        // leaves both the raised and the pressed offset pairs exactly as the default does.
        let even = NeumorphicMetrics(depth: 10, lightShadowReach: 1)
        #expect(even.shadowOffsets(isHighlighted: false) == (near: -10, far: 10))
        #expect(even.shadowOffsets(isHighlighted: true) == (near: 5, far: -5))
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func recessedWellDrawsSomethingUnderTheDefaultPalette() throws {
        // Checks only that the well renders non-background pixels under the default palette
        // (the fill fallback). It does not judge the recess direction.
        let view = Color.clear.frame(width: 120, height: 120)
            .neumorphicInnerShadow(in: Circle())
            .padding(30)
            .background(Color(white: 0.86))
            .neumorphicTheme(NeumorphicPalette())
        let image = try #require(render(view))
        #expect(image.pixelsDifferingFromBackground() > 200)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func raisedShadowDrawsBehindAShape() throws {
        // Checks only that the raised modifier renders non-background pixels, not their layout.
        let surface = Color(white: 0.9)
        let view = Circle().fill(surface).frame(width: 110, height: 110)
            .neumorphicShadow()
            .padding(30)
            .background(surface)
            .neumorphicTheme(NeumorphicPalette(surface: surface))
        let image = try #require(render(view))
        #expect(image.pixelsDifferingFromBackground() > 200)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func lightShadowReachReachesTheRaisedDrawing() throws {
        // A custom reach must change what is drawn, not only the offset pair. Render the same
        // raised circle with the default and a full reach; the full reach pushes the light
        // shadow further to the upper-left, so an outer upper-left point reads brighter.
        let surface = Color(white: 0.85)
        func raised(reach: CGFloat) -> RenderedImage? {
            render(ZStack {
                surface
                Circle().fill(surface).frame(width: 120, height: 120).neumorphicShadow()
            }
            .neumorphicTheme(
                NeumorphicPalette(surface: surface),
                metrics: NeumorphicMetrics(shadowRadius: 12, depth: 24, lightShadowReach: reach)),
                side: 200)
        }
        let half = try #require(raised(reach: 0.5))
        let full = try #require(raised(reach: 1))
        #expect(full.averageLuminance(x: 30, y: 30) > half.averageLuminance(x: 30, y: 30) + 2)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func raisedAndRecessedReadAsOppositeReliefs() throws {
        // The raised shadow and the recessed well pass the same offset pair; the relief flips
        // only because one draws behind the shape and the other inside it. Compare the
        // upper-left and lower-right brightness of each look to pin that opposite reading.
        let deep = NeumorphicMetrics(shadowRadius: 12, depth: 24)
        let surface = Color(white: 0.85)

        let raised = try #require(render(ZStack {
            surface
            Circle().fill(surface).frame(width: 120, height: 120).neumorphicShadow()
        }
        .neumorphicTheme(NeumorphicPalette(surface: surface), metrics: deep), side: 200))
        // Raised: light shadow upper-left, dark shadow lower-right.
        #expect(raised.averageLuminance(x: 38, y: 38) > raised.averageLuminance(x: 162, y: 162) + 8)

        let recessed = try #require(render(ZStack {
            Color(white: 0.86)
            Color.clear.frame(width: 140, height: 140).neumorphicInnerShadow(in: Circle())
        }
        .neumorphicTheme(NeumorphicPalette(), metrics: deep), side: 200))
        // Recessed: the relief flips, dark upper-left and light lower-right.
        #expect(recessed.averageLuminance(x: 66, y: 66) < recessed.averageLuminance(x: 134, y: 134) - 8)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func aDisabledControlRendersDimmerThanAnEnabledOne() throws {
        let surface = Color(white: 0.85)
        func control(disabled: Bool) -> some View {
            ZStack {
                surface
                Button("Go") {}.buttonStyle(NeumorphicButtonStyle()).disabled(disabled)
            }
            .neumorphicTheme(NeumorphicPalette(surface: surface))
        }
        let enabled = try #require(render(control(disabled: false), side: 200)).totalContrastFromBackground()
        let disabled = try #require(render(control(disabled: true), side: 200)).totalContrastFromBackground()
        #expect(enabled > 0)
        // The disabled surface renders at half opacity, so it blends toward the background.
        #expect(disabled < enabled * 0.8)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test func theToggleStyleLooksDifferentOnAndOff() throws {
        let surface = Color(white: 0.85)
        func toggle(_ on: Bool) -> some View {
            Toggle("Dark", isOn: .constant(on))
                .toggleStyle(NeumorphicToggleStyle())
                .labelsHidden()
                .padding(30)
                .background(surface)
                .neumorphicTheme(NeumorphicPalette(surface: surface))
        }
        let on = try #require(render(toggle(true)))
        let off = try #require(render(toggle(false)))
        #expect(on.differs(from: off) > 150)
    }

    @available(macOS 13.0, iOS 16.0, *)
    @Test(arguments: [NeumorphicMetrics(cornerRadius: 40), NeumorphicMetrics(strokeWidth: 12)])
    func customMetricsReachTheDrawing(custom: NeumorphicMetrics) throws {
        // An on toggle shows its accent outline, so a custom corner radius or a custom stroke
        // width each changes the drawing; the render must differ from the default metrics.
        let surface = Color(white: 0.85)
        func toggle(_ metrics: NeumorphicMetrics) -> some View {
            Toggle("Dark", isOn: .constant(true))
                .toggleStyle(NeumorphicToggleStyle())
                .labelsHidden()
                .padding(30)
                .background(surface)
                .neumorphicTheme(NeumorphicPalette(surface: surface), metrics: metrics)
        }
        let standard = try #require(render(toggle(NeumorphicMetrics())))
        let changed = try #require(render(toggle(custom)))
        #expect(standard.differs(from: changed) > 150)
    }
}

/// A rendered bitmap of a view, with helpers to measure it. Build one with `render(_:)`.
@available(macOS 13.0, iOS 16.0, *)
private struct RenderedImage {
    let pixels: [UInt8]
    let width: Int
    let height: Int
    let bytesPerRow: Int

    private func luminance(x: Int, y: Int) -> Double {
        let i = y * bytesPerRow + x * 4
        return 0.299 * Double(pixels[i]) + 0.587 * Double(pixels[i + 1]) + 0.114 * Double(pixels[i + 2])
    }

    /// The top-left corner, taken as the background.
    private var backgroundLuminance: Double { luminance(x: 2, y: 2) }

    /// Average luminance (0-255) of a box centered on (x, y).
    func averageLuminance(x: Int, y: Int, box: Int = 10) -> Double {
        var sum = 0.0, count = 0
        for yy in (y - box)...(y + box) where yy >= 0 && yy < height {
            for xx in (x - box)...(x + box) where xx >= 0 && xx < width {
                sum += luminance(x: xx, y: yy)
                count += 1
            }
        }
        return count == 0 ? 0 : sum / Double(count)
    }

    /// Number of pixels whose luminance is more than `threshold` from the background.
    func pixelsDifferingFromBackground(threshold: Double = 16) -> Int {
        let background = backgroundLuminance
        var differing = 0
        for y in 0..<height {
            for x in 0..<width where abs(luminance(x: x, y: y) - background) > threshold {
                differing += 1
            }
        }
        return differing
    }

    /// Sum over every pixel of its luminance distance from the background.
    func totalContrastFromBackground() -> Double {
        let background = backgroundLuminance
        var total = 0.0
        for y in 0..<height {
            for x in 0..<width {
                total += abs(luminance(x: x, y: y) - background)
            }
        }
        return total
    }

    /// Number of pixels whose luminance differs from the matching pixel of `other` by more
    /// than `threshold`. Both renders must be the same size.
    func differs(from other: RenderedImage, threshold: Double = 16) -> Int {
        guard width == other.width, height == other.height else { return max(width * height, other.width * other.height) }
        var differing = 0
        for y in 0..<height {
            for x in 0..<width where abs(luminance(x: x, y: y) - other.luminance(x: x, y: y)) > threshold {
                differing += 1
            }
        }
        return differing
    }
}

/// Renders a view off-screen to a `side` by `side` bitmap. Returns nil when ImageRenderer
/// produces no image, so a caller using `try #require` fails the test instead of measuring
/// an empty result.
@available(macOS 13.0, iOS 16.0, *)
@MainActor
private func render(_ view: some View, side: CGFloat = 180) -> RenderedImage? {
    let renderer = ImageRenderer(content: view.frame(width: side, height: side))
    renderer.scale = 1
    guard let cgImage = renderer.cgImage else { return nil }
    let width = cgImage.width, height = cgImage.height
    let bytesPerRow = width * 4
    var pixels = [UInt8](repeating: 0, count: bytesPerRow * height)
    guard let context = CGContext(
        data: &pixels, width: width, height: height, bitsPerComponent: 8,
        bytesPerRow: bytesPerRow, space: CGColorSpaceCreateDeviceRGB(),
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    ) else { return nil }
    context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))
    return RenderedImage(pixels: pixels, width: width, height: height, bytesPerRow: bytesPerRow)
}

#if canImport(AppKit) || canImport(UIKit)
// One light and one dark appearance, in that order, that the color tests resolve dynamic colors
// against. On iOS these are trait collections; on macOS they are the aqua appearances.
#if canImport(UIKit)
private typealias TestAppearance = UITraitCollection
private let testAppearances: [UITraitCollection] = [
    UITraitCollection(userInterfaceStyle: .light),
    UITraitCollection(userInterfaceStyle: .dark),
]
#elseif canImport(AppKit)
private typealias TestAppearance = NSAppearance
private let testAppearances: [NSAppearance] = [
    NSAppearance(named: .aqua)!,
    NSAppearance(named: .darkAqua)!,
]
#endif

/// A gray surface that resolves to `light` in a light appearance and `dark` in a dark one, so a
/// test can check that shades derived from a dynamic surface stay dynamic.
@MainActor
private func dynamicGraySurface(light: Double, dark: Double) -> Color {
    #if canImport(UIKit)
    return Color(uiColor: UIColor { traits in
        UIColor(white: traits.userInterfaceStyle == .dark ? dark : light, alpha: 1)
    })
    #else
    return Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua
            ? NSColor(white: dark, alpha: 1) : NSColor(white: light, alpha: 1)
    })
    #endif
}

/// The sRGB components (0-1) of `color` resolved for a specific light or dark appearance. The
/// four measurements below all read from this one platform bridge.
@MainActor
private func resolvedRGBA(of color: Color, in appearance: TestAppearance)
    -> (r: Double, g: Double, b: Double, a: Double) {
    #if canImport(UIKit)
    let resolved = UIColor(color).resolvedColor(with: appearance)
    var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
    resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
    return (Double(r), Double(g), Double(b), Double(a))
    #else
    var rgba = (r: 0.0, g: 0.0, b: 0.0, a: 0.0)
    appearance.performAsCurrentDrawingAppearance {
        if let rgb = NSColor(color).usingColorSpace(.deviceRGB) {
            rgba = (Double(rgb.redComponent), Double(rgb.greenComponent),
                    Double(rgb.blueComponent), Double(rgb.alphaComponent))
        }
    }
    return rgba
    #endif
}

/// The red component (0-1) of a color resolved for a specific appearance.
@MainActor
private func resolvedRedComponent(of color: Color, in appearance: TestAppearance) -> Double {
    resolvedRGBA(of: color, in: appearance).r
}

/// The WCAG relative luminance of a color resolved for a specific appearance.
@MainActor
private func resolvedLuminance(of color: Color, in appearance: TestAppearance) -> Double {
    let c = resolvedRGBA(of: color, in: appearance)
    func lin(_ v: Double) -> Double { v <= 0.03928 ? v / 12.92 : pow((v + 0.055) / 1.055, 2.4) }
    return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b)
}

/// The WCAG contrast ratio between two colors, each resolved for `appearance`.
@MainActor
private func resolvedContrast(_ a: Color, _ b: Color, in appearance: TestAppearance) -> Double {
    let la = resolvedLuminance(of: a, in: appearance)
    let lb = resolvedLuminance(of: b, in: appearance)
    return (max(la, lb) + 0.05) / (min(la, lb) + 0.05)
}

/// The HSB brightness (0-1) of a color resolved for a specific appearance, which is the largest
/// of its three sRGB components.
@MainActor
private func resolvedBrightness(of color: Color, in appearance: TestAppearance) -> Double {
    let c = resolvedRGBA(of: color, in: appearance)
    return max(c.r, c.g, c.b)
}
#endif
