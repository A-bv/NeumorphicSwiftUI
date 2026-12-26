# NeumorphicSwiftUI

**NeumorphicSwiftUI adds button and toggle styles to SwiftUI, and a shadow for any view, that look pressed into or raised out of the background.**

[![CI](https://github.com/A-bv/NeumorphicSwiftUI/actions/workflows/ci.yml/badge.svg)](https://github.com/A-bv/NeumorphicSwiftUI/actions/workflows/ci.yml)
![iOS 15+](https://img.shields.io/badge/iOS-15%2B-1575F9)
![macOS 12+](https://img.shields.io/badge/macOS-12%2B-1575F9)
![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?logo=swift&logoColor=white)
[![License: MIT](https://img.shields.io/badge/License-MIT-3DA639)](LICENSE)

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

In Xcode, open **File ▸ Add Package Dependencies…** and paste the URL:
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

## Architecture

The library is a styling layer for SwiftUI views: it has no app, no screens, no storage and no networking. The code has three public parts:

- **Styles** draw the controls: `NeumorphicButtonStyle` and `NeumorphicToggleStyle` are SwiftUI `ButtonStyle` and `ToggleStyle` values. Both build on one internal surface, so a button and a toggle under the same theme look the same.
- **Shadows** give a shape its relief: `neumorphicShadow()` adds the raised shadow pair behind a filled shape, and `neumorphicInnerShadow(in:)` carves a given shape into a recessed well (iOS 16, macOS 13).
- **Theming** holds the look: `NeumorphicPalette` holds the colors, and `NeumorphicMetrics` holds the shape.
  - e.g. the corner radius, the shadow blur, the stroke width and the depth.

The parts meet in the SwiftUI environment. `neumorphicTheme(_:)` sets the palette and `neumorphicMetrics(_:)` sets the metrics for the views under it. The Styles and the Shadows read them from there, so changing either redraws the views that read it. Both have a default, so there is no setup step. There is no global state.

Every shadow offset is computed from `depth`. The raised shadow and the recessed well use the same pair of offsets. One is drawn behind the shape and the other inside it, which flips the relief. A pressed button, or a toggle that is on, swaps its two shadows and halves their offsets.

The package layers on top of your own views, and you still draw your own background. The default palette, used when you set none, suits a light background.

## Tests
Run the suite from the package root. It covers the palette derivation, the shadow geometry, and that the button style and both shadows render:
```bash
swift test
```

## License
MIT. See [LICENSE](LICENSE).
