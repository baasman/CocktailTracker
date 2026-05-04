import SwiftUI

/// Bartender's Notebook color tokens. Light = cream paper, dark = oxblood/black.
/// All colors are programmatic so the design system is version-controlled in code,
/// not in the asset catalog. Use `Color.surface`, `Color.accentBB`, etc.
extension Color {
    static let surface = Color(
        light: Color(hex: 0xF5EDE0),
        dark: Color(hex: 0x1C0F0A)
    )

    static let surfaceElevated = Color(
        light: Color(hex: 0xFFFAF1),
        dark: Color(hex: 0x2A1812)
    )

    static let textPrimary = Color(
        light: Color(hex: 0x1C0F0A),
        dark: Color(hex: 0xF0E4D0)
    )

    static let textSecondary = Color(
        light: Color(hex: 0x5C4F3D),
        dark: Color(hex: 0x8C7E66)
    )

    /// Named `accentBB` to avoid collision with SwiftUI's `Color.accentColor`.
    static let accentBB = Color(
        light: Color(hex: 0xA85A1F),
        dark: Color(hex: 0xD4843E)
    )

    static let diffAdded = Color(
        light: Color(hex: 0x5A7A45),
        dark: Color(hex: 0x7BA968)
    )

    static let diffRemoved = Color(
        light: Color(hex: 0x8B3A35),
        dark: Color(hex: 0xB85450)
    )

    static let diffChanged = Color(
        light: Color(hex: 0xA87838),
        dark: Color(hex: 0xC49A4A)
    )

    static let divider = Color(
        light: Color(hex: 0xD8C9B0),
        dark: Color(hex: 0x3D2818)
    )
}

extension Color {
    init(light: Color, dark: Color) {
        self.init(uiColor: UIColor { trait in
            trait.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
        })
    }

    init(hex: UInt32) {
        let r = Double((hex >> 16) & 0xFF) / 255.0
        let g = Double((hex >> 8) & 0xFF) / 255.0
        let b = Double(hex & 0xFF) / 255.0
        self.init(red: r, green: g, blue: b)
    }
}
