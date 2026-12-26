# NeumorphicSwiftUI

**Button and toggle styles for SwiftUI, and a shadow for any view, that look pressed into or raised out of the background.**

[![CI](https://github.com/A-bv/NeumorphicSwiftUI/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicSwiftUI/actions/workflows/ci.yml)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
![iOS 15+ | macOS 12+](https://img.shields.io/badge/platform-iOS%2015%2B%20%7C%20macOS%2012%2B-007AFF?logo=apple&logoColor=white)
![SPM](https://img.shields.io/badge/SPM-compatible-success)
[![License: MIT](https://img.shields.io/badge/License-MIT-lightgrey)](LICENSE)

This is the neumorphic look: a control shares the background color and stands out only through light and shadow. One surface color builds the whole palette, or you set every color by hand. It has no dependencies.

<table>
  <tr>
    <td width="50%"><img src="Docs/demo-blue.png" width="100%" alt="Slate-blue theme"></td>
    <td width="50%"><img src="Docs/demo-pink.png" width="100%" alt="Blush theme"></td>
  </tr>
  <tr>
    <td width="50%"><img src="Docs/demo-teal.png" width="100%" alt="Mint theme"></td>
    <td width="50%"><img src="Docs/demo-purple.png" width="100%" alt="Lilac theme"></td>
  </tr>
</table>

*Press the button, hold the switch. The same controls in light and dark, shown in four of the palettes you can give it.*

## Install

In Xcode, **File ▸ Add Package Dependencies…** and paste:
```
https://github.com/A-bv/NeumorphicSwiftUI
```

## Usage
Import it, then pick one color near the top of your app (`myGray` below stands for your own
color, e.g. `extension Color { static let myGray = Color(white: 0.9) }`):
```swift
import NeumorphicSwiftUI

ContentView()
    .neumorphicTheme(NeumorphicPalette(surface: .myGray))
```
`.neumorphicTheme` only puts the palette in the environment; your view still draws its own
background, so give that view the same color for the controls to blend in. Give it a surface
color that adapts to light and dark, such as a system or asset color, and the whole palette
adapts with it.

Then style anything inside it:
```swift
Button("Send") {}.buttonStyle(NeumorphicButtonStyle())
Toggle("Dark", isOn: $isOn).toggleStyle(NeumorphicToggleStyle())
Circle().fill(Color.myGray).neumorphicShadow()
```
To set every color yourself, use the memberwise initializer, which takes them all.

To change the corner radius, shadow softness, or depth, pass metrics alongside the palette:
```swift
ContentView()
    .neumorphicTheme(
        NeumorphicPalette(surface: .myGray),
        metrics: NeumorphicMetrics(cornerRadius: 20, shadowRadius: 16, depth: 16))
```

To carve a shape into a recessed well instead of raising a control, use the inner shadow (iOS 16 / macOS 13):
```swift
Color.clear.frame(width: 120, height: 120).neumorphicInnerShadow(in: Circle())
Text("-12 dB").padding(28).neumorphicInnerShadow(in: RoundedRectangle(cornerRadius: 16))
```
On iOS 15 / macOS 12 this modifier does not exist, so keep it behind your own
`if #available(iOS 16, macOS 13, *)` check.

See the button, toggle, and raised shadow in code: [`Examples/DemoApp`](Examples/DemoApp).

## Accessibility

Not reviewed against WCAG 2.1 AA.

- **VoiceOver:** the toggle is announced as a switch with its on or off value, a button keeps its label, and the shadows are skipped.
- **Text size:** labels follow the user's chosen size, because the styles don't change their font.
- **Contrast:** a control has the color of its background, so its edges are faint. Check them with your colors.

## Architecture

The library is a styling layer for SwiftUI views: it has no app, no screens, no storage, no networking and no global state. The code has three public parts:

- **Styles** draw a button and a toggle, as a SwiftUI `ButtonStyle` and a `ToggleStyle`.
  - e.g. `NeumorphicButtonStyle`, `NeumorphicToggleStyle`.
- **Shadows** make a shape look raised or pressed in: one raises a filled shape, the other carves a shape into a recessed well.
  - e.g. `neumorphicShadow()`, `neumorphicInnerShadow(in:)`.
- **Theme** holds the look: the colors and the sizes.
  - e.g. `NeumorphicPalette` for the colors, `NeumorphicMetrics` for the corner radius, shadow blur, stroke width and depth.

Workflow:

- **Set:** the app sets the Theme on a view, and the SwiftUI environment passes it to the views under it.
  - e.g. `neumorphicTheme(_:)` for the colors, `neumorphicMetrics(_:)` for the sizes.
- **Draw:** the Styles and the Shadows read the Theme from the environment, so a change to the Theme redraws them.

Design choices:

- **Defaults:** the colors and the sizes each have a default, so there is no setup step. The default colors suit a light background.
- **Shared surface:** the two Styles draw with the same internal view, so a button and a toggle under the same Theme look the same.
  - e.g. `NeumorphicSurface`.
- **Depth:** every shadow's offset, its distance from the shape, is computed from the depth, so a larger depth looks more raised, and a well looks deeper.
- **Raised and recessed:** the raised shadow and the recessed well use the same two offsets. The first draws its shadows behind the shape. The second draws them inside it, which makes the shape look pressed in.
- **Pressed look:** a pressed button, or a toggle that is on, swaps its two shadows and halves their offsets.
- **Separate shadows:** a raised shape has a light shadow and a dark one. The Styles and the raised shadow draw each one behind its own copy of the shape, so one does not shade the other.
- **Concurrency:** the Theme's colors and sizes are `Sendable`, safe to use from any thread.

## Tests

```sh
swift test
```

The tests cover the palette derivation, the shadow geometry, and that the button style and both shadows render.

## License
MIT. See [LICENSE](LICENSE).
