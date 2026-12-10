import SwiftUI
import AppKit

/// Global visual tokens. Paired with the restrained "single accent color + monochrome rest" style,
/// keeping all four screens consistent in spacing, corner radius, and fill, and toning down the
/// "tool/dashboard" feel.
enum Theme {
    /// Control panel width.
    static let panelWidth: CGFloat = 320
    /// Left label column width for settings rows: aligns the leading edge of controls in paired inline
    /// rows like "pattern / intensity", without truncation across languages.
    static let rowLabelWidth: CGFloat = 76
    /// Common corner radius.
    static let corner: CGFloat = 8
    /// Neutral button/swatch fill (adapts to light/dark, introduces no extra hue).
    static let neutralFill = Color.primary.opacity(0.05)
    /// Neutral foreground (slightly dimmer than pure primary, so it doesn't compete with the accent color).
    static let neutralLabel = Color.primary.opacity(0.82)
    /// Smallest comfortable pointer target (pt): WCAG 2.2 "target size (minimum)", and about the system's
    /// regular control height. Icon-only buttons and text links are padded up to this — a bare 12–15 pt
    /// SF Symbol or 11 pt caption is a precision task with a mouse.
    static let minHit: CGFloat = 24
    /// Fill of custom capsule controls (the number stepper). Measured against the system's bordered
    /// controls on a grouped-form row (black ≈6 % in light, white ≈10 % in dark), so a custom control sits
    /// beside native ones without standing out.
    static let controlFill = Color(nsColor: NSColor(name: nil) { appearance in
        appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
            ? NSColor.white.withAlphaComponent(0.10)
            : NSColor.black.withAlphaComponent(0.064)
    })
}
