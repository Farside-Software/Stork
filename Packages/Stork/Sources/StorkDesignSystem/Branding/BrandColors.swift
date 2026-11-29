//
//  BrandColors.swift
//  StorkDesignSystem
//
//  The Stork brand palette, defined in code (display-P3) so the colors resolve identically
//  in the app, widgets, watch, and host `swift build` without relying on asset-catalog
//  symbol generation. Declared on `ShapeStyle where Self == Color` (mirroring how Xcode's
//  generated color symbols and SwiftUI's built-ins work) so `.storkBlue` is usable both as
//  a `Color` value and directly in `.foregroundStyle`/`.fill`/`.tint`.
//

import SwiftUI

public extension ShapeStyle where Self == Color {
    /// Primary brand blue — boys, the info accent, and the app tint.
    static var storkBlue: Color { Color(.displayP3, red: 78 / 255, green: 171 / 255, blue: 255 / 255) }

    /// Brand pink — girls.
    static var storkPink: Color { Color(.displayP3, red: 233 / 255, green: 113 / 255, blue: 255 / 255) }

    /// Brand purple — loss and VBAC.
    static var storkPurple: Color { Color(.displayP3, red: 96 / 255, green: 54 / 255, blue: 255 / 255) }

    /// Brand orange — cesarean.
    static var storkOrange: Color { Color(.displayP3, red: 232 / 255, green: 103 / 255, blue: 43 / 255) }
}

// MARK: - Accessible variants
//
// The brand colours are decorative: white on the blue is 2.4:1, on the pink 2.5:1, on the
// orange 3.3:1, and the purple is 2.8:1 as text on a dark background. Use the brand colours
// for dots, marbles, charts and other marks that carry no text, and these where people
// have to read something:
//
//   • `*Ink`  — text, icons and tints drawn on the page background (light or dark).
//   • `*Fill` — fills that sit behind white text (buttons, the delivery cards).
//
// Each has a normal value and one for Increase Contrast; the ink also follows Dark Mode.
// WCAG ratios (normal / Increase Contrast): ink on #F2F2F7 and on #2C2C2E, fill with white.
//   blue    ink 4.7+ / 7.0+   fill 4.69 / 7.02
//   pink    ink 4.6+ / 7.0+   fill 4.65 / 7.15
//   purple  ink 5.4+ / 7.0+   fill 6.05 / 7.09
//   orange  ink 4.6+ / 7.0+   fill 4.66 / 7.04

public extension Color {
    static let storkBlueInk = Color.storkAdaptive(light: 0x226FB5, dark: 0x4EABFF, lightIncreased: 0x12528C, darkIncreased: 0x78BFFF)
    static let storkPinkInk = Color.storkAdaptive(light: 0xA73EBA, dark: 0xE971FF, lightIncreased: 0x812791, darkIncreased: 0xEF99FF)
    static let storkPurpleInk = Color.storkAdaptive(light: 0x6036FF, dark: 0xA086FF, lightIncreased: 0x4C25E0, darkIncreased: 0xBFAFFF)
    static let storkOrangeInk = Color.storkAdaptive(light: 0xBA4915, dark: 0xEA7640, lightIncreased: 0x913307, darkIncreased: 0xF2A784)

    static let storkBlueFill = Color.storkAdaptive(light: 0x2777BF, dark: 0x2777BF, lightIncreased: 0x165B99, darkIncreased: 0x165B99)
    static let storkPinkFill = Color.storkAdaptive(light: 0xB145C4, dark: 0xB145C4, lightIncreased: 0x8A2D9C, darkIncreased: 0x8A2D9C)
    static let storkPurpleFill = Color.storkAdaptive(light: 0x6036FF, dark: 0x6036FF, lightIncreased: 0x542CED, darkIncreased: 0x542CED)
    static let storkOrangeFill = Color.storkAdaptive(light: 0xC45019, dark: 0xC45019, lightIncreased: 0x9C380A, darkIncreased: 0x9C380A)

    /// A colour that follows Dark Mode and Increase Contrast. Values are sRGB hex.
    static func storkAdaptive(light: UInt32, dark: UInt32, lightIncreased: UInt32, darkIncreased: UInt32) -> Color {
        #if canImport(UIKit) && !os(watchOS)
        Color(UIColor { traits in
            let increased = traits.accessibilityContrast == .high
            let isDark = traits.userInterfaceStyle == .dark
            return UIColor(storkHex: isDark ? (increased ? darkIncreased : dark) : (increased ? lightIncreased : light))
        })
        #elseif os(watchOS)
        // The watch is always dark and has no dynamic colours: use the dark value.
        Color(.sRGB, red: Double((dark >> 16) & 0xFF) / 255, green: Double((dark >> 8) & 0xFF) / 255, blue: Double(dark & 0xFF) / 255)
        #else
        Color(.sRGB, red: Double((light >> 16) & 0xFF) / 255, green: Double((light >> 8) & 0xFF) / 255, blue: Double(light & 0xFF) / 255)
        #endif
    }
}

public extension ShapeStyle where Self == Color {
    static var storkBlueInk: Color { Color.storkBlueInk }
    static var storkPinkInk: Color { Color.storkPinkInk }
    static var storkPurpleInk: Color { Color.storkPurpleInk }
    static var storkOrangeInk: Color { Color.storkOrangeInk }
    static var storkBlueFill: Color { Color.storkBlueFill }
    static var storkPinkFill: Color { Color.storkPinkFill }
    static var storkPurpleFill: Color { Color.storkPurpleFill }
    static var storkOrangeFill: Color { Color.storkOrangeFill }
}

#if canImport(UIKit) && !os(watchOS)
import UIKit

private extension UIColor {
    convenience init(storkHex hex: UInt32) {
        self.init(red: CGFloat((hex >> 16) & 0xFF) / 255, green: CGFloat((hex >> 8) & 0xFF) / 255, blue: CGFloat(hex & 0xFF) / 255, alpha: 1)
    }
}
#endif
